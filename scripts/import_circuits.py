"""Verify the complete benchmark snapshots before regenerating DUTs and selection records."""

import argparse
import json
import os
from pathlib import Path
import sys

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.design.benchmarks import check_novelty, generate, generate_sky, register, source_measurements
from anakim.design.snapshots import acquire


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--download", action="store_true", help="Fetch missing source files before verifying")
    args = parser.parse_args()
    work = Path(os.environ.get("ANAKIM_WORKDIR") or REPO).resolve()
    folder = work / "data/sources/benchmarks"
    acquire(folder, json.loads((REPO / "configs/benchmark_sources.json").read_text()), args.download)
    register(REPO, folder)
    generate(REPO, folder)
    generate_sky(REPO, folder)
    source_measurements(folder)
    check_novelty(REPO, work / "data/releases")


if __name__ == "__main__":
    main()
