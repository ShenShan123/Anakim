"""Evaluate frozen Phase 1 models or support-only baselines at matched budgets."""

import argparse
import os
from pathlib import Path
import sys
import time

import numpy as np
import torch
from scipy.special import expit

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.release import read, write_table
from anakim.dataset.transfer import BUDGETS, RELEASES, Cell, decode, load_cells
from anakim.evaluation.transfer import baseline, score, tabpfn
from anakim.models.circuit import CircuitRegressor
from anakim.pdk.catalog import digest
from anakim.simulation.qualification import write_json
from anakim.training.transfer import Fold, Grid, folds


def restore(grid: Grid, folder: Path, fold: Fold, lut: bool) -> CircuitRegressor:
    info = read(folder / "manifest.json")
    cfg = info["config"]
    if (info.get("relative", False) != grid.relative or Fold(**info["fold"]) != fold
            or info["releases"] != RELEASES or info["lut"] != lut
            or info["sources"] != [[c.topology, c.pdk] for c in grid.cells if fold.source(c)]
            or info["targets"] != [[c.topology, c.pdk] for c in grid.cells if fold.target(c)]
            or digest(folder / "model.pt") != read(folder / "training.json")["sha256"]):
        raise ValueError(f"incompatible provenance for {folder}")
    model = CircuitRegressor(grid.x.size(-1), cfg["width"], cfg["layers"], grid.relative)
    model.load_state_dict(torch.load(folder / "model.pt", map_location="cpu", weights_only=True))
    return model.to(grid.device).eval().requires_grad_(False)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run-id", required=True)
    parser.add_argument("--device", default="cuda" if torch.cuda.is_available() else "cpu")
    parser.add_argument("--method", choices=["topology", "technology", "joint", "variants", "variants_technology",
                                             "familiar", "all", "tabpfn", "gp", "mean", "trees"],
                        required=True)
    parser.add_argument("--checkpoint", type=Path, help="Local TabPFN v2 regressor")
    parser.add_argument("--no-lut", action="store_true")
    parser.add_argument("--support-seed", type=int, nargs="+", help="Resample nested supports from train designs")
    args = parser.parse_args()
    work = Path(os.environ.get("ANAKIM_WORKDIR") or REPO).expanduser()
    root = work / "runs/experiments" / args.run_id
    if args.method == "tabpfn" and args.checkpoint is None:
        parser.error("supply the pinned TabPFN weights with --checkpoint")
    cells = load_cells(work / "data/releases")
    methods = ("technology", "variants", "variants_technology") if args.method == "familiar" else [args.method]
    grid = None
    for method in methods:
        jobs = folds(cells, method)
        if jobs and grid is None:
            info = read(root / jobs[0].name / "manifest.json")
            grid = Grid(cells, args.device, not args.no_lut, info.get("relative", False))
        for seed in args.support_seed or [None]:
            evaluate(args, root, cells, grid, jobs, method, seed)


def evaluate(args: argparse.Namespace, root: Path, cells: list[Cell], grid: Grid | None, jobs: list[Fold],
             method: str, seed: int | None) -> None:
    out = root / ("scores" if seed is None else f"scores-{seed}") / method
    if jobs and grid is None:
        raise ValueError("neural models require a feature grid")
    for fold in jobs:
        if not (root / fold.name / "training.json").is_file():
            raise FileNotFoundError(f"training incomplete for {fold.name}")
    regressor = None
    if method == "tabpfn":
        os.environ["TABPFN_DISABLE_TELEMETRY"] = "1"
        regressor = tabpfn(args.checkpoint, args.device)
    out.mkdir(parents=True, exist_ok=False)
    records, times = [], []
    budgets = BUDGETS if jobs else BUDGETS[1:]
    if method == "all":
        # This checkpoint has already learned from the entire support pool.
        budgets = (0,)
    for fold in jobs or [None]:
        if fold:
            model = restore(grid, root / fold.name, fold, not args.no_lut)
        for i, c in enumerate(cells):
            if fold and not fold.target(c):
                continue
            predictions = []
            for k in budgets:
                start = time.monotonic()
                if fold:
                    z = grid.evaluate(model, i, k, "test", seed)
                    pred = decode(z, c.kind, c.conditions[0]["vdd_v"], grid.relative)
                    pred[..., 3] = expit(pred[..., 3])
                else:
                    pred = baseline(c, k, method, regressor, seed)
                times.append(dict(topology=c.topology, pdk=c.pdk, support=k, seconds=time.monotonic() - start))
                if fold:
                    # Intervene on all three hidden regression labels and auxiliary outcomes.
                    query = c.indices("test")
                    original = grid.y[i, :, query].clone()
                    grid.y[i, :, query] = torch.nan
                    np.testing.assert_array_equal(z, grid.evaluate(model, i, k, "test", seed))
                    grid.y[i, :, query] = original
                records.extend(score(c, pred, method, k))
                predictions.append(pred)
            name = f"{c.topology}-{c.pdk}"
            np.savez_compressed(out / f"{name}.npz", support=c.ids[c.support(seed)[:max(budgets)]].astype(str),
                                query=c.ids[c.indices("test")].astype(str), budgets=budgets,
                                conditions=[p["device_condition_id"] for p in c.conditions],
                                predictions=np.stack(predictions))
            print(method, name, len(times), flush=True)
    expected = 60 if method in ("variants", "variants_technology") else 180
    if len(times) != expected * len(budgets):
        raise ValueError("incomplete evaluation")
    write_table(out / "scores.csv", records)
    write_table(out / "timings.csv", times)
    write_json(out / "manifest.json", dict(releases=RELEASES, method=method, budgets=budgets, support_seed=seed,
               hidden_label_checks=len(times) if jobs else 0, device=args.device,
               checkpoint=digest(args.checkpoint) if args.checkpoint else None))


if __name__ == "__main__":
    main()
