"""Final per-category labels. No simulator flags or internal probes enter the target tensor."""

import hashlib
from pathlib import Path

import numpy as np
import pandas as pd

from anakim.dataset.phases import Dataset, SOURCES
from anakim.dataset.release import read
from anakim.pdk.catalog import digest

RELEASE = "performance-v1"
POWER = "supply_power_w"
AMP = ("gain_db", "bw_hz", "gbw_hz", "unity_hz", "psrr_1khz_db")
REJECTION = ("psrr_1khz_db", "psrr_1mhz_db")
TIMING = ("tplh_s", "tphl_s")
TRANSFER = ("gain_1mhz", "gain_100mhz")
TARGETS = {
    "ota": ("gm_s", "gm_span_s", "pulse_swing_v", *AMP, POWER),
    "opamp": ("step_gain", "tracking_error_v", "late_span_v", "dc_error_v", *AMP, POWER),
    "bandgap": ("ref_v", "ref_span_v", "late_span_v", "line_regulation", *REJECTION, POWER),
    "ldo": ("load_regulation_v", "droop_v", "late_span_v", "line_regulation", *REJECTION, POWER),
    "buck": ("ripple_v", "avg_v", "cycle_span_v", "load_power_w", POWER),
    "sensor": ("step_gain", "offset_v", "dc_sensitivity_v", *TRANSFER, POWER),
    "differential": ("step_gain", "common_mode_v", "dc_gain", "gain_db", "bw_hz", POWER),
    "filter": ("pass_gain", "stop_gain", "dc_gain", "gain_db", "bw_hz"),
    "adc": ("max_error_lsb", "min_step_lsb", "dc_max_error_lsb", POWER),
    "dac": ("max_error_lsb", "min_step_lsb", "dc_max_error_lsb", "dc_max_dnl_lsb", POWER),
    "converter": ("ratio", "ripple_v", "settling_shift_v", POWER),
    "sampler": ("hold_error_v", "droop_v", "track_error_v", *TRANSFER, POWER),
    "mux": ("max_error_v", "step_gain", "track_error_v", *TRANSFER, POWER),
    "comparator": ("decision_margin_v", "reset_error_v", POWER),
    "delay": (*TIMING, POWER),
}
SLOTS = max(map(len, TARGETS.values()))
IDENTITY = ["topology", "pdk", "design_id", "condition_id", "split", "corner", "temperature_c", "vdd_v"]


def order_hash(rows):
    """Bind compact sidecar rows to the exact order of the hash-pinned observations."""
    h = hashlib.sha256()
    for design, condition in zip(rows.design_id, rows.condition_id, strict=True):
        h.update(bytes.fromhex(design))
        h.update(bytes.fromhex(condition))
    return h.hexdigest()


def final_labels(kind, rows):
    """Use only final outcomes. PVT spreads are defined once at the nominal row."""
    if kind in ("ota", "bandgap"):
        name, target = ("gm_s", "gm_span_s") if kind == "ota" else ("ref_v", "ref_span_v")
        group = rows.groupby("design_id")[name]
        spread = group.transform("max") - group.transform("min")
        rows[target] = spread.where((rows.temperature_c == 25) & (group.transform("count") == 3))
    if "late_span_v" in TARGETS[kind]:
        rows["late_span_v"] = rows.high_v - rows.low_v
    if kind == "buck":
        cycles = rows[[f"cy{i}_v" for i in range(1, 6)]]
        rows["cycle_span_v"] = cycles.max(axis=1, skipna=False) - cycles.min(axis=1, skipna=False)
    if kind == "converter":
        rows["settling_shift_v"] = rows.avg_v - rows.early_v
    if kind == "comparator":
        rows["reset_error_v"] = rows.reset_v.abs()
    if kind in ("ota", "opamp"):
        rows["gbw_hz"] = 10 ** (rows.gain_db / 20) * rows.bw_hz
    labels = rows[list(TARGETS[kind])]
    if np.isinf(labels.to_numpy()).any() or labels.isna().all(axis=1).any():
        raise ValueError(f"invalid performance labels for {kind}")
    return labels


def performance(dataset: Dataset, kind: str, *, features=()):
    """Return IDs, optional design coordinates and physical targets. NaN means masked."""
    root = dataset.catalog.parent / RELEASE
    manifest = read(root / "manifest.json")
    if (manifest["sources"] != SOURCES or manifest["targets"] != {k: list(v) for k, v in TARGETS.items()}
            or manifest["reader"] != digest(Path(__file__))):
        raise ValueError("performance schema or source release mismatch")
    features = tuple(features)
    if features:
        from anakim.dataset.endpoints import PARAMETERS, WIDTHS
        if set(features) - {*PARAMETERS, *WIDTHS, "minp", "mmir", "mtail"}:
            raise ValueError("only sizing parameters may accompany labels")
    rows = pd.concat([pd.read_csv(p, float_precision="round_trip") for p in dataset.files(kind)],
                     ignore_index=True)
    if kind in manifest["supplements"]:
        info = manifest["supplements"][kind]
        path = root / f"{kind}.csv.gz"
        if digest(path) != info["sha256"] or order_hash(rows) != info["order_sha256"]:
            raise ValueError(f"modified or misaligned performance data for {kind}")
        extra = pd.read_csv(path, float_precision="round_trip")
        if len(rows) != len(extra) or list(extra) != info["columns"]:
            raise ValueError(f"incorrect supplemental shape for {kind}")
        rows = rows.join(extra)
    labels = final_labels(kind, rows)
    keep = [*IDENTITY, *(f for f in features if f in rows and f not in IDENTITY)]
    return pd.concat([rows[keep], labels], axis=1)
