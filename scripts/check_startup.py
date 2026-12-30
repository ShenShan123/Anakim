"""Run independent bandgap startups for the new designs or recheck the historical disputes."""

import argparse
import os
from pathlib import Path
import re
import sys

import pandas as pd

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.simulation.startup import ramps, review_disputes


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run-id", required=True)
    parser.add_argument("--jobs", type=int, default=4)
    parser.add_argument("--verify", action="store_true")
    parser.add_argument("--disputed", action="store_true", help="Repeat the original disputed cases at finer resolution")
    args = parser.parse_args()
    if not re.fullmatch(r"[\w-]+", args.run_id) or args.jobs < 1:
        parser.error("use a plain run ID and positive job count")
    work = Path(os.getenv("ANAKIM_WORKDIR") or REPO).resolve()
    fn = review_disputes if args.disputed else ramps
    results = fn(REPO, work, args.run_id, args.jobs, args.verify)
    path = work / "runs/hspice" / args.run_id / "startup.csv"
    if args.verify:
        pd.testing.assert_frame_equal(pd.read_csv(path, float_precision="round_trip"), results, check_exact=True)
    else:
        results.to_csv(path, index=False)
    print(results.groupby("pdk").size())
    if args.disputed:
        print(results.groupby("pdk").agg({"disputed": "sum", "max_startup_change_v": "max"}))


if __name__ == "__main__":
    main()
