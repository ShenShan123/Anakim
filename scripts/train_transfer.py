"""Pretrain one model per held-out class, PDK or intersection on Phase 1."""

import argparse
from dataclasses import asdict
import os
from pathlib import Path
import sys

os.environ.setdefault("CUBLAS_WORKSPACE_CONFIG", ":4096:8")

import numpy as np
import torch

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.transfer import BUDGETS, RELEASES, load_cells
from anakim.pdk.catalog import digest
from anakim.simulation.qualification import write_json
from anakim.training.transfer import Grid, fit, folds


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run-id", required=True)
    parser.add_argument("--device", default="cuda" if torch.cuda.is_available() else "cpu")
    parser.add_argument("--steps", type=int, default=4800)
    parser.add_argument("--seed", type=int, default=20261221)
    parser.add_argument("--batch", type=int, default=96)
    parser.add_argument("--queries", type=int, default=32)
    parser.add_argument("--width", type=int, default=128)
    parser.add_argument("--layers", type=int, default=4)
    parser.add_argument("--no-lut", action="store_true")
    parser.add_argument("--shards", type=int, default=1)
    parser.add_argument("--shard", type=int, default=0)
    parser.add_argument("--relative", action="store_true", help="Pretrain with support normalization and task augmentation")
    parser.add_argument("--shunt", action="store_true", help="Augment supported op-amp tasks with a parallel load")
    parser.add_argument("--regime", choices=["topology", "technology", "joint", "variants", "variants_technology",
                                           "familiar", "all"], help="familiar runs all three within-class comparisons")
    args = parser.parse_args()
    if args.shunt and not args.relative:
        parser.error("--shunt requires --relative")
    if args.width <= 0 or args.width % 4 or args.layers < 0 or min(args.batch, args.queries) < 1:
        parser.error("use a positive width divisible by four, nonnegative layers and positive batch and queries")
    if not 0 <= args.shard < args.shards or args.steps < 1 or args.steps % len(BUDGETS):
        parser.error("invalid shard or step count (use a positive multiple of six)")
    if args.device.startswith("cuda:"):
        torch.cuda.set_device(args.device)
    torch.use_deterministic_algorithms(True)
    work = Path(os.environ.get("ANAKIM_WORKDIR") or REPO).expanduser()
    out = work / "runs/experiments" / args.run_id
    cells = load_cells(work / "data/releases")
    grid = Grid(cells, args.device, not args.no_lut, args.relative)
    jobs = folds(cells, args.regime)
    config = {k: vars(args)[k] for k in ("steps", "seed", "width", "layers", "batch", "queries", "shunt")}
    for fold in jobs[args.shard::args.shards]:
        folder = out / fold.name
        folder.mkdir(parents=True, exist_ok=False)
        manifest = dict(releases=RELEASES, config=config, lut=not args.no_lut, relative=args.relative, fold=asdict(fold),
                        torch=str(torch.__version__), numpy=np.__version__, python=sys.version,
                        device=torch.cuda.get_device_name(args.device) if grid.x.is_cuda else "cpu",
                        sources=[(c.topology, c.pdk) for c in cells if fold.source(c)],
                        targets=[(c.topology, c.pdk) for c in cells if fold.target(c)])
        write_json(folder / "manifest.json", manifest)
        model, stats = fit(grid, fold, **config)
        checkpoint = folder / "model.pt"
        torch.save(model.state_dict(), checkpoint)
        write_json(folder / "training.json", dict(stats, sha256=digest(checkpoint)))


if __name__ == "__main__":
    main()
