"""Numerical sensitivity checks on support labels, independent of model predictions."""

from itertools import combinations

import numpy as np
import pandas as pd

from anakim.evaluation.paired import errors


def mape_bound(a, b):
    """Lower bound the worse MAPE of one prediction vector against two readings.

    For each λ in [0,1], the maximum dominates the λ-weighted mean.
    Its minimum per row is |a-b| times the smaller weighted inverse
    denominator. The sum is piecewise linear and peaks at a breakpoint.
    A zero has no percentage term, but each reading keeps its own count.
    """
    n, m = np.count_nonzero(a), np.count_nonzero(b)
    if not n or not m:
        return np.nan, np.nan
    both = (a != 0) & (b != 0)
    if not both.any():
        return 0., .5
    u, v = n * np.abs(a[both]), m * np.abs(b[both])
    weights = u / (u + v)
    cost = np.minimum(weights[:, None] / u, (1 - weights[:, None]) / v)
    lower = 100 * (cost * np.abs(a[both] - b[both])).sum(1)
    i = lower.argmax()
    return lower[i], weights[i]


def compare(a, b):
    """Use the first solver as reference. Include measured zeros in physical errors."""
    if (a.shape != b.shape or np.isinf(a).any() or np.isinf(b).any()
            or not np.array_equal(np.isfinite(a), np.isfinite(b))):
        raise ValueError("unmatched solver readings")
    valid = np.isfinite(a)
    a, b = a[valid], b[valid]
    if not len(a):
        raise ValueError("no paired readings")
    scores = errors(a[None, :], b[None, :])
    bound, weight = mape_bound(a, b)
    return dict(measured=len(a), missing=(~valid).sum(), first_nonzero=np.count_nonzero(a),
                second_nonzero=np.count_nonzero(b), sign_flips=(a*b < 0).sum(),
                over_10pct=((a != 0) & (np.abs(a - b) > .1 * np.abs(a))).sum(),
                mape_lower_bound=bound, first_weight=weight,
                **{name: float(scores[name]) for name in ("mae", "mape", "r2")})


def precision_summary(traces):
    """Pool all three PVTs and enumerate only the solver levels used by each bench."""
    rows = []
    for (top, pdk, metric), group in traces.groupby(["topology", "pdk", "metric"]):
        if (len(group) != 300 or group.design_id.nunique() != 100
                or group.duplicated(["design_id", "temperature_c"]).any()):
            raise ValueError("incomplete support panel")
        levels = ["base", "tight", "fine"] if metric == "psrr_1khz_db" else ["base", "limited", "tight", "fine", "half"]
        values = {"release": group.release.to_numpy()}
        for level in levels:
            forward = group[level + "_batch"]
            single = group.row_id.eq(1)
            if (not forward.equals(group[level + "_reverse"]) or single.sum() != 3
                    or not forward[single].equals(group.loc[single, level + "_single"])):
                raise ValueError("order-dependent measurement")
            values[level] = forward.to_numpy()
        for first, second in combinations(values, 2):
            rows.append(dict(topology=top, pdk=pdk, metric=metric, first=first, second=second,
                             **compare(values[first], values[second])))
    return pd.DataFrame(rows)


def waveform_figure(traces):
    """Plot actual logged voltages at the two most sensitive support examples."""
    from anakim.evaluation.figures import MUTED, Line2D, plt, style
    levels = (("base", "Default", "#984d66"), ("limited", "1 ns limit", "#286aa0"),
              ("half", "Level 6, 0.25 ns limit", "#007971"))
    fig, (left, right) = plt.subplots(1, 2, figsize=(13, 5.4))
    fig.subplots_adjust(left=.077, right=.978, bottom=.17, top=.65, wspace=.24)
    fig.text(.034,.905,"One circuit input, different numerical answers", weight="bold", fontsize=18)
    fig.text(.035,.844,"ASAP7   /   −40 °C   /   FF   /   HSPICE N-2017.12-SP2   /   Support designs only",
             color=MUTED, fontsize=11)
    handles = []
    for level, label, color in levels:
        data = traces[traces.level.eq(level)]
        shunt = data[(data.topology == "shunt_trim") & (data.time_s >= 800e-9)]
        amp = data[(data.topology == "nested_miller") & (data.time_s >= 500e-9)]
        if len(amp) != 51 or len(shunt) != 41:
            raise ValueError("incomplete support waveform")
        left.plot(shunt.time_s * 1e9, shunt.output_v.abs(), color=color, lw=1.9)
        right.plot(amp.time_s * 1e9, amp.output_v, color=color, lw=1.8)
        handles.append(Line2D([], [], color=color, label=label, lw=2))
    for ax in (left, right):
        ax.set_xlabel("Time (ns)", labelpad=8)
        style(ax)
    left.set_yscale("log")
    left.set_title("Bandgap 86   /   Absolute output (V)", loc="left", weight="bold", fontsize=12, pad=10)
    right.set_title("Op-amp 40   /   Output (V)", loc="left", weight="bold", fontsize=12, pad=10)
    right.axhline(.49, lw=1.2, ls=":", color=MUTED)
    fig.legend(handles=handles, loc="center left", bbox_to_anchor=(.027, .772), ncol=3, frameon=False)
    return fig
