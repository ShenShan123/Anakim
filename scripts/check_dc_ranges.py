"""Verify wider OTA and differential DC sweeps on the original design and PVT rows."""

import argparse
import os
from pathlib import Path
import sys

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.simulation.range_check import execute


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run-id", required=True, help="Name for the raw HSPICE evidence")
    parser.add_argument("--jobs", type=int, default=1)
    args = parser.parse_args()
    if not args.run_id or Path(args.run_id).name != args.run_id or args.run_id == ".." or args.jobs < 1:
        parser.error("use a plain run ID and a positive job count")
    work = Path(os.getenv("ANAKIM_WORKDIR") or REPO).resolve()
    execute(REPO, work, args.run_id + "-pilot", args.jobs, pilot=True)
    execute(REPO, work, args.run_id, args.jobs)
    execute(REPO, work, args.run_id, args.jobs, pilot=True, refine=True)
    execute(REPO, work, args.run_id, args.jobs, refine=True)
    execute(REPO, work, args.run_id, args.jobs, refine=True, tighten=True)


if __name__ == "__main__":
    main()
