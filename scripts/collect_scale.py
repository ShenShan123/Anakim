"""Generate and measure the transistor-scale expansion across the six pinned processes."""

import argparse
import os
from pathlib import Path
import re
import sys

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.simulation.scale import run_sweeps


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run-id", required=True)
    parser.add_argument("--jobs", type=int, default=4)
    parser.add_argument("--pilot", action="store_true", help="three single runs plus both batch orders at 25 C")
    parser.add_argument("--generate", action="store_true", help="regenerate the configured DUT templates")
    parser.add_argument("--reuse", nargs="+", default=[])
    parser.add_argument("--limit-step", nargs=3, metavar=("TOPOLOGY", "PDK", "TEMP"),
                        help="limit Newton steps to 0.1 V and use shorter batches at a difficult DC condition")
    args = parser.parse_args()
    if args.jobs < 1 or not all(re.fullmatch(r"[\w-]+", x) for x in [args.run_id, *args.reuse]):
        parser.error("use plain run IDs and a positive job count")
    if args.limit_step and (args.pilot or args.limit_step[2] not in ("-40", "25", "125")):
        parser.error("--limit-step requires a grid run and one of -40, 25, 125")
    root = Path(os.environ.get("ANAKIM_WORKDIR") or REPO).resolve()
    run_sweeps(REPO, root, args.run_id, args.jobs, args.pilot, args.reuse, args.generate, args.limit_step)


if __name__ == "__main__":
    main()
