"""Collect or replay the frozen PMOS and current-mode bandgap extensions."""

import argparse
import json
import os
from pathlib import Path
import re
import sys

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.benchmarks import replay_run
from anakim.simulation.analog_extension import SPACE, check_waveforms, temperature_ramps
from anakim.simulation.benchmarks import run_sweeps


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run-id", required=True)
    parser.add_argument("--jobs", type=int, default=4)
    parser.add_argument("--pilot", action="store_true")
    parser.add_argument("--reuse", nargs="+", default=[])
    parser.add_argument("--settings", type=Path)
    parser.add_argument("--verify", action="store_true")
    parser.add_argument("--waveforms", metavar="PILOT", help="record or verify one nominal trace per cell")
    parser.add_argument("--ramps", action="store_true", help="verify bandgap temperature operating points")
    args = parser.parse_args()
    if args.jobs < 1 or not all(re.fullmatch(r"[\w-]+", name)
                                for name in (args.run_id, *args.reuse, args.waveforms or "none")):
        parser.error("use plain run IDs and a positive job count")
    root = Path(os.environ.get("ANAKIM_WORKDIR") or REPO).resolve()
    if args.ramps:
        if args.pilot or args.reuse or args.settings or args.waveforms:
            parser.error("supply ramps use only the nominal transistor models")
        rows = temperature_ramps(REPO, root, args.run_id, args.jobs, args.verify)
        print(len(rows), "supply ramp checks")
    elif args.waveforms:
        if args.pilot or args.reuse or args.settings:
            parser.error("waveform checks use the measurements of an existing pilot")
        check_waveforms(REPO, root, args.run_id, args.waveforms, args.jobs, args.verify)
    elif args.verify:
        _, _, attempts, fixes, _, _ = replay_run(REPO, root, args.run_id, args.pilot, SPACE)
        print(f"{len(attempts)} attempts, {len(fixes)} corrections")
    else:
        settings = json.loads(args.settings.read_text()) if args.settings else None
        run_sweeps(REPO, root, args.run_id, args.jobs, args.pilot, args.reuse, space=SPACE, settings=settings)


if __name__ == "__main__":
    main()
