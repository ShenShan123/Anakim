"""Rebuild or verify the Git-based circuit adaptations."""

import argparse
import os
from pathlib import Path
import sys

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.design.git_circuits import generate
from anakim.design.modules import generate as generate_modules


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--download", action="store_true")
    parser.add_argument("--check", action="store_true")
    source = parser.add_mutually_exclusive_group()
    source.add_argument("--blocks", action="store_true", help="Small cores and driven medium circuits")
    source.add_argument("--modules", action="store_true", help="Build or check the hierarchical systems")
    source.add_argument("--module-candidates", action="store_true", help="Additional large and extra-large sizes")
    args = parser.parse_args()
    work = Path(os.environ.get("ANAKIM_WORKDIR") or REPO).resolve()
    if args.blocks:
        from anakim.design.blocks import generate as generate_blocks
        config = generate_blocks(REPO, work, args.download, args.check)
    elif args.modules or args.module_candidates:
        config = generate_modules(REPO, work, args.download, args.check, candidates=args.module_candidates)
    else:
        config = generate(REPO, work, args.download, args.check)
    print(len(config["circuits"]), "distinct circuits")


if __name__ == "__main__":
    main()
