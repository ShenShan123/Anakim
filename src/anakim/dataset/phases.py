"""The Phase 1 and Phase 5 datasets. Each folder holds one table per circuit category."""

from collections.abc import Iterator, Sequence
import csv
from dataclasses import dataclass
import gzip
import os
from pathlib import Path
from typing import TYPE_CHECKING

from anakim.dataset.files import check_files, read

if TYPE_CHECKING:
    from pandas import DataFrame

PHASES = ("phase1", "phase5")
# Frozen from the historical graph's validation scores by evaluation.focus.rank_variants.
# Keep evaluation data out of the training loader, including at import time.
TRANSFER_HOLDOUTS = {"ota": "folded_cascode", "opamp": "nested_miller",
                     "bandgap": "shunt_trim", "ldo": "pmos_input"}
IDENTITY = ("topology", "pdk", "design_id", "condition_id", "split", "corner", "temperature_c", "vdd_v")
KEYS = ("design_id", "condition_id", "split")
CONTEXT = tuple(c for c in IDENTITY if c not in KEYS)
INPUT_UNITS = {
    **dict.fromkeys("inp mir tail drive sink biasw branch highw loww width".split(), "size_unit"),
    **dict.fromkeys("damp gainfb kptat minp mmir mtail slope".split(), "1"),
    **dict.fromkeys("ccpf cpf flypf outpf".split(), "pF"),
    **dict.fromkeys("rbk rk rlk rsk rtk".split(), "kohm"),
    "vb": "VDD", "luh": "uH", "av": "V/V", "gmu": "uS", "leakmeg": "Mohm", "cff": "fF", "outff": "fF",
}


def variable_units(names):
    """Keep one meaning per sizing column across all categories. Width units depend on the PDK."""
    return {name: INPUT_UNITS[name] for name in names}


def transfer_sources(graphs, holdouts):
    """Keep the same cluster exclusion for full, sampled and four-size training."""
    reserved = {graphs[t]["cluster"] for t in holdouts.values()}
    return {t for t, graph in graphs.items() if graph["cluster"] not in reserved}


def release_root(root=None):
    if root is not None:
        return Path(root)
    return Path(os.environ.get("ANAKIM_WORKDIR") or Path.cwd()).expanduser() / "data/releases"


def target_files(folder, manifest, category):
    """Return the ordered, checksummed CSV parts of one logical target table."""
    if category not in manifest["topologies"]:
        raise ValueError(f"unknown category {category!r}")
    parts = manifest.get("table_parts", {}).get(category, [])
    expected = [f"{category}_part{i + 2}.csv.gz" for i in range(len(parts))]
    if parts != expected or set(parts) - manifest.get("sha256", {}).keys():
        raise ValueError(f"invalid target parts for {category}")
    return (folder / f"{category}.csv.gz", *(folder / name for name in parts))


def read_targets(folder, manifest, category, **kwargs):
    """Preserve order and exact values across the repository file-size boundary."""
    import pandas as pd

    frames = [pd.read_csv(path, float_precision="round_trip", **kwargs)
              for path in target_files(folder, manifest, category)]
    if any(not frame.columns.equals(frames[0].columns) for frame in frames[1:]):
        raise ValueError(f"misaligned target columns in {category}")
    return frames[0] if len(frames) == 1 else pd.concat(frames, ignore_index=True)


@dataclass(frozen=True)
class Samples:
    """Aligned physical values for one category. Keys and split stay outside the predictors."""

    inputs: "DataFrame"
    targets: "DataFrame"
    keys: "DataFrame"

    @property
    def target_mask(self):
        """True for a measured value, including zero, on either functionality label."""
        return self.targets.notna()


class Dataset:
    """One verified dataset. The optional root is the directory containing phase1 and phase5."""

    def __init__(self, phase: str, root: Path | None = None) -> None:
        if phase not in PHASES:
            raise ValueError(f"unknown dataset {phase!r}, expected phase1 or phase5")
        self.phase, self.folder = phase, release_root(root) / phase
        self.manifest = read(self.folder / "manifest.json")
        if self.manifest["dataset"] != phase:
            raise ValueError(f"wrong manifest in {self.folder}")
        check_files(self.folder, self.manifest)
        self.categories = tuple(self.manifest["topologies"])
        if any(set(self.categories) != self.manifest[name].keys() for name in ("variables", "targets")):
            raise ValueError(f"incomplete input or target schema in {phase}")
        for category in self.categories:
            inputs = self.variables(category)
            if set(inputs).intersection(self.targets(category)):
                raise ValueError(f"overlapping inputs and targets for {category}")
        self.designs, self.observation_count = self.manifest["designs"], self.manifest["observations"]
        self.splits = self.manifest["splits"]

    @property
    def roster(self) -> dict:
        """The balanced benchmark population, keyed by distinct schematic."""
        return self.manifest["scale"]["topologies"]

    @property
    def transfer_holdouts(self) -> dict:
        """One fixed challenge topology per selected class on both predictive kits."""
        return {k: t for k, t in TRANSFER_HOLDOUTS.items() if k in self.categories}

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
        """Select the frozen four-size population or its subset eligible for joint training."""
        quotas = {t: s["per_split"] for t, s in self.candidate_roster.items() if s["category"] == category}
        return self._select_designs(category, columns, quotas, candidates=True, joint_source=joint_source)

    def _select_designs(self, category, columns, quotas, *, candidates=False, joint_source=False):
        import pandas as pd
        from anakim.dataset.candidate_balance import FIELDS, select
        from anakim.dataset.files import original_models

        if not quotas:
            raise ValueError(f"{category} is outside the balanced population")
        fields = [*FIELDS, "temperature_c"]
        rows = self.table(category, None if columns is None else list(dict.fromkeys([*fields, *columns])))
        rows = rows[rows.topology.isin(quotas)]
        if candidates and "candidate_designs.csv" in self.manifest["sha256"]:
            index = pd.read_csv(self.folder / "candidate_designs.csv")
            chosen = index[index.category.eq(category)]
        else:
            models = original_models(self.manifest, self.load("models"))
            chosen = select(rows[rows.pdk.isin(models)], quotas, models)
        if joint_source:
            sources = transfer_sources(self.load("graphs"), self.transfer_holdouts)
            chosen = chosen[chosen.split.eq("train") & ~chosen.pdk.isin(self.manifest["test_pdks"])
                            & chosen.topology.isin(sources)]
        result = rows[rows.design_id.isin(chosen.design_id)]
        if (len(result) != 3 * len(chosen) or not result.temperature_c.isin([-40, 25, 125]).all()
                or not result.groupby("design_id").temperature_c.nunique().eq(3).all()):
            raise ValueError(f"incomplete PVT coverage in {category}")
        return (result if columns is None else result[list(columns)]).reset_index(drop=True)

    def file(self, category: str, audit: bool = False) -> Path:
        """First target file or the row-aligned audit file. Use files() for all target parts."""
        if category not in self.categories:
            raise ValueError(f"unknown {self.phase} category {category!r}")
        return self.folder / f"{category}{'_audit' if audit else ''}.csv.gz"

    def files(self, category: str) -> tuple[Path, ...]:
        return target_files(self.folder, self.manifest, category)

    def variables(self, category: str) -> tuple[str, ...]:
        units = self.manifest["variables"][category]
        if not units or units.keys() - INPUT_UNITS.keys() or units != variable_units(units):
            raise ValueError(f"unexpected sizing units for {category}")
        return tuple(units)

    def targets(self, category: str) -> tuple[str, ...]:
        """Stored columns, including diagnostic measurements retained for replay."""
        return tuple(self.manifest["targets"][category])

    def samples(self, category: str, *, split=None, scale=None, pdk=None, joint_source=False) -> Samples:
        """Read all matching designs and their PVT rows. Preserve category-specific target order."""
        from anakim.dataset.candidate_balance import SCALES
        from anakim.dataset.performance import FINAL_TARGETS, performance
        from anakim.design.scale import size_band, transistor_count

        if category not in self.categories:
            raise ValueError(f"unknown {self.phase} category {category!r}")
        if split is not None and split not in self.splits:
            raise ValueError(f"unknown split {split!r}")
        if scale is not None and scale not in (*SCALES, "unassigned_20"):
            raise ValueError(f"unknown scale {scale!r}")
        if pdk is not None and pdk not in self.load("models"):
            raise ValueError(f"unknown process {pdk!r}")
        if joint_source and (split not in (None, "train") or pdk in self.manifest["test_pdks"]):
            raise ValueError("joint_source requires training designs on source processes")
        rows = performance(self, category, features=True)
        if joint_source:
            split = "train"
        if split:
            rows = rows[rows.split.eq(split)]
        if pdk:
            rows = rows[rows.pdk.eq(pdk)]
        if scale or joint_source:
            graphs = self.load("graphs")
            tops = set(self.manifest["topologies"][category])
            if scale:
                tops = {t for t in tops if size_band(transistor_count(graphs[t])) == scale}
            if joint_source:
                tops &= transfer_sources(graphs, self.transfer_holdouts)
                rows = rows[~rows.pdk.isin(self.manifest["test_pdks"])]
            rows = rows[rows.topology.isin(tops)]
        rows = rows.reset_index(drop=True)
        final = [m for m in self.targets(category) if m in FINAL_TARGETS[category]]
        return Samples(rows[[*CONTEXT, *self.variables(category)]], rows[final],
                       rows[list(KEYS)])

    def load(self, name: str) -> dict:
        """Shared catalogs: graphs, models or conditions."""
        return read(self.folder / f"{name}.json")

    def design_status(self, category: str) -> "DataFrame":
        """Audit operation, original checks and all applicable performance limits per design."""
        from anakim.dataset.operation import KEYS, PROBES, design_status
        from anakim.dataset.performance import FINAL_TARGETS

        fields = ["design_id", *KEYS, "temperature_c", "vdd_v", "status", "functionality",
                  *PROBES.get(category, "").split(), *FINAL_TARGETS[category]]
        return design_status(category, self.table(category, list(dict.fromkeys(fields))))

    def rows(self, category: str) -> Iterator[dict[str, str]]:
        """Stream one category without pandas."""
        for path in self.files(category):
            with gzip.open(path, "rt", newline="") as stream:
                yield from csv.DictReader(stream)

    def table(self, category: str, columns: Sequence[str] | None = None):
        """Return the category as a pandas DataFrame. Named audit columns are joined on request."""
        import pandas as pd

        if columns is None:
            return read_targets(self.folder, self.manifest, category)
        wanted = {*columns, "design_id", "condition_id"}
        rows = read_targets(self.folder, self.manifest, category, usecols=wanted.__contains__)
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


def load_samples(category: str, *, root: Path | None = None, split=None, scale=None, pdk=None,
                 joint_source=False) -> Samples:
    """Find a category in the two manifests and verify its owning release once."""
    root = release_root(root)
    owners = [p for p in PHASES if category in read(root / p / "manifest.json")["topologies"]]
    if len(owners) != 1:
        raise ValueError(f"unknown or ambiguous category {category!r}")
    return Dataset(owners[0], root).samples(category, split=split, scale=scale, pdk=pdk, joint_source=joint_source)
