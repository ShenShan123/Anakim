"""DC operating points, loaded output impedance and noise targets for arrays and analog systems."""

import numpy as np
import pandas as pd

# Span of the input sweep as a fraction of the nominal rail.
ORIGINAL = {"linearizer": 0.2, "shunt": 0.6, "flash": 0.5, "rdac": 0.5}
PROBES = ("vminput", "vcenter", "vpinput", "i_minus", "i_center", "i_plus")
METRICS = (
    "dc_gain",
    "output_low_input_v",
    "output_mid_input_v",
    "output_high_input_v",
    "midpoint_error_v",
    "supply_power_w",
    "peak_power_w",
)
LOADED = (*METRICS, "minimum_step_v", "max_line_error_v", "loaded_output_v", "load_droop_v", "loaded_power_w")
SYSTEMS = {
    "powergate": (*LOADED, "rail_drop_v", "load_power_w"),
    "gainbank": (*LOADED, "signal_gain"),
    "currentdac": (*LOADED, "midscale_current_a", "current_span_a"),
    "sensorhub": (*LOADED, "readout_error_v"),
}
SPAN = {**ORIGINAL, **dict.fromkeys(SYSTEMS, 0.5)}
PORT = {
    "z1k": "loaded_zout_1khz_ohm",
    "z1meg": "loaded_zout_1mhz_ohm",
    "noise1k": "output_noise_1khz_vrthz",
    "noise1meg": "output_noise_1mhz_vrthz",
}
END_POWER = {"i_minus": "power_low_input_w", "i_plus": "power_high_input_w"}
INNER_POWER = {"i_q1": "power_quarter_span_w", "i_q3": "power_three_quarter_span_w"}
INNER_OUTPUT = {"vq1": "output_quarter_span_v", "vq3": "output_three_quarter_span_v"}


def sweep_power(kind, raw, vd):
    """Signed VDD power at each normal-load control setting other than the stored midpoint."""
    names = END_POWER | (INNER_POWER if kind in SYSTEMS else {})
    return -raw[list(names)].rename(columns=names).mul(vd, axis=0)


def dc_points(kind, raw, vd):
    """Return the DC power and output points absent from the original target table."""
    points = sweep_power(kind, raw, vd)
    if kind in SYSTEMS:
        points = points.join(raw[list(INNER_OUTPUT)].rename(columns=INNER_OUTPUT))
    if kind == "gainbank":
        points["output_low_signal_v"] = raw.vsignal
    return points


def array_targets(kind):
    extra = list(END_POWER.values())
    if kind in SYSTEMS:
        extra.extend(INNER_POWER.values())
    extra.extend(PORT.values())
    if kind in SYSTEMS:
        extra.extend(INNER_OUTPUT.values())
    if kind == "gainbank":
        extra.append("output_low_signal_v")
    return (*SYSTEMS.get(kind, METRICS), *extra)


def probe_names(kind):
    if kind not in SYSTEMS:
        return PROBES
    shared = (*PROBES, "vq1", "vq3", "i_q1", "i_q3", "vload", "i_load")
    return (*shared, "vsignal") if kind == "gainbank" else shared


def transfer(kind, raw, vd):
    """Compare the central output with endpoint interpolation. Power is drawn from Vsup only."""
    lo, mid, hi = raw.vminput, raw.vcenter, raw.vpinput
    currents = ["i_minus", "i_center", "i_plus"]
    if kind in SYSTEMS:
        currents += ["i_q1", "i_q3"]
    power = -raw[currents].mul(vd, axis=0)
    direction = -1 if kind == "shunt" else 1
    valid = np.isfinite(lo) & np.isfinite(mid) & np.isfinite(hi)
    monotone = ((mid - lo) * direction >= 0) & ((hi - mid) * direction >= 0)
    swing = (hi - lo) * direction >= 0.01 * vd
    result = pd.DataFrame(
        dict(
            dc_gain=(hi - lo) / (SPAN[kind] * vd),
            output_low_input_v=lo,
            output_mid_input_v=mid,
            output_high_input_v=hi,
            midpoint_error_v=mid - (hi + lo) / 2,
            supply_power_w=power.i_center,
            peak_power_w=power.max(axis=1, skipna=False),
        )
    )
    if kind in SYSTEMS:
        voltages = raw[["vminput", "vq1", "vcenter", "vq3", "vpinput"]].to_numpy()
        valid = np.isfinite(voltages).all(axis=1)
        result["minimum_step_v"] = np.diff(voltages, axis=1).min(axis=1)
        monotone = result.minimum_step_v >= 0
        chord = np.linspace(lo, hi, 5, axis=1)
        result["max_line_error_v"] = np.abs(voltages - chord).max(axis=1)
        result["loaded_output_v"] = raw.vload
        result["load_droop_v"] = mid - raw.vload
        result["loaded_power_w"] = -vd * raw.i_load
        if kind == "powergate":
            result["rail_drop_v"] = vd - mid
            result["load_power_w"] = mid**2 / 5000
        elif kind == "currentdac":
            result["midscale_current_a"] = mid / 5000
            result["current_span_a"] = (hi - lo) / 5000
        elif kind == "gainbank":
            result["signal_gain"] = (mid - raw.vsignal) / (0.4 * vd)
            valid &= np.isfinite(raw.vsignal)
            monotone &= result.signal_gain > 0
        elif kind == "sensorhub":
            # Unloaded bridge followed by the nominal differential gain of 1.5.
            ideal = np.asarray(vd).reshape(-1, 1) * (0.5 + 0.75 * np.linspace(-0.25, 0.25, 5))
            result["readout_error_v"] = np.abs(voltages - ideal).max(axis=1)
    result["functionality"] = np.select([~valid, monotone & swing], ["unknown", "functional"], "nonfunctional")
    return result


def check_transfer(kind, rows):
    result = transfer(kind, rows, rows.vdd_v)
    fields = list(SYSTEMS.get(kind, METRICS))
    if not np.allclose(
        result[fields], rows[fields], equal_nan=True, rtol=1e-12, atol=1e-18
    ) or not result.functionality.equals(rows.functionality):
        raise ValueError(f"{kind} DC targets or functionality disagree with probes")
    if "power_low_input_w" in rows:
        points = dc_points(kind, rows, rows.vdd_v)
        ports = rows[list(PORT.values())]
        if (not np.array_equal(rows[points.columns], points, equal_nan=True)
                or not np.isfinite(ports).all().all() or ports.le(0).any().any()):
            raise ValueError(f"invalid {kind} power, impedance or noise measurements")
