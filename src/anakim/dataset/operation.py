"""Count distinct designs with usable responses at every released operating point."""

import numpy as np
import pandas as pd

from anakim.dataset.specifications import performance_status

# Probe names for the seven categories whose original checks included accuracy limits.
# The original observation flags, targets and masks remain available for audit.
PROBES = {
    "opamp": "before_v after_v late_span_v step_gain",
    "ldo": "before_v after_v late_span_v load_regulation_v",
    "buck": "supply_power_w ripple_v sw_lo sw_hi cy1_v cy2_v cy3_v cy4_v cy5_v",
    "differential": "stage_v before_v after_v step_gain neg_v pos_v",
    "converter": "ratio ripple_v settling_shift_v supply_power_w",
    "sampler": "low_v high_v track_v droop_v",
    "mux": "max_error_v branch_v before_v high_v low_v",
}
KEYS = ["topology", "pdk", "split"]
# Integer percentages keep the gates exact even for small categories.
MINIMUM = {"working": 70, "original_working": 45, "full_pass": 30}


def additions_needed(designs, passes, percent):
    """Smallest x >= 0 satisfying 100 * (passes + x) >= percent * (designs + x)."""
    margin = 100 - percent
    return np.maximum(0, (percent * designs - 100 * passes + margin - 1) // margin)


def operating(kind, r):
    """Check for signal response, regulation or switching, independently of application specs."""
    v = r.vdd_v
    if kind == "opamp":
        return ((r.before_v / v - .60).abs().le(.10) & (r.after_v / v - .70).abs().le(.10)
                & r.step_gain.between(.30, 2) & r.late_span_v.le(.075 * v)
                & r.late_span_v.le(r.after_v - r.before_v))
    if kind == "ldo":
        return ((r.before_v / v - .70).abs().le(.12) & (r.after_v / v - .70).abs().le(.12)
                & r.load_regulation_v.abs().le(.12 * v) & r.late_span_v.le(.06 * v))
    if kind == "buck":
        cycles = r[[f"cy{i}_v" for i in range(1, 6)]].div(v, axis=0)
        return (r.supply_power_w.gt(0) & (cycles - .5).abs().le(.10).all(axis=1)
                & r.ripple_v.between(0, .2 * v) & (r.sw_hi - r.sw_lo).ge(.6 * v))
    if kind == "differential":
        return (r.stage_v.gt(0) & r.before_v.lt(0) & r.after_v.gt(0) & r.step_gain.ge(.4)
                & r.neg_v.gt(.02 * v) & r.pos_v.gt(r.neg_v) & r.pos_v.lt(.98 * v))
    if kind == "converter":
        return (r.ratio.between(.375, .52) & r.ripple_v.between(0, .10 * v)
                & r.settling_shift_v.abs().le(.02 * v) & r.supply_power_w.gt(0))
    if kind == "sampler":
        return (r.low_v.between(0, .5 * v) & r.high_v.between(.5 * v, v)
                & r.track_v.between(.5 * v, v) & (r.high_v - r.low_v).ge(.25 * v)
                & r.droop_v.abs().le(.075 * v))
    if kind == "mux":
        return (r.max_error_v.le(.275 * v) & r.branch_v.gt(.50 * v)
                & (r.high_v - np.maximum(r.before_v, r.low_v)).ge(.24 * v))
    return r.functionality.eq("functional")


def design_status(kind, rows):
    """Return one record per complete geometry. An unknown observation cannot count as a pass."""
    by = rows.design_id
    ids = rows[["design_id", *KEYS]].drop_duplicates()
    if (by.isna().any() or not ids.design_id.is_unique or len(rows) != len(ids) * 3
            or rows.duplicated(["design_id", "temperature_c"]).any()
            or not rows.temperature_c.isin([-40, 25, 125]).all()
            or not rows.functionality.isin(["functional", "nonfunctional", "unknown"]).all()):
        raise ValueError(f"inconsistent design, split or PVT siblings in {kind}")
    known = rows.status.eq("completed") & rows.functionality.ne("unknown") & rows.vdd_v.gt(0)
    if kind in PROBES:
        known &= np.isfinite(rows[PROBES[kind].split()]).all(axis=1)
    passed = known & operating(kind, rows)
    strict = known & rows.functionality.eq("functional")
    missing, outside = performance_status(kind, rows)
    state = pd.DataFrame(dict(points=passed, original_points=strict, unknown_points=~known,
                              missing_metrics=missing, outside_limits=outside))
    counts = state.groupby(by, sort=False).sum()
    counts["working"] = counts.points.eq(3)
    counts["original_working"] = counts.original_points.eq(3)
    counts["complete"] = counts.missing_metrics.eq(0)
    counts["within_limits"] = counts.complete & counts.outside_limits.eq(0)
    counts["full_pass"] = counts.original_working & counts.within_limits
    return ids.join(counts, on="design_id").reset_index(drop=True)


def design_counts(kind, rows, audit, runs):
    """Count the original draw and new HSPICE training geometries separately."""
    fields = ["status", *PROBES.get(kind, "").split()]
    designs = design_status(kind, rows.join(audit[[f for f in fields if f not in rows]]))
    added = audit.run_id.isin(runs)
    new = rows.loc[added, "design_id"].unique()
    if added.sum() != 3 * len(new) or not rows.loc[added, "split"].eq("train").all():
        raise ValueError("new designs must have three training observations")
    designs["added"] = designs.design_id.isin(new)
    designs["added_working"] = designs.added & designs.working
    designs["added_original"] = designs.added & designs.original_working
    designs["added_full"] = designs.added & designs.full_pass
    designs["changed"] = designs.working & ~designs.original_working
    designs["lost"] = ~designs.working & designs.original_working
    report = designs.groupby(KEYS).agg(
        designs=("design_id", "size"), original_working=("original_working", "sum"),
        working=("working", "sum"), changed=("changed", "sum"), lost=("lost", "sum"),
        added=("added", "sum"), added_working=("added_working", "sum"), added_original=("added_original", "sum"),
        working_points=("points", "sum"), unknown_points=("unknown_points", "sum"),
        complete=("complete", "sum"), within_limits=("within_limits", "sum"), full_pass=("full_pass", "sum"),
        added_full=("added_full", "sum"), missing_metrics=("missing_metrics", "sum"),
        outside_limits=("outside_limits", "sum"))
    return report.reset_index().assign(category=kind)


def study_counts(datasets):
    """Audit every released design and the exact eligible training cells of both studies."""
    from anakim.dataset.focus import split_roster
    from anakim.dataset.phases import TRANSFER_HOLDOUTS

    graphs = {t: g for ds in datasets for t, g in ds.load("graphs").items()}
    cells = pd.concat([pd.read_csv(ds.folder / "cells.csv") for ds in datasets], ignore_index=True)
    counts = pd.concat([pd.read_csv(ds.folder / "design_checks.csv") for ds in datasets], ignore_index=True)
    keys = ["category", "topology", "pdk"]
    expected = cells.melt(id_vars=keys, value_vars=["train", "validation", "test"],
                          var_name="split", value_name="designs")
    expected = expected[expected.designs.gt(0)].set_index([*keys, "split"])
    if not expected.designs.sort_index().equals(counts.set_index([*keys, "split"]).designs.sort_index()):
        raise ValueError("design checks do not match release splits")
    train = counts[counts.split.eq("train")]
    groups = [counts.assign(axis="release"), train.assign(axis="train")]
    for axis in ("technology", "topology"):
        sources, _ = split_roster(cells, graphs, TRANSFER_HOLDOUTS, axis=axis)
        selected = train.merge(sources[keys], on=keys, validate="one_to_one")
        if selected.designs.sum() != sources.train.sum():
            raise ValueError(f"incomplete {axis} training audit")
        groups.append(selected.assign(axis=axis))
    all_rows = pd.concat(groups, ignore_index=True)
    reports = []
    for keys in (["axis", "category"], ["axis", "category", "pdk"]):
        report = all_rows.groupby(keys, as_index=False).sum(numeric_only=True)
        report["before_designs"] = report.designs - report.added
        report["before_working"] = report.original_working - report.added_original
        report["working_fraction"] = report.working / report.designs
        report["strict_fraction"] = report.original_working / report.designs
        report["full_fraction"] = report.full_pass / report.designs
        for field, name in (("working", "shortfall"), ("original_working", "strict_shortfall"),
                            ("full_pass", "full_shortfall")):
            report[name] = additions_needed(report.designs, report[field], MINIMUM[field])
        reports.append(report)
    return reports


def require_quality(categories):
    """Require all three minimum rates in every category and population before training."""
    from anakim.dataset.performance import FINAL_TARGETS

    wanted = {(axis, k) for axis in ("release", "train", "technology", "topology") for k in FINAL_TARGETS}
    fields = ["designs", *MINIMUM, "unknown_points"]
    if (len(categories) != len(wanted) or not {"axis", "category", *fields} <= set(categories)
            or set(zip(categories.axis, categories.category)) != wanted
            or categories[fields].isna().any().any() or categories[fields].mod(1).ne(0).any().any()):
        raise ValueError("incomplete category audit")
    below = pd.Series(False, index=categories.index)
    for field, percent in MINIMUM.items():
        below |= categories[field] * 100 < categories.designs * percent
    bad = categories[below
                     | categories.full_pass.gt(categories.original_working)
                     | categories.designs.le(0) | categories.working.gt(categories.designs)
                     | categories.original_working.gt(categories.designs) | categories.unknown_points.ne(0)]
    if not bad.empty:
        failures = bad[["axis", "category", *fields]].to_dict("records")
        raise ValueError(f"unresolved design quality: {failures}")
