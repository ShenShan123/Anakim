"""Loaded amplifier, frequency-conversion and oscillator measurements in SI units."""

import numpy as np
import pandas as pd

AMPLIFIERS = ("voltageamp", "lna", "pa", "rfstage")
CONVERTERS = ("mixer", "receiver")
OSCILLATORS = ("vco", "transmitter")
AC = "ac_low ac_mid ac_hi ac_pk ac_phase noiseout"
TONES = "i_sup v_avg v_pk v_lo v_rms q_as q_ac q_bs q_bc q_ims q_imc"
TANK = " ".join(f"{field}_{end}" for end in ("lo", "hi") for field in ("i", "max", "min", "rms", "early"))
CYCLES = "cycles_lo_s cycles_hi_s"
PROBES = {
    **{k: f"{TONES} {AC} " + ("half_power" if k == "voltageamp" else "ac_ref") for k in AMPLIFIERS},
    **dict.fromkeys(CONVERTERS, TONES + " q_los q_loc q_rfs q_rfc"),
    "vco": f"{TANK} {CYCLES}",
    "transmitter": f"{TANK} {CYCLES} tank_lo tank_hi",
}
DRIVEN = ("supply_current_a", "supply_power_w", "output_mean_v", "output_rms_v", "peak_to_peak_v",
          "tone1_v", "tone2_v", "im3_v", "tone1_power_w", "tone2_power_w", "im3_power_w")
LINEAR = ("gain_1khz", "gain_at_tone", "gain_10ghz", "peak_gain", "phase_at_tone_deg", "output_noise_vrthz")
FREE = tuple(f"{field}_{end}_{unit}" for end in ("lo", "hi") for field, unit in (
    ("supply_current", "a"), ("supply_power", "w"), ("output_rms", "v"), ("peak_to_peak", "v"),
    ("tank_early", "v"), ("frequency", "hz"))) + ("tuning_slope_hz_per_v",)
METRICS = {
    "voltageamp": (*DRIVEN, "tone_gain", *LINEAR, "bw_hz"),
    **dict.fromkeys(("lna", "pa", "rfstage"), (*DRIVEN, "tone_gain", *LINEAR, "reflection_magnitude", "transducer_gain")),
    **dict.fromkeys(CONVERTERS, (*DRIVEN, "conversion_gain", "lo_feedthrough_v", "rf_feedthrough_v")),
    "vco": FREE,
    "transmitter": (*FREE, "tank_lo_v", "tank_hi_v", "load_power_lo_w", "load_power_hi_w"),
}
MASKS = {"voltageamp": {"bw_hz": "no_half_power_fall"},
         **dict.fromkeys(OSCILLATORS, dict.fromkeys(
             ("frequency_lo_hz", "frequency_hi_hz", "tuning_slope_hz_per_v"), "insufficient_oscillation"))}


def tone(raw, name):
    """A coherent sine/cosine average is half the corresponding peak amplitude."""
    return 2 * np.hypot(raw[f"q_{name}s"], raw[f"q_{name}c"])


def functioning(kind, raw, vd):
    """Test the driven response or sustained oscillation independently of AC and noise."""
    if kind not in OSCILLATORS:
        # Require both wanted tones, resolved above 1% of their open-circuit drives.
        return np.minimum(tone(raw, "a"), tone(raw, "b")) >= (5e-4 if kind == "pa" else 1e-4)
    ok = pd.Series(True, index=raw.index)
    for end in ("lo", "hi"):
        tank = raw[f"tank_{end}"] if kind == "transmitter" else raw[f"rms_{end}"]
        ok &= (tank >= .01 * vd) & (tank >= .8 * raw[f"early_{end}"]) & raw[f"cycles_{end}_s"].gt(0)
        if kind == "transmitter":
            ok &= raw[f"rms_{end}"] >= 1e-4
    return ok


def driven(kind, raw, vd):
    """The transient tones alone provide no AC gain or noise measurement."""
    out = pd.DataFrame(index=raw.index)
    load = raw.rk * 1000 if kind == "voltageamp" else 10000 if kind in CONVERTERS else 50
    drive = .05 if kind == "pa" else .01
    out["supply_current_a"] = -raw.i_sup
    out["supply_power_w"] = -vd * raw.i_sup
    out["output_mean_v"] = raw.v_avg
    out["output_rms_v"] = raw.v_rms
    out["peak_to_peak_v"] = raw.v_pk - raw.v_lo
    for target, probe in zip(("tone1", "tone2", "im3"), ("a", "b", "im")):
        amplitude = tone(raw, probe)
        out[target + "_v"] = amplitude
        out[target + "_power_w"] = amplitude**2 / (2 * load)
    if kind in CONVERTERS:
        out["conversion_gain"] = out.tone1_v / drive
        out["lo_feedthrough_v"] = tone(raw, "lo")
        out["rf_feedthrough_v"] = tone(raw, "rf")
    else:
        out["tone_gain"] = out.tone1_v / drive
    return out


def response(kind, raw, vd):
    required = set(PROBES[kind].split()) - {"half_power", *CYCLES.split()}
    if not np.isfinite(raw[list(required)]).all().all():
        raise ValueError(f"incomplete {kind} measurements")
    out = pd.DataFrame(index=raw.index)
    if kind in OSCILLATORS:
        for end in ("lo", "hi"):
            rms = raw[f"rms_{end}"]
            current = -raw[f"i_{end}"]
            elapsed = raw[f"cycles_{end}_s"]
            if not elapsed.dropna().between(0, 40e-9, inclusive="right").all():
                raise ValueError("invalid oscillator timing window")
            tank = raw[f"tank_{end}"] if kind == "transmitter" else rms
            out[f"supply_current_{end}_a"] = current
            out[f"supply_power_{end}_w"] = vd * current
            out[f"output_rms_{end}_v"] = rms
            out[f"peak_to_peak_{end}_v"] = raw[f"max_{end}"] - raw[f"min_{end}"]
            out[f"tank_early_{end}_v"] = raw[f"early_{end}"]
            out[f"frequency_{end}_hz"] = 10 / elapsed.where(tank >= .01 * vd)
            if kind == "transmitter":
                out[f"tank_{end}_v"] = tank
                out[f"load_power_{end}_w"] = rms**2 / 50
        out["tuning_slope_hz_per_v"] = (out.frequency_hi_hz - out.frequency_lo_hz) / (.5 * vd)
    else:
        out = driven(kind, raw, vd)
        if kind in AMPLIFIERS:
            out[list(LINEAR)] = raw[AC.split()]
            if kind == "voltageamp":
                out["bw_hz"] = raw.half_power
            else:
                out["reflection_magnitude"] = raw.ac_ref
                # Matched 50 ohm reference. Available input power is V_open,peak²/(8R).
                out["transducer_gain"] = 4 * raw.ac_mid**2
    return out.assign(functionality=np.where(functioning(kind, raw, vd), "functional", "nonfunctional"))
