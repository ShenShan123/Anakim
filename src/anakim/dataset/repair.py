"""Replay signed supply thresholds and independently confirmed operating points."""

from collections import defaultdict
from concurrent.futures import ProcessPoolExecutor, ThreadPoolExecutor
import csv
import hashlib
import math
import shutil

import numpy as np
import pandas as pd

from anakim.dataset.performance import TARGETS, optimized_settings
from anakim.dataset.phases import PHASES, Dataset
from anakim.dataset.release import read
from anakim.dataset.updates import rounded, supplement, write_table
from anakim.design.retune import retune
from anakim.pdk.catalog import digest
from anakim.performance.interfaces import agrees, metrics
from anakim.performance.metrics import dropout, lowest_supply
from anakim.simulation.dc_review import KEYS, METRICS, followups
from anakim.simulation.performance import RAW, disputed, raised_gmin, replay
from anakim.simulation.qualification import write_json
from anakim.simulation.sweep import measurements


def supply_pair(work, records, conditions):
    """Decode both pinned sweeps, including their original row maps and design parameters."""
    pair = []
    for record in records:
        path = work / "runs/hspice" / record.run_id / record.batch_id

        def checked(name, expected):
            data = (path / name).read_bytes()
            if hashlib.sha256(data).hexdigest() != expected:
                raise ValueError(f"changed {path / name}")
            return data.decode()

        checked("deck.sp", record.deck_sha256)
        mapping = list(csv.DictReader(checked("rows.csv", record.rows_sha256).splitlines()))
        params, ids = {}, {}
        for row in mapping:
            rid = int(row.pop("row_id"))
            if (rid in ids or row.pop("run_id") != record.run_id or row.pop("batch_id") != record.batch_id):
                raise ValueError(f"invalid sweep mapping in {path}")
            ids[rid] = tuple(row.pop(k) for k in KEYS)
            params[rid] = {k: float(v) for k, v in row.items()}
        if len(ids) != record.rows or set(ids) != set(range(1, len(ids) + 1)):
            raise ValueError(f"incomplete sweep in {path}")
        temps = {conditions[cid]["temperature_c"] for did, cid in ids.values()}
        temp, = temps
        raw = checked("result.ms0", record.raw_sha256)
        if f"VERSION='{record.version}'" not in raw.splitlines()[0]:
            raise ValueError(f"changed simulator version in {path}")
        fields = [f"s{i}" for i in range(21)]
        values = measurements(raw, params, fields, temp)
        pair.append((ids, params, values))
    (ids, params, first), (other, variables, second) = pair
    if ids != other or params != variables or list(ids) != list(reversed(other)):
        raise ValueError(f"misaligned reverse sweep in {path}")
    index = pd.MultiIndex.from_tuples(list(ids.values()), names=KEYS)
    a, b = [np.array([[s[r][f] for f in fields] for r in ids]) for s in (first, second)]
    if not np.all(np.abs(a - b) <= np.maximum(1e-6, .001 * np.maximum(abs(a), abs(b)))):
        raise ValueError(f"disputed supply sweep in {path}")
    return pd.DataFrame(a, index=index, columns=fields).join(pd.DataFrame(list(params.values()), index=index))


def supply_values(work, ds, kind, rows, jobs, *, optimized=False):
    """Recompute the one affected quantity at the original sizing, without changing eligibility."""
    name = "optimization_checks" if optimized else "attempts"
    register = pd.read_csv(ds.folder / f"{name}.csv", low_memory=False)
    register = register[register.bench.eq(kind + "_supply")]
    records = {(r.run_id, r.batch_id): r for r in register.itertuples()}
    pairs = [(r, records[v, b.removesuffix("-batch") + "-reverse"])
             for (v, b), r in records.items() if b.endswith("-batch")]
    if len(pairs) * 2 != len(register) or ("status" in register and not register.status.eq("completed").all()):
        raise ValueError(f"incomplete {kind} supply evidence")
    conditions = ds.load("conditions")
    with ThreadPoolExecutor(jobs) as pool:
        raw = pd.concat(pool.map(lambda p: supply_pair(work, p, conditions), pairs), verify_integrity=True)
    actual = rows.set_index(KEYS, verify_integrity=True)
    if not optimized and len(raw) != len(actual):
        raise ValueError(f"unexpected {kind} sweep size")
    raw = raw.loc[actual.index]
    for name in ds.variables(kind):
        if not raw[name].eq(actual[name]).all():
            raise ValueError(f"changed {kind} supply sizing for {name}")
    if optimized:
        for name in ds.manifest["optimization_variables"].get(kind, {}):
            if not raw[name].fillna(actual[name]).eq(actual[name]).all():
                raise ValueError(f"changed optimized {kind} sizing for {name}")
    metric = "dropout_v" if kind == "ldo" else "min_supply_v"
    values = pd.Series(index=actual.index, dtype=float)
    for vd, group in actual.groupby("vdd_v"):
        part = raw.loc[group.index, [f"s{i}" for i in range(21)]]
        if kind == "ldo":
            if not np.allclose(part.s20, .7 * vd + group.output_error_v, rtol=0, atol=1e-7):
                raise ValueError("wrong nominal LDO output")
            values.loc[group.index] = dropout(part.to_numpy(), vd)
        else:
            values.loc[group.index] = lowest_supply(part.to_numpy(), vd, .05)
    if not values.notna().equals(actual[metric].notna()):
        raise ValueError(f"changed {kind} supply eligibility")
    return values if optimized else rounded(values)


def confirmed_values(test, vd, readings):
    """Require two sweep orders at both limits and an independent final single."""

    required = ["tight-batch", "tight-reverse", "fine-batch", "fine-reverse", "single"]
    if set(readings) != set(required):
        raise ValueError(f"incomplete {test} confirmation")
    single = readings["single"]
    if test == "differential_functional":
        if not all(agrees("differential", vd, single, x) for x in readings.values()):
            raise ValueError("disputed differential transient")
        return metrics("differential", single, vd)
    name, span = METRICS[test]
    values = supplement(test, pd.DataFrame.from_records([readings[k] for k in required]), vd)[name]
    if (not np.isfinite(values).all() or any(disputed(single, x) for x in readings.values())
            or not math.isclose(values.min(), values.max(), rel_tol=.001, abs_tol=1e-6 / span)):
        raise ValueError(f"disputed {test} result {values.tolist()}")
    return {name: float(f"{values.iloc[-1]:.8g}")}


def replay_points(repo, work, datasets, version):
    """Rebuild the selection from the two independent screens, replay each raw measurement."""

    folder = work / "runs/hspice" / version
    screens = read(folder / "run.json")["screens"]
    if any(not s or "/" in s or s in (".", "..") for s in screens):
        raise ValueError("invalid DC screen IDs")
    probes, metadata, checks = defaultdict(dict), {}, []
    for case in followups(repo, work, datasets, screens):
        test, name, deck, inputs, fields, temp, analysis, ids, batch, selected, evidence = case
        path = folder / name
        results = replay(path, deck, inputs, fields, temp, analysis, ids, ())
        if raised_gmin(path):
            raise ValueError(f"raised GMINDC in {name}")
        attempt = read(path / "attempt.json")
        checks.append(dict(kind=test, run_id=version, batch_id=name, rows=len(inputs), version=attempt["version"],
                           deck_sha256=digest(path / "deck.sp"), mapping_sha256=digest(path / "rows.csv"),
                           raw_sha256=digest(path / RAW[analysis]), listing_sha256=digest(path / "result.lis")))
        if len(inputs) == 1:
            prefix, level, _, _ = name.rsplit("-", 3)
            label = "single"
        else:
            prefix, level, order = name.rsplit("-", 2)
            label = level + "-" + order
        for rid, result in results.items():
            if rid > len(selected):  # control
                continue
            key = (test, selected[rid - 1])
            probes[key][label] = result
            metadata[key] = (prefix, rid, ids[rid], batch.vdd_v.iloc[0])
    changes = []
    for (test, idx), readings in probes.items():
        prefix, rid, ids, vd = metadata[test, idx]
        try:
            values = confirmed_values(test, vd, readings)
        except ValueError as err:
            raise ValueError(f"{prefix} row {rid}: {err}") from err
        changes.append((test, idx, prefix, rid, ids, values))
    if not checks or len({a["version"] for a in checks + evidence}) != 1:
        raise ValueError("absent checks or mismatched HSPICE versions")
    return changes, pd.DataFrame(evidence + checks).rename(columns={"mapping_sha256": "rows_sha256", "kind": "bench"})


def apply_points(kind, rows, audit, changes):
    """Only the remeasured bench can replace its own targets and probes."""

    records = []
    for test, idx, prefix, rid, ids, values in changes:
        if test.split("_")[0] != kind:
            continue
        if (any(rows.at[idx, k] != ids[k] or audit.at[idx, k] != ids[k] for k in KEYS)
                or rows.at[idx, "pdk"] != "freepdk3"):
            raise ValueError(f"wrong observation for {prefix} row {rid}")
        for name, new in values.items():
            if name == "specification":
                continue
            data = rows if name in TARGETS[kind] or name == "functionality" else audit
            old = data.at[idx, name]
            if pd.isna(old) or (name != "functionality" and not np.isfinite(new)):
                raise ValueError(f"invalid correction for {prefix} {name}")
            data.at[idx, name] = new
            records.append(dict(category=kind, **ids, bench=test, batch=prefix, row_id=rid,
                                field=name, original=old, confirmed=new))
    return records


def publish(releases, output, datasets, version, proof, supplies, jobs):
    """Stage corrections in the two existing releases. All masks and assignments must survive."""

    changes, evidence = proof
    with ProcessPoolExecutor(jobs) as pool:
        for phase, ds in datasets.items():
            stage = output / phase
            shutil.copytree(releases / phase, stage)
            records, counts, tasks = [], {}, []
            for kind in ds.categories:
                points = [c for c in changes if c[0].split("_")[0] == kind]
                if not points and kind not in supplies:
                    continue
                rows = ds.table(kind)
                audit = pd.read_csv(ds.file(kind, audit=True), float_precision="round_trip", low_memory=False)
                if not rows[KEYS].equals(audit[KEYS]):
                    raise ValueError(f"misaligned audit rows in {kind}")
                if kind in supplies:
                    metric = "dropout_v" if kind == "ldo" else "min_supply_v"
                    values = supplies[kind]
                    if not values.index.equals(pd.MultiIndex.from_frame(rows[KEYS])):
                        raise ValueError(f"wrong supply observation order in {kind}")
                    before = rows[metric].copy()
                    rows[metric] = values.to_numpy()
                    if not np.isfinite(rows[metric]).equals(np.isfinite(before)):
                        raise ValueError(f"wrong {kind} eligibility")
                    mask = before.notna() & before.ne(rows[metric])
                    if mask.any():
                        counts[metric] = int(mask.sum())
                        audit["original_" + metric] = before.where(mask)
                        print(kind, metric, counts[metric], "corrected", flush=True)
                    elif not points:
                        continue
                records.extend(apply_points(kind, rows, audit, points))
                if kind == "differential":
                    links = retune(kind, rows, ds.variables(kind))
                    audit[links.columns] = links
                    cells = pd.read_csv(stage / "cells.csv", float_precision="round_trip")
                    for (top, pdk), cell in rows.groupby(["topology", "pdk"]):
                        ix = cells.topology.eq(top) & cells.pdk.eq(pdk)
                        n = cell.functionality.eq("functional").sum()
                        cells.loc[ix, ["functional", "nonfunctional"]] = [n, len(cell) - n]
                    cells.to_csv(stage / "cells.csv", index=False)
                tasks.append(pool.submit(write_table, rows, stage / ds.file(kind).name))
                if kind == "differential" or kind in supplies:
                    tasks.append(pool.submit(write_table, audit, stage / ds.file(kind, audit=True).name))
            for task in tasks:
                task.result()
            checks = evidence[evidence.bench.str.split("_").str[0].isin(ds.categories)].copy()
            checks["engine"] = "hspice"
            checks.to_csv(stage / "point_checks.csv", index=False)
            pd.DataFrame(records).to_csv(stage / "point_results.csv", index=False)
            manifest = dict(ds.manifest, point_run=version, supply_corrections=counts)
            manifest["sha256"] = {p.name: digest(p) for p in sorted(stage.iterdir()) if p.name != "manifest.json"}
            write_json(stage / "manifest.json", manifest)


def repair(repo, work, releases, version, output, jobs):
    datasets = {phase: Dataset(phase, releases) for phase in PHASES}
    if any(ds.manifest.get("point_run") for ds in datasets.values()):
        raise ValueError("use the pre-audit inputs to replay the operating-point corrections")
    ds = datasets["phase1"]
    optimized = optimized_settings(ds, "ldo")
    old = optimized.set_index(KEYS).dropout_v
    checked = supply_values(work, ds, "ldo", optimized, jobs, optimized=True)
    if not np.allclose(old, checked, rtol=0, atol=1e-12):
        raise ValueError("rebuild optimized dropout measurements")
    supplies = {k: supply_values(work, ds, k, ds.table(k), jobs) for k in ("ldo", "bandgap")}
    proof = replay_points(repo, work, datasets, version)
    publish(releases, output, datasets, version, proof, supplies, jobs)


def check_points(folder, kind, rows, audit, manifest):
    """Check the reported values against the release and the five required check IDs."""
    version = manifest["point_run"]
    for metric, count in manifest["supply_corrections"].items():
        if metric not in rows:
            continue
        old = audit["original_" + metric].dropna()
        new = rows.loc[old.index, metric]
        if (len(old) != count or not np.isfinite(old).all() or not np.isfinite(new).all()
                or new.eq(old).any()):
            raise ValueError(f"invalid {metric} repair trace")
    results = pd.read_csv(folder / "point_results.csv", dtype=str)
    results = results[results.category.eq(kind)]
    if results.empty:
        return
    checks = pd.read_csv(folder / "point_checks.csv")
    hashes = ["deck_sha256", "rows_sha256", "raw_sha256"]
    if (not checks.engine.eq("hspice").all() or checks.duplicated(["run_id", "batch_id"]).any() or not checks.rows.gt(0).all()
            or checks.version.nunique(dropna=False) != 1 or checks.version.isna().any()
            or not all(checks[h].str.fullmatch("[0-9a-f]{64}", na=False).all() for h in hashes)):
        raise ValueError(f"invalid operating point register for {kind}")
    proof = checks[checks.run_id.eq(version)].set_index("batch_id")
    if (results.duplicated([*KEYS, "field"]).any()
            or not proof.listing_sha256.str.fullmatch("[0-9a-f]{64}", na=False).all()):
        raise ValueError(f"invalid operating point evidence for {kind}")
    index = pd.MultiIndex.from_frame(rows[KEYS])
    for record in results.itertuples():
        i = index.get_loc((record.design_id, record.condition_id))
        field, rid = record.field, int(record.row_id)
        value = (rows if field in rows else audit).at[i, field]
        expected = record.confirmed if field == "functionality" else float(record.confirmed)
        point = rows.loc[i]
        prefix = f"{point.topology}-{point.pdk}-{point.corner}-{point.temperature_c}-"
        if value != expected or not record.batch.startswith(prefix) or rid < 1:
            raise ValueError(f"incorrect confirmed {field} for {record.design_id}")
        for suffix in ("tight-batch", "tight-reverse", "fine-batch", "fine-reverse", f"fine-single-{rid}"):
            batch = proof.loc[record.batch + "-" + suffix]
            if batch.bench != record.bench or (batch.rows != 1 if "single" in suffix else batch.rows <= rid):
                raise ValueError(f"missing confirmation for {record.design_id}")
