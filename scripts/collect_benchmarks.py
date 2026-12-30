"""Measure the benchmark circuit adaptations on pinned processes."""

import argparse
import json
import os
from pathlib import Path
import re
import sys

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.design import ampic, interfaces
from anakim.simulation import balance55, functional, icsprout55, quality, references, reliability
from anakim.simulation.benchmarks import (AMPLIFIERS, BLOCK_SPACE, CANDIDATE_SPACE, GIT_SPACE, MODULE_SPACE,
                                          PAIRED, RADIO, RESPONSES, SKY_SPACE, SPACE, STRICT_SWITCHES, run_sweeps)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run-id", required=True)
    parser.add_argument("--jobs", type=int, default=4)
    parser.add_argument("--pilot", action="store_true", help="three single runs plus both batch orders at 25 C")
    parser.add_argument("--reuse", nargs="+", default=[])
    source = parser.add_mutually_exclusive_group()
    parser.set_defaults(space=SPACE)
    for option, space, help_text in (
        ("--references", references.SPACE, "Collect the seven-process bandgap variants"),
        ("--quality", quality.SPACE, "Add source designs to meet the 30%%, 45%% and 70%% category targets"),
        ("--balance55", balance55.SPACE, "Collect training designs for underrepresented ICsprout55 categories"),
        ("--strict-switches", STRICT_SWITCHES, "Collect training-only samplers and multiplexers on ICsprout55"),
        ("--reliability", reliability.SPACE, "Collect training designs for categories with low functionality"),
        ("--functional", functional.SPACE, "Collect the training-only circuit repairs"),
        ("--icsprout55", icsprout55.SPACE, "Qualify or collect the 42-category ICsprout55 source grid"),
        ("--paired-targets", PAIRED, "Complete category coverage on ASAP7 and FreePDK3"),
        ("--interfaces", interfaces.SPACE, "SKY130 RF, current-input and additional control ports"),
        ("--ampic", ampic.SPACE, "AMPICBench for noncommercial research (CC BY-NC 4.0)"),
        ("--aicircuit", RADIO, "Voltage, RF and transceiver circuits on SKY130 and FreePDK45"),
        ("--small-amps", AMPLIFIERS, "SKY130 LOADBench and AnalogGym small amplifiers and regulators"),
        ("--responses", RESPONSES, "Additional SKY130 cores and AnalogGym front ends"),
        ("--blocks", BLOCK_SPACE, "Small and medium SKY130 building blocks"),
        ("--git", GIT_SPACE, "Git-based medium and larger adaptations"),
        ("--modules", MODULE_SPACE, "Hierarchical large and extra-large designs"),
        ("--module-candidates", CANDIDATE_SPACE, "Additional large and extra-large sizes"),
        ("--sky", SKY_SPACE, "SKY130 external control and load-response circuits"),
    ):
        source.add_argument(option, dest="space", action="store_const", const=space, help=help_text)
    source.add_argument("--array-ports", action="store_true", help="Output impedance and noise on the array grid")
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
    settings = {}
    if args.space == icsprout55.SPACE and not args.pilot:
        settings = json.loads((REPO / icsprout55.SOLVERS).read_text())
    if args.settings:
        settings.update(json.loads(args.settings.read_text()))
    run_sweeps(REPO, root, args.run_id, args.jobs, args.pilot, args.reuse, space=args.space, settings=settings)


if __name__ == "__main__":
    main()
