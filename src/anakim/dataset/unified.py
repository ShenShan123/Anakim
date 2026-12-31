"""A split-free view of the sealed tables and independently checked process ports."""

from functools import cached_property
import gzip
import json

from anakim.dataset.files import check_files, read
from anakim.dataset.phases import (CONTEXT, PHASES, Dataset as Phase, Samples, release_root,
                                   transfer_sources, TRANSFER_HOLDOUTS)
from anakim.pdk.catalog import digest

IDS = ["design_id", "condition_id"]
CELL = ["category", "topology", "pdk"]


def port_status(category, rows):
    """Use the sealed audit with one common population for every observation."""
    from anakim.dataset.operation import design_status

    return design_status(category, rows.assign(split="all")).drop(columns="split")


def qualify(cells, kits):
    """Apply the design thresholds separately to each complete seven-candidate set."""
    from anakim.dataset.operation import MINIMUM

    fields = list(MINIMUM)
    if (len(kits) != 7 or set(cells.pdk) != set(kits) or cells.duplicated(CELL).any()
            or not cells.groupby(["category", "topology"]).size().eq(len(kits)).all()
            or not cells[fields].isin([True, False]).all().all()
            or not cells.working.eq(cells.candidate_id.notna()).all()
            or (cells.full_pass & ~cells.original_working | cells.original_working & ~cells.working).any()):
        raise ValueError("inconsistent seven-process candidates")
    groups = cells.groupby(["category", "topology"])
    totals = groups[["designs", *fields]].sum()
    gaps = cells.loc[~cells.working].sort_values("pdk").groupby(["category", "topology"]).pdk.agg(" ".join)
    totals["gaps"] = gaps.reindex(totals.index, fill_value="")
    totals["qualified"] = totals.working.eq(len(kits))
    for name, threshold in MINIMUM.items():
        totals["qualified"] &= totals[name] * 100 >= threshold * len(kits)
    return totals.reset_index()


def split_ids(designs, axis, panel, graphs, test_pdks):
    """Assign one role per design, regardless of the historical storage partition."""
    import numpy as np

    if axis == "technology":
        withheld = designs.pdk.isin(test_pdks)
    elif axis == "topology":
        withheld = ~designs.topology.isin(transfer_sources(graphs, TRANSFER_HOLDOUTS))
    else:
        raise ValueError("expected technology or topology")
    result = designs[["design_id", "topology", "pdk"]].copy()
    result["split_id"] = np.where(withheld, "held_out", "source")
    result = result.merge(panel, on=["design_id", "topology", "pdk"], how="left", validate="one_to_one")
    assigned = result.role.notna()
    if (assigned.sum() != len(panel) or not result.loc[assigned, "split_id"].eq("held_out").all()
            or not result.loc[assigned, "role"].isin(["query", "support"]).all()):
        raise ValueError("missing or overlapping evaluation IDs")
    result.loc[assigned, "split_id"] = result.loc[assigned, "role"]
    return result.drop(columns="role")


def geometry_defaults(graphs, models):
    """Recover the fixed dimensions of standard devices for comparison with alternate sizes."""
    drive = {}
    for top, graph in graphs.items():
        if graph["class"] == "ldo":
            count, = {i.get("multiplicity", 1) for i in graph["instances"].values() if i.get("size") == "drive"}
            drive[top] = count
    return {"length_nm": {k: m["length_nm"] for k, m in models.items()}, "mdrive": drive}


def dimensions(category, owner):
    return owner.manifest.get("optimization_variables", {}).get(category, {})


def with_defaults(rows, fields, defaults):
    for name in fields:
        source = (rows.topology.map(defaults["mdrive"]) if name == "mdrive"
                  else rows.pdk.map(defaults["length_nm"]))
        rows[name] = rows[name].fillna(source).astype(int) if name in rows else source
    return rows


class Dataset:
    """One catalog, one set of observations per category, optional transfer IDs."""

    def __new__(cls, phase=None, root=None):
        # The original exports remain available for exact replay of published studies.
        if phase not in (None, "unified"):
            return Phase(phase, root)
        return super().__new__(cls)

    def __init__(self, phase=None, root=None):
        root = release_root(root)
        self.folder = root / "unified"
        self.manifest = read(self.folder / "manifest.json")
        if (self.manifest["dataset"] != "unified" or self.manifest["sources"] != {
                name: digest(root / name / "manifest.json") for name in PHASES}):
            raise ValueError("wrong unified release or source tables")
        check_files(self.folder, self.manifest)
        self._parts = [Phase(name, root) for name in PHASES]
        self._owners = {k: ds for ds in self._parts for k in ds.categories}
        self.categories = tuple(self._owners)
        self.designs = self.manifest["designs"]
        self.observation_count = self.manifest["observations"]
        if (len(self.categories) != sum(len(ds.categories) for ds in self._parts)
                or set(self.categories) != set(self.manifest["categories"])
                or sum(self.manifest["categories"].values()) != self.designs
                or self.observation_count != 3 * self.designs):
            raise ValueError("inconsistent unified catalog")

    @cached_property
    def cells(self):
        import pandas as pd

        return pd.read_csv(self.folder / "cells.csv.gz")

    @cached_property
    def topologies(self):
        import pandas as pd

        return pd.read_csv(self.folder / "topologies.csv.gz", keep_default_na=False)

    @cached_property
    def imported(self):
        return {k: v for ds in self._parts for k, v in ds.imported.items()}

    def device_curves(self):
        """Gate-voltage sweeps keyed by device condition, polarity, width, length and copies."""
        import pandas as pd

        base = pd.read_csv(self._parts[0].folder / "device_curves.csv", float_precision="round_trip")
        extra = pd.read_csv(self.folder / "sky130_devices.csv.gz", float_precision="round_trip")
        return pd.concat([base.assign(copies=1), extra], ignore_index=True)

    @cached_property
    def _defaults(self):
        return geometry_defaults(self._parts[0].load("graphs"), self.load("models"))

    def load(self, name):
        if name == "models":
            return self._parts[0].load(name)
        if name not in ("conditions", "graphs"):
            raise ValueError("expected models, graphs or conditions")
        tables = [ds.load(name) for ds in self._parts]
        if name == "conditions":
            with gzip.open(self.folder / "conditions.json.gz", "rt") as stream:
                tables.append(json.load(stream))
        combined = {k: v for table in tables for k, v in table.items()}
        if len(combined) != sum(map(len, tables)):
            raise ValueError(f"duplicate {name}")
        return combined

    def _owner(self, category):
        if category not in self._owners:
            raise ValueError(f"unknown category {category!r}")
        return self._owners[category]

    def variables(self, category):
        owner = self._owner(category)
        return (*owner.variables(category), *dimensions(category, owner))

    def targets(self, category):
        from anakim.dataset.performance import FINAL_TARGETS

        self._owner(category)
        return FINAL_TARGETS[category]

    def _ports(self, category, columns):
        import pandas as pd

        name = f"ports/{category}.csv.gz"
        if name in self.manifest["sha256"]:
            return pd.read_csv(self.folder / name, usecols=columns, float_precision="round_trip")[columns]
        return None

    def table(self, category, columns=None):
        """Project before concatenation so IDs and inputs can be read without loading targets."""
        import pandas as pd

        fields = [*IDS, *CONTEXT, *self.variables(category), *self.targets(category), "functionality"]
        wanted = fields if columns is None else list(columns)
        if not wanted or set(wanted) - set(fields):
            raise ValueError("unknown unified column")
        owner = self._owner(category)
        extra = [c for c in dimensions(category, owner) if c in wanted]
        original = [c for c in wanted if c not in extra]
        if extra:
            original = list(dict.fromkeys([*original, "topology", "pdk"]))
        base = owner.table(category, original)
        if extra:
            base = with_defaults(base, extra, self._defaults)[wanted]
        result = pd.concat([base, self._ports(category, wanted)], ignore_index=True)
        if len(result) != 3 * self.manifest["categories"][category]:
            raise ValueError(f"missing observations in {category}")
        return result

    def rows(self, category):
        """Iterate observations without carrying the historical storage partitions into the public schema."""
        import csv

        owner = self._owner(category)
        columns = [*IDS, *CONTEXT, *self.variables(category), *self.targets(category), "functionality"]
        paths = list(owner.files(category))
        name = f"ports/{category}.csv.gz"
        if name in self.manifest["sha256"]:
            paths.append(self.folder / name)
        for path in paths:
            with gzip.open(path, "rt", newline="") as stream:
                for row in csv.DictReader(stream):
                    for k in dimensions(category, owner):
                        if k not in row:
                            value = (self._defaults["mdrive"][row["topology"]] if k == "mdrive"
                                     else self._defaults["length_nm"][row["pdk"]])
                            row[k] = str(value)
                    yield {k: row[k] for k in columns}

    def samples(self, category, *, pdk=None, topology=None, scale=None, qualified=False):
        from anakim.dataset.candidate_balance import SCALES
        from anakim.design.scale import size_band, transistor_count

        inputs = [*CONTEXT, *self.variables(category)]
        targets = list(self.targets(category))
        if pdk is not None and pdk not in self.load("models"):
            raise ValueError(f"unknown process {pdk!r}")
        if topology is not None and topology not in self._owner(category).manifest["topologies"][category]:
            raise ValueError(f"unknown topology {topology!r} in {category}")
        if scale is not None and scale not in (*SCALES, "unassigned_20"):
            raise ValueError(f"unknown scale {scale!r}")
        rows = self.table(category, [*inputs, *targets, *IDS])
        if qualified:
            tops = self.topologies.loc[self.topologies.qualified, "topology"]
            ids = self.cells.loc[self.cells.topology.isin(tops), "candidate_id"]
            rows = rows[rows.design_id.isin(ids)]
        if pdk is not None:
            rows = rows[rows.pdk.eq(pdk)]
        if topology is not None:
            rows = rows[rows.topology.eq(topology)]
        if scale is not None:
            graphs = self._owner(category).load("graphs")
            tops = [t for t in rows.topology.unique() if size_band(transistor_count(graphs[t])) == scale]
            rows = rows[rows.topology.isin(tops)]
        rows = rows.reset_index(drop=True)
        return Samples(rows[inputs], rows[targets], rows[IDS])

    def split_ids(self, category, *, axis):
        import pandas as pd

        panel = pd.read_csv(self.folder / "test_ids.csv.gz", dtype={"support_rank": "Int64"})
        selected = panel[panel.category.eq(category)].drop(columns="category")
        designs = self.table(category, ["design_id", "topology", "pdk"]).drop_duplicates()
        return split_ids(designs, axis, selected, self.load("graphs") if axis == "topology" else None,
                         self.manifest["test_pdks"])

    def design_status(self, category):
        import pandas as pd
        from anakim.dataset.operation import PROBES

        base = self._owner(category).design_status(category).drop(columns="split")
        fields = ["design_id", *CONTEXT, "status", "functionality", *self.targets(category),
                  *PROBES.get(category, "").split()]
        ports = self._ports(category, list(dict.fromkeys(fields)))
        if ports is None:
            return base
        return pd.concat([base, port_status(category, ports)], ignore_index=True)
