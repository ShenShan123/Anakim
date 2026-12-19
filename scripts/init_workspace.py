"""Create the local directories used by Anakim datasets and experiments."""

import os
from pathlib import Path


DIRECTORIES = (
    "data/sources",
    "data/topology",
    "data/design",
    "data/pdk",
    "data/performance",
    "data/releases",
    "runs/hspice",
    "runs/experiments",
)


def main():
    location = os.environ.get("ANAKIM_WORKDIR")
    root = Path(location).expanduser() if location else Path(__file__).resolve().parents[1]
    if not root.is_absolute():
        raise SystemExit("ANAKIM_WORKDIR must be an absolute path.")
    for name in DIRECTORIES:
        (root / name).mkdir(parents=True, exist_ok=True)
    print(f"Anakim workspace ready at {root}")


if __name__ == "__main__":
    main()
