"""Retune on the measured sizing grid while keeping each design and its labels intact."""

import numpy as np
import pandas as pd

from anakim.dataset.performance import ONCE, TARGETS


def _choices(frame, metrics, variables):
    """One control vector per design, tested on all three matching PVTs."""
    ordered = frame.sort_values(["design_id", "temperature_c"])
    n = ordered.design_id.nunique()
    if len(ordered) != 3 * n or not ordered.groupby("design_id").size().eq(3).all():
        raise ValueError("retuning needs three observations per design")
    conditions = ordered[["corner", "temperature_c", "vdd_v"]].to_numpy().reshape(n, 3, 3)
    if not (conditions == conditions[0]).all() or len(set(conditions[0, :, 1])) != 3:
        raise ValueError("retuning needs identical operating conditions")
    x = ordered[list(variables)].to_numpy(float).reshape(n, 3, -1)
    if not np.isfinite(x).all() or not (x == x[:, :1]).all():
        raise ValueError("inconsistent design variables across PVTs")
    # Normalize distances using the training cell only. Equal distances break by design ID.
    x = x[:, 0]
    span = np.ptp(x, axis=0)
    x = (x - x.min(axis=0)) / np.where(span > 0, span, 1.)
    missing = ordered[list(metrics)].isna()
    for name in set(metrics) & set(ONCE):
        missing[name] &= ordered.temperature_c.eq(25)
    absent = missing.to_numpy().reshape(n, -1)
    failures = ordered.functionality.ne("functional").to_numpy().reshape(n, 3)
    gaps = absent.sum(axis=1)
    failed = failures.sum(axis=1)
    # A retune must retain every original measurement and every functional PVT.
    # Group identical masks to search the sampled grid once per distinct constraint.
    masks = np.packbits(np.column_stack((absent, failures)), axis=1)
    ids = ordered.design_id.to_numpy()[::3]
    result = pd.DataFrame(index=ids, columns=["retune_design_id", "retune_outcome"], dtype=object)
    result.loc[gaps > 0, "retune_outcome"] = "no_improvement"
    for mask in np.unique(masks[gaps > 0], axis=0):
        src = np.flatnonzero((masks == mask).all(axis=1))
        valid = np.flatnonzero(((masks & mask) == masks).all(axis=1) & (gaps < gaps[src[0]]))
        if not len(valid):
            continue
        # Maximize coverage, then functional conditions, then minimize the sizing change.
        valid = valid[gaps[valid] == gaps[valid].min()]
        valid = valid[failed[valid] == failed[valid].min()]
        for offset in range(0, len(src), 64):
            ix = src[offset:offset + 64]
            distance = ((x[ix, None] - x[valid]) ** 2).sum(axis=2)
            target = valid[distance.argmin(axis=1)]
            if (distance.min(axis=1) == 0).any():
                raise ValueError("duplicate parameter vector in retuning grid")
            result.loc[ids[ix], "retune_design_id"] = ids[target]
            result.loc[ids[ix], "retune_outcome"] = np.where(gaps[target] == 0, "complete", "partial")
    return result


def retune(kind, rows, variables):
    """Return audit links only. No evaluation design supplies a candidate or a tuning objective."""
    train = rows.loc[rows.split.eq("train")]
    parts = [_choices(cell, TARGETS[kind], variables) for _, cell in train.groupby(["topology", "pdk"])]
    choices = pd.concat(parts, verify_integrity=True)
    result = rows[["design_id"]].join(choices, on="design_id")
    if result.loc[~rows.split.eq("train"), "retune_outcome"].notna().any():
        raise ValueError("retune crosses a split")
    return result.drop(columns="design_id")
