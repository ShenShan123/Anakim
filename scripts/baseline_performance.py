"""Score independent fixed-topology regressors on both frozen multi-metric holdouts."""

import argparse
from collections import Counter
import os
from pathlib import Path
import sys
import time

import pandas as pd

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.joint import SPLITS, benchmark
from anakim.dataset.asap7 import all_asap7
from anakim.dataset.transfer import BUDGETS
from anakim.evaluation.performance import fixed_topology, performance_scores, support_mean
from anakim.evaluation.transfer import tabpfn
from anakim.pdk.catalog import digest
from anakim.simulation.qualification import write_json
from anakim.training.endpoints import DRAWS


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run-id", required=True)
    parser.add_argument("--device", default="cpu")
    parser.add_argument("--methods", nargs="+", choices=("mean", "gp", "trees", "tabpfn"), required=True)
    parser.add_argument("--tabpfn-checkpoint", type=Path)
    parser.add_argument("--budgets", nargs="+", type=int, choices=BUDGETS[1:], default=BUDGETS[1:])
    parser.add_argument("--draws", nargs="+", type=int, default=DRAWS)
    parser.add_argument("--asap7", action="store_true", help="all measured ASAP7 topologies")
    args = parser.parse_args()
    if "tabpfn" in args.methods and not args.tabpfn_checkpoint:
        parser.error("supply the pinned --tabpfn-checkpoint")
    if not args.run_id or args.run_id == ".." or Path(args.run_id).name != args.run_id:
        parser.error("invalid run ID")
    base = Path(os.getenv("ANAKIM_WORKDIR") or REPO)
    _, tasks, schema = (all_asap7 if args.asap7 else benchmark)(base / "data/releases")
    for method in args.methods:
        out = base / "runs/experiments" / args.run_id / method
        out.mkdir(parents=True)
        write_json(out / "schema.json", schema)
        estimator = tabpfn(args.tabpfn_checkpoint, args.device) if method == "tabpfn" else None
        timings, rows = Counter(), []
        start = time.monotonic()
        for task in tasks:
            c = task.cell
            for k in args.budgets:
                if len(c.indices("train")) < k:
                    continue
                for draw in args.draws:
                    for split in SPLITS:
                        if method == "mean":
                            pred = support_mean(c, k, draw, split)
                        else:
                            pred = fixed_topology(c, k, draw, method, estimator, split, timings)
                        rows.extend(dict(row, report=task.report, tier=task.tier, split=split, draw=draw)
                                    for row in performance_scores(c, pred, method, k, split))
            print(method, task.report, c.topology, c.pdk, round(time.monotonic() - start, 2), flush=True)
        timings["total_seconds"] = time.monotonic() - start
        pd.DataFrame(rows).to_csv(out / "scores.csv.gz", index=False)
        write_json(out / "result.json", dict(method=method, timings=timings, device=args.device,
                   checkpoint=digest(args.tabpfn_checkpoint) if estimator is not None else None,
                   schema=digest(out / "schema.json"), scores=digest(out / "scores.csv.gz"),
                   budgets=args.budgets, draws=args.draws))


if __name__ == "__main__":
    main()
