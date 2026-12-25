"""Recheck FreePDK3 operating points in forward and reverse HSPICE sweeps."""

import argparse
import os
from pathlib import Path
import sys

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.simulation.dc_review import BENCHES, confirm, run


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run-id", required=True)
    parser.add_argument("--jobs", type=int, default=1)
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--confirm", nargs=2, metavar=("DV50", "DV25"))
    mode.add_argument("--dv", choices=["0.05", "0.025"])
    args = parser.parse_args()
    ids = [args.run_id, *(args.confirm or [])]
    if args.jobs < 1 or any(Path(v).name != v or v in ("", "..") for v in ids):
        parser.error("use a plain run ID and positive job count")
    work = Path(os.getenv("ANAKIM_WORKDIR") or REPO).resolve()
    if args.confirm:
        confirm(REPO, work, args.run_id, args.jobs, args.confirm)
    else:
        run(REPO, work, args.run_id, args.jobs, list(BENCHES), args.dv)


if __name__ == "__main__":
    main()
