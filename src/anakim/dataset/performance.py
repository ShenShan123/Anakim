"""Released measurements and final regression targets in slot order. NaN means undefined."""

from anakim.dataset.phases import IDENTITY, Dataset
from anakim.performance.benchmarks import METRICS as BENCHMARKS
from anakim.performance.arrays import METRICS, ORIGINAL, SPAN, SYSTEMS, array_targets

POWER = "supply_power_w"
AMP = ("gain_db", "bw_hz", "gbw_hz", "unity_hz", "psrr_1khz_db")
REJECTION = ("psrr_1khz_db", "psrr_1mhz_db")
TIMING = ("tplh_s", "tphl_s")
TRANSFER = ("gain_1mhz", "gain_100mhz")
LOOP = ("phase_margin_deg", "gain_margin_db")
SPOT = ("noise_1khz_vrthz", "noise_1mhz_vrthz")
SLEW = ("slew_rise_vps", "slew_fall_vps")
DYNAMIC = ("sndr_db", "sfdr_db")
STATIC = ("inl_lsb", "offset_lsb", "gain_error_lsb")
ISOLATION = ("isolation_1mhz_db", "isolation_100mhz_db")
TARGETS = {
    "ota": ("gm_s", "gm_span_s", "pulse_swing_v", *AMP, POWER, *LOOP, "cmrr_1khz_db", *SPOT, "offset_v", "p1db_v",
            *SLEW, "rout_ohm", "output_swing_v"),
    "opamp": ("step_gain", "tracking_error_v", "late_span_v", "dc_error_v", *AMP, POWER, *LOOP, "cmrr_1khz_db",
              *SPOT, "input_range_v", "output_swing_v", "settling_time_s", "overshoot_pct", *SLEW),
    "bandgap": ("ref_v", "ref_span_v", "late_span_v", "line_regulation", *REJECTION, POWER, "tempco_ppm_c",
                "min_supply_v", "noise_1khz_vrthz", "noise_vrms", "startup_time_s"),
    "ldo": ("load_regulation_v", "droop_v", "late_span_v", "line_regulation", *REJECTION, POWER, "loop_gain_db",
            *LOOP, "loop_unity_hz", "noise_1khz_vrthz", "noise_vrms", "output_error_v", "ground_current_a",
            "dropout_v", "startup_time_s", "recovery_time_s", "overshoot_v"),
    "buck": ("ripple_v", "avg_v", "cycle_span_v", "load_power_w", POWER, "efficiency", "startup_time_s",
             "undershoot_v", "load_step_v", "steady_v", "steady_ripple_v"),
    "sensor": ("step_gain", "offset_v", "dc_sensitivity_v", *TRANSFER, POWER, "bw_hz", "strain_noise_1khz",
               "strain_noise_1mhz", "nonlinearity_pct", "settling_time_s"),
    "differential": ("step_gain", "common_mode_v", "dc_gain", "gain_db", "bw_hz", POWER, "gbw_hz", *SPOT, "p1db_v",
                     "output_swing_v", "thd_db", "settling_time_s"),
    "filter": ("pass_gain", "stop_gain", "dc_gain", "gain_db", "bw_hz", "peaking_db", "stop_hz", "group_delay_s",
               "settling_time_s", "overshoot_pct"),
    "adc": ("max_error_lsb", "min_step_lsb", "dc_max_error_lsb", POWER, "dnl_lsb", *STATIC, *DYNAMIC,
            "max_rate_hz"),
    "dac": ("max_error_lsb", "min_step_lsb", "dc_max_error_lsb", "dc_max_dnl_lsb", POWER, *STATIC, *DYNAMIC,
            "settling_time_s", "glitch_v"),
    "converter": ("ratio", "ripple_v", "settling_shift_v", POWER, "efficiency", "startup_time_s", "rout_ohm"),
    "sampler": ("hold_error_v", "droop_v", "track_error_v", *TRANSFER, POWER, "bw_hz", *ISOLATION, "noise_vrms",
                *DYNAMIC, "acquisition_time_s", "pedestal_v"),
    "mux": ("max_error_v", "step_gain", "track_error_v", *TRANSFER, POWER, "bw_hz", *ISOLATION, "on_resistance_ohm",
            "thd_db", "switch_time_s"),
    "comparator": ("decision_margin_v", "reset_error_v", POWER, "delay_s", "delay_small_s", "reset_time_s",
                   "kickback_v"),
    "delay": (*TIMING, POWER, "rise_time_s", "fall_time_s", "supply_sensitivity_spv", "static_power_w"),
}
TARGETS.update(dict.fromkeys(ORIGINAL, METRICS))
BALANCED = tuple(TARGETS)
TARGETS.update(BENCHMARKS)
TARGETS.update({kind: array_targets(kind) for kind in SPAN})
# Derived from the original transient voltage windows. Keep every previous slot fixed.
NEW_TARGETS = {"ldo": ("transient_error_v",), "adc": ("rms_error_lsb",), "dac": ("rms_error_lsb",)}
for _kind, _metrics in NEW_TARGETS.items():
    TARGETS[_kind] += _metrics
# The transmitter bench measures these at the oscillator tank, before the PA.
# Retain the raw columns for provenance. The standalone VCO probes its output.
TANK_DIAGNOSTICS = frozenset(("tank_early_lo_v", "tank_early_hi_v", "tank_lo_v", "tank_hi_v",
                              "frequency_lo_hz", "frequency_hi_hz", "tuning_slope_hz_per_v"))
FINAL_TARGETS = {**TARGETS, "transmitter": tuple(m for m in TARGETS["transmitter"] if m not in TANK_DIAGNOSTICS)}
SLOTS = max(map(len, TARGETS.values()))
# Spreads over temperature belong to one design. They are stored once, at its 25 C row.
ONCE = ("gm_span_s", "ref_span_v", "tempco_ppm_c")


def sizing_targets(kind):
    """The historical sizing audit has no saved voltage windows for its alternate settings."""
    return tuple(m for m in TARGETS[kind] if m not in NEW_TARGETS.get(kind, ()))


def schema_targets(kind, *, array_ports):
    """Ordered targets for the current release or a DC-only array collection during replay."""
    return SYSTEMS.get(kind, METRICS) if kind in SPAN and not array_ports else TARGETS[kind]


def performance(dataset: Dataset, kind: str, *, features: bool = False):
    """Return identities, optional design variables and physical targets of one category."""
    targets = schema_targets(kind, array_ports="array_ports" in dataset.manifest)
    if dataset.targets(kind) != targets:
        raise ValueError(f"performance schema mismatch for {kind}")
    return dataset.table(kind, [*IDENTITY, *(dataset.variables(kind) if features else ()), *targets])


def outcomes(dataset: Dataset, kind: str):
    """One audit outcome per target and observation, in the same order as performance()."""
    import pandas as pd

    keys = ["design_id", "condition_id"]
    targets = dataset.targets(kind) if kind in SPAN else TARGETS[kind]
    rows = dataset.table(kind, [*keys, "temperature_c", *targets])
    audit = pd.read_csv(dataset.file(kind, audit=True), usecols=lambda c: c in keys or c.endswith("_reason"),
                        low_memory=False)
    if not rows[keys].equals(audit[keys]):
        raise ValueError(f"misaligned outcomes in {kind}")
    result = rows[keys].copy()
    for metric in targets:
        state = pd.Series("measured", index=rows.index)
        missing = rows[metric].isna()
        if metric in ONCE:
            nominal = rows.temperature_c.eq(25)
            state[~nominal] = "nominal_only"
            missing &= nominal
        if missing.any():
            state[missing] = audit.loc[missing, metric + "_reason"]
            if state.isna().any():
                raise ValueError(f"unexplained missing {kind} {metric}")
        result[metric] = state.astype("category")
    return result


def optimized_settings(dataset: Dataset, kind: str):
    """Selected HSPICE follow-ups, once per new sizing and PVT. Audit only, outside the frozen grid."""
    if kind not in dataset.manifest.get("optimization_designs", {}):
        raise ValueError(f"no targeted sizing experiment for {kind}")
    pvt = ["topology", "pdk", "split", "corner", "temperature_c", "vdd_v"]
    extra = dataset.manifest.get("optimization_variables", {}).get(kind, {})
    fields = ["design_id", "condition_id", *dataset.variables(kind), *extra, *sizing_targets(kind), "functionality"]
    rows = dataset.table(kind, [*pvt, *("optimized_" + k for k in fields)])
    selected = rows[rows.optimized_design_id.notna()].drop_duplicates()
    selected = selected.rename(columns=lambda c: c.removeprefix("optimized_"))
    if (not selected.split.eq("train").all() or selected.duplicated(["design_id", "condition_id"]).any()
            or not selected.groupby("design_id").temperature_c.nunique().eq(3).all()):
        raise ValueError("inconsistent optimized settings")
    return selected[[*IDENTITY, *fields[2:]]].reset_index(drop=True)
