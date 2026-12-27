"""Explain masked physical targets without exposing audit data to the predictor."""

import numpy as np
import pandas as pd

from anakim.dataset.performance import ONCE, TARGETS, schema_targets

from anakim.performance.radio import MASKS

# A single failed prerequisite is identifiable from the mask alone for these targets.
AMPLIFIER = dict(bw_hz="no_half_power_fall", gbw_hz="no_half_power_fall", unity_hz="no_unity_fall",
                 phase_margin_deg="no_loop_unity_crossing", gain_margin_db="no_phase_crossing")
SIMPLE = {
    **MASKS,
    "ota": dict(**AMPLIFIER, offset_v="no_clamp_current_null", slew_rise_vps="nonpositive_source_current",
                slew_fall_vps="nonpositive_sink_current"),
    "opamp": dict(**AMPLIFIER, overshoot_pct="step_too_small", slew_rise_vps="no_rise_pair_in_window",
                  slew_fall_vps="no_fall_pair_in_window"),
    "ldo": dict(phase_margin_deg="no_loop_unity_crossing", loop_unity_hz="no_loop_unity_crossing",
                gain_margin_db="no_phase_crossing"),
    "bandgap": dict(psrr_1khz_db="rail_response_at_floor", psrr_1mhz_db="rail_response_at_floor",
                    tempco_ppm_c="reference_too_small"),
    "sensor": dict(nonlinearity_pct="span_too_small"),
    "delay": dict(tplh_s="no_rise_in_window", tphl_s="no_fall_in_window"),
}


def diagnostics(test, raw, vd):
    """Disambiguate masks while the original, reconciled measurements are available."""
    reasons = pd.DataFrame(index=raw.index)

    def band(target, start, end, lo="below", hi="above", small=None):
        last = raw[[lo, hi]].max(axis=1)
        why = pd.Series(index=raw.index, dtype=object)
        why[last.isna()] = "no_band_crossing"
        why[last < start] = "crossing_before_start"
        why[last > end - .05 * (end - start)] = "late_band_crossing"
        if small is not None:
            why[small] = "reference_too_small" if test == "bandgap_start" else "step_too_small"
        reasons[target] = why

    if test in ("ota_static", "differential_range"):
        response = raw.i_11 - raw.i_9 if test == "ota_static" else raw.s1
        reasons["p1db_v"] = np.where(response > 0, "no_1db_compression", "nonpositive_initial_gain")
    elif test == "opamp_dc":
        # The tracking voltage is a required probe. It can only be masked by reconciliation.
        reasons["dc_error_v"] = pd.Series("solver_disagreement", index=raw.index).where(raw.dc_out.isna())
    elif test == "opamp_range":
        missing = raw.filter(regex=r"^s\d+$").isna()
        reasons["input_range_v"] = np.where(missing.all(axis=1), "unconfirmed_operating_point", "solver_disagreement")
    elif test == "opamp_step":
        band("settling_time_s", 100.5e-9, 10e-6, small=(raw.final - raw.initial) <= .05 * vd)
    elif test == "bandgap_start":
        band("startup_time_s", 25e-9, 10e-6, small=raw.final <= .01 * vd)
    elif test == "ldo_load":
        band("startup_time_s", 25e-9, 10e-6, "start_lo", "start_hi")
        band("recovery_time_s", 10.005e-6, 20e-6, "step_lo", "step_hi")
    elif test == "ldo_supply":
        reasons["dropout_v"] = np.where(abs(raw.s20 - .7 * vd) >= .07 * vd, "outside_regulation", "no_supply_exit")
    elif test == "bandgap_supply":
        reasons["min_supply_v"] = np.where(raw.s20 <= .01 * vd, "reference_too_small", "no_supply_exit")
    elif test == "sensor_settle":
        band("settling_time_s", 10.05e-9, 210e-9, small=abs(raw.final - raw.initial) <= .001 * vd)
    elif test in ("differential_tone", "mux_tone"):
        disputed = raw[[f"s{i}" for i in range(32)]].isna().any(axis=1)
        reasons["thd_db"] = np.where(disputed, "solver_disagreement", "undefined_spectral_ratio")
        if test == "differential_tone":
            band("settling_time_s", 10.05e-9, 500e-9, small=abs(raw.final - raw.initial) <= .0001 * vd)
        else:
            band("switch_time_s", 10.1e-9, 500e-9)
    elif test == "sampler_tone":
        band("acquisition_time_s", 30.1e-9, 600e-9)
    elif test == "adc_ramp":
        why = np.select([raw.t1.isna(), raw.t7.isna(), raw.t7 <= raw.t1],
                        ["no_first_transition", "no_last_transition", "nonpositive_code_span"],
                        default="missing_interior_transition")
        for name in ("dnl_lsb", "inl_lsb", "gain_error_lsb", "offset_lsb"):
            reasons[name] = why
    elif test == "adc_tone":
        reasons["max_rate_hz"] = np.select(
            [raw.up_s.isna(), raw.down_s.isna(), ~raw.up_s.between(-.5e-9, 199.5e-9),
             ~raw.down_s.between(-.5e-9, 199.5e-9)],
            ["no_up_transition", "no_down_transition", "up_outside_window", "down_outside_window"],
            default="nonpositive_delay")
    elif test == "dac_tone":
        disputed = raw[[f"s{i}" for i in range(32)]].isna().any(axis=1)
        for metric in ("sndr_db", "sfdr_db"):
            reasons[metric] = np.where(disputed, "solver_disagreement", "undefined_spectral_ratio")
    elif test == "ota_open":
        for metric, field in (("noise_1khz_vrthz", "noise1k"), ("noise_1mhz_vrthz", "noise1m")):
            reasons[metric] = np.where(raw[field].isna(), "solver_disagreement", "nonpositive_noise")
    elif test == "comparator_edges":
        for metric, signal in (("delay_s", "large_s"), ("delay_small_s", "small_s"), ("reset_time_s", "reset_s")):
            reasons[metric] = np.where(raw[signal].isna(), "no_threshold_crossing", "crossing_outside_window")
    return reasons


def annotate(kind, rows, audit, details):
    """A reason belongs only to an eligible blank. Never infer success from a failed crossing."""
    for metric in TARGETS[kind]:
        column = metric + "_reason"
        missing = rows[metric].isna()
        if metric in ONCE:
            missing &= rows.temperature_c.eq(25)
        if metric in details:
            audit[column] = details[metric].where(missing)
        elif metric in SIMPLE.get(kind, {}):
            previous = audit.get(column, pd.Series(index=rows.index, dtype=object))
            audit[column] = previous.fillna(SIMPLE[kind][metric]).where(missing)
        elif column in audit:
            audit[column] = audit[column].where(missing)
        if column in audit and not missing.any():
            del audit[column]


def validate_reasons(kind, rows, audit):
    """Validate each individual reason, including the two off-nominal rows of design-wide metrics."""
    records = []
    expected = set()
    metrics = schema_targets(kind, array_ports="power_low_input_w" in rows)
    for metric in metrics:
        missing = rows[metric].isna()
        if metric in ONCE:
            missing &= rows.temperature_c.eq(25)
        if not missing.any():
            continue
        name = metric + "_reason"
        expected.add(name)
        if name not in audit or not audit[name].notna().equals(missing):
            raise ValueError(f"inconsistent mask or missing reason for {kind} {metric}")
        codes = audit.loc[missing, name]
        allowed = set(REASONS.get(metric, ()))
        if metric in SIMPLE.get(kind, {}):
            allowed.add(SIMPLE[kind][metric])
        if (kind, metric) in {("ota", "offset_v"), ("ota", "p1db_v"), ("differential", "p1db_v")}:
            allowed.update(("dc_grid_disagreement", "below_dc_resolution"))
        if metric in ("gain_db", "gbw_hz", "psrr_1khz_db", "psrr_1mhz_db", "cmrr_1khz_db", "loop_gain_db"):
            allowed.add("response_at_floor")
        if not codes.isin(allowed | {"solver_disagreement"}).all():
            raise ValueError(f"unknown reason for {kind} {metric}")
        counts = codes.groupby([rows.loc[missing, "pdk"], codes]).size()
        for (pdk, reason), count in counts.items():
            records.append(dict(category=kind, pdk=pdk, metric=metric, reason=reason, missing=int(count)))
    if expected != {name for name in audit if name.endswith("_reason")}:
        raise ValueError(f"extraneous reason in {kind}")
    return records


BAND = ("crossing_before_start", "no_band_crossing", "late_band_crossing")
REASONS = {
    "input_range_v": ("unconfirmed_operating_point",),
    "p1db_v": ("no_1db_compression", "nonpositive_initial_gain"),
    "settling_time_s": (*BAND, "step_too_small"),
    "startup_time_s": (*BAND, "reference_too_small"),
    "acquisition_time_s": BAND,
    "switch_time_s": BAND,
    "thd_db": ("undefined_spectral_ratio",),
    "recovery_time_s": BAND,
    "dropout_v": ("outside_regulation", "no_supply_exit"),
    "min_supply_v": ("reference_too_small", "no_supply_exit"),
    "sndr_db": ("undefined_spectral_ratio",),
    "sfdr_db": ("undefined_spectral_ratio",),
    "noise_1khz_vrthz": ("nonpositive_noise",),
    "noise_1mhz_vrthz": ("nonpositive_noise",),
    "max_rate_hz": ("no_up_transition", "no_down_transition", "up_outside_window",
                    "down_outside_window", "nonpositive_delay"),
    **{k: ("no_threshold_crossing", "crossing_outside_window") for k in ("delay_s", "delay_small_s", "reset_time_s")},
    **{k: ("no_first_transition", "no_last_transition", "nonpositive_code_span", "missing_interior_transition")
       for k in ("gain_error_lsb", "inl_lsb", "dnl_lsb", "offset_lsb")},
}


def check_confirmations(folder, kind, rows, audit, run_id):
    """Check both sweep orders, evidence links and the physical basis of each zero recovery."""
    table = pd.read_csv(folder / "confirmations.csv")
    table = table[table.bench.str.startswith(kind + "_")]
    if table.empty and "confirmation_batch" not in audit:
        return
    hashes = ["deck_sha256", "rows_sha256", "raw_sha256", "listing_sha256"]
    if (table.empty or table.batch_id.duplicated().any() or not table.run_id.eq(run_id).all()
            or not table.engine.eq("hspice").all() or table.version.nunique() != 1
            or table[hashes + ["version"]].isna().any().any()
            or not all(table[c].str.fullmatch("[0-9a-f]{64}").all() for c in hashes)):
        raise ValueError(f"invalid confirmation register for {kind}")
    table[["name", "level", "order"]] = table.batch_id.str.rsplit("-", n=2, expand=True)
    counts = table.pivot(index=["name", "level"], columns="order", values="rows")
    if not counts.batch.eq(counts.reverse).all() or not counts.batch.gt(1).all():
        raise ValueError(f"missing confirmation replay for {kind}")
    if "single" in counts and not counts.single.dropna().eq(1).all():
        raise ValueError(f"invalid independent recheck for {kind}")
    checked = audit.confirmation_batch.notna()
    names = audit.loc[checked, "confirmation_batch"]
    ids = audit.loc[checked, "confirmation_row_id"]
    n = counts.xs("base", level="level").batch
    key = rows.loc[checked, ["topology", "pdk", "corner", "temperature_c"]].astype(str).agg("-".join, axis=1)
    if not names.str.rsplit("-", n=2).str[0].equals(key):
        raise ValueError(f"wrong topology or operating point in {kind} confirmation")
    if (set(n.index) != set(names) or set(table.name) != set(names) or not ids.between(1, names.map(n)).all()
            or not ids.eq(ids.astype(int)).all() or audit[checked].duplicated(["confirmation_batch", "confirmation_row_id"]).any()
            or not checked.equals(audit.confirmation_row_id.notna())):
        raise ValueError(f"misaligned confirmation links in {kind}")
    selected = audit.loc[checked, "confirmation_level"]
    if not selected.isin(["fine", "tighter", "dense"]).all():
        raise ValueError(f"invalid confirmation setting in {kind}")
    for finer, base in (("fine", "base"), ("tighter", "tight"), ("dense", "grid")):
        groups = set(table.name[table.level.eq(finer)])
        if (groups != set(table.name[table.level.eq(base)]) or not set(names[selected.eq(finer)]) <= groups
                or groups and not counts.xs(base, level="level").equals(counts.xs(finer, level="level"))):
            raise ValueError(f"incomplete {finer} evidence for {kind}")
    if "recovered_metrics" in audit:
        for metric in audit.recovered_metrics.dropna().unique():
            selected = audit.recovered_metrics.eq(metric)
            if not checked[selected].all() or rows.loc[selected, metric.split()].isna().any().any():
                raise ValueError(f"unverified recovered {kind} metrics")
    if kind == "ldo":
        zero = rows.recovery_time_s.eq(0)
        v = audit.confirmation_heavy_v
        proved = (checked & v.gt(0) & audit.confirmation_step_min_v.between(.99 * v, v)
                  & audit.confirmation_step_max_v.between(v, 1.01 * v))
        if not proved[zero].all():
            raise ValueError("zero recovery without in-band voltage extrema")


def check_dc_range(folder, kind, rows, audit, run_id):
    """Reconcile row IDs, sweep pairs, grid agreement and physical voltage limits."""
    if kind not in ("ota", "differential") or not run_id:
        return
    register = pd.read_csv(folder / "dc_checks.csv")
    hashes = ["deck_sha256", "rows_sha256", "raw_sha256", "listing_sha256"]
    if (not register.run_id.eq(run_id).all() or not register.engine.eq("hspice").all()
            or register.version.nunique(dropna=False) != 1 or register.version.isna().any()
            or register.batch_id.duplicated().any() or not register.rows.gt(1).all()
            or not all(register[c].str.fullmatch("[a-f0-9]{64}", na=False).all() for c in hashes)):
        raise ValueError(f"invalid DC evidence in {kind}")
    sizes = register.set_index("batch_id").rows
    checked = audit.range_batch.notna()
    tag = audit.loc[checked, "range_batch"]
    pvt = rows.loc[checked, ["topology", "pdk", "corner", "temperature_c"]].astype(str).agg("-".join, axis=1)
    if not tag.str.rsplit("-", n=1).str[0].equals(kind + "-" + pvt):
        raise ValueError(f"wrong design or PVT in {kind} DC scan")
    scans = tag + "-scan"
    ids = audit.loc[checked, "range_row_id"]
    if (not checked.equals(audit.range_row_id.notna()) or not ids.between(1, scans.map(sizes)).all()
            or not ids.eq(ids.round()).all() or audit.duplicated(["range_batch", "range_row_id"])[checked].any()):
        raise ValueError(f"misaligned DC scan rows in {kind}")
    expected = set(scans)
    used = []
    population = pd.Series(False, index=rows.index)
    for metric in (["offset_v", "p1db_v"] if kind == "ota" else ["p1db_v"]):
        prefix = "range_" + metric
        state = audit[prefix + "_outcome"]
        population |= state.notna()
        hit = state.notna() & state.ne("unbracketed")
        ids = audit[prefix + "_row_id"]
        parts = audit[prefix + "_parts"]
        accepted = state.eq("recovered")
        reason = audit[metric + "_reason"]
        unbracketed = "no_clamp_current_null" if metric == "offset_v" else "no_1db_compression"
        if (not state.eq("unbracketed").equals(reason.eq(unbracketed))
                or not state[hit & ~accepted].equals(reason[hit & ~accepted])
                or not accepted.equals(state.notna() & rows[metric].notna())
                or not hit.equals(ids.notna()) or not hit.equals(parts.notna()) or not parts[hit].isin((20, 80)).all()):
            raise ValueError(f"wrong DC outcomes for {kind} {metric}")
        base = audit.loc[hit, "range_batch"]
        batch = base.where(parts[hit].eq(20), base + "-tight")
        for label in (base, batch):
            expected.update(label + "-batch")
            expected.update(label + "-reverse")
        if (not ids[hit].between(1, (batch + "-batch").map(sizes)).all()
                or not ids[hit].eq(ids[hit].round()).all()):
            raise ValueError(f"out-of-range DC check row for {kind} {metric}")
        used.append(pd.DataFrame(dict(batch=batch, rid=ids[hit])))
        coarse = audit[prefix + "_coarse"]
        value = rows.loc[accepted, metric]
        ratio = value / rows.loc[accepted, "vdd_v"]
        if metric == "offset_v":
            ratio = ratio.abs()
        low, high = (.2, .7) if kind == "ota" else (.4, .6)
        if (not coarse.notna().equals(accepted) or not ratio.between(low, high).all()
                or not np.isclose(value, coarse[accepted], rtol=.001, atol=1e-6).all()):
            raise ValueError(f"unconfirmed voltage for {kind} {metric}")
    if (not checked.equals(population) or expected != set(sizes.index) or pd.concat(used).duplicated().any()
            or any(sizes[n] != sizes[n.removesuffix('-batch') + '-reverse'] for n in expected if n.endswith("-batch"))):
        raise ValueError(f"incomplete DC checks for {kind}")
