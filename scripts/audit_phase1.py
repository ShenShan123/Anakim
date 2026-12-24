"""Audit the archived Phase 1 exports and print one coverage row per topology and process."""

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
from anakim.dataset.archive import Archive
from anakim.dataset.quality import check_candidates, check_completion, combined_coverage, coverage
from anakim.dataset.release import read


def audit(work: Path, release: str, portable: bool) -> list[dict]:
    root = work / "data/releases"
    if release == "phase1":
        dataset = Archive(release, root)
        if portable:
            check_completion(dataset.catalog)
        else:
            for folder in dataset.folders:
                run = read(folder / "manifest.json")["expansion_run"]
                publish(work, run, folder.name, verify=True)
        return combined_coverage(dataset.folders)

    # Individual source runs can still be checked against their original evidence.
    folder = root / release
    manifest = read(folder / "manifest.json")
    if portable:
        check_files(folder, manifest)
    elif manifest["purpose"] in ("phase1_expansion", "phase1_supplement", "phase1_completion"):
        publish(work, manifest["expansion_run"], release, verify=True)
    else:
        audit_pilot(work, release)
    report = coverage(folder)
    if manifest["purpose"] == "phase1_supplement":
        check_files(folder.parent / manifest["base"], read(folder.parent / manifest["base"] / "manifest.json"))
        check_candidates(folder)
    if manifest["purpose"] == "phase1_completion" and portable:
        check_completion(folder)
    return report


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--release", default="phase1", help="Optional individual export for a replay audit")
    parser.add_argument("--portable", action="store_true", help="Skip raw reconstruction")
    args = parser.parse_args()
    work = Path(os.environ.get("ANAKIM_WORKDIR") or REPO).expanduser()
    report = audit(work, args.release, args.portable)
    writer = csv.DictWriter(sys.stdout, fieldnames=list(report[0]), lineterminator="\n")
    writer.writeheader()
    writer.writerows(report)


if __name__ == "__main__":
    main()
