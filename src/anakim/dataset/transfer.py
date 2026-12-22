"""Build PVT-aligned tasks from the Phase 1 dataset."""

from dataclasses import dataclass
from pathlib import Path

import numpy as np
import pandas as pd

from anakim.dataset.phases import Dataset, SOURCES
from anakim.dataset.release import read

RELEASES = SOURCES["phase1"]
# Freeze the historical within-class split independently of how measurements are packaged.
VARIANT_HOLDOUT = frozenset({
    "folded_cascode", "telescopic", "nested_miller", "push_pull", "cascode_reference",
    "ptat_feedback", "nmos_pass", "pmos_input", "interleaved_pwm", "cmos_driver",
})
# One bench-specific output alongside the two common supply measurements.
METRIC = dict(ota="gm_s", opamp="step_gain", bandgap="ref_v", ldo="after_v", buck="avg_v")
BUDGETS = (0, 5, 10, 20, 50, 100)
SIZES = ("inp", "mir", "tail", "drive", "sink", "biasw", "branch", "highw", "loww")
PARAMS = dict(vb=1, ccpf=1, rbk=500, kptat=20, luh=100, cpf=400, gainfb=1)
TYPES = ("nmos", "pmos", "R", "C", "L", "Q", "V", "E", "G")
PINS = ("d", "g", "s", "b", "+", "-", "collector", "base", "emitter", "control")
PORTS = ("vdd", "vss", "out", "ip", "im", "bias", "vref")
# DC flag, reference or target / VDD, load in pF, conductance in mS.
BENCH = dict(ota=(1, .5, 0, 0), opamp=(0, .7, .5, 0), ldo=(0, .7, 5, .015),
             bandgap=(0, 0, 0, .0001), buck=(0, .5, 0, .5))


@dataclass
class Cell:
    kind: str
    topology: str
    pdk: str
    pool: str
    ids: np.ndarray
    splits: np.ndarray
    conditions: list[dict]
    graph: tuple[np.ndarray, ...]
    x: np.ndarray
    devices: np.ndarray
    y: np.ndarray
    new_topology: bool = False

    coordinates = len(PARAMS) + len(SIZES)

    def model_inputs(self, relative: bool) -> np.ndarray:
        return relative_inputs(self.x) if relative else self.x

    def model_targets(self, relative: bool) -> np.ndarray:
        return encode(self.y, self.kind, self.conditions[0]["vdd_v"], relative)

    @property
    def metrics(self) -> tuple[str, ...]:
        return "idd_a", "supply_power_w", METRIC[self.kind]

    def indices(self, split: str) -> np.ndarray:
        return np.flatnonzero(self.splits == split)

    def support(self, seed: int | None = None) -> np.ndarray:
        ids = self.indices("train")
        if seed is not None:
            # The cell's first design hash separates draws without coupling them to cell order.
            ids = np.random.default_rng([seed, int(str(self.ids[0])[:8], 16)]).permutation(ids)
        return ids[:max(BUDGETS)]


def connectivity(graph: dict, port_names: tuple[str, ...] = PORTS) -> tuple[np.ndarray, ...]:
    """Static device type, role-specific device-to-net incidence and external pins."""
    devices = graph["instances"]
    edges = []
    types = np.zeros((len(devices), len(TYPES)), np.float32)
    for i, (name, part) in enumerate(devices.items()):
        types[i, TYPES.index(part.get("model", name.rsplit(".", 1)[-1][0]))] = 1
        edges.extend((i, PINS.index(role), net) for role, net in part["terminals"].items())
        edges.extend((i, PINS.index("control"), net) for net in part.get("control_nets", []))
    nets = sorted({net for _, _, net in edges})
    pins = np.zeros((len(devices), len(PINS), len(nets)), np.float32)
    for i, role, net in edges:
        pins[i, role, nets.index(net)] = 1
    ports = np.zeros((len(nets), len(port_names)), np.float32)
    for name in graph["ports"]:
        ports[nets.index(name), port_names.index(name)] = 1
    return types, pins, ports


def device_inputs(rows: pd.DataFrame, graph: dict, model: dict, curves: pd.DataFrame) -> np.ndarray:
    """Use a single-device curve at the drawn width. Multiplicity is a separate input."""
    result = np.zeros((len(rows), len(graph["instances"]), 8), np.float32)
    for i, part in enumerate(graph["instances"].values()):
        if "model" not in part:
            continue
        width = rows[part["size"]].to_numpy()
        count = part["multiplicity"]
        if isinstance(count, str):
            count = rows[count].to_numpy()
        name = model["models"][part["model"]]
        values = curves.loc[name].loc[width].to_numpy()
        if values.shape != (len(rows), 5) or not np.isfinite(values).all():
            raise ValueError("missing or ambiguous device curve")
        result[:, i, 0] = np.log(width / (1 if model["size_unit"] == "fin" else 100)) / 3
        result[:, i, 1] = np.log(count) / 3
        result[:, i, 2] = 1
        result[:, i, 3:] = np.arcsinh(values * 1e12) / 20
    return result


def features(rows: pd.DataFrame, kind: str, model: dict, point: dict) -> np.ndarray:
    """Fixed unit conversions, no fitted statistics. Explicitly whitelist inputs."""
    vdd = point["vdd_v"]
    fixed = [vdd / 2, point["temperature_c"] / 100, model["length_nm"] / 500,
             float(model["size_unit"] == "fin"), *(point["corner"] == c for c in ("TT", "SS", "FF")),
             *BENCH[kind]]
    columns = [np.broadcast_to(fixed, (len(rows), len(fixed)))]
    for name, scale in PARAMS.items():
        if name in rows:
            columns.extend([rows[name] / scale, np.ones(len(rows))])
        else:
            columns.append(np.zeros((len(rows), 2)))
    for name in SIZES:
        if name in rows:
            size = rows[name] * rows.get("m" + name, 1)
            columns.append(np.log1p(size / model["length_nm"] * (15 if model["size_unit"] == "fin" else 1)))
        else:
            columns.append(np.zeros(len(rows)))
    return np.column_stack(columns).astype(np.float32)


def relative_inputs(x: np.ndarray) -> np.ndarray:
    """Put variable design coordinates first so task augmentation never changes PVT."""
    end = x.shape[-1] - len(SIZES)
    start = end - 2 * len(PARAMS)
    params, present = x[..., start:end:2], x[..., start+1:end:2]
    coords = np.log(np.maximum(params, .001))
    coords[..., 0] = (params[..., 0] - .32) * 6  # Bias is a fraction, including zero.
    # Recover the effective width ratios before taking log differences.
    sizes = np.expm1(x[..., end:])
    log_size = np.where(sizes > 0, np.log(np.maximum(sizes, .001)) - 1.3, 0.)
    return np.concatenate((coords * present, log_size, x[..., :start], present), axis=-1)


def encode(y: np.ndarray, kind: str, vdd: float, relative: bool = False) -> np.ndarray:
    """Dimensionless targets. Preserve negative currents and measured zeros."""
    z = y.copy()
    n = 3 if kind == "ota" else 2
    z[..., :n] = np.arcsinh(y[..., :n] * 1e6) / 3
    if relative:
        # I/V and P/V² are the same quantity. Two scales cover leakage and strong drive.
        z[..., 0] = np.arcsinh(y[..., 0] * 1e6 / vdd) / 3
        z[..., 1] = np.arcsinh(y[..., 1] * 1e5 / vdd**2) / 3
    if METRIC[kind].endswith("_v"):
        z[..., 2] /= vdd
    return z.astype(np.float32)


def decode(z: np.ndarray, kind: str, vdd: float, relative: bool = False) -> np.ndarray:
    y = z.astype(np.float64)
    n = 3 if kind == "ota" else 2
    y[..., :n] = np.sinh(y[..., :n] * 3) * 1e-6
    if relative:
        y[..., 0] = (y[..., 0] + 10 * y[..., 1]) * vdd / 2
        y[..., 1] = y[..., 0] * vdd
    if METRIC[kind].endswith("_v"):
        y[..., 2] *= vdd
    if not np.isfinite(y).all():
        raise ValueError("nonfinite prediction")
    return y


def phase1_owners(dataset: Dataset) -> pd.DataFrame:
    columns = ["class", "design_id", "group_id", "topology_id", "pdk", "split"]
    owners = pd.concat([pd.read_csv(folder / "splits.csv.gz", usecols=columns, index_col="design_id")
                        for folder in dataset.folders])
    if owners.group_id.duplicated().any() or owners.index.has_duplicates or len(owners) != dataset.designs:
        raise ValueError("incomplete or repeated Phase 1 geometry group or design")
    return owners


def load_cells(root: Path) -> list[Cell]:
    dataset = Dataset("phase1", root)
    catalog = dataset.catalog
    models = read(catalog / "models.json")
    graphs = read(catalog / "graphs.json")
    points = {p["condition_id"]: p for p in read(catalog / "conditions.json")}
    curves = pd.read_csv(catalog / "device_curves.csv")
    curves["gate"] = curves.groupby(["condition_id", "model", "size"]).abs_vgs_v.rank()
    lut = curves.pivot(index=["condition_id", "model", "size"], columns="gate", values="id_a").sort_index()
    owners = phase1_owners(dataset)
    cells = []
    for kind, metric in METRIC.items():
        frames = [pd.read_csv(path) for path in dataset.files(kind)]
        for (top, pdk), frame in pd.concat(frames).groupby(["topology", "pdk"]):
            graph, model = graphs[top], models[pdk]
            frame = frame.sort_values(["temperature_c", "design_id"])
            if len(frame) != 3 * 4096 or graph["class"] != kind:
                raise ValueError(f"incorrect coverage for {top}/{pdk}")
            ids = frame.design_id.to_numpy()[:4096]
            assignment = owners.loc[ids]
            splits = assignment.split.to_numpy()
            if (len(set(ids)) != 4096 or not (assignment.topology_id == graph["topology_id"]).all()
                    or not (assignment.pdk == pdk).all()
                    or not np.array_equal(frame.design_id, np.tile(ids, 3))
                    or not np.array_equal(frame.split, np.tile(splits, 3))):
                raise ValueError(f"misaligned designs for {top}/{pdk}")
            inputs, devices, conditions = [], [], []
            for _, rows in frame.groupby("temperature_c"):
                # The pilot OTA and its multiplicity extension share physical stimulus and PVT.
                pts = [points[c] for c in rows.condition_id.unique()]
                pt = pts[0]
                if (len(rows) != len(ids) or len({p["device_condition_id"] for p in pts}) != 1
                        or any(p["circuit_class"] != kind or p["revision"] != model["revision"]
                               or p["pdk"] != pdk for p in pts)):
                    raise ValueError(f"misaligned conditions for {top}/{pdk}")
                conditions.append({k: pt[k] for k in ("corner", "temperature_c", "vdd_v", "device_condition_id")})
                inputs.append(features(rows, kind, model, pt))
                devices.append(device_inputs(rows, graph, model, lut.loc[pt["device_condition_id"]]))
            y = frame[["idd_a", "supply_power_w", metric]].copy()
            y["functional"] = frame.functionality.map({"functional": 1, "nonfunctional": 0})
            if not np.isfinite(y.to_numpy()).all():
                raise ValueError(f"missing required targets for {top}/{pdk}")
            cells.append(Cell(kind, top, pdk, model["pool"], ids.copy(), splits, conditions,
                              connectivity(graph), np.stack(inputs), np.stack(devices),
                              y.to_numpy().reshape(3, len(ids), 4), top in VARIANT_HOLDOUT))
    if len(cells) != 180 or len(owners) != 180 * 4096:
        raise ValueError("incomplete grid")
    return cells
