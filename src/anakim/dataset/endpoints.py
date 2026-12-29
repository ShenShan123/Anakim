"""Joint holdout loader for historical endpoints and multi-metric performance."""

from dataclasses import dataclass
from pathlib import Path

import numpy as np
import pandas as pd

from anakim.dataset.archive import SOURCES
from anakim.dataset.files import original_models
from anakim.dataset.performance import BALANCED, TARGETS, SLOTS, performance, schema_targets
from anakim.dataset.phases import IDENTITY, PHASES, Dataset
from anakim.dataset.quality import distinct_wiring
from anakim.dataset.transfer import (PARAMS, PORTS, SIZES, Cell, connectivity,
                                     device_inputs, device_table)

# The single-endpoint study recorded the exports behind the two datasets.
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


# Fixed regression units. Voltages use the applied supply and unlisted suffixes stay as measured.
UNITS = {"_db": 40., "_deg": 90., "_hz": 1e8, "_w": 1e-4, "_lsb": 4., "_s": 1e-9, "_vps": 1e7, "_ohm": 1e4,
         "_a": 1e-5, "_vrthz": 1e-6, "_vrms": 1e-4, "_pct": 10., "_c": 1e3, "_spv": 1e-9}
MICROSECOND = ("opamp", "bandgap", "ldo", "buck", "converter", "filter")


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


@dataclass
class PerformanceCell(EndpointCell):
    """Slot names are category specific. Pad missing and inapplicable labels with NaN."""
    numeric_only = True
    target_names: tuple[str, ...] = ()

    @property
    def metrics(self) -> tuple[str, ...]:
        return self.target_names or TARGETS[self.kind]

    @property
    def unit(self) -> np.ndarray:
        units = np.ones(SLOTS)
        vd = self.conditions[0]["vdd_v"]
        for i, metric in enumerate(self.metrics):
            suffix = metric[metric.rfind("_"):]
            if metric.startswith("strain_noise"):
                units[i] = 1e-6
            elif metric == "tuning_slope_hz_per_v":
                units[i] = 1e8
            elif suffix == "_v":
                units[i] = vd
            elif metric.startswith("gm_"):
                units[i] = 1e-4
            elif suffix == "_s" and self.kind in MICROSECOND:
                units[i] = 1e-6
            else:
                units[i] = UNITS.get(suffix, 1.)
        return units


def coordinates(rows: pd.DataFrame, model: dict, point: dict, kind: str, *, multi=False, balanced=False) -> np.ndarray:
    """Physical coordinates and presence flags, followed by process, PVT and bench."""
    classes = TARGETS if multi or kind not in ENDPOINTS else ENDPOINTS
    if balanced:
        if kind not in BALANCED:
            raise ValueError(f"{kind} outside the frozen benchmark")
        classes = BALANCED
    x = np.zeros((len(rows), 2 * COORDINATES + 7 + len(classes)), dtype=np.float32)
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
        *(kind == k for k in classes)]
    if not np.isfinite(x).all():
        raise ValueError(f"invalid design coordinates for {kind}")
    return x


def load_endpoints(root: Path, *, multi: bool = False) -> list[EndpointCell]:
    """Load both datasets. Keep only source cells and joint targets."""
    datasets = [Dataset(phase, root) for phase in PHASES]
    owner = {kind: ds for ds in datasets for kind in ds.categories}
    held = {k: v[0] for k, v in ENDPOINTS.items()}
    if (not set(BALANCED) <= owner.keys() <= TARGETS.keys() or any(ds.manifest["test_pdks"] != list(TEST_PDKS)
            or ds.manifest["holdouts"] != {k: held[k] for k in ds.categories if k in held} for ds in datasets)):
        raise ValueError("performance holdout changed")
    graphs = {name: g for ds in datasets for name, g in ds.load("graphs").items()}
    if (not distinct_wiring(graphs.values()) or len(graphs) != sum(len(v) for ds in datasets
                                                            for v in ds.manifest["topologies"].values())
            or any(graphs[t]["class"] != k for k, t in held.items())):
        raise ValueError("ambiguous topology holdout")
    # Preserve the historical single-endpoint study. The multi-metric fit uses the balanced roster.
    sources = {t for t, g in graphs.items() if g["class"] in ENDPOINTS and t not in held.values()}
    for ds in datasets:
        sources.difference_update(ds.imported)
        sources.difference_update(ds.manifest.get("extension", {}).get("new_topologies", []))
    targets = set(held.values())
    if multi:
        roster = {name: info for ds in datasets for name, info in ds.roster.items()}
        sources = {t for t, spec in roster.items() if not spec["holdout"]}
        targets.update(roster.keys() - sources)
    if {graphs[t]["cluster"] for t in sources} & {graphs[t]["cluster"] for t in targets}:
        raise ValueError("related circuits cross the joint holdout")
    models, lut = datasets[0].load("models"), device_table(datasets[0])
    models = original_models(datasets[0].manifest, models)
    if any(ds.manifest["sha256"][f] != datasets[0].manifest["sha256"][f]
           for ds in datasets for f in ("models.json", "device_curves.csv")):
        raise ValueError("the datasets disagree on device models")
    points = {cid: p for ds in datasets for cid, p in ds.load("conditions").items()}
    circuits = {}
    cells = []
    for kind in BALANCED if multi else ENDPOINTS:
        dataset = owner[kind]
        if multi:
            names = dataset.targets(kind)
            if names != schema_targets(kind, array_ports="array_ports" in dataset.manifest):
                raise ValueError(f"performance schema mismatch for {kind}")
            fields = [*IDENTITY, *dataset.variables(kind), *names]
            # The full historical targets are also scored, including the two simple scale targets.
            chunks = []
            if any(spec["category"] == kind for spec in dataset.roster.values()):
                chosen = dataset.balanced(kind, fields)
                chunks.append(chosen[~chosen.topology.isin(held.values())])
            if kind in held:
                complete = performance(dataset, kind, features=True)
                chunks.append(complete[complete.topology.eq(held[kind])])
            data = pd.concat(chunks, ignore_index=True)
        else:
            metric = ENDPOINTS[kind][1]
            data = dataset.table(kind, [*IDENTITY, *dataset.variables(kind), metric])
        for (top, pdk), frame in data.groupby(["topology", "pdk"]):
            if pdk not in models or top not in (targets if pdk in TEST_PDKS else sources):
                continue
            graph, model = graphs[top], models[pdk]
            frame = frame.sort_values(["temperature_c", "design_id"])
            n = (sum(dataset.manifest["scale"]["per_split"].values())
                 if multi and top not in held.values() else 4096)
            ids = frame.design_id.to_numpy()[:n].copy()
            splits = frame.split.to_numpy()[:n]
            if (len(set(ids)) != n or graph["class"] != kind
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
                inputs.append(coordinates(rows, model, pt, kind, multi=multi, balanced=multi))
                devices.append(device_inputs(rows, graph, model, lut.loc[pt["device_condition_id"]]))
            if multi:
                y = np.full((3, len(ids), SLOTS), np.nan)
                y[..., :len(names)] = frame[list(names)].to_numpy().reshape(3, len(ids), -1)
            else:
                y = frame[metric].to_numpy().reshape(3, len(ids), 1)
            if not np.isfinite(y).any(-1).all() or len({p["vdd_v"] for p in conditions}) != 1:
                raise ValueError(f"incomplete endpoint or inconsistent supply in {top}/{pdk}")
            cls = PerformanceCell if multi else EndpointCell
            if top not in circuits:
                circuits[top] = connectivity(graph, ALL_PORTS)
            options = {"target_names": names} if multi else {}
            cells.append(cls(kind, top, pdk, model["pool"], ids, splits, conditions,
                             circuits[top], np.stack(inputs), np.stack(devices), y, top in targets, **options))
    expected = {(t, p) for p in models for t in (targets if p in TEST_PDKS else sources)}
    if {(c.topology, c.pdk) for c in cells} != expected or len(cells) != len(expected):
        raise ValueError("incomplete or duplicate collection")
    return cells
