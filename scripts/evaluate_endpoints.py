"""Evaluate locked final checkpoints or matched local regressors on category endpoints."""

import argparse
from dataclasses import asdict
import os
from pathlib import Path
import sys
import time

os.environ.setdefault("TABPFN_DISABLE_TELEMETRY", "1")
os.environ.setdefault("CUBLAS_WORKSPACE_CONFIG", ":4096:8")

import numpy as np
import torch

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.endpoints import (ALL_PORTS, COORDINATES, ENDPOINTS, FEATURES, INPUTS, TEST_PDKS,
                                      EndpointCell, load_endpoints)
from anakim.dataset.release import read, write_table
from anakim.dataset.transfer import BUDGETS
from anakim.evaluation.transfer import baseline, score, tabpfn
from anakim.models.circuit import CircuitRegressor
from anakim.pdk.catalog import digest
from anakim.simulation.qualification import write_json
from anakim.training.endpoints import (DRAWS, EXCLUSIONS, HOLDOUT, PADDED_DEVICES, compute, counts,
                                       schedule, source, targets)
from anakim.training.scaling import BATCH, LAYERS, QUERIES, SEEDS
from anakim.training.transfer import Grid


def locals_only(out: Path, cells: list[EndpointCell], device: str, checkpoint: Path) -> None:
    out.mkdir(parents=True, exist_ok=False)
    for method in ("mean", "gp", "trees", "tabpfn"):
        regressor = tabpfn(checkpoint, device) if method == "tabpfn" else None
        records = []
        start = time.monotonic()
        for c in cells:
            for draw in DRAWS:
                for split in (("validation", "test") if method == "mean" else ("test",)):
                    for k in BUDGETS[1:]:
                        pred = baseline(c, k, method, regressor, draw, split)
                        records.extend(dict(row, split=split, draw=draw)
                                       for row in score(c, pred, method, k, split))
            print(method, c.topology, c.pdk, flush=True)
        path = out / f"{method}.csv"
        write_table(path, records)
        write_json(path.with_suffix(".json"), dict(seconds=time.monotonic() - start,
                   sha256=digest(path), releases=INPUTS, draws=DRAWS,
                   checkpoint=digest(checkpoint) if regressor is not None else None))


def episodes(grid: Grid) -> list[tuple[str, list[int], int, int, torch.Tensor]]:
    """Batch only equal query lengths. Preserve the exact support IDs across PVTs."""
    jobs = []
    for split in ("validation", "test"):
        sizes = sorted({len(c.indices(split)) for c in grid.cells})
        for size in sizes:
            indices = [i for i, c in enumerate(grid.cells) if len(c.indices(split)) == size]
            for draw in DRAWS:
                for k in BUDGETS:
                    if not k and draw != DRAWS[0]:
                        continue
                    ids = []
                    for i in indices:
                        c = grid.cells[i]
                        row = np.r_[c.support(draw)[:k], c.indices(split)]
                        if not size or len(np.unique(row)) != k + size:
                            raise ValueError("support and query overlap or incomplete budget")
                        ids.append(row)
                    tensor = torch.as_tensor(np.stack(ids), device=grid.device).repeat_interleave(3, dim=0)
                    jobs.append((split, indices, draw, k, tensor))
    return jobs


@torch.inference_mode()
def evaluate(root: Path, cells: list[EndpointCell], group: str, device: str, seeds: list[int]) -> None:
    pool = [c for c in cells if HOLDOUT.source(c)]
    sources = [[c.topology, c.pdk] for c in pool if source(c, group)]
    held = [c for c in cells if HOLDOUT.target(c) and c.kind in targets(group)]
    grid = Grid(held, device, relative=True)
    jobs = episodes(grid)
    mask = torch.as_tensor(np.stack([c.splits != "train" for c in held]), device=device)
    mask = mask[:, None, :, None].expand_as(grid.y)
    grid.y.masked_fill_(mask, torch.nan)
    hidden = grid.y.masked_fill(mask, -12345.)
    for seed in seeds:
        out = root / group / str(seed)
        info = read(out / "manifest.json")
        expected = dict(releases=INPUTS, group=group, seed=seed, test_pdks=list(TEST_PDKS),
                        endpoints={k: list(v) for k, v in ENDPOINTS.items()}, targets=list(targets(group)),
                        sources=sources, layers=LAYERS, batch=BATCH, queries=QUERIES, features=FEATURES,
                        devices=PADDED_DEVICES, schedule=[asdict(s) for s in schedule(group)])
        if any(info[key] != value for key, value in expected.items()):
            raise ValueError(f"wrong experiment manifest in {out}")
        for scale in schedule(group):
            path = out / scale.name
            stats = read(path / "training.json")
            take = counts(pool, group, scale.limit)
            if (stats["sha256"] != digest(path / "model.pt") or stats["scale"] != asdict(scale)
                    or stats["seed"] != seed or stats["history"][-1]["step"] != scale.steps
                    or stats["estimated_flops"] != scale.steps * compute(scale.width)
                    or stats["counts"] != take[take > 0].tolist() or stats["train_designs"] != scale.limit
                    or stats["source_cells"] != len(sources)):
                raise ValueError(f"inconsistent training artifacts in {path}")
            model = CircuitRegressor(FEATURES, scale.width, LAYERS, True, ports=len(ALL_PORTS),
                                     coordinates=COORDINATES, outputs=1)
            model.load_state_dict(torch.load(path / "model.pt", map_location="cpu", weights_only=True))
            model.to(device).eval().requires_grad_(False)
            if sum(p.numel() for p in model.parameters()) != stats["parameters"]:
                raise ValueError("incorrect parameter count")
            rows = []
            checks = 0
            start = time.monotonic()
            for split, indices, draw, k, ids in jobs:
                task = torch.tensor(indices, device=device).repeat_interleave(3)
                pvt = torch.arange(3, device=device).repeat(len(indices))
                pred = grid.predict(model, task, pvt, ids, k)
                grid.y, hidden = hidden, grid.y
                other = grid.predict(model, task, pvt, ids, k)
                grid.y, hidden = hidden, grid.y
                if not torch.equal(pred, other):
                    raise ValueError("hidden query measurements changed predictions")
                checks += len(indices)
                physical = pred.cpu().numpy().reshape(len(indices), 3, -1, 1).astype(float)
                for i, z in zip(indices, physical):
                    c = held[i]
                    rows.extend(dict(row, split=split, draw=draw)
                                for row in score(c, z * c.unit, group, k, split))
            write_table(path / "scores.csv", rows)
            write_json(path / "evaluation.json", dict(checks=checks, draws=DRAWS, seconds=time.monotonic() - start,
                       checkpoint=stats["sha256"], sha256=digest(path / "scores.csv")))
            print(path, checks, "hidden-label checks", flush=True)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run-id", required=True)
    parser.add_argument("--device", default="cuda")
    parser.add_argument("--baselines", type=Path, help="Run local baselines with these TabPFN weights")
    parser.add_argument("--seed", nargs="+", type=int, choices=SEEDS, default=list(SEEDS))
    parser.add_argument("--group", choices=EXCLUSIONS, nargs="+", default=list(EXCLUSIONS))
    args = parser.parse_args()
    if args.device.startswith("cuda:"):
        torch.cuda.set_device(args.device)
    work = Path(os.environ.get("ANAKIM_WORKDIR") or REPO).expanduser()
    root = work / "runs/experiments" / args.run_id
    cells = load_endpoints(work / "data/releases")
    held = [c for c in cells if HOLDOUT.target(c)]
    if {(c.topology, c.pdk) for c in held} != {(t, p) for t, _, _ in ENDPOINTS.values() for p in TEST_PDKS}:
        raise ValueError("missing held topology or PDK")
    if args.baselines:
        locals_only(root / "baselines", held, args.device, args.baselines)
        return
    torch.use_deterministic_algorithms(True)
    for group in args.group:
        evaluate(root, cells, group, args.device, args.seed)


if __name__ == "__main__":
    main()
