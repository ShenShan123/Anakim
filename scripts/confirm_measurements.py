"""Recheck disputed measurements and missing regulator recovery times at two HSPICE settings."""

import argparse
import os
from pathlib import Path
import sys

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.simulation.confirmation import execute


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run-id", required=True)
    parser.add_argument("--jobs", type=int, default=1)
    args = parser.parse_args()
    if not args.run_id or Path(args.run_id).name != args.run_id or args.run_id == ".." or args.jobs < 1:
        parser.error("use a fresh run ID and a positive job count")
    execute(REPO, Path(os.getenv("ANAKIM_WORKDIR") or REPO).resolve(), args.run_id, args.jobs)
