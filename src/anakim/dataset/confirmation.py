"""Verify targeted replays, apply only confirmed recoveries and refresh the audit links."""

from concurrent.futures import ProcessPoolExecutor
import shutil

import numpy as np
import pandas as pd

from anakim.dataset.outcomes import annotate
from anakim.dataset.performance import TARGETS
from anakim.dataset.phases import PHASES, Dataset
from anakim.dataset.release import read
from anakim.dataset.updates import finish, rounded, write_table
from anakim.design.retune import retune
from anakim.pdk.catalog import inventory
from anakim.performance.metrics import convert
from anakim.simulation.confirmation import CHECKS, KEYS, batches, checks, consistent, finest, recovery, samples_for
from anakim.simulation.performance import category, floor

# Only signals originally disputed may be restored by a confirmation run.
SIGNALS = {
    "ota_open": {"phase_margin_deg": ("phase", "start_deg"), "gain_margin_db": ("cross_db", "wrap_db", "start_deg"),
                 "noise_1khz_vrthz": ("noise1k",), "noise_1mhz_vrthz": ("noise1m",)},
    "opamp_step": {"slew_rise_vps": ("rise_s",), "slew_fall_vps": ("fall_s",)},
    "dac_tone": {"sndr_db": tuple(f"s{i}" for i in range(32)), "sfdr_db": tuple(f"s{i}" for i in range(32))},
}


def confirmed(test, metric, samples, vd):
    """Require matching masks and numbers across both orders, isolated starts and the final two settings."""
    signals = SIGNALS[test][metric]
    for name in signals:
        present = [s[name] for s in samples if name in s]
        if present and (len(present) != len(samples) or not consistent(present, floor(name, test))):
            return np.nan, "solver_disagreement"
    frame = pd.DataFrame(samples)
    for name in ("phase", "cross_db", "wrap_db", "rise_s", "fall_s", "below", "above"):
        if name not in frame:
            frame[name] = np.nan
    values = convert(test, frame, vd, None)[metric]
    if values.isna().all():
        return np.nan, None  # A consistently absent crossing keeps its physical reason.
    if not consistent(values.to_list(), floor(metric, test)):
        return np.nan, "solver_disagreement"
    return float(values.iloc[-1]), None


def apply_checks(repo, work, ds, test, run_id, rows, audit):
    models, roots = inventory(repo, read(repo / "configs/pilot.json"), spice_only=True)
    evidence = []
    changes, recovered_names = {}, {}
    fixes = pd.read_csv(ds.folder / "corrections.csv")
    disputed = fixes[fixes.corrected.isna()].groupby(KEYS).signal.agg(set).to_dict()
    for case in batches(repo, work, ds, test, run_id, models, roots, verify=True):
        name, _, _, vd, batch, count, _, _ = case
        readings, records = checks(work / "runs/hspice" / run_id, case, verify=True)
        evidence.extend(records)
        for rid, i in enumerate(batch.index[:count], 1):
            audit.at[i, "confirmation_batch"] = name
            audit.at[i, "confirmation_row_id"] = rid
            subset = samples_for(readings, rid)
            audit.at[i, "confirmation_level"] = finest(readings, rid)[-1]
            if test == "ldo_load":
                for probe in ("step_min", "step_max", "heavy"):
                    audit.at[i, f"confirmation_{probe}_v"] = subset[-1][probe]
                value, reason = recovery(subset)
                if reason:
                    audit.at[i, "recovery_time_s_reason"] = reason
                else:
                    changes.setdefault("recovery_time_s", {})[i] = value
                continue
            signals = disputed[rows.at[i, "design_id"], rows.at[i, "condition_id"]]
            for metric, inputs in SIGNALS[test].items():
                if not signals.intersection(inputs) or pd.notna(rows.at[i, metric]):
                    continue
                value, reason = confirmed(test, metric, subset, vd)
                if reason:
                    audit.at[i, metric + "_reason"] = reason
                if np.isfinite(value):
                    changes.setdefault(metric, {})[i] = value
    for metric, values in changes.items():
        recovered = rounded(pd.Series(values))
        for i in values:
            recovered_names.setdefault(i, []).append(metric)
        rows.loc[recovered.index, metric] = recovered
        reason = metric + "_reason"
        if reason in audit:
            audit.loc[recovered.index, reason] = np.nan
            if not audit[reason].notna().any():
                del audit[reason]
        print(test, metric, len(values), "confirmed", flush=True)
    if recovered_names:
        audit["recovered_metrics"] = pd.Series({i: " ".join(names) for i, names in recovered_names.items()})
    return evidence, bool(changes)


def complete_category(repo, work, ds, kind, run_id, output):
    rows = ds.table(kind)
    audit = pd.read_csv(ds.file(kind, audit=True), float_precision="round_trip", low_memory=False)
    if not rows[KEYS].equals(audit[KEYS]):
        raise ValueError(f"misaligned audit rows for {kind}")
    # Replaying the campaign must verify previously recovered values too. Rebuild
    # those slots from the rechecks, leaving unrelated measured values untouched.
    prior = {}
    if "recovered_metrics" in audit:
        for i, names in audit.pop("recovered_metrics").dropna().items():
            fields = names.split()
            if not set(fields) <= set(TARGETS[kind]):
                raise ValueError(f"unknown recovery target for {kind}")
            for metric in fields:
                prior[i, metric] = rows.at[i, metric]
                rows.at[i, metric] = np.nan
    annotate(kind, rows, audit, {})
    evidence = []
    for test in CHECKS[ds.phase]:
        if category(test) == kind:
            evidence, changed = apply_checks(repo, work, ds, test, run_id, rows, audit)
            if any(rows.at[i, metric] != value for (i, metric), value in prior.items()):
                raise ValueError(f"recheck changed a prior recovery in {kind}")
            if changed:
                write_table(rows, output / ds.file(kind).name)
    links = retune(kind, rows, ds.variables(kind))
    audit[links.columns] = links
    print(kind, links[rows.temperature_c.eq(25)].retune_outcome.value_counts().to_dict(), flush=True)
    write_table(audit, output / ds.file(kind, audit=True).name)
    return evidence


def complete(repo, work, releases, run_id, output, jobs):
    """Replay checks from raw artifacts and write both datasets to the staging directory."""
    datasets = [Dataset(phase, releases) for phase in PHASES]
    with ProcessPoolExecutor(max_workers=jobs) as pool:
        tasks = {}
        for ds in datasets:
            folder = output / ds.phase
            shutil.copytree(ds.folder, folder)
            counts = pd.read_csv(ds.folder / "coverage.csv")
            kinds = set(counts.loc[counts.missing.gt(0), "category"]) | {category(t) for t in CHECKS[ds.phase]}
            tasks[ds.phase] = [pool.submit(complete_category, repo, work, ds, k, run_id, folder)
                               for k in ds.categories if k in kinds]
        for ds in datasets:
            folder = output / ds.phase
            records = [r for task in tasks[ds.phase] for r in task.result()]
            pd.DataFrame(records).to_csv(folder / "confirmations.csv", index=False)
            finish(folder, dict(ds.manifest, confirmation_run=run_id), jobs)
