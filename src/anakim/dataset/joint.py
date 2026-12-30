"""Frozen multi-metric tasks used by all Phase 2 and 3 experiments."""

from dataclasses import dataclass
from hashlib import sha256
from pathlib import Path

import numpy as np

from anakim.dataset.endpoints import ENDPOINTS, TEST_PDKS, PerformanceCell, load_endpoints
from anakim.dataset.files import read
from anakim.dataset.performance import BALANCED, ONCE, SLOTS, TARGETS
from anakim.dataset.phases import PHASES
from anakim.evaluation.performance import balanced_cell
from anakim.pdk.catalog import digest

MANIFESTS = {
    "phase1": "6f5870226ca0d02211e57d32b88d1970ad3ef3df365375feccb276772c1df815",
    "phase5": "1394ae40ce16e76a0be99fb5ca11393aef1b06c232266683b7859c6002622eb1",
}
SPLITS = ("validation", "test")
PILOT_PROCESSES = {"sky130": "real", "gf180mcu": "real", "ihp_sg13g2": "real",
                   "freepdk45": "predictive", "asap7": "predictive", "freepdk3": "predictive"}
PROCESS = {**PILOT_PROCESSES, "icsprout55": "real"}


def unit(metric):
    if metric in ("gm_s", "gm_span_s"):
        return "S"
    if metric.startswith("strain_noise"):
        return "1/sqrt(Hz)"
    if metric in ("gain_1khz", "gain_1mhz", "gain_100mhz", "gain_10ghz", "gain_at_tone"):
        return "V/V"
    if metric == "current_gain":
        return "A/A"
    if metric in ("reflection_magnitude", "transducer_gain"):
        return "1"
    if metric == "tuning_slope_hz_per_v":
        return "Hz/V"
    suffix = metric.split("_")[-1]
    units = dict(db="dB", deg="deg", hz="Hz", w="W", lsb="LSB", s="s", vps="V/s", ohm="ohm",
                 a="A", vrthz="V/sqrt(Hz)", vrms="V RMS", pct="%", c="ppm/degC", spv="s/V", v="V",
                 gain="V/V", regulation="V/V", ratio="V/V", efficiency="1")
    return units[suffix]


@dataclass
class Task:
    report: str
    tier: str
    cell: PerformanceCell


def fingerprint(ids):
    return sha256("\n".join(map(str, ids)).encode()).hexdigest()


def partition(cell, *, training_only=False):
    expected = {"train"} if training_only else {"train", *SPLITS}
    if len(set(cell.ids)) != len(cell.ids) or set(cell.splits) != expected:
        raise ValueError("duplicate design or invalid split")
    return {s: fingerprint(cell.ids[cell.indices(s)]) for s in ("train", *SPLITS)}


def benchmark(root: Path):
    """Verify both whole releases, then pin schema, derivations, units and ordered split IDs."""
    if {p: digest(root / p / "manifest.json") for p in PHASES} != MANIFESTS:
        raise ValueError("the frozen multi-metric manifests have changed")
    cells = load_endpoints(root, multi=True)
    manifests = [read(root / p / "manifest.json") for p in PHASES]
    roster = {t: spec for m in manifests for t, spec in m["scale"]["topologies"].items()}
    original = {t for t, _, _ in ENDPOINTS.values()}
    balanced = {t for t, spec in roster.items() if spec["holdout"]}
    sources = [c for c in cells if not c.new_topology]
    tasks = []
    for c in cells:
        if c.metrics != TARGETS[c.kind] or np.isinf(c.y).any():
            raise ValueError("invalid target schema or value")
        for j, name in enumerate(c.metrics):
            if name in ONCE and np.isfinite(c.y[[0, 2], :, j]).any():
                raise ValueError("design span outside nominal task")
        if not c.new_topology:
            continue
        if c.topology in original:
            tasks.append(Task("original", "all", c))
        if c.topology in balanced:
            small = balanced_cell(c, dict(train=132, validation=4, test=8))
            tasks.append(Task("balanced", roster[c.topology]["scale"], small))
    if ({(c.topology, c.pdk) for c in sources} !=
            {(t, p) for t in roster.keys() - balanced - original for p in PILOT_PROCESSES.keys() - set(TEST_PDKS)}
            or len(sources) != 96 or any(len(c.indices("train")) != 132 for c in sources)):
        raise ValueError("invalid joint source cells")
    for report, names, n in [("original", original, 9408), ("balanced", balanced, 128)]:
        subset = [t.cell for t in tasks if t.report == report]
        if ({(c.topology, c.pdk) for c in subset} != {(t, p) for t in names for p in TEST_PDKS}
                or [sum(len(c.indices(s)) for c in subset) for s in SPLITS] != [n // 2, n]):
            raise ValueError(f"invalid {report} holdout")
    package = Path(__file__).resolve().parents[1]
    files = ("dataset/performance.py", "dataset/endpoints.py", "dataset/transfer.py",
             "performance/arrays.py", "performance/metrics.py", "performance/interfaces.py")
    schema = dict(manifests=MANIFESTS, derivations={p: digest(package / p) for p in files},
                  categories=list(BALANCED), slots=SLOTS, nominal_only=list(ONCE),
                  mask="finite, including zero and nonfunctional", test_pdks=list(TEST_PDKS),
                  targets={k: [[name, unit(name)] for name in TARGETS[k]] for k in BALANCED},
                  partitions={f"{t.report}/{t.cell.topology}/{t.cell.pdk}": partition(t.cell)
                              for t in [*tasks, *(Task("source", "", c) for c in sources)]})
    return sources, tasks, schema
