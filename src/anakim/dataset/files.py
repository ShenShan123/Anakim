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


def original_models(manifest, models):
    """Keep the six-kit qualification and benchmark checks on their recorded scope."""
    if "extension" not in manifest:
        return models
    if "icsprout55" not in models or len(models) != 7:
        raise ValueError("incomplete extended process catalog")
    return {name: model for name, model in models.items() if name != "icsprout55"}


def original_attempts(manifest, attempts):
    """Extension sweeps have their own paired and single-run checks."""
    runs = {run for info in manifest.get("extension", {}).get("campaigns", {}).values()
            for run in [info["run"], *info["reuse"]]}
    return attempts[~attempts.run_id.isin(runs)] if runs else attempts


def original_cells(ds):
    """Rebuild the split quotas used by historical balanced rosters."""
    import pandas as pd

    cells = pd.read_csv(ds.folder / "cells.csv")
    if "extension" in ds.manifest:
        cells = cells.set_index(["topology", "pdk"], verify_integrity=True)
        for cell, split in ds.manifest["extension"]["added"].items():
            pair = tuple(cell.split("/"))
            for name, count in split.items():
                cells.loc[pair, name] -= count
        cells = cells[cells[["train", "validation", "test"]].sum(axis=1).gt(0)].reset_index()
    return cells
