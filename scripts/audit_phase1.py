"""Audit the pilot or expansion and print the per-topology report as CSV."""

import argparse
import csv
import os
from pathlib import Path
import sys

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.audit import audit_pilot
from anakim.dataset.expanded_release import publish
from anakim.dataset.phase1 import check_files
from anakim.dataset.quality import check_candidates, check_completion, coverage
from anakim.dataset.release import read


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--release", default="phase1-v1")
    parser.add_argument("--portable", action="store_true", help="Skip raw reconstruction")
    args = parser.parse_args()
    work = Path(os.environ.get("ANAKIM_WORKDIR") or REPO).expanduser()
    folder = work / "data/releases" / args.release
    manifest = read(folder / "manifest.json")
    if args.portable:
        check_files(folder, manifest)
    elif manifest["purpose"] in ("phase1_expansion", "phase1_supplement", "phase1_completion"):
        publish(work, manifest["expansion_run"], args.release, verify=True)
    else:
        audit_pilot(work, args.release)
    report = coverage(folder)
    if manifest["purpose"] == "phase1_supplement":
        check_files(folder.parent / manifest["base"], read(folder.parent / manifest["base"] / "manifest.json"))
        check_candidates(folder)
    if manifest["purpose"] == "phase1_completion" and args.portable:
        check_completion(folder)
    writer = csv.DictWriter(sys.stdout, fieldnames=list(report[0]), lineterminator="\n")
    writer.writeheader()
    writer.writerows(report)


if __name__ == "__main__":
    main()
