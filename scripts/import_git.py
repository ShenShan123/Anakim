"""Rebuild or verify the Git-based circuit adaptations."""

import argparse
import os
from pathlib import Path
import sys

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.design.git_circuits import generate


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--download", action="store_true")
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    work = Path(os.environ.get("ANAKIM_WORKDIR") or REPO).resolve()
    config = generate(REPO, work, args.download, args.check)
    print(len(config["circuits"]), "distinct circuits")


if __name__ == "__main__":
    main()
