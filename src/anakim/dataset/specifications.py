"""Evaluate the fixed numerical constraints independently of simulation and functional status."""

from functools import lru_cache
from pathlib import Path

import numpy as np
import pandas as pd

from anakim.dataset.joint import unit
from anakim.dataset.performance import FINAL_TARGETS, ONCE

LIMITS = "configs/performance_limits.csv"
COLUMNS = ["category", "metric", "unit", "pvt", "scale", "value", "minimum", "maximum", "reference_designs"]


def validate_limits(table):
    """Require exactly one unambiguous numerical rule for each final output and no probes."""
    expected = [(kind, name) for kind, names in FINAL_TARGETS.items() for name in names]
    if list(table) != COLUMNS or list(zip(table.category, table.metric)) != expected:
        raise ValueError("performance limits differ from the final metric registry")
    for rule in table.itertuples():
        if (rule.unit != unit(rule.metric) or rule.pvt != ("nominal" if rule.metric in ONCE else "all")
                or rule.scale != ("VDD" if rule.unit == "V" else "physical")
                or rule.value not in ("signed", "magnitude")
                or not rule.reference_designs > 0
                or not np.isfinite([rule.minimum, rule.maximum]).any()
                or np.isinf([rule.minimum, rule.maximum]).any()
                or rule.minimum > rule.maximum
                or rule.value == "magnitude" and (rule.minimum < 0 or rule.maximum < 0)):
            raise ValueError(f"invalid constraint for {rule.category}.{rule.metric}")


@lru_cache(maxsize=1)
def limits():
    table = pd.read_csv(Path(__file__).resolve().parents[3] / LIMITS, float_precision="round_trip")
    validate_limits(table)
    return {kind: tuple(group.itertuples(index=False)) for kind, group in table.groupby("category")}


def check_metric(rule, values, vdd):
    """Apply inclusive limits in physical units or as a fraction of the actual supply."""
    if rule.scale == "VDD":
        values = values / vdd
    if rule.value == "magnitude":
        values = np.abs(values)
    valid = np.isfinite(values)
    if pd.notna(rule.minimum):
        valid &= values >= rule.minimum
    if pd.notna(rule.maximum):
        valid &= values <= rule.maximum
    return valid


def performance_status(kind, rows):
    """Count missing and out-of-range final measurements per observation. Never fill a gap."""
    vdd = rows.vdd_v.to_numpy(dtype=float)
    if not (np.isfinite(vdd) & (vdd > 0)).all():
        raise ValueError(f"invalid supply for {kind} performance audit")
    nominal = rows.temperature_c.eq(25).to_numpy()
    missing = np.zeros(len(rows), dtype=int)
    outside = np.zeros(len(rows), dtype=int)
    for rule in limits()[kind]:
        required = nominal if rule.pvt == "nominal" else True
        values = rows[rule.metric].to_numpy(dtype=float)
        measured = np.isfinite(values)
        if rule.pvt == "nominal" and (measured & ~nominal).any():
            raise ValueError(f"non-nominal design-wide measurement for {kind}.{rule.metric}")
        missing += required & ~measured
        outside += required & measured & ~check_metric(rule, values, vdd)
    return missing, outside
