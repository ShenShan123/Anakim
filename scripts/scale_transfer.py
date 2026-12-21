"""Train the Phase 1 data and width sweeps and score only frozen validation designs."""

import argparse
from dataclasses import asdict
import os
from pathlib import Path
import sys
import time

os.environ.setdefault("CUBLAS_WORKSPACE_CONFIG", ":4096:8")

import numpy as np
import torch
from scipy.special import expit

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.release import write_table
from anakim.dataset.transfer import RELEASES, decode, load_cells
from anakim.evaluation.transfer import score
from anakim.models.circuit import CircuitRegressor
from anakim.pdk.catalog import digest
from anakim.simulation.qualification import write_json
from anakim.training.scaling import (BATCH, LAYERS, PAIRS, QUERIES, SEEDS, flops_per_step, partition,
                                     schedule, source_topologies, training_order, validation_batches)
from anakim.training.transfer import Fold, Grid, fit


@torch.no_grad()
def validate(grid: Grid, model: CircuitRegressor, fold: Fold, new_only: bool = False) -> list[dict]:
    """Validation outcomes stay outside the device tensors used for prediction."""
    records = []
    for indices, k, ids in validation_batches(grid, fold):
        if new_only and not grid.cells[indices[0]].new_topology:
            continue
        cells = torch.tensor(indices, device=grid.device).repeat_interleave(3)
        pvt = torch.arange(3, device=grid.device).repeat(len(indices))
        z = grid.predict(model, cells, pvt, ids, k).cpu().numpy().reshape(len(indices), 3, -1, 4)
        for i, predictions in zip(indices, z):
            c = grid.cells[i]
            pred = decode(predictions, c.kind, c.conditions[0]["vdd_v"], relative=True)
            pred[..., 3] = expit(pred[..., 3])
            records.extend(score(c, pred, partition(fold, c), k, split="validation"))
    return records


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run-id", required=True)
    parser.add_argument("--pair", type=int, choices=range(len(PAIRS)), required=True)
    parser.add_argument("--diversity", action="store_true", help="Vary coverage at 46,080 source designs")
    parser.add_argument("--device", default="cuda" if torch.cuda.is_available() else "cpu")
    args = parser.parse_args()
    torch.use_deterministic_algorithms(True)
    if args.device.startswith("cuda:"):
        torch.cuda.set_device(args.device)
    root = Path(os.environ.get("ANAKIM_WORKDIR") or REPO).expanduser()
    real, predictive = PAIRS[args.pair]
    fold = Fold("", real, variants=True, paired_pdk=predictive)
    out = root / "runs/experiments" / args.run_id / fold.name
    out.mkdir(parents=True, exist_ok=False)
    cells = load_cells(root / "data/releases")
    grid = Grid(cells, args.device, relative=True)
    for i, c in enumerate(cells):
        grid.y[i, :, c.splits != "train"] = torch.nan
    counts = grid.count
    write_json(out / "manifest.json", dict(releases=RELEASES, fold=asdict(fold), torch=str(torch.__version__),
               numpy=np.__version__, device=torch.cuda.get_device_name(args.device) if grid.x.is_cuda else "cpu",
               relative=True, lut=True, layers=LAYERS, batch=BATCH, queries=QUERIES, seeds=SEEDS,
               schedule=[asdict(s) for s in schedule(args.diversity)],
               partition=[(c.topology, c.pdk, partition(fold, c)) for c in cells]))
    for seed in SEEDS:
        for i, c in enumerate(cells):
            order = training_order(c, seed)
            grid.train[i, :len(order)] = torch.as_tensor(order, device=grid.device)
        for n, scale in enumerate(schedule(args.diversity), start=1):
            folder = out / str(seed) / scale.name
            folder.mkdir(parents=True)
            grid.count = counts if scale.limit is None else counts.clamp_max(scale.limit)
            print(folder, flush=True)
            tops = source_topologies(cells, seed, n) if args.diversity else None
            model, stats = fit(grid, fold, scale.steps, seed, scale.width, LAYERS, BATCH, QUERIES,
                               episode_seed=seed, topologies=tops)
            stats["topologies"] = tops
            start = time.monotonic()
            rows = validate(grid, model, fold, args.diversity)
            stats["validation_seconds"] = time.monotonic() - start
            torch.save(model.state_dict(), folder / "model.pt")
            write_table(folder / "validation.csv", rows)
            stats.update(seed=seed, scale=asdict(scale), estimated_flops=scale.steps * flops_per_step(scale.width),
                         sha256=digest(folder / "model.pt"), scores_sha256=digest(folder / "validation.csv"))
            write_json(folder / "training.json", stats)


if __name__ == "__main__":
    main()
