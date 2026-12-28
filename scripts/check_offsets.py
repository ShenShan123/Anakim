"""Confirm training-only low-resolution OTA offsets against a full-interval DC sweep."""

import argparse
import os
from pathlib import Path
import re
import sys

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.simulation.offsets import run


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run-id", required=True)
    parser.add_argument("--jobs", type=int, default=4)
    args = parser.parse_args()
    if args.jobs < 1 or not re.fullmatch("[A-Za-z0-9_-]+", args.run_id):
        parser.error("use positive jobs and a plain run ID")
    root = Path(os.environ.get("ANAKIM_WORKDIR") or REPO).resolve()
    run(REPO, root, args.run_id, args.jobs)


if __name__ == "__main__":
    main()
