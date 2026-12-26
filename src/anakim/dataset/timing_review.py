"""Confirm disputed transient labels at their original sizing, stimulus and deadline."""

import shutil

import numpy as np
import pandas as pd

from anakim.dataset.ota import key
from anakim.dataset.phases import Dataset, PHASES
from anakim.dataset.release import read
from anakim.dataset.updates import finish, write_table
from anakim.design.retune import retune
from anakim.pdk.catalog import digest, inventory, verify_simulation_pins
from anakim.simulation.confirmation import KEYS, REVIEW_PAIRS, SLEW_PAIR, batches, checks, consistent, recovery

TARGETS = {"ldo": ("recovery_time_s",), "opamp": ("slew_rise_vps", "slew_fall_vps")}
PROBES = {"ldo": ("heavy", "step_min", "step_max", "step_lo", "step_hi"), "opamp": ("rise_s", "fall_s")}


def verdict(metric, samples, vd):
    if metric == "recovery_time_s":
        return recovery(samples)
    signal, absent = (("rise_s", "no_rise_pair_in_window") if metric == "slew_rise_vps"
                      else ("fall_s", "no_fall_pair_in_window"))
    times = [s[signal] for s in samples if signal in s]
    if not times:
        return np.nan, absent
    if len(times) != len(samples) or min(times) <= 0 or not consistent(times, 1e-15):
        return np.nan, "solver_disagreement"
    rates = [0.18 * vd / t for t in times]
    return (rates[-1], None) if consistent(rates, 1e-6) else (np.nan, "solver_disagreement")


def decide(kind, metric, levels, vd):
    """Use finer regulator solutions where necessary and independently cross-check follower integration methods."""
    pairs = REVIEW_PAIRS if kind == "ldo" else (REVIEW_PAIRS[0], SLEW_PAIR)
    if not set(pairs[0]) <= levels.keys() or levels.keys() - {level for pair in pairs for level in pair}:
        raise ValueError("unknown or missing timing settings")
    initial = [s for level in pairs[0] for s in levels[level]]
    value, reason = verdict(metric, initial, vd)
    for pair in pairs[1:]:
        retry = kind == "opamp" or reason == "solver_disagreement"
        present = set(pair) & levels.keys()
        if (present and present != set(pair)) or retry != bool(present):
            raise ValueError("missing or unexpected timing refinement")
        if retry:
            samples = [s for level in pair for s in levels[level]]
            if kind == "opamp" and reason != "solver_disagreement":
                samples = initial + samples
            value, reason = verdict(metric, samples, vd)
    return value, reason


def apply_review(repo, work, ds, folder, manifest, run):
    models, roots = inventory(repo, read(repo / "configs/pilot.json"), spice_only=True)
    pins = {kit: info["sha256"] for kit, info in models.items()}
    verify_simulation_pins(pins, ds.load("models"))
    evidence, samples, population = [], [], {}
    for kind, metrics in TARGETS.items():
        test = "ldo_load" if kind == "ldo" else "opamp_step"
        rows = ds.table(kind)
        audit = pd.read_csv(ds.file(kind, audit=True), float_precision="round_trip", low_memory=False)
        if not rows[KEYS].equals(audit[KEYS]) or "timing_review" in manifest:
            raise ValueError("unexpected source tables for timing review")
        wanted = {(i, m) for m in metrics for i in audit.index[audit[m + "_reason"].eq("solver_disagreement")]}
        if not wanted:
            continue
        seen = set()
        for case in batches(repo, work, ds, test, run, models, roots, verify=True, disputed_only=True):
            tag, _, _, vd, batch, count, _, _ = case
            readings, jobs = checks(work / "runs/hspice" / run, case, verify=True, disputed_only=True)
            evidence.extend(jobs)
            for rid, i in enumerate(batch.index[:count], 1):
                for metric in metrics:
                    if (i, metric) not in wanted:
                        continue
                    seen.add((i, metric))
                    original = rows.loc[i, KEYS].to_dict()
                    probes = {}
                    for (level, order), result in readings.items():
                        if rid not in result:
                            continue
                        part = {k: result[rid][k] for k in PROBES[kind] if k in result[rid]}
                        probes.setdefault(level, []).append(part)
                        samples.append(dict(original, category=kind, metric=metric, batch_id=f"{tag}-{level}-{order}",
                                            row_id=rid, **part))
                    value, reason = decide(kind, metric, probes, vd)
                    rows.at[i, metric] = value
                    audit.at[i, metric + "_reason"] = reason if reason else np.nan
        if seen != wanted:
            raise ValueError(f"incomplete {kind} timing review")
        population[kind] = key(sorted((rows.at[i, "design_id"], rows.at[i, "condition_id"], m) for i, m in wanted))
        affected = set(rows.loc[[i for i, _ in wanted], "topology"])
        selected = rows.topology.isin(affected)
        links = retune(kind, rows[selected], ds.variables(kind))
        audit.loc[selected, links.columns] = links
        write_table(rows, folder / ds.file(kind).name)
        write_table(audit, folder / ds.file(kind, audit=True).name)
    if not population:
        raise ValueError("no disputed timing measurements to review")
    pd.DataFrame(evidence).to_csv(folder / "timing_review_checks.csv", index=False)
    fields = [*KEYS, "category", "metric", "batch_id", "row_id", *PROBES["ldo"], *PROBES["opamp"]]
    write_table(pd.DataFrame(samples, columns=fields), folder / "timing_review_samples.csv.gz")
    archive = work / "runs/hspice" / run / "incomplete"
    interrupted = []
    completed = {job["batch_id"]: job for job in evidence}
    for directory in sorted(archive.glob("*/*")):
        batch = directory.parent.name
        if batch not in completed:
            continue
        files = {p.name: digest(p) for p in directory.iterdir() if p.name in
                 {"deck.sp", "rows.csv", "result.mt0", "result.lis", "console.log", "attempt.json"}}
        if files.get("deck.sp") != completed[batch]["deck_sha256"] or files.get("rows.csv") != completed[batch]["rows_sha256"]:
            raise ValueError(f"interrupted timing attempt has different inputs from its replacement in {batch}")
        interrupted.append(dict(batch_id=batch, path=str(directory.relative_to(archive.parent)), sha256=files))
    manifest["timing_review"] = dict(run=run, population=population, models=pins, interrupted=interrupted)


def publish(repo, work, run, staged, jobs):
    for phase in PHASES:
        ds = Dataset(phase, work / "data/releases")
        folder = staged / phase
        shutil.copytree(ds.folder, folder)
        if phase == "phase1":
            apply_review(repo, work, ds, folder, ds.manifest, run)
            finish(folder, ds.manifest, jobs)


def verify_review(folder, info, kind, rows, audit):
    """Verify current targets, then reconstruct the inputs used by the historical sizing search."""
    events = pd.read_csv(folder / "timing_review_checks.csv")
    interrupted = info.get("interrupted", [])
    attempts = [attempt["path"] for attempt in interrupted]
    if len(set(attempts)) != len(attempts) or {a["batch_id"] for a in interrupted} - set(events.batch_id):
        raise ValueError("unmatched interrupted timing attempt")
    test = "ldo_load" if kind == "ldo" else "opamp_step"
    events = events[events.bench.eq(test)].set_index("batch_id", verify_integrity=True)
    hashes = ["deck_sha256", "rows_sha256", "raw_sha256", "listing_sha256"]
    if (events.empty or not events.run_id.eq(info["run"]).all() or not events.engine.eq("hspice").all()
            or events.version.nunique(dropna=False) != 1 or events.version.isna().any()
            or any(not events[h].str.fullmatch("[0-9a-f]{64}", na=False).all() for h in hashes)):
        raise ValueError(f"invalid {kind} timing review evidence")
    for attempt in interrupted:
        if attempt["batch_id"] in events.index:
            job = events.loc[attempt["batch_id"]]
            if attempt["sha256"].get("deck.sp") != job.deck_sha256 or attempt["sha256"].get("rows.csv") != job.rows_sha256:
                raise ValueError("interrupted timing input differs from the accepted repeat")
    data = pd.read_csv(folder / "timing_review_samples.csv.gz", float_precision="round_trip")
    samples = data[data.category.eq(kind)].copy()
    samples[["tag", "level", "order"]] = samples.batch_id.str.rsplit("-", n=2, expand=True)
    identity = KEYS + ["metric"]
    if (samples.empty or samples.duplicated([*identity, "level", "order"]).any()
            or key(sorted(samples[identity].drop_duplicates().itertuples(index=False, name=None))) != info["population"][kind]
            or set(samples.batch_id) != set(events.index) or not samples.metric.isin(TARGETS[kind]).all()):
        raise ValueError(f"incomplete {kind} timing review")
    pre_rows, pre_audit = rows.copy(), audit.copy()
    for metric in samples.metric.unique():
        column = metric + "_reason"
        pre_audit[column] = pre_audit[column].astype(object)
    indices = pd.Series(rows.index, index=pd.MultiIndex.from_frame(rows[KEYS]))
    for (tag, level), block in samples.groupby(["tag", "level"]):
        ordered = {}
        for order in ("batch", "reverse", "single"):
            part = block[block.order.eq(order)][[*KEYS, "row_id"]].drop_duplicates()
            rid = part.row_id.to_list()
            job = events.loc[f"{tag}-{level}-{order}"]
            if (part.row_id.duplicated().any() or len(rid) + int(order != "single") != job.rows
                    or part.duplicated(KEYS).any()):
                raise ValueError(f"misaligned timing row map for {job.name}")
            ordered[order] = sorted(rid)
        if ordered["batch"] != ordered["reverse"] or ordered["single"] != ordered["batch"][:1]:
            raise ValueError(f"missing timing replicas for {tag}")
    for (design, cid, metric), s in samples.groupby(identity, sort=False):
        i = indices.loc[(design, cid)]
        row = rows.loc[i]
        rid, = s.row_id.unique()
        tag, = s.tag.unique()
        prefix = f"{row.topology}-{row.pdk}-{row.corner}-{row.temperature_c}-"
        if not tag.startswith(prefix) or not tag.endswith("-" + test) or rid < 1:
            raise ValueError(f"wrong timing replicate for {design}/{cid}")
        probes = {}
        for level, block in s.groupby("level", sort=False):
            fields = block[list(PROBES[kind])].to_dict("records")
            probes[level] = [{k: v for k, v in r.items() if pd.notna(v)} for r in fields]
        for pair in (REVIEW_PAIRS if kind == "ldo" else (REVIEW_PAIRS[0], SLEW_PAIR)):
            chosen = s[s.level.isin(pair)]
            orders = ("batch", "reverse", "single") if chosen.order.eq("single").any() else ("batch", "reverse")
            if not chosen.empty and set(chosen.batch_id) != {f"{tag}-{l}-{o}" for l in pair for o in orders}:
                raise ValueError(f"incomplete resolution pair for {design}/{cid}")
        value, reason = decide(kind, metric, probes, row.vdd_v)
        observed = audit.at[i, metric + "_reason"]
        if not ((pd.isna(row[metric]) and np.isnan(value) and observed == reason)
                or (row[metric] == value and pd.isna(observed) and reason is None)):
            raise ValueError(f"unconfirmed {kind} {metric} in {design}/{cid}")
        pre_rows.at[i, metric] = np.nan
        pre_audit.at[i, metric + "_reason"] = "solver_disagreement"
    return pre_rows, pre_audit
