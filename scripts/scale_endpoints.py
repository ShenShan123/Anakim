"""Train paired scaling curves on the joint Phase 1 and Phase 5 source partition."""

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

from anakim.dataset.endpoints import ENDPOINTS, FEATURES, INPUTS, TEST_PDKS, load_endpoints
from anakim.pdk.catalog import digest
from anakim.simulation.qualification import write_json
from anakim.training.endpoints import (EXCLUSIONS, HOLDOUT, PADDED_DEVICES, compute, counts, schedule,
                                       source, targets)
from anakim.training.scaling import BATCH, LAYERS, QUERIES, SEEDS, training_order
from anakim.training.transfer import Grid, fit


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run-id", required=True)
    parser.add_argument("--group", choices=EXCLUSIONS, required=True)
    parser.add_argument("--device", default="cuda")
    parser.add_argument("--seed", type=int, choices=SEEDS, nargs="+", default=SEEDS)
    args = parser.parse_args()
    torch.use_deterministic_algorithms(True)
    if args.device.startswith("cuda:"):
        torch.cuda.set_device(args.device)
    work = Path(os.environ.get("ANAKIM_WORKDIR") or REPO).expanduser()
    folder = work / "runs/experiments" / args.run_id / args.group
    cells = [c for c in load_endpoints(work / "data/releases") if HOLDOUT.source(c)]
    if len(cells) != 180 or any(c.topology == ENDPOINTS[c.kind][0] or c.pdk in TEST_PDKS for c in cells):
        raise ValueError("contaminated source pool")
    grid = Grid(cells, args.device, relative=True)
    if grid.x.size(-1) != FEATURES or grid.devices.size(3) != PADDED_DEVICES:
        raise ValueError("unexpected model input shape")
    for i, c in enumerate(cells):
        if not source(c, args.group):
            grid.y[i] = torch.nan
        else:
            grid.y[i, :, c.splits != "train"] = torch.nan
    tops = sorted({c.topology for c in cells if source(c, args.group)})
    jobs = schedule(args.group)
    for seed in args.seed:
        out = folder / str(seed)
        out.mkdir(parents=True, exist_ok=False)
        for i, c in enumerate(cells):
            order = training_order(c, seed)
            grid.train[i, :len(order)] = torch.as_tensor(order, device=args.device)
        write_json(out / "manifest.json", dict(
            releases=INPUTS, group=args.group, seed=seed, test_pdks=TEST_PDKS, endpoints=ENDPOINTS,
            targets=targets(args.group), sources=[[c.topology, c.pdk] for c in cells if source(c, args.group)],
            layers=LAYERS, batch=BATCH, queries=QUERIES, features=FEATURES, devices=PADDED_DEVICES,
            schedule=[asdict(s) for s in jobs], torch=str(torch.__version__), numpy=np.__version__,
            device=torch.cuda.get_device_name() if grid.x.is_cuda else "cpu"))
        for scale in jobs:
            path = out / scale.name
            path.mkdir()
            take = counts(cells, args.group, scale.limit)
            grid.count = torch.as_tensor(take, device=args.device)
            print(path, flush=True)
            model, stats = fit(grid, HOLDOUT, scale.steps, seed, scale.width, LAYERS, BATCH, QUERIES,
                               episode_seed=seed, topologies=tops)
            if stats["train_designs"] != scale.limit or stats["source_cells"] != len(tops) * 4:
                raise ValueError("incorrect source selection")
            torch.save(model.state_dict(), path / "model.pt")
            stats.update(seed=seed, scale=asdict(scale), estimated_flops=scale.steps * compute(scale.width),
                         counts=take[take > 0].tolist(), sha256=digest(path / "model.pt"))
            write_json(path / "training.json", stats)
            del model


if __name__ == "__main__":
    main()
