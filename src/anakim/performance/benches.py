"""Transient functionality and raw-signal agreement across both collections."""

import math

from anakim.performance import transient
from anakim.simulation.sweep import Row


def metrics(kind: str, r: Row, vd: float) -> dict:
    if kind in ("opamp", "ldo", "bandgap", "buck"):
        return transient.metrics(kind, r, vd)
    values = dict(r)
    if "i_vdd" in r:
        values["supply_power_w"] = -r["i_vdd"] * vd
    if kind in ("sensor", "differential"):
        gain = (r["after_v"]-r["before_v"])/(0.02*vd)
        values["step_gain"] = gain
        if kind == "sensor":
            values["offset_v"] = (r["after_v"] + r["before_v"] - vd)/2
            ok = (r["bridge_v"] > 0 and r["preamp_v"] > 0 and gain >= 1
                  and 0.02*vd < r["before_v"] < r["after_v"] < 0.98*vd)
        else:
            values["common_mode_v"] = (r["pos_v"] + r["neg_v"])/2
            ok = (r["stage_v"] > 0 and r["before_v"] < 0 < r["after_v"] and gain >= 1
                  and 0.02*vd < r["neg_v"] < r["pos_v"] < 0.98*vd)
    elif kind == "filter":
        values["pass_gain"] = r["pass_v"]*math.sqrt(2)/(0.05*vd)
        values["stop_gain"] = r["stop_v"]*math.sqrt(2)/(0.05*vd)
        ok = 0.7 <= values["pass_gain"] <= 1.5 and values["stop_gain"] < 0.25 and r["band_v"] > 0
    elif kind in ("adc", "dac"):
        codes = [8*r[f"d{i}_v"]/vd for i in range(8)]
        values["max_error_lsb"] = max(abs(v-i) for i, v in enumerate(codes))
        values["min_step_lsb"] = min(b-a for a, b in zip(codes, codes[1:]))
        ok = values["max_error_lsb"] < 0.5 and values["min_step_lsb"] > 0 and r["mid_v"] > 0.5*vd
    elif kind == "converter":
        values["ratio"] = r["avg_v"]/vd
        values["ripple_v"] = r["high_v"]-r["low_v"]
        ok = (0.4 <= values["ratio"] <= 0.52 and 0 <= values["ripple_v"] <= 0.1*vd
              and abs(r["early_v"]-r["avg_v"]) <= 0.02*vd and values["supply_power_w"] > 0)
    else:
        raise ValueError(f"unknown bench {kind}")
    return dict(values, functionality="functional" if ok else "nonfunctional", specification="not_run")


def agrees(kind: str, vd: float, a: Row, b: Row) -> bool:
    return (a.keys() == b.keys() and metrics(kind, a, vd)["functionality"] == metrics(kind, b, vd)["functionality"]
            and all(math.isclose(a[k], b[k], rel_tol=1e-3, abs_tol=1e-11 if k == "i_vdd" else 1e-6) for k in a))
