"""Replay impedance and noise sweeps and join them to the original DC observations."""

from collections import Counter
from concurrent.futures import ThreadPoolExecutor
import hashlib
import re
import shutil

import numpy as np
import pandas as pd

from anakim.dataset.files import original_models
from anakim.dataset.phases import Dataset, IDENTITY, PHASES
from anakim.dataset.release import read
from anakim.dataset.updates import finish, write_table
from anakim.pdk.catalog import digest, verify_simulation_pins
from anakim.performance.arrays import PORT, SPAN, array_targets, dc_points
from anakim.simulation.array_ports import prepare
from anakim.simulation.performance import agrees, collect, floor, staged_deck, verify_inputs
from anakim.simulation.scale import PARAMS
from anakim.simulation.sweep import render_sweep, variants

KEYS = ["design_id", "condition_id"]
LINK = ["port_run_id", "port_batch", "port_row_id"]


def readings_hash(rows):
    """Bind accepted physical readings to the DC observation and HSPICE row order."""
    h = hashlib.sha256()
    for design, cid in rows[KEYS].itertuples(index=False, name=None):
        h.update(bytes.fromhex(design) + bytes.fromhex(cid))
    h.update(rows[list(PORT.values())].to_numpy(dtype=">f8").tobytes())
    return h.hexdigest()


def rejected_attempts(folder, reuse, task, pilot):
    """Retain prior failures with the same mapped inputs and stimulus, including solver-only retries."""
    test, group, _, cell, deck, offset, cid = task
    rows = cell[cell.split.eq("train")].iloc[:3] if pilot else cell
    ids = dict(enumerate(rows[KEYS].to_dict("records"), 1))
    inputs = dict(enumerate(rows[PARAMS].to_dict("records"), 1))
    orders = variants(inputs) if pilot else {"batch": inputs, "reverse": dict(reversed(inputs.items()))}
    prefix = "-".join(map(str, (*group[:4], offset, "port")))
    for run in reuse:
        for order, batch in orders.items():
            path = folder.parent / run / f"{prefix}-{order}"
            saved = path / "attempt.json"
            listing = path / "result.lis"
            if not all(f.is_file() for f in (path / "deck.sp", path / "rows.csv", listing)):
                continue
            a = read(saved) if saved.is_file() else None
            if a and (a["status"] == "completed" or a["row_ids"] != list(batch)):
                continue
            old = (path / "deck.sp").read_text()
            expected = staged_deck(render_sweep(deck, batch), path)
            solver = r"(?m)^\.option kcltest=1 .*$"
            if re.sub(solver, "", old) != re.sub(solver, "", expected):
                continue
            deck_hash = digest(path / "deck.sp")
            if a:
                verify_inputs(path, old, batch, "ac", ids, a)
            else:
                expected_rows = [dict(run_id=run, batch_id=path.name, row_id=i, **ids[i], **params)
                                 for i, params in batch.items()]
                mapped = pd.read_csv(path / "rows.csv", float_precision="round_trip")
                if not pd.DataFrame(expected_rows).equals(mapped):
                    raise ValueError(f"changed interrupted array mapping {path}")
            raw = path / "result.ma0"
            version = re.search(r"HSPICE -- (\S+ \S+) ", listing.read_text(errors="replace"))[1]
            yield dict(kind=test, run_id=run, batch_id=path.name, rows=len(batch), version=version,
                       deck_sha256=deck_hash, mapping_sha256=digest(path / "rows.csv"),
                       raw_sha256=digest(raw if raw.exists() else listing), status="rejected" if a else "unrecorded")


def replay_run(repo, work, run, pilot, jobs):
    folder = work / "runs/hspice" / run
    tasks, pins = prepare(repo, work, run, pilot, verify=True)
    record = read(folder / "run.json")
    if not record["complete"] or record["errors"] or any(record[k] != v for k, v in pins.items()):
        raise ValueError(f"incomplete or changed port measurements in {run}")

    def replay_task(task):
        test, _, _, cell, _, _, cid = task
        evidence = []
        raw = collect(folder, *task[:-1], pilot, [*record["reuse"], run], evidence=evidence, corrections=[])
        rows = cell.loc[cell.split.eq("train")].iloc[:3] if pilot else cell
        if pilot:
            raw = []
            for i in range(1, 4):
                entry, = [e for e in evidence if e["batch_id"].endswith(f"-single-{i}")]
                path = folder.parent / entry["run_id"] / entry["batch_id"] / "attempt.json"
                raw.append(read(path)["results"][str(i)])
            raw = pd.DataFrame(raw, index=rows.index)
        if (set(raw) != PORT.keys() or not np.isfinite(raw).all().all() or raw.le(0).any().any()):
            raise ValueError(f"unresolved port reading in {test} {cid}")
        values = rows[KEYS].join(raw.rename(columns=PORT))
        primary, = [e for e in evidence if e.get("status", "completed") == "completed"
                    and e["batch_id"].endswith("-batch") and "-finer-" not in e["batch_id"]]
        values = values.assign(port_run_id=primary["run_id"], port_batch=primary["batch_id"],
                               port_row_id=np.arange(1, len(rows)+1))
        evidence.extend(rejected_attempts(folder, record["reuse"], task, pilot))
        for e in evidence:
            path = folder.parent / e["run_id"] / e["batch_id"]
            e.update(condition_id=cid, stage="pilot" if pilot else "grid", engine="hspice",
                     status=e.get("status", "completed"), listing_sha256=digest(path / "result.lis"),
                     readings_sha256=readings_hash(values) if e is primary and not pilot else "")
            e["rows_sha256"] = e.pop("mapping_sha256")
        return values, evidence

    with ThreadPoolExecutor(jobs) as pool:
        parts = list(pool.map(replay_task, tasks))
    frame = pd.concat([v for v, _ in parts]).set_index(KEYS, verify_integrity=True)
    return record, frame, pd.DataFrame(e for _, proof in parts for e in proof)


def publish(repo, work, run, pilot, staged, jobs, timing=None):
    qualified, reference, trials = replay_run(repo, work, pilot, True, jobs)
    record, values, sweeps = replay_run(repo, work, run, False, jobs)
    if any(qualified[k] != record[k] for k in ("inputs", "models", "assignments")):
        raise ValueError("array port pilot and production populations differ")
    actual = values.loc[reference.index]
    tolerances = {col: floor(probe) for probe, col in PORT.items()}
    for a, b in zip(reference[list(PORT.values())].to_dict("records"), actual[list(PORT.values())].to_dict("records")):
        if not agrees(a, b, tolerances):
            raise ValueError("standalone and production array measurements disagree")
    evidence = pd.concat([trials, sweeps], ignore_index=True)
    for phase in PHASES:
        ds = Dataset(phase, work / "data/releases")
        folder = staged / phase
        if "array_ports" in ds.manifest:
            raise ValueError(f"array ports already published in {phase}")
        shutil.copytree(ds.folder, folder)
        m = ds.manifest
        m["array_ports"] = dict(run=run, pilot=pilot, reuse=record["reuse"], pilot_reuse=qualified["reuse"],
                                models=record["models"])
        m["benches"].update(record["inputs"])
        cids = set()
        for kind in set(ds.categories) & SPAN.keys():
            rows = ds.table(kind)
            audit = pd.read_csv(ds.file(kind, audit=True), float_precision="round_trip")
            if not rows[KEYS].equals(audit[KEYS]):
                raise ValueError(f"unaligned DC results in {kind}")
            added = values.loc[pd.MultiIndex.from_frame(rows[KEYS])].set_axis(rows.index)
            cids.update(rows.condition_id.unique())
            rows = rows.join(dc_points(kind, audit, rows.vdd_v)).join(added[list(PORT.values())])
            fields = [*IDENTITY, *ds.variables(kind)]
            write_table(rows[[*fields, *array_targets(kind), "functionality"]], folder / ds.file(kind).name)
            write_table(audit.join(added[LINK]), folder / ds.file(kind, audit=True).name)
        evidence[evidence.condition_id.isin(cids)].to_csv(folder / "array_port_checks.csv", index=False)
        if timing and phase == "phase1":
            from anakim.dataset.timing_review import apply_review
            apply_review(repo, work, ds, folder, m, timing)
        finish(folder, m, jobs)


def verify_ports(ds):
    info = ds.manifest["array_ports"]
    models = original_models(ds.manifest, ds.load("models"))
    verify_simulation_pins(info["models"], models)
    jobs = pd.read_csv(ds.folder / "array_port_checks.csv", keep_default_na=False)
    hashes = ["deck_sha256", "rows_sha256", "raw_sha256", "listing_sha256"]
    if (jobs.duplicated(["run_id", "batch_id"]).any() or not jobs.engine.eq("hspice").all()
            or jobs.version.nunique() != 1 or not jobs.version.astype(bool).all()
            or not jobs.status.isin(["completed", "rejected", "unrecorded"]).all()
            or any(not jobs[k].str.fullmatch("[0-9a-f]{64}").all() for k in hashes)):
        raise ValueError("invalid array port evidence")
    for stage, run, reuse in (("grid", "run", "reuse"), ("pilot", "pilot", "pilot_reuse")):
        selected = jobs.stage.eq(stage)
        if not jobs.loc[selected, "run_id"].isin([info[run], *info[reuse]]).all():
            raise ValueError(f"unknown {stage} array run")
    by_id = jobs.set_index(["run_id", "batch_id"], verify_integrity=True)
    seen = set()
    points = ds.load("conditions")
    trials = Counter()
    for kind in set(ds.categories) & SPAN.keys():
        rows = ds.table(kind, [*KEYS, *LINK, *PORT.values()])
        if "extension" in ds.manifest:
            rows = rows[rows.condition_id.map(lambda cid: points[cid]["pdk"]).isin(models)]
        if rows.isna().any().any():
            raise ValueError(f"missing array port results in {kind}")
        for (run, batch), part in rows.groupby(LINK[:2]):
            part = part.sort_values("port_row_id")
            cid, = part.condition_id.unique()
            p, job = points[cid], by_id.loc[(run, batch)]
            prefix = f"{p['topology']}-{p['pdk']}-{p['corner']}-{p['temperature_c']}-"
            if (job.condition_id != cid or job.kind != kind + "_port" or job.stage != "grid"
                    or job.status != "completed" or not batch.startswith(prefix) or not batch.endswith("-batch")
                    or not np.array_equal(part.port_row_id, np.arange(1, job.rows + 1))
                    or readings_hash(part) != job.readings_sha256):
                raise ValueError(f"unverified port readings in {run}/{batch}")
            seen.add((run, batch))
            if p["temperature_c"] == 25:
                trials[cid] = 5
    if (set(by_id.index[by_id.stage.eq("grid") & by_id.readings_sha256.ne("")]) != seen
            or Counter(jobs.loc[jobs.stage.eq("pilot") & jobs.status.eq("completed"), "condition_id"]) != trials):
        raise ValueError("missing port batches or qualification cells")
    for (cid, stage), events in jobs.groupby(["condition_id", "stage"]):
        if stage not in ("pilot", "grid"):
            raise ValueError("unexpected port measurement stage")
        good = events[events.status.eq("completed")].set_index("batch_id", verify_integrity=True)
        for attempt in events[events.status.ne("completed")].itertuples():
            prefix, order = attempt.batch_id.rsplit("-", 1)
            matches = good.reindex([attempt.batch_id, f"{prefix}-balanced-{order}"])
            if not (matches.rows.eq(attempt.rows) & matches.kind.eq(attempt.kind)).any():
                raise ValueError(f"missing replacement port attempt for {attempt.batch_id}")
        for name, job in good.iterrows():
            if name.endswith("-batch"):
                other = name.removesuffix("-batch") + "-reverse"
                if other not in good.index or job.rows != good.loc[other, "rows"]:
                    raise ValueError(f"missing reversed port sweep for {name}")
        if stage == "pilot":
            p = points[cid]
            prefix = f"{p['topology']}-{p['pdk']}-{p['corner']}-{p['temperature_c']}-0-port-"
            expected = {prefix+t: n for t, n in (("single-1", 1), ("single-2", 1), ("single-3", 1),
                                                   ("batch", 3), ("reverse", 3))}
            if good.rows.to_dict() != expected:
                raise ValueError(f"incomplete port qualification at {cid}")
