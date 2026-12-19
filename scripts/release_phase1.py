"""Export or verify a portable, five-class pilot release."""

import argparse
import os
from pathlib import Path
import sys

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.phase1 import publish, verify


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--release", required=True)
    parser.add_argument("--ota")
    parser.add_argument("--transient")
    parser.add_argument("--verify", action="store_true", help="Check the exported directory only")
    args = parser.parse_args()
    work = Path(os.environ.get("ANAKIM_WORKDIR") or REPO).expanduser()
    if not args.verify and not (args.ota and args.transient):
        parser.error("specify both --ota and --transient runs or use --verify")
    try:
        if args.verify:
            result = verify(work / "data/releases" / args.release)
            print(f"{result['designs']} designs, {result['observations']} observations verified")
        else:
            print(publish(work, args.ota, args.transient, args.release))
    except (ValueError, OSError, ImportError) as exc:
        raise SystemExit(str(exc)) from exc


if __name__ == "__main__":
    main()
