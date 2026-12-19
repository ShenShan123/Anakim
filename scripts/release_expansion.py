"""Audit the source runs and export a complete section 1.7 release."""

import argparse
import os
from pathlib import Path
import sys

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.expanded_release import publish


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run-id", required=True)
    parser.add_argument("--release", required=True)
    args = parser.parse_args()
    work = Path(os.environ.get("ANAKIM_WORKDIR") or REPO).expanduser()
    print(publish(work, args.run_id, args.release))


if __name__ == "__main__":
    main()
