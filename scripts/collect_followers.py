"""Confirm missing imported op-amp input ranges at the original 21 sample voltages."""

import argparse
import os
from pathlib import Path
import re
import sys

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.simulation.followers import points


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run-id", required=True)
    parser.add_argument("--jobs", type=int, default=4)
    parser.add_argument("--resume", action="store_true")
    args = parser.parse_args()
    if not re.fullmatch(r"[\w-]+", args.run_id) or args.jobs < 1:
        parser.error("use a plain run ID and a positive job count")
    work = Path(os.environ.get("ANAKIM_WORKDIR") or REPO).resolve()
    rows = points(REPO, work, args.run_id, args.jobs, resume=args.resume)
    rows.to_csv(work / "runs/hspice" / args.run_id / "points.csv", index=False)
    print(rows.status.value_counts())
    counts = rows.groupby(["design_id", "condition_id", "sample"]).value_v.count()
    if counts.empty or not counts.eq(2).all():
        raise SystemExit("Incomplete follower measurements. Inspect points.csv before replay.")


if __name__ == "__main__":
    main()
