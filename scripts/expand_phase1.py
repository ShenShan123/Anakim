"""Collect the additional Phase 1 designs using HSPICE and a frozen pilot."""

import argparse
import os
from pathlib import Path
import sys

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.expansion import collect


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run-id", required=True)
    parser.add_argument("--jobs", type=int, default=1)
    parser.add_argument("--resume", action="store_true")
    parser.add_argument("--collection", action="store_true", help="Extend phase1-v2 and measure a frozen subset")
    args = parser.parse_args()
    work = Path(os.environ.get("ANAKIM_WORKDIR") or REPO).expanduser()
    collect(REPO, work, args.run_id, args.jobs, args.resume, args.collection)


if __name__ == "__main__":
    main()
