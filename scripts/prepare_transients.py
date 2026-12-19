"""Collect the four transient circuit classes across all pilot PDKs in the workspace."""

import argparse
import os
from pathlib import Path
import sys

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.transient import collect


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run-id", required=True)
    parser.add_argument("--jobs", type=int, default=1, help="Maximum concurrent HSPICE processes")
    args = parser.parse_args()
    work = Path(os.environ.get("ANAKIM_WORKDIR") or REPO).expanduser()
    try:
        collect(REPO, work, args.run_id, args.jobs)
    except (OSError, ValueError, RuntimeError, ImportError) as exc:
        raise SystemExit(str(exc)) from exc


if __name__ == "__main__":
    main()
