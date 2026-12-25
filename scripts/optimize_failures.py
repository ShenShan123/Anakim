"""Simulate targeted training settings at the three original operating points."""
import argparse
import os
from pathlib import Path
import sys

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.phases import Dataset
from anakim.design.optimization import PHASE
from anakim.simulation.optimization import check_widths, run, supplement_search
from anakim.simulation.windows import observe


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run-id", required=True)
    parser.add_argument("--jobs", type=int, default=8)
    parser.add_argument("--kinds", nargs="+", choices=PHASE, default=list(PHASE))
    parser.add_argument("--finalists", action="store_true",
                        help="Run just the additional screened designs. With --pilot, check all PVTs")
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--pilot", action="store_true")
    mode.add_argument("--supplement", action="store_true", help="Check the new OTA DC and regulator recovery gaps")
    mode.add_argument("--widths", action="store_true", help="Qualify extended sizes at all corners")
    mode.add_argument("--windows", action="store_true", help="Observe missing training timings on longer holds")
    args = parser.parse_args()
    if (Path(args.run_id).name != args.run_id or args.run_id in ("", "..") or args.jobs < 1
            or len(set(args.kinds)) != len(args.kinds)):
        parser.error("use a plain run ID, distinct categories and positive job count")
    work = Path(os.getenv("ANAKIM_WORKDIR") or REPO).resolve()
    if args.supplement:
        supplement_search(REPO, work, args.run_id, args.kinds, args.jobs)
        return
    if args.widths:
        print(len(list(check_widths(REPO, work, args.run_id, False))), "device sweeps passed")
        return
    if args.windows:
        for kind in args.kinds:
            if kind != "ota":
                ds = Dataset(PHASE[kind], work / "data/releases")
                values, _ = observe(REPO, work, args.run_id, ds, kind, args.jobs)
                print(values.groupby(["metric", "outcome"]).size(), flush=True)
        return
    run(REPO, work, args.run_id, args.jobs, args.kinds, args.pilot, args.finalists)


if __name__ == "__main__":
    main()
