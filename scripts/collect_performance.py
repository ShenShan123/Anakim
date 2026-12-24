"""Run supplementary HSPICE benches over pinned design and condition IDs."""

import argparse
import os
from pathlib import Path
import sys

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.simulation.performance import FULL_TESTS, SOURCED, TESTS, execute


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run-id", required=True)
    parser.add_argument("--pdk", nargs="+", required=True)
    parser.add_argument("--kinds", choices=[*TESTS, *FULL_TESTS], nargs="+", default=list(SOURCED),
                        help="Benches to run. The default is every bench that scripts/datasets.py needs")
    parser.add_argument("--pilot", action="store_true")
    parser.add_argument("--jobs", type=int, default=1)
    parser.add_argument("--batch-size", type=int, default=4096, choices=[64, 128, 256, 512, 1024, 2048, 4096])
    parser.add_argument("--reuse", nargs="+", default=[], help="Replay verified batches from these runs")
    parser.add_argument("--designs", type=int, help="Check only the first training designs of every cell")
    parser.add_argument("--refine", action="store_true", help="Repeat transients with half the step limit")
    args = parser.parse_args()
    if any(not n or Path(n).name != n or n == ".." for n in [args.run_id, *args.reuse]) or args.jobs < 1:
        parser.error("use a fresh directory name and a positive job count")
    if len(set(args.kinds)) != len(args.kinds) or len(set(args.pdk)) != len(args.pdk):
        parser.error("repeated PDK or bench")
    root = Path(os.getenv("ANAKIM_WORKDIR") or REPO).resolve()
    execute(REPO, root, args.run_id, args.pdk, args.kinds, args.jobs, args.pilot, args.batch_size, args.reuse,
            args.designs, args.refine)


if __name__ == "__main__":
    main()
