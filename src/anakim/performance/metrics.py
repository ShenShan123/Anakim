"""Convert raw HSPICE measurements into final physical metrics. NaN marks an undefined value."""

import numpy as np
import pandas as pd

FLOOR_DB = -560.  # HSPICE VDB for zero response. See circuits/smoke/psrr_floor.sp.
CYCLES = {32: 13, 16: 7}  # Tone cycles for each coherent record length.


def samples(raw: pd.DataFrame) -> np.ndarray:
    return raw[[f"s{i}" for i in range(sum(c[0] == "s" and c[1:].isdigit() for c in raw))]].to_numpy()


def positive(values: pd.Series) -> pd.Series:
    return values.where(values > 0)


def settled(raw: pd.DataFrame, start: float, end: float, lo: str = "below", hi: str = "above") -> pd.Series:
    """Last entry into the final band. Mask responses still crossing in the final 5% of the window."""
    last = raw[[lo, hi]].max(axis=1)
    return (last - start).where((last >= start) & (last <= end - 0.05 * (end - start)))


def spectrum(x: np.ndarray, cycles: int) -> tuple[np.ndarray, np.ndarray]:
    """Fundamental and non-DC bin powers of one-sided coherent records."""
    power = np.abs(np.fft.rfft(x - x.mean(axis=1, keepdims=True), axis=1)) ** 2
    if x.shape[1] % 2 == 0:
        power[:, -1] /= 2
    signal = power[:, cycles].copy()
    power[:, [0, cycles]] = 0
    return signal, power


def ratio_db(signal: np.ndarray, error: np.ndarray) -> np.ndarray:
    ok = (signal > 0) & (error > 0)
    return 10 * np.log10(np.divide(signal, error, out=np.full(len(signal), np.nan), where=ok))


def dynamic(x: np.ndarray) -> dict[str, np.ndarray]:
    """SNDR counts every error bin. SFDR compares against the largest one."""
    signal, power = spectrum(x, CYCLES[x.shape[1]])
    return dict(sndr_db=ratio_db(signal, power.sum(1)), sfdr_db=ratio_db(signal, power.max(1)))


def distortion(x: np.ndarray) -> np.ndarray:
    """THD in dB from harmonics two to nine of a single sampled period."""
    signal, power = spectrum(x, 1)
    return -ratio_db(signal, power[:, 2:10].sum(1))


def quantize(x: np.ndarray, vd: float) -> np.ndarray:
    """Nearest three-bit code of the behavioral weighted output."""
    return np.clip(np.round(8 * x / vd), 0, 7)


def longest_run(error: np.ndarray, step: float) -> np.ndarray:
    """Width of the widest contiguous region with nonpositive error, interpolating both edges."""
    best = np.zeros(len(error))
    run = np.zeros(len(error))
    for a, b in zip(error.T[:-1], error.T[1:]):
        crosses = (a > 0) != (b > 0)
        inside = np.where(crosses, np.minimum(a, b) / np.where(crosses, -np.abs(a - b), 1), a <= 0)
        run = np.where(a > 0, 0, run) + step * inside
        best = np.maximum(best, run)
    return best


def compression(x: np.ndarray, y: np.ndarray) -> np.ndarray:
    """Input amplitude where large-signal gain is 1 dB below the smallest-input gain."""
    gain = y[:, 1:] / x[1:]
    limit = gain[:, 0] * 10 ** (-1 / 20)
    low = (gain <= limit[:, None]) & (limit > 0)[:, None]
    i = low.argmax(1)
    row = np.arange(len(y))
    hi, lo = gain[row, i - 1], gain[row, i]
    at = x[i] + (x[i + 1] - x[i]) * (hi - limit) / np.where(hi > lo, hi - lo, np.nan)
    return np.where(low.any(1), at, np.nan)


def lowest_supply(v: np.ndarray, vd: float, tolerance: float, *, drop_only: bool = False) -> np.ndarray:
    """Follow a falling supply from nominal to the first exit, interpolating the actual voltage."""
    grid = np.linspace(0, vd, v.shape[1])
    nominal = v[:, -1:]
    low = (1 - tolerance) * nominal
    high = (1 + tolerance) * nominal
    outside = v < low
    if not drop_only:
        outside |= v > high
    # Never interpolate |Vout - Vnom| across Vnom. The absolute value folds
    # the two sides together and can move the apparent crossing by a grid cell.
    valid = (nominal[:, 0] > 0.01 * vd) & np.isfinite(v).all(1) & outside.any(1)
    rows = np.flatnonzero(valid)
    i = len(grid) - 1 - outside[rows, ::-1].argmax(1)
    a, b = v[rows, i], v[rows, i + 1]
    level = np.where(a < low[rows, 0], low[rows, 0], high[rows, 0])
    result = np.full(len(v), np.nan)
    result[rows] = grid[i] + (grid[i + 1] - grid[i]) * (level - a) / (b - a)
    return result


def dropout(v: np.ndarray, vd: float) -> np.ndarray:
    """Supply minus output at a 2% decrease, only for a regulated nominal output."""
    nominal = v[:, -1]
    regulated = np.abs(nominal - 0.7 * vd) < 0.07 * vd
    supply = lowest_supply(v, vd, 0.02, drop_only=True)
    return np.where(regulated, supply - 0.98 * nominal, np.nan)


def loop(raw: pd.DataFrame) -> dict[str, pd.Series]:
    """Phase margin at the last unity crossing and gain margin at the first 180 degree crossing.

    The bench reports 180 degrees plus the loop phase, unwrapped from 1 Hz. A loop that leads at 1 Hz starts just
    past -180, one turn low. Phase rises through the resonance of an unstable inner loop, so a reading above 180 is
    taken one turn lower and shows the loop as unstable."""
    lead = raw.start_deg < -90
    phase = raw.phase + 360 * lead
    return dict(phase_margin_deg=phase - 360 * (phase > 180), gain_margin_db=-raw.cross_db.where(~lead, raw.wrap_db))


def margins(raw: pd.DataFrame) -> pd.DataFrame:
    """Stability and noise in unity feedback. CMRR is the ratio of the two clamped open-loop gains."""
    gain, common = (raw[c].mask(raw[c] == FLOOR_DB) for c in ("gain1k", "common1k"))
    return pd.DataFrame(dict(**loop(raw), cmrr_1khz_db=gain - common, noise_1khz_vrthz=positive(raw.noise1k),
                             noise_1mhz_vrthz=positive(raw.noise1m)))


def convert(test: str, raw: pd.DataFrame, vd: float, params: pd.DataFrame) -> pd.DataFrame:
    """Return the named targets of one bench. Bench text defines every window and threshold."""
    kind, name = test.split("_", 1)
    out: dict[str, object] = {}
    if name == "open":
        return margins(raw)
    if test == "ota_static":
        i = raw[[f"i_{k}" for k in range(21)]].to_numpy()
        x = 0.2 * vd * np.linspace(0, 1, 11) ** 2
        out = dict(offset_v=0.2 * vd * raw.null * raw.null.abs(), p1db_v=compression(x, (i[:, 10:] - i[:, 10::-1]) / 2),
                   slew_rise_vps=positive(raw.i_20) / 0.5e-12, slew_fall_vps=positive(-raw.i_0) / 0.5e-12, rout_ohm=0.1 * vd / positive(raw.i_hi - raw.i_lo),
                   output_swing_v=raw.v_pos - raw.v_neg)
    elif test == "opamp_range":
        v = samples(raw)
        error = np.abs(v - np.linspace(0, vd, v.shape[1])) - 0.02 * vd
        width = longest_run(error, vd / (v.shape[1] - 1))
        width[~np.isfinite(v).all(axis=1)] = np.nan
        out = dict(input_range_v=width, output_swing_v=raw.v_pos - raw.v_neg)
    elif test == "opamp_step":
        tracks = (raw.final - raw.initial) > 0.05 * vd
        out = dict(settling_time_s=settled(raw, 100.5e-9, 10e-6).where(tracks),
                   overshoot_pct=(1000 * (raw.peak - raw.final) / vd).where(tracks),
                   slew_rise_vps=0.18 * vd / positive(raw.rise_s), slew_fall_vps=0.18 * vd / positive(raw.fall_s))
    elif test == "bandgap_temp":
        out = dict(tempco_ppm_c=(1e6 / 165) * (raw.ref_max - raw.ref_min) / raw.ref_mean.where(raw.ref_mean > 0.01 * vd))
    elif test == "bandgap_supply":
        out = dict(min_supply_v=lowest_supply(samples(raw), vd, 0.05))
    elif name == "noise" and kind in ("bandgap", "ldo"):
        out = dict(noise_1khz_vrthz=positive(raw.noise1k), noise_vrms=np.sqrt(positive(raw.power)))
    elif test == "bandgap_start":
        out = dict(startup_time_s=settled(raw, 25e-9, 10e-6).where(raw.final > 0.01 * vd))
    elif test == "ldo_loop":
        out = dict(loop_gain_db=raw.loop_db.mask(raw.loop_db <= FLOOR_DB), **loop(raw), loop_unity_hz=raw.loop_hz)
    elif test == "ldo_supply":
        v = samples(raw)
        nominal = v[:, -1]
        out = dict(output_error_v=nominal - 0.7 * vd, ground_current_a=raw.i_in - nominal * 1.5e-5,
                   dropout_v=dropout(v, vd))
    elif test == "ldo_load":
        out = dict(startup_time_s=settled(raw, 25e-9, 10e-6, "start_lo", "start_hi"),
                   recovery_time_s=settled(raw, 10.005e-6, 20e-6, "step_lo", "step_hi"),
                   overshoot_v=raw.peak - raw.released)
    elif test == "buck_load":
        out = dict(efficiency=raw.rms_v**2 / 2e3 / positive(-raw.i_in * vd), startup_time_s=raw.rise_at - 50e-9,
                   undershoot_v=raw.floor - raw.dip, load_step_v=raw.light - raw.heavy,
                   steady_v=raw.light, steady_ripple_v=raw.ceiling - raw.floor)
    elif test == "converter_load":
        out = dict(efficiency=raw.rms_v**2 / 1e4 / positive(-raw.i_in * vd), startup_time_s=raw.rise_at - 10e-9,
                   rout_ohm=(raw.light - raw.heavy) / (raw.heavy / 5e3 - raw.light / 1e4))
    elif test == "sensor_band":
        out = dict(bw_hz=raw.bw_hz, strain_noise_1khz=positive(raw.noise1k), strain_noise_1mhz=positive(raw.noise1m))
    elif test == "sensor_line":
        v = samples(raw)
        line = v[:, :1] + (v[:, -1:] - v[:, :1]) * np.linspace(0, 1, v.shape[1])
        span = np.abs(v[:, -1] - v[:, 0])
        out = dict(nonlinearity_pct=100 * np.abs(v - line).max(1) / np.where(span > 1e-3 * vd, span, np.nan))
    elif test == "sensor_settle":
        out = dict(settling_time_s=settled(raw, 10.05e-9, 210e-9).where((raw.final - raw.initial).abs() > 1e-3 * vd))
    elif test == "differential_noise":
        out = dict(noise_1khz_vrthz=positive(raw.noise1k), noise_1mhz_vrthz=positive(raw.noise1m))
    elif test == "differential_range":
        v = samples(raw)
        x = 0.4 * vd * np.linspace(0, 1, v.shape[1]) ** 2
        out = dict(p1db_v=compression(x, v), output_swing_v=2 * np.abs(v[:, -1]))
    elif test in ("differential_tone", "mux_tone"):
        out = dict(thd_db=distortion(samples(raw)))
        if kind == "mux":
            out["switch_time_s"] = settled(raw, 10.1e-9, 500e-9)
        else:
            step = (raw.final - raw.initial).abs() > 1e-4 * vd
            out["settling_time_s"] = settled(raw, 10.05e-9, 500e-9).where(step)
    elif test == "filter_shape":
        out = dict(peaking_db=(raw.peak_db - raw.gain0).clip(lower=0), stop_hz=raw.stop_hz,
                   group_delay_s=(raw.phase_lo - raw.phase_hi) / 360 / 10e3)
    elif test == "filter_step":
        out = dict(settling_time_s=settled(raw, 100.5e-9, 10e-6), overshoot_pct=100 * (raw.peak / raw.final - 1))
    elif test == "adc_ramp":
        t = 8e3 * raw[[f"t{k}" for k in range(1, 8)]].to_numpy()
        lsb = (t[:, -1:] - t[:, :1]) / 6
        width = np.diff(t, axis=1) / np.where(lsb > 0, lsb, np.nan) - 1
        out = dict(dnl_lsb=np.abs(width).max(1), inl_lsb=np.abs(np.cumsum(width, axis=1)).max(1),
                   offset_lsb=t[:, 0] - 1, gain_error_lsb=t[:, -1] - t[:, 0] - 6)
    elif test == "adc_tone":
        # The second step starts at 1 us. Each half-supply reference is 0.5 ns into its 200 ns window.
        times = raw[["up_s", "down_s"]]
        valid = times.where(times.ge(-0.5e-9) & times.le(199.5e-9))
        out = dict(dynamic(quantize(samples(raw), vd)), max_rate_hz=1 / positive(valid.max(axis=1, skipna=False)))
    elif test == "dac_dc":
        codes = raw.to_numpy() * (8 / vd)
        span = codes[:, -1:] - codes[:, :1]
        line = (codes - codes[:, :1]) * 7 / np.where(span > 0, span, np.nan)
        out = dict(inl_lsb=np.abs(line - np.arange(8)).max(1), offset_lsb=codes[:, 0], gain_error_lsb=span[:, 0] - 7)
    elif test == "dac_tone":
        edge = raw[["three", "four"]]
        out = dict(dynamic(samples(raw)), settling_time_s=settled(raw, 3.401e-6, 3.8e-6),
                   glitch_v=np.maximum(raw.high - edge.max(axis=1), edge.min(axis=1) - raw.low).clip(lower=0))
    elif test == "sampler_band":
        out = dict(bw_hz=raw.bw_hz, isolation_1mhz_db=-raw.feed1m.mask(raw.feed1m == FLOOR_DB),
                   isolation_100mhz_db=-raw.feed100m.mask(raw.feed100m == FLOOR_DB), noise_vrms=np.sqrt(positive(raw.power)))
    elif test == "sampler_tone":
        out = dict(dynamic(samples(raw)), acquisition_time_s=settled(raw, 30.1e-9, 600e-9))
    elif test == "mux_band":
        out = dict(bw_hz=raw.bw_hz, isolation_1mhz_db=-raw.feed1m.mask(raw.feed1m == FLOOR_DB),
                   isolation_100mhz_db=-raw.feed100m.mask(raw.feed100m == FLOOR_DB))
    elif test == "mux_switch":
        out = dict(on_resistance_ohm=positive(0.01 / positive(raw.i_path) - 1e3 * params.rsk))
    elif test == "comparator_edges":
        # TRIG AT measures from the midpoint of each 0.2 ns edge. HSPICE's TD sets only
        # the lower bound, so a late crossing can belong to the following stimulus.
        out = dict(delay_s=raw.large_s.where(raw.large_s.between(-0.1e-9, 39.9e-9)),
                   delay_small_s=raw.small_s.where(raw.small_s.between(-0.1e-9, 49.9e-9)),
                   reset_time_s=raw.reset_s.where(raw.reset_s.between(-0.1e-9, 29.9e-9)),
                   kickback_v=np.maximum(raw.kick_hi, -raw.kick_lo))
    elif test == "delay_edges":
        out = dict(rise_time_s=raw.rise_s, fall_time_s=raw.fall_s,
                   supply_sensitivity_spv=(raw.nominal_s - raw.reduced_s) / (0.05 * vd))
    elif test == "delay_leak":
        out = dict(static_power_w=-vd * (raw.i_low + raw.i_high) / 2)
    else:
        raise ValueError(f"unknown bench {test}")
    return pd.DataFrame({k: np.asarray(v, dtype=float) for k, v in out.items()}, index=raw.index)
