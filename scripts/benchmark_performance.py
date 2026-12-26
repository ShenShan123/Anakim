"""Fit a scale-balanced regressor and score the balanced and original joint holdouts."""

import argparse
import os
from pathlib import Path
import sys

import numpy as np
import pandas as pd
import torch

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.endpoints import ENDPOINTS, TEST_PDKS, load_endpoints
from anakim.dataset.phases import PHASES
from anakim.dataset.release import read
from anakim.dataset.transfer import BUDGETS
from anakim.evaluation.performance import balanced_cell, fixed_topology, performance_scores, support_mean
from anakim.pdk.catalog import digest
from anakim.simulation.qualification import write_json
from anakim.training.endpoints import HOLDOUT
from anakim.training.transfer import Grid, fit


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run-id", required=True)
    parser.add_argument("--device", default="cpu")
    parser.add_argument("--steps", type=int, default=4800)
    parser.add_argument("--seed", type=int, default=17)
    parser.add_argument("--width", type=int, default=192)
    parser.add_argument("--batch", type=int, default=96)
    parser.add_argument("--local", nargs="+", choices=["gp", "trees", "tabpfn"], default=[])
    parser.add_argument("--tabpfn-checkpoint")
    parser.add_argument("--budgets", nargs="+", type=int, choices=BUDGETS, default=BUDGETS)
    args = parser.parse_args()
    regressor = None
    if "tabpfn" in args.local:
        from anakim.evaluation.transfer import tabpfn
        if not args.tabpfn_checkpoint:
            parser.error("supply the pinned --tabpfn-checkpoint")
        regressor = tabpfn(Path(args.tabpfn_checkpoint), args.device)
    if not args.run_id or Path(args.run_id).name != args.run_id or args.run_id == "..":
        parser.error("use a fresh run directory name")
    root = Path(os.getenv("ANAKIM_WORKDIR") or REPO).resolve()
    releases = root / "data/releases"
    out = root / "runs/experiments" / args.run_id
    out.mkdir(parents=True)
    cells = load_endpoints(releases, multi=True)
    train = [c for c in cells if HOLDOUT.source(c)]
    held = [c for c in cells if HOLDOUT.target(c)]
    manifests = [read(releases / p / "manifest.json") for p in PHASES]
    scales = [m["scale"] for m in manifests]
    roster = {t: spec for scale in scales for t, spec in scale["topologies"].items()}
    original = {t for t, _, _ in ENDPOINTS.values()}
    forbidden = original | {t for t, spec in roster.items() if spec["holdout"]}
    if (len(train) != 96 or any(c.pdk in TEST_PDKS or c.topology in forbidden for c in train)
            or {(c.topology, c.pdk) for c in held} != {(t, p) for t in forbidden for p in TEST_PDKS}):
        raise ValueError("invalid topology or process exclusion")
    grid = Grid(train, args.device, relative=True)
    for i, cell in enumerate(train):
        grid.y[i, :, cell.splits != "train"] = torch.nan
    model, stats = fit(grid, HOLDOUT, args.steps, args.seed, args.width, 4, args.batch, 32)
    del grid
    torch.save(model.state_dict(), out / "model.pt")
    checks, rows, balanced = 0, [], []
    evaluations = [(c, None) for c in held if c.topology in original]
    for scale in scales:
        for cell in held:
            if cell.topology in scale["topologies"]:
                evaluations.append((balanced_cell(cell, scale["per_split"]), scale["topologies"][cell.topology]))
    for cell, spec in evaluations:
        grid = Grid([cell], args.device, relative=True)
        queries = cell.indices("test")
        for index, k in enumerate(args.budgets):
            pred = grid.evaluate(model, 0, k, "test", args.seed)
            # Replace all query outcomes and masks across all PVT siblings.
            grid.y[:, :, queries] = -9999. if index % 2 else torch.nan
            if not np.array_equal(pred, grid.evaluate(model, 0, k, "test", args.seed)):
                raise ValueError("hidden labels changed predictions")
            checks += 1
            estimates = {"anakim": pred * cell.unit}
            if k:
                estimates["mean"] = support_mean(cell, k, args.seed)
                for method in args.local:
                    estimates[method] = fixed_topology(cell, k, args.seed, method, regressor)
            for method, estimate in estimates.items():
                scores = performance_scores(cell, estimate, method, k)
                if spec is None:
                    rows.extend(scores)
                else:
                    balanced.extend(dict(row, scale=spec["scale"], transistors=spec["transistors"]) for row in scores)
        print(cell.topology, cell.pdk, "passed", flush=True)
    pd.DataFrame(rows).to_csv(out / "scores.csv", index=False)
    pd.DataFrame(balanced).to_csv(out / "scale_scores.csv", index=False)
    write_json(out / "manifest.json", dict(
        settings=vars(args), stats=stats, targets={k: v for m in manifests for k, v in m["targets"].items()}, checks=checks,
        holdouts=sorted(forbidden), test_pdks=TEST_PDKS, roster=roster,
        scale_scores=digest(out / "scale_scores.csv"),
        datasets={p: digest(releases / p / "manifest.json") for p in PHASES},
        model=digest(out / "model.pt"), scores=digest(out / "scores.csv")))


if __name__ == "__main__":
    main()
