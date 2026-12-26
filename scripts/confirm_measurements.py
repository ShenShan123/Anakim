"""Recheck disputed measurements and regulator recovery times using paired HSPICE solver settings."""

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
    parser.add_argument("--disputed-only", action="store_true",
                        help="Refine the remaining regulator recovery and follower slew disagreements")
    parser.add_argument("--resume", action="store_true", help="Verify completed attempts and resume the same review")
    parser.add_argument("--tests", nargs="+", choices=("ldo_load", "opamp_step"),
                        help="Limit a disputed timing review to these benches")
    args = parser.parse_args()
    if not args.run_id or Path(args.run_id).name != args.run_id or args.run_id == ".." or args.jobs < 1:
        parser.error("use a fresh run ID and a positive job count")
    if (args.tests or args.resume) and not args.disputed_only:
        parser.error("--tests and --resume apply to the disputed timing review")
    execute(REPO, Path(os.getenv("ANAKIM_WORKDIR") or REPO).resolve(), args.run_id, args.jobs,
            disputed_only=args.disputed_only, resume=args.resume, tests=args.tests)
