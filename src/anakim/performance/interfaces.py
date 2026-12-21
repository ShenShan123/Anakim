"""Interface benches added after the hash-pinned Phase 5 v1 and v2 metrics."""

import math

from anakim.performance import benches
from anakim.simulation.sweep import Row


def metrics(kind: str, r: Row, vd: float) -> dict:
    values = dict(r)
    if kind == "sampler":
        values["acquisition_error_v"] = r["track_v"] - 0.75*vd
        values["droop_v"] = r["initial_v"] - r["high_v"]
        values["hold_error_v"] = max(abs(r["low_v"] - 0.25*vd), abs(r["high_v"] - 0.75*vd))
        ok = (values["hold_error_v"] <= 0.05*vd and abs(values["acquisition_error_v"]) <= 0.05*vd
              and abs(values["droop_v"]) <= 0.02*vd)
    elif kind == "mux":
        values["step_gain"] = (r["high_v"] - r["low_v"])/(0.6*vd)
        values["max_error_v"] = max(abs(r["before_v"] - 0.2*vd), abs(r["high_v"] - 0.8*vd),
                                    abs(r["low_v"] - 0.2*vd))
        ok = values["max_error_v"] <= 0.08*vd and r["branch_v"] > 0.5*vd
    elif kind == "comparator":
        values["decision_margin_v"] = min(-r["negative_v"], r["positive_v"])
        ok = values["decision_margin_v"] >= 0.2*vd and abs(r["reset_v"]) <= 0.05*vd
    elif kind == "delay":
        # Equivalent missing pulse area over each 10 ns window, including the input edge.
        values["rise_deficit_s"] = 1e-8*(1 - r["rise_mean_v"]/vd)
        values["fall_excess_s"] = 1e-8*r["fall_mean_v"]/vd
        ok = r["high_v"] >= 0.9*vd and r["low_v"] <= 0.1*vd and r["internal_v"] <= 0.1*vd
    else:
        return benches.metrics(kind, r, vd)
    return dict(values, supply_power_w=-r["i_vdd"]*vd,
                functionality="functional" if ok else "nonfunctional", specification="not_run")


def agrees(kind: str, vd: float, a: Row, b: Row) -> bool:
    if kind not in ("sampler", "mux", "comparator", "delay"):
        return benches.agrees(kind, vd, a, b)
    return (a.keys() == b.keys() and metrics(kind, a, vd)["functionality"] == metrics(kind, b, vd)["functionality"]
            and all(math.isclose(a[k], b[k], rel_tol=1e-3, abs_tol=1e-11 if k == "i_vdd" else 1e-6) for k in a))
