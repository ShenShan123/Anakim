"""Response measurements of the imported circuits. All currents enter the load or meter."""

import numpy as np
import pandas as pd

from anakim.performance import radio

PUMP = "chargepump"
RESPONSE = ("gainstage", "passbank", "biasref", "samplebank", "clockbank", "lcstage", "slicer", "tuning", "currentstage", "currentport")
PROBES = dict.fromkeys(RESPONSE, "v_pre v_early v_post v_bottom v_top v_min v_max i_pre i_post p_avg")
PROBES[PUMP] = "i_up i_down i_off i_both i_after i_sup i_up_mean i_down_mean"
COMMON = ("initial_output_v", "early_output_v", "final_output_v", "minimum_output_v", "maximum_output_v",
          "ripple_v", "output_change_v", "initial_current_a", "final_current_a", "supply_power_w")
METRICS = {
    PUMP: ("source_current_a", "sink_current_a", "mismatch_a", "idle_current_a", "overlap_current_a",
           "recovery_error_a", "mean_source_a", "mean_sink_a", "supply_power_w"),
    "currentstage": (*COMMON, "output_current_a", "current_change_a"),
    "currentport": (*COMMON, "output_current_a", "current_gain", "transimpedance_ohm"),
    "gainstage": (*COMMON, "step_gain"),
    "passbank": (*COMMON, "load_regulation_v", "droop_v"),
    "biasref": (*COMMON, "line_regulation"),
    "samplebank": (*COMMON, "step_gain", "hold_error_v"),
    "clockbank": (*COMMON, "clock_feedthrough_v"),
    "slicer": (*COMMON, "decision_margin_v"),
    "tuning": (*COMMON, "peak_to_peak_v"),
    "lcstage": (*COMMON, "control_gain"),
}

METRICS.update(radio.METRICS)
PROBES.update(radio.PROBES)


def response(kind, raw, vd):
    """Use only the applied stimulus and measured quantities, never source labels."""
    if kind in radio.METRICS:
        return radio.response(kind, raw, vd)
    if not np.isfinite(raw[PROBES[kind].split()].to_numpy()).all():
        raise ValueError(f"incomplete {kind} probe")
    if kind == PUMP:
        frame = pd.DataFrame(dict(source_current_a=raw.i_up, sink_current_a=-raw.i_down,
                                  mismatch_a=raw.i_up + raw.i_down, idle_current_a=raw.i_off,
                                  overlap_current_a=raw.i_both, recovery_error_a=raw.i_after - raw.i_off,
                                  mean_source_a=raw.i_up_mean, mean_sink_a=-raw.i_down_mean,
                                  supply_power_w=-vd * raw.i_sup))
        ok = (raw.i_up > 1e-9) & (raw.i_down < -1e-9)
    else:
        # Late averages and extrema are inside the broader post-stimulus window.
        if not (raw.v_early.between(raw.v_bottom, raw.v_top)
                & raw.v_post.between(raw.v_min, raw.v_max)
                & raw.v_min.ge(raw.v_bottom) & raw.v_max.le(raw.v_top)).all():
            raise ValueError(f"inconsistent {kind} transient windows")
        delta = raw.v_post - raw.v_pre
        frame = pd.DataFrame(dict(initial_output_v=raw.v_pre, early_output_v=raw.v_early,
                                  final_output_v=raw.v_post, minimum_output_v=raw.v_bottom,
                                  maximum_output_v=raw.v_top, ripple_v=raw.v_max - raw.v_min,
                                  output_change_v=delta, initial_current_a=-raw.i_pre,
                                  final_current_a=-raw.i_post, supply_power_w=raw.p_avg))
        ok = (raw.v_post > .01 * vd) & (raw.v_post < .99 * vd) & (frame.ripple_v <= .05 * vd)
        if kind == "currentport":
            frame["output_current_a"] = raw.v_post / 10000
            frame["transimpedance_ohm"] = delta / 4e-6
            frame["current_gain"] = frame.transimpedance_ohm / 10000
            ok &= frame.current_gain.abs() >= .01
        elif kind == "currentstage":
            frame["output_current_a"] = raw.v_post / 10000
            frame["current_change_a"] = delta / 10000
            ok &= frame.current_change_a.abs() > 1e-9
        elif kind == "gainstage":
            frame["step_gain"] = delta / (.1 * vd)
            ok &= frame.step_gain.abs() >= .1
        elif kind == "samplebank":
            frame["step_gain"] = delta / (.5 * vd)
            frame["hold_error_v"] = raw.v_post - .75 * vd
            ok &= (frame.hold_error_v.abs() <= .1 * vd) & ((raw.v_pre - .25 * vd).abs() <= .1 * vd)
        elif kind == "clockbank":
            frame["clock_feedthrough_v"] = (raw.v_top - raw.v_pre).abs().combine(
                (raw.v_bottom - raw.v_pre).abs(), np.maximum)
            ok &= frame.clock_feedthrough_v <= .1 * vd
        elif kind == "passbank":
            frame["load_regulation_v"] = -delta
            frame["droop_v"] = raw.v_pre - raw.v_bottom
            ok &= delta.abs() <= .05 * vd
        elif kind == "biasref":
            frame["line_regulation"] = delta / (.05 * vd)
            ok &= frame.line_regulation.abs() <= .5
        elif kind == "slicer":
            frame["decision_margin_v"] = np.minimum(.5 * vd - raw.v_pre, raw.v_post - .5 * vd)
            ok = frame.decision_margin_v.abs().gt(.1 * vd) & (delta.abs() > .5 * vd)
        elif kind == "tuning":
            frame["peak_to_peak_v"] = raw.v_top - raw.v_bottom
            ok = frame.ripple_v > .2 * vd
        elif kind == "lcstage":
            frame["control_gain"] = delta / (.5 * vd)
            ok &= frame.control_gain.abs() >= .01
    return frame.assign(functionality=np.where(ok, "functional", "nonfunctional"))


def check_response(kind, rows):
    expected = response(kind, rows, rows.vdd_v)
    if (not expected.functionality.equals(rows.functionality)
            or not np.array_equal(rows[list(METRICS[kind])], expected[list(METRICS[kind])], equal_nan=True)):
        raise ValueError(f"wrong benchmark response for {kind}")
