"""The Phase 1 and Phase 5 datasets. Each folder holds one table per circuit category."""

from collections.abc import Iterator, Sequence
import csv
import gzip
import os
from pathlib import Path

from anakim.dataset.phase1 import check_files
from anakim.dataset.release import read

PHASES = ("phase1", "phase5")
IDENTITY = ("topology", "pdk", "design_id", "condition_id", "split", "corner", "temperature_c", "vdd_v")


class Dataset:
    """One verified dataset. The optional root is the directory containing phase1 and phase5."""

    def __init__(self, phase: str, root: Path | None = None) -> None:
        if phase not in PHASES:
            raise ValueError(f"unknown dataset {phase!r}, expected phase1 or phase5")
        if root is None:
            root = Path(os.environ.get("ANAKIM_WORKDIR") or Path.cwd()).expanduser() / "data/releases"
        self.phase, self.folder = phase, root / phase
        self.manifest = read(self.folder / "manifest.json")
        if self.manifest["dataset"] != phase:
            raise ValueError(f"wrong manifest in {self.folder}")
        check_files(self.folder, self.manifest)
        self.categories = tuple(self.manifest["topologies"])
        self.designs, self.observation_count = self.manifest["designs"], self.manifest["observations"]
        self.splits = self.manifest["splits"]

    @property
    def roster(self) -> dict:
        """The balanced benchmark population, keyed by distinct schematic."""
        return self.manifest["scale"]["topologies"]

    @property
    def imported(self) -> dict:
        """Externally sourced topologies, including those in existing categories."""
        return self.manifest.get("benchmarks", {}).get("topologies", {})

    def balanced(self, category: str, columns: Sequence[str] | None = None):
        """Select the same number of designs in each split per topology/PDK. Never split PVT siblings."""
        quotas = {t: self.manifest["scale"]["per_split"] for t, s in self.roster.items() if s["category"] == category}
        return self._select_designs(category, columns, quotas)

    @property
    def candidate_roster(self) -> dict:
        """Measured small, medium, large and extra-large schematics and their frozen split budgets."""
        return self.manifest.get("candidate_balance", {})

    def balanced_candidates(self, category: str, columns: Sequence[str] | None = None, *, joint_source=False):
        """Select the four-size population. joint_source returns training designs on source processes."""
        quotas = {t: s["per_split"] for t, s in self.candidate_roster.items() if s["category"] == category}
        return self._select_designs(category, columns, quotas, candidates=True, joint_source=joint_source)

    def _select_designs(self, category, columns, quotas, *, candidates=False, joint_source=False):
        import pandas as pd
        from anakim.dataset.candidate_balance import FIELDS, select

        if not quotas:
            raise ValueError(f"{category} is outside the balanced population")
        fields = [*FIELDS, "temperature_c"]
        rows = self.table(category, None if columns is None else list(dict.fromkeys([*fields, *columns])))
        rows = rows[rows.topology.isin(quotas)]
        if candidates and "candidate_designs.csv" in self.manifest["sha256"]:
            index = pd.read_csv(self.folder / "candidate_designs.csv")
            chosen = index[index.category.eq(category)]
        else:
            chosen = select(rows, quotas, self.load("models"))
        if joint_source:
            chosen = chosen[chosen.split.eq("train") & ~chosen.pdk.isin(self.manifest["test_pdks"])]
        result = rows[rows.design_id.isin(chosen.design_id)]
        if (len(result) != 3 * len(chosen) or not result.temperature_c.isin([-40, 25, 125]).all()
                or not result.groupby("design_id").temperature_c.nunique().eq(3).all()):
            raise ValueError(f"incomplete PVT coverage in {category}")
        return (result if columns is None else result[list(columns)]).reset_index(drop=True)

    def file(self, category: str, audit: bool = False) -> Path:
        """The table of one category, or the row-aligned audit table with probes and provenance."""
        if category not in self.categories:
            raise ValueError(f"unknown {self.phase} category {category!r}")
        return self.folder / f"{category}{'_audit' if audit else ''}.csv.gz"

    def variables(self, category: str) -> tuple[str, ...]:
        return tuple(self.manifest["variables"][category])

    def targets(self, category: str) -> tuple[str, ...]:
        return tuple(self.manifest["targets"][category])

    def load(self, name: str) -> dict:
        """Shared catalogs: graphs, models or conditions."""
        return read(self.folder / f"{name}.json")

    def rows(self, category: str) -> Iterator[dict[str, str]]:
        """Stream one category without pandas."""
        with gzip.open(self.file(category), "rt", newline="") as stream:
            yield from csv.DictReader(stream)

    def table(self, category: str, columns: Sequence[str] | None = None):
        """Return the category as a pandas DataFrame. Named audit columns are joined on request."""
        import pandas as pd

        path = self.file(category)
        if columns is None:
            return pd.read_csv(path, float_precision="round_trip")
        wanted = {*columns, "design_id", "condition_id"}
        rows = pd.read_csv(path, usecols=wanted.__contains__, float_precision="round_trip")
        extra = [c for c in columns if c not in rows]
        if extra:
            keys = ["design_id", "condition_id"]
            audit = pd.read_csv(self.file(category, audit=True), usecols=[*keys, *extra],
                                float_precision="round_trip", low_memory=False)
            if not audit[keys].equals(rows[keys]):
                raise ValueError(f"misaligned audit table for {category}")
            rows = rows.join(audit[extra])
        return rows[list(columns)]


def observations(phase: str, category: str, root: Path | None = None) -> Iterator[dict[str, str]]:
    """Read a single category as dictionaries of strings."""
    return Dataset(phase, root).rows(category)
