"""Functional checks for the four transient benches, independent of specification limits."""

import math

from anakim.simulation.sweep import Row


def metrics(kind: str, r: Row, vd: float) -> dict:
    power = -r["i_vdd"] * vd
    span = r["high_v"] - r["low_v"]
    values = dict(r, idd_a=-r["i_vdd"], supply_power_w=power)
    del values["i_vdd"]
    if kind == "opamp":
        gain = (r["after_v"] - r["before_v"]) / (0.1 * vd)
        values.update(step_gain=gain, tracking_error_v=r["after_v"] - 0.70 * vd)
        ok = (abs(r["before_v"] / vd - 0.60) <= 0.05 and abs(gain - 1) <= 0.3
              and abs(values["tracking_error_v"]) <= 0.05 * vd and span <= 0.02 * vd)
    elif kind == "ldo":
        values.update(load_regulation_v=r["before_v"] - r["after_v"],
                      droop_v=r["before_v"] - r["dip_v"])
        ok = (max(abs(r[k] / vd - 0.70) for k in ("before_v", "after_v")) <= 0.05
              and span <= 0.03 * vd)
    elif kind == "bandgap":
        values.update(delta_vbe_v=r["vbe1_v"] - r["vbe8_v"])
        ok = (0.1 < r["ref_v"] < 0.95 * vd and values["delta_vbe_v"] > 0.01 and span <= 0.001)
    elif kind == "buck":
        cycles = [r[f"cy{i}_v"] for i in range(1, 6)]
        out = r["rms_v"]**2 / 2000
        # Window power ratio includes energy released from storage, excludes ideal control power.
        values.update(ripple_v=span, load_power_w=out, power_ratio=out / power if power > 0 else None)
        ok = (power > 0 and max(abs(v / vd - 0.5) for v in cycles) <= 0.075
              and span <= 0.2 * vd and r["sw_hi"] - r["sw_lo"] >= 0.6 * vd)
    else:
        raise ValueError(f"unknown transient bench {kind}")
    return dict(values, functionality="functional" if ok else "nonfunctional", specification="not_run")


def agrees(kind: str, vd: float, a: Row, b: Row) -> bool:
    if metrics(kind, a, vd)["functionality"] != metrics(kind, b, vd)["functionality"]:
        return False
    return a.keys() == b.keys() and all(
        math.isclose(a[k], b[k], rel_tol=1e-3, abs_tol=1e-11 if k == "i_vdd" else 1e-6)
        for k in a
    )
