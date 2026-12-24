"""Collect or audit the Phase 5 hierarchical systems."""

import argparse
import os
from pathlib import Path
import re
import sys

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset import systems
from anakim.dataset.expansion import run_tasks
from anakim.dataset.archive import CANDIDATES, Archive


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run-id")
    parser.add_argument("--jobs", type=int, default=1)
    parser.add_argument("--release")
    parser.add_argument("--verify", action="store_true")
    parser.add_argument("--resume", action="store_true")
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--expand", action="store_true", help="Extend the frozen Phase 5 pilot")
    mode.add_argument("--collection", action="store_true", help="Freeze the 30-topology grid and measure new systems")
    mode.add_argument("--remaining", action="store_true", help="Measure only the remaining frozen candidates")
    args = parser.parse_args()
    work = Path(os.environ.get("ANAKIM_WORKDIR") or REPO).expanduser()
    if (not work.is_absolute() or args.jobs < 1 or any(not re.fullmatch(r"[A-Za-z0-9_-]+", s)
            for s in (args.run_id, args.release) if s is not None)):
        parser.error("invalid workspace, job count or ID")
    if args.verify:
        root = work / "data/releases"
        folder = Archive("phase5", root).catalog if args.release in (None, "phase5") else root / args.release
        systems.verify(REPO, folder)
    elif not args.run_id:
        parser.error("use --run-id for collection or --verify for offline audit")
    elif args.release:
        systems.publish(work, args.run_id, args.release)
    else:
        if not args.resume:
            systems.freeze(REPO, work, args.run_id, args.jobs, args.expand, args.collection, args.remaining)
        if not (work / "data/sources" / args.run_id / "configs/spaces/phase5.json").exists():
            parser.error("expected a Phase 5 run")
        if args.resume and args.remaining:
            from anakim.dataset.release import read
            if read(work / "runs/experiments" / args.run_id / "frozen.json")["base"] != CANDIDATES["phase5"]:
                parser.error("expected a Phase 5 remaining-design run")
        run_tasks(REPO, work, args.run_id, args.jobs, args.resume)


if __name__ == "__main__":
    main()
