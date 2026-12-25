"""Replay rail-limited DC checks and extend only previously unmeasured targets."""

from concurrent.futures import ProcessPoolExecutor
import shutil

import numpy as np
import pandas as pd

from anakim.dataset.phases import Dataset
from anakim.dataset.release import read
from anakim.dataset.updates import finish, rounded, write_table
from anakim.design.retune import retune
from anakim.pdk.catalog import digest, inventory
from anakim.simulation.range_check import BENCHES, KEYS, cases, detail, evaluate, targets


def evidence(folder, name):
    path = folder / name
    a = read(path / "attempt.json")
    return dict(run_id=folder.name, batch_id=name, engine=a["engine"], version=a["version"],
                rows=len(a["row_ids"]), deck_sha256=a["deck_sha256"], rows_sha256=digest(path / "rows.csv"),
                raw_sha256=digest(path / "result.ms0"), listing_sha256=digest(path / "result.lis"))


def replay_case(folder, case, wanted):
    tag, _, batch, count, _, _, vd = case
    use, found, samples = detail(folder, case, wanted, verify=True)
    evidence_names = [tag + "-scan"]
    if use:
        evidence_names.extend([tag + "-batch", tag + "-reverse"])
    records = {}
    for i, idx in enumerate(batch.index[:count], 1):
        r = records[idx] = dict(range_batch=tag, range_row_id=i)
        for metric, indices in wanted.items():
            if idx in indices:
                r[f"range_{metric}_outcome"] = "unbracketed"

    def update(entries, values, parts):
        retry = []
        for rid, item in enumerate(entries, 1):
            idx, metric, _, _ = item
            outcome, coarse, value = evaluate(item, rid, tag, vd, found, values, parts)
            if outcome == "dc_grid_disagreement":
                retry.append(item)
            prefix = "range_" + metric
            record = records[idx]
            record[prefix + "_row_id"] = rid
            record[prefix + "_parts"] = parts
            record[prefix + "_outcome"] = outcome
            if outcome == "recovered":
                record[prefix + "_coarse"] = coarse
                record[metric] = value
        return retry

    retry = update(use, samples, 20)
    if retry:
        focused, _, finer = detail(folder, case, wanted, tighten=True, verify=True)
        if focused != retry:
            raise ValueError(f"unexpected refinement in {tag}")
        update(focused, finer, 80)
        evidence_names.extend([tag + "-tight-batch", tag + "-tight-reverse"])
    return records, [evidence(folder, name) for name in evidence_names]


def apply_range(ds, kind, rows, audit, wanted, checks):
    """Restore checked values only. Never move measurements between designs."""
    if not rows[KEYS].equals(audit[KEYS]) or set(checks.index) != set().union(*wanted.values()):
        raise ValueError(f"wrong rows in {kind} DC extension")
    prior = ds.manifest.get("dc_range_run")
    for metric, indices in wanted.items():
        state = checks["range_" + metric + "_outcome"].dropna()
        if set(state.index) != indices:
            raise ValueError(f"wrong population for {metric}")
        values = rounded(checks.pop(metric).dropna())
        if not values.index.equals(state.index[state.eq("recovered")]):
            raise ValueError(f"unconfirmed {metric} in {kind}")
        original = rows.loc[state.index, metric].dropna()
        if len(original) and (not prior or not original.equals(values.reindex(original.index))):
            raise ValueError(f"refusing to overwrite a measured {metric}")
        rows.loc[values.index, metric] = values
        audit.loc[values.index, metric + "_reason"] = np.nan
        unresolved = state[~state.isin(["recovered", "unbracketed"])]
        audit.loc[unresolved.index, metric + "_reason"] = unresolved
        print(kind, metric, state.value_counts().to_dict(), flush=True)
    audit[checks.columns] = checks
    links = retune(kind, rows, ds.variables(kind))
    audit[links.columns] = links


def extend_category(repo, work, ds, kind, run_id, output, jobs):
    _, _, bench = BENCHES[kind]
    models, roots = inventory(repo, read(repo / "configs/pilot.json"), spice_only=True)
    folder = work / "runs/hspice" / run_id
    wanted = targets(ds, kind)
    records, registry = [], []
    with ProcessPoolExecutor(jobs) as pool:
        tasks = []
        for case in cases(repo, work, ds, kind, run_id, models, roots, verify=True):
            subset = {name: indices.intersection(case[2].index) for name, indices in wanted.items()}
            tasks.append(pool.submit(replay_case, folder, case, subset))
        for task in tasks:
            changes, attempts = task.result()
            records.append(pd.DataFrame.from_dict(changes, orient="index"))
            registry.extend(attempts)
    checks = pd.concat(records, verify_integrity=True).sort_index()
    rows = ds.table(kind)
    audit = pd.read_csv(ds.file(kind, audit=True), float_precision="round_trip", low_memory=False)
    apply_range(ds, kind, rows, audit, wanted, checks)
    write_table(rows, output / ds.file(kind).name)
    write_table(audit, output / ds.file(kind, audit=True).name)
    pd.DataFrame(registry).to_csv(output / "dc_checks.csv", index=False)
    path = f"circuits/{kind}/shared/{bench}"
    return dict(ds.manifest, dc_range_run=run_id, benches={**ds.manifest["benches"], path: digest(repo / path)})


def extend_dc(repo, work, releases, run_id, output, jobs):
    """Build both datasets in a staging directory and regenerate counts and file pins."""
    with ProcessPoolExecutor(min(jobs, 2)) as pool:
        tasks = {}
        for kind, (phase, _, _) in BENCHES.items():
            ds = Dataset(phase, releases)
            shutil.copytree(ds.folder, output / phase)
            tasks[phase] = pool.submit(extend_category, repo, work, ds, kind, run_id, output / phase, max(1, jobs // 2))
        for phase, task in tasks.items():
            finish(output / phase, task.result(), jobs)
