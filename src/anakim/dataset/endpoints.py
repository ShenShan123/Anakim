"""Joint holdout loader for historical endpoints and multi-metric performance."""

import gzip
import json
from pathlib import Path

import numpy as np
import pandas as pd

from anakim.dataset.phases import Dataset, SOURCES
from anakim.dataset.performance import RELEASE, TARGETS, SLOTS, performance
from anakim.dataset.quality import connectivity as signature
from anakim.dataset.release import read
from anakim.dataset.transfer import (PARAMS, PORTS, SIZES, Cell, connectivity,
                                     device_inputs, phase1_owners)

INPUTS = {**SOURCES["phase1"], **SOURCES["phase5"]}
TEST_PDKS = ("asap7", "freepdk3")
# Largest frozen test partition within each category, then alphabetical topology.
# The last column is a fixed unit for the regression head. None means applied VDD.
ENDPOINTS = {
    "ota": ("folded_cascode", "gm_s", 1e-4),
    "opamp": ("nested_miller", "step_gain", 1.),
    "bandgap": ("cascode_reference", "ref_v", None),
    "ldo": ("nmos_pass", "load_regulation_v", None),
    "buck": ("cmos_driver", "ripple_v", None),
    "sensor": ("half_bridge", "step_gain", 20.),
    "differential": ("cascode_chain", "step_gain", 10.),
    "filter": ("gm_c_third_order", "pass_gain", 1.),
    "adc": ("interpolating_flash", "max_error_lsb", 4.),
    "dac": ("segmented_3b", "max_error_lsb", 4.),
    "converter": ("interleaved_2to1", "ratio", 1.),
    "sampler": ("dummy_hold", "hold_error_v", None),
    "mux": ("nmos_mux", "max_error_v", None),
    "comparator": ("equalized_latch", "decision_margin_v", None),
    "delay": ("delay_four", "rise_deficit_s", 1e-8),
}
ALL_PORTS = PORTS + ("strain", "op", "om", "vin", "a", "b", "b0", "b1", "b2", "track", "sel", "rst")
PARAMETERS = dict(**PARAMS, rtk=10, rlk=20, av=10, gmu=30, damp=1, rk=5, slope=4,
                  flypf=10, outpf=40, rsk=1, leakmeg=2, cff=32, outff=32)
WIDTHS = (*SIZES, "width")
COORDINATES = len(PARAMETERS) + len(WIDTHS)
FEATURES = 2 * COORDINATES + 7 + len(ENDPOINTS)


class EndpointCell(Cell):
    coordinates = COORDINATES

    @property
    def unit(self) -> float:
        return ENDPOINTS[self.kind][2] or self.conditions[0]["vdd_v"]

    @property
    def metrics(self) -> tuple[str, ...]:
        return (ENDPOINTS[self.kind][1],)

    def model_inputs(self, relative: bool) -> np.ndarray:
        return self.x

    def model_targets(self, relative: bool) -> np.ndarray:
        return (self.y / self.unit).astype(np.float32)


class PerformanceCell(EndpointCell):
    """Slot names are category specific. Pad missing and inapplicable labels with NaN."""
    numeric_only = True

    @property
    def metrics(self) -> tuple[str, ...]:
        return TARGETS[self.kind]

    @property
    def unit(self) -> np.ndarray:
        units = np.ones(SLOTS)
        references = {"_db": 40., "_hz": 1e8, "_w": 1e-4, "_lsb": 4., "_v": self.conditions[0]["vdd_v"]}
        for i, metric in enumerate(self.metrics):
            if metric.startswith("gm_"):
                units[i] = 1e-4
            elif metric.endswith("_s"):
                units[i] = 1e-9
            else:
                units[i] = references.get(metric[metric.rfind("_"):], 1.)
        return units


def coordinates(rows: pd.DataFrame, model: dict, point: dict, kind: str) -> np.ndarray:
    """Physical coordinates and presence flags, followed by process, PVT and bench."""
    x = np.zeros((len(rows), FEATURES), dtype=np.float32)
    for i, name in enumerate((*PARAMETERS, *WIDTHS)):
        if name not in rows:
            continue
        value = rows[name].to_numpy()
        if name == "vb":
            x[:, i] = (value - .32) * 6
        elif name in PARAMETERS:
            x[:, i] = np.log(value / PARAMETERS[name])
        else:
            size = value * rows.get("m" + name, 1)
            x[:, i] = np.log(size * (15 if model["size_unit"] == "fin" else 1) / model["length_nm"]) - 1.3
        x[:, COORDINATES + i] = 1
    x[:, 2 * COORDINATES:] = [
        point["vdd_v"] / 2, point["temperature_c"] / 100, model["length_nm"] / 500,
        model["size_unit"] == "fin", *(point["corner"] == c for c in ("TT", "SS", "FF")),
        *(kind == k for k in ENDPOINTS)]
    if not np.isfinite(x).all():
        raise ValueError(f"invalid design coordinates for {kind}")
    return x


def system_owners(root: Path, kind: str) -> pd.DataFrame:
    columns = ["design_id", "group_id", "topology_id", "pdk", "split"]
    with gzip.open(root / f"{kind}_designs.jsonl.gz", "rt") as stream:
        records = ({k: d[k] for k in columns} for d in map(json.loads, stream))
        return pd.DataFrame.from_records(records).set_index("design_id")


def load_endpoints(root: Path, *, multi: bool = False) -> list[EndpointCell]:
    """Validate identities across releases. Keep only source cells or joint targets."""
    if multi:
        info = read(root / RELEASE / "manifest.json")
        if info["holdouts"] != {k: v[0] for k, v in ENDPOINTS.items()} or info["test_pdks"] != list(TEST_PDKS):
            raise ValueError("performance holdout changed")
    phase1, phase5 = Dataset("phase1", root), Dataset("phase5", root)
    first, systems = phase1.catalog, phase5.catalog
    graphs = {**read(first / "graphs.json"), **read(systems / "graphs.json")}
    if (len({signature(g) for g in graphs.values()}) != 60
            or len({g["cluster"] for g in graphs.values()}) != 60
            or any(graphs[t]["class"] != k for k, (t, _, _) in ENDPOINTS.items())):
        raise ValueError("ambiguous topology holdout")
    models = read(first / "models.json")
    points = {p["condition_id"]: p for p in read(first / "conditions.json")}
    points.update(read(systems / "conditions.json"))
    curves = pd.read_csv(first / "device_curves.csv")
    curves["gate"] = curves.groupby(["condition_id", "model", "size"]).abs_vgs_v.rank()
    lut = curves.pivot(index=["condition_id", "model", "size"], columns="gate", values="id_a").sort_index()
    owners = phase1_owners(phase1)
    cells = []
    designs: set[str] = set()
    groups: set[str] = set()
    for kind, (held, metric, _) in ENDPOINTS.items():
        dataset = phase1 if kind in phase1.categories else phase5
        catalog = owners[owners["class"] == kind] if dataset is phase1 else system_owners(systems, kind)
        designs.update(catalog.index)
        groups.update(catalog.group_id)
        if len(designs) != len(groups) or catalog.index.has_duplicates or not catalog.group_id.is_unique:
            raise ValueError(f"duplicate design or geometry in {kind}")
        fields = {"topology", "pdk", "design_id", "split", "condition_id", "temperature_c", metric,
                  *PARAMETERS, *WIDTHS, "minp", "mmir", "mtail"}
        if multi:
            data = performance(dataset, kind, features=(*PARAMETERS, *WIDTHS, "minp", "mmir", "mtail"))
        else:
            data = pd.concat([pd.read_csv(path, usecols=fields.__contains__) for path in dataset.files(kind)])
        for (top, pdk), frame in data.groupby(["topology", "pdk"]):
            if (top == held) != (pdk in TEST_PDKS):
                continue
            graph, model = graphs[top], models[pdk]
            frame = frame.sort_values(["temperature_c", "design_id"])
            ids = frame.design_id.to_numpy()[:4096].copy()
            assignment = catalog.loc[ids]
            splits = assignment.split.to_numpy()
            if (len(set(ids)) != 4096 or graph["class"] != kind
                    or not (assignment.topology_id == graph["topology_id"]).all()
                    or not (assignment.pdk == pdk).all()
                    or not np.array_equal(frame.design_id, np.tile(ids, 3))
                    or not np.array_equal(frame.split, np.tile(splits, 3))):
                raise ValueError(f"misaligned design or partition in {top}/{pdk}")
            inputs, devices, conditions = [], [], []
            for temp, rows in frame.groupby("temperature_c"):
                pts = [points[cid] for cid in rows.condition_id.unique()]
                pt = pts[0]
                if (len(rows) != len(ids) or len({p["device_condition_id"] for p in pts}) != 1
                        or any(p["temperature_c"] != temp or p["pdk"] != pdk
                               or p["revision"] != model["revision"] for p in pts)):
                    raise ValueError(f"misaligned conditions for {top}/{pdk}")
                conditions.append({k: pt[k] for k in ("corner", "temperature_c", "vdd_v", "device_condition_id")})
                inputs.append(coordinates(rows, model, pt, kind))
                devices.append(device_inputs(rows, graph, model, lut.loc[pt["device_condition_id"]]))
            if multi:
                y = np.full((3, len(ids), SLOTS), np.nan)
                y[..., :len(TARGETS[kind])] = frame[list(TARGETS[kind])].to_numpy().reshape(3, len(ids), -1)
            else:
                y = frame[metric].to_numpy().reshape(3, len(ids), 1)
            if not np.isfinite(y).any(-1).all() or len({p["vdd_v"] for p in conditions}) != 1:
                raise ValueError(f"incomplete endpoint or inconsistent supply in {top}/{pdk}")
            cls = PerformanceCell if multi else EndpointCell
            cells.append(cls(kind, top, pdk, model["pool"], ids, splits, conditions,
                                      connectivity(graph, ALL_PORTS), np.stack(inputs), np.stack(devices), y, top == held))
    if len(designs) != 360 * 4096 or len(groups) != len(designs) or len(cells) != 210:
        raise ValueError("incomplete or duplicate collection")
    return cells
