"""Read release metadata and validate files without importing simulator code."""

import json
from pathlib import Path

from anakim.pdk.catalog import digest


def read(path: Path) -> dict | list:
    return json.loads(path.read_text())


def check_files(root: Path, manifest: dict) -> None:
    for name, checksum in manifest["sha256"].items():
        if digest(root / name) != checksum:
            raise ValueError(f"checksum mismatch: {name}")
