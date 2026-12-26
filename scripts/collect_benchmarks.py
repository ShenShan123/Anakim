"""Measure the benchmark circuit adaptations across the six pinned processes."""

import argparse
import json
import os
from pathlib import Path
import re
import sys

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.simulation.benchmarks import run_sweeps


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run-id", required=True)
    parser.add_argument("--jobs", type=int, default=4)
    parser.add_argument("--pilot", action="store_true", help="three single runs plus both batch orders at 25 C")
    parser.add_argument("--reuse", nargs="+", default=[])
    source = parser.add_mutually_exclusive_group()
    source.add_argument("--git", action="store_true", help="Git-based medium and larger adaptations")
    source.add_argument("--modules", action="store_true", help="Hierarchical large and extra-large designs")
    source.add_argument("--module-candidates", action="store_true", help="Additional large and extra-large sizes")
    source.add_argument("--array-ports", action="store_true", help="Output impedance and noise on the array grid")
    source.add_argument("--sky", action="store_true", help="SKY130 external control and load-response circuits")
    parser.add_argument("--settings", type=Path, help="Targeted solver and batching retries as JSON")
    args = parser.parse_args()
    if args.jobs < 1 or not all(re.fullmatch(r"[\w-]+", x) for x in [args.run_id, *args.reuse]):
        parser.error("use plain run IDs and a positive job count")
    root = Path(os.environ.get("ANAKIM_WORKDIR") or REPO).resolve()
    if args.array_ports:
        if args.settings:
            parser.error("--settings applies to DC and functional benchmarks")
        from anakim.simulation.array_ports import run_ports
        run_ports(REPO, root, args.run_id, args.pilot, args.jobs, args.reuse)
        return
    run_sweeps(REPO, root, args.run_id, args.jobs, args.pilot, args.reuse, args.sky,
               json.loads(args.settings.read_text()) if args.settings else None, git=args.git, modules=args.modules,
               module_candidates=args.module_candidates)


if __name__ == "__main__":
    main()
