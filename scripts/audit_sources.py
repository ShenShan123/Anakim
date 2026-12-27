"""Rebuild or check the final audit of all seven sources in original_plan.md section 2.1."""

import argparse
from collections import Counter
import csv
import os
from pathlib import Path
import sys
from tempfile import TemporaryDirectory

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.files import read
from anakim.design import aicircuit, ampic, interfaces, source_audit
from anakim.design.benchmarks import check_novelty, register
from anakim.design.snapshots import acquire, acquire_files


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--download", action="store_true", help="Retrieve missing pinned upstream archives")
    parser.add_argument("--check", action="store_true", help="Verify DUTs and source registers without rewriting them")
    args = parser.parse_args()
    work = Path(os.environ.get("ANAKIM_WORKDIR") or REPO).resolve()
    folder = work / "data/sources/benchmarks"
    acquire(folder, read(REPO / "configs/benchmark_sources.json"), args.download)
    acquire_files(folder, read(REPO / ampic.PINS), args.download)
    # Recheck every LOADBench, AnalogGym, AICircuit and evaluation-only ADB member,
    # including small circuits that the original import did not admit.
    with TemporaryDirectory() as tmp:
        (Path(tmp) / "docs").mkdir()
        register(Path(tmp), folder, evaluation=False)
        path = "docs/benchmark-circuits.csv"
        if (Path(tmp) / path).read_bytes() != (REPO / path).read_bytes():
            raise ValueError("source register changed")
    source_audit.generate_amplifiers(REPO, work, args.check)
    source_audit.generate_responses(REPO, work, args.check)
    interfaces.generate(REPO, work, args.check)
    aicircuit.generate(REPO, work, args.check)
    ampic.generate(REPO, work, args.check)
    with (REPO / source_audit.REGISTER).open() as stream:
        rows = [r for r in csv.DictReader(stream) if r["family"] != "front_end"]
    if (sum(int(r["rows"]) for r in rows) != 130409 or sum(int(r["bases"]) for r in rows) != 63354
            or sum(int(r["bases"]) for r in rows if r["source"] == "ocb") != 60000
            or any(r["outcome"] not in ("previous", "adapted") for r in rows if r["source"] == "ocb")):
        raise ValueError("incomplete SKY130 or OCB selection")
    print(Counter(item["source"] for path in source_audit.audit_spaces()
                  for item in read(REPO / path)["circuits"].values()))
    if args.check:
        check_novelty(REPO, work / "data/releases")


if __name__ == "__main__":
    main()
