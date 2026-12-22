"""Read the two complete datasets while preserving immutable source provenance."""

from collections.abc import Iterator
import csv
import gzip
import os
from pathlib import Path

from anakim.dataset.phase1 import check_files
from anakim.dataset.release import read
from anakim.pdk.catalog import digest

# Only disjoint contributions belong here. A cumulative export already includes its parents.
_INDEX = read(Path(__file__).with_name("sources.json"))
SOURCES: dict[str, dict[str, str]] = {phase: entry["measurements"] for phase, entry in _INDEX.items()}
# The frozen candidate files are only for collection and replay, never extra observations.
CANDIDATES: dict[str, str] = {phase: entry["candidates"] for phase, entry in _INDEX.items()}


class Dataset:
    """One verified phase. The optional root is the directory containing the source exports."""

    def __init__(self, phase: str, root: Path | None = None) -> None:
        if phase not in SOURCES:
            raise ValueError(f"unknown dataset {phase!r}, expected phase1 or phase5")
        if root is None:
            root = Path(os.environ.get("ANAKIM_WORKDIR") or Path.cwd()).expanduser() / "data/releases"
        self.phase = phase
        self.folders = tuple(root / name for name in SOURCES[phase])
        self.designs = self.observation_count = 0
        catalogs = []
        self.splits = dict(train=0, validation=0, test=0)
        for folder in self.folders:
            path = folder / "manifest.json"
            if digest(path) != SOURCES[phase][folder.name]:
                raise ValueError(f"changed manifest in {folder}")
            manifest = read(path)
            check_files(folder, manifest)
            self.designs += manifest["designs"]
            self.observation_count += manifest["observations"]
            for split in self.splits:
                self.splits[split] += manifest["splits"][split]
            if manifest["purpose"] == f"{phase}_completion":
                catalogs.append((folder, tuple(manifest["topologies"])))
        if (len(catalogs) != 1 or self.designs != 30 * 6 * 4096 or self.observation_count != 3 * self.designs
                or sum(self.splits.values()) != self.designs):
            raise ValueError(f"incomplete {phase} dataset")
        self.catalog, self.categories = catalogs[0]

    def files(self, category: str) -> tuple[Path, ...]:
        """Observation files in stable order, excluding candidate and diagnostic tables."""
        if category not in self.categories:
            raise ValueError(f"unknown {self.phase} category {category!r}")
        return tuple(folder / f"{category}.csv.gz" for folder in self.folders)

    def rows(self, category: str) -> Iterator[dict[str, str]]:
        """Stream the category once, retaining raw units, IDs, split and missing fields."""
        for path in self.files(category):
            with gzip.open(path, "rt", newline="") as stream:
                yield from csv.DictReader(stream)


def observations(phase: str, category: str, root: Path | None = None) -> Iterator[dict[str, str]]:
    """Read a single category without selecting source files."""
    return Dataset(phase, root).rows(category)
