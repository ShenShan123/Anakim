"""Publish new topologies in the existing category files after replaying their HSPICE sweeps."""

from collections import defaultdict
from concurrent.futures import ProcessPoolExecutor
from contextlib import nullcontext
import csv
from functools import partial
from itertools import groupby
import json
import re
import shutil

import numpy as np
import pandas as pd

from anakim.dataset.files import original_attempts, original_cells, original_models
from anakim.dataset.ota import key
from anakim.dataset.outcomes import annotate, diagnostics, validate_reasons
from anakim.dataset.performance import TARGETS
from anakim.dataset.phases import Dataset, IDENTITY, PHASES, variable_units
from anakim.dataset.release import read
from anakim.dataset.scale import append
from anakim.dataset.updates import batch_records, correction_records, derive, finish, order_hash, physical, write_table
from anakim.design import ampic, interfaces
from anakim.design.aicircuit import KINDS, RADIO, radio_graph
from anakim.design.benchmarks import graph_of
from anakim.design.blocks import SPACE as BLOCK_SPACE
from anakim.design.git_circuits import SPACE as GIT_SPACE, graph_for_git
from anakim.design.modules import SPACE as MODULE_SPACE, CANDIDATE_SPACE, system_graph
from anakim.design.retune import retune
from anakim.design.scale import tier, transistor_count
from anakim.pdk.catalog import digest, verify_simulation_pins
from anakim.performance import radio
from anakim.performance.arrays import METRICS as ARRAY_DC, PORT, SPAN, SYSTEMS, dc_points, probe_names, transfer
from anakim.performance.benchmarks import METRICS, PROBES, PUMP, RESPONSE, response
from anakim.performance.interfaces import metrics
from anakim.simulation import references
from anakim.simulation.benchmarks import (AMPLIFIERS, PAIRED, RESPONSES, SKY_SPACE, SPACE, SPACES, candidates,
                                          inputs, paired_targets, prepare, radio_subset, refinements, tests)
from anakim.simulation.git_circuits import primary as primary_test, draw
from anakim.simulation.performance import agrees, collect, floor, raised_gmin, verify_inputs
from anakim.simulation.qualification import write_json
from anakim.simulation.sweep import render_sweep

FIRST = {"ota", "buck", "bandgap", "linearizer", "shunt", "opamp", "ldo", "gainstage", "biasref", "passbank",
         "powergate", "gainbank", "currentport", *radio.AMPLIFIERS}
COLUMNS = ["design_id", "condition_id"]


def convert(kind, rows, probes):
    """Combine only readings of the same designs, PVT and test fixture."""
    vd = rows.vdd_v.iloc[0]
    base = probes[primary_test(kind)]
    if kind in SPAN:
        if not np.isfinite(base.to_numpy()).all():
            raise ValueError(f"incomplete DC measurements for {kind}")
        values = rows.join(base).join(transfer(kind, base, vd))
        if kind + "_port" in probes:
            port = probes[kind + "_port"]
            if set(port) != set(PORT) or not np.isfinite(port).all().all() or port.le(0).any().any():
                raise ValueError(f"unresolved array port measurements for {kind}")
            values = values.join(dc_points(kind, base, vd)).join(port.rename(columns=PORT))
        return values
    if kind in METRICS:
        return rows.join(list(probes.values()))
    if not np.isfinite(base.to_numpy()).all():
        raise ValueError(f"incomplete base measurements for {kind}")
    parts = [rows]
    if kind != "ota":
        parts.append(pd.DataFrame([metrics(kind, r, vd) for r in base.to_dict("records")], index=rows.index))
    details = []
    for name, raw in probes.items():
        if name.endswith("_functional"):
            continue
        details.append(diagnostics(name, raw, vd))
        parts.append(physical(name, raw.copy(), vd, rows))
    frame = derive(kind, pd.concat(parts, axis=1, verify_integrity=True))
    if kind == "bandgap" and "tempco_ppm_c" not in frame:
        frame["tempco_ppm_c"] = np.nan
    if kind == "buck":
        frame["power_ratio_valid"] = frame.power_ratio.notna()
    audit = pd.DataFrame(index=rows.index)
    annotate(kind, frame, audit, pd.concat(details, axis=1))
    for target in TARGETS[kind]:
        absent = frame[target].isna()
        if not absent.any():
            continue
        reason = target + "_reason"
        if target in ("cmrr_1khz_db", "psrr_1khz_db", "psrr_1mhz_db", "gain_db", "loop_gain_db"):
            audit[reason] = pd.Series("response_at_floor", index=frame.index).where(absent)
        if target.startswith("noise_") and reason not in audit:
            audit[reason] = pd.Series("nonpositive_noise", index=frame.index).where(absent)
        if target == "gbw_hz" and frame.gain_db.isna().any():
            audit.loc[frame.gain_db.isna(), reason] = "response_at_floor"
    # Cross-PVT spreads become eligible only after the full cell has been assembled.
    if kind not in ("ota", "bandgap"):
        validate_reasons(kind, frame, audit)
    return frame.join(audit)


def rejected_dc_batches(folder, prior_runs, task):
    """Keep failed full DC sweeps when the same inputs are retried in shorter batches."""
    test, group, params, rows, deck, start, point = task
    top, pdk, corner, temp, _ = group
    ids = dict(enumerate(rows[COLUMNS].to_dict("records"), 1))
    inputs = dict(enumerate(rows[params].to_dict("records"), 1))
    for run in prior_runs:
        for order, batch in (("batch", inputs), ("reverse", dict(reversed(inputs.items())))):
            path = folder.parent / run / f"{top}-{pdk}-{corner}-{temp}-{start}-{order}"
            if not (path / "attempt.json").is_file():
                continue
            attempt = read(path / "attempt.json")
            if attempt["status"] != "failed" or attempt["row_ids"] != list(batch):
                continue
            verify_inputs(path, render_sweep(deck, batch), batch, "dc", ids, attempt)
            raw = path / "result.ms0"
            log = path / "result.lis"
            listing = log.read_text(errors="replace")
            version = re.search(r"HSPICE -- (\S+ \S+) ", listing)[1]
            data = raw.read_text()
            if f"VERSION='{version}'" not in data or "failed" not in data.split():
                raise ValueError(f"no failed DC measurement in {path}")
            yield dict(kind=test, run_id=run, batch_id=path.name, rows=len(batch), status="rejected",
                       version=version, condition_id=point["condition_id"], elapsed_s=attempt["elapsed_s"],
                       deck_sha256=digest(path / "deck.sp"), mapping_sha256=digest(path / "rows.csv"),
                       raw_sha256=digest(raw), listing_sha256=digest(log),
                       warnings=sum("warning" in line.lower() for line in listing.splitlines()))


def replay_batch(folder, pilot, runs, task):
    """Read the raw sweep, log and retry evidence without launching a simulator."""
    test, group, params, batch, deck, start, point = task
    proof, fixes = [], []
    raw = collect(folder, test, group, params, batch, deck, start, pilot, runs,
                  evidence=proof, corrections=fixes, recover_swing=True)
    for e in proof:
        path = folder.parent / e["run_id"] / e["batch_id"]
        if pilot and raised_gmin(path):
            raise ValueError(f"invalid qualification operating point {path}")
        attempt = read(path / "attempt.json")
        e.update(condition_id=point["condition_id"], listing_sha256=digest(path / "result.lis"),
                 elapsed_s=attempt["elapsed_s"], warnings=len(attempt.get("warnings", [])))
    return raw, proof, fixes


def replay_run(repo, work, run, pilot, space, *, check_nominal=None, jobs=1):
    folder, tasks, pins, graphs = prepare(repo, work, run, pilot, replay=True, space=space)
    record = read(folder / "run.json")
    if not record["complete"] or record["errors"] or any(record[k] != v for k, v in pins.items()):
        raise ValueError(f"incomplete or changed collection {run}")
    with ProcessPoolExecutor(jobs) if jobs > 1 else nullcontext() as pool:
        frames = collect_frames(folder, tasks, record, space, pilot, check_nominal, pool.map if pool else map)
    return (*frames, graphs, record)


def collect_frames(folder, tasks, record, space, pilot, check_nominal, ordered_map):
    """Replay batches concurrently within a PVT, preserving the original row and attempt order."""
    evidence, corrections, parts, points = [], [], defaultdict(list), {}
    replay = partial(replay_batch, folder, pilot, [*record["reuse"], folder.name])
    for group, sweep in groupby(tasks, key=lambda task: task[1]):
        sweep = list(sweep)
        rows = sweep[0][3].copy()
        probes = defaultdict(list)
        settings = {k: v for k, v in record.get("settings", {}).items()
                    if k.split("/", 1)[1] == "/".join(map(str, group[:4]))}
        if space in (MODULE_SPACE, CANDIDATE_SPACE) and not pilot and settings:
            for task in sweep:
                evidence.extend(rejected_dc_batches(folder, record["reuse"], task))
        blocks = list(refinements(sweep, settings))
        for block, (raw, proof, fixes) in zip(blocks, ordered_map(replay, blocks), strict=True):
            test, _, _, batch, _, _, point = block
            probes[test].append(raw)
            evidence.extend(proof)
            corrections.extend(fixes)
            review = test == "bandgap_temp" and (group[0] == "current_sum" or space == references.SPACE)
            if not pilot and (test == primary_test(point["circuit_class"]) or test.endswith("_port") or review):
                primary, = [e for e in proof if e.get("status") != "rejected"
                            and e["batch_id"].endswith("-batch") and "-finer-" not in e["batch_id"]]
                prefix = "dc_" if review else "port_" if test.endswith("_port") else ""
                column = "port_batch" if prefix == "port_" else prefix + "batch_id"
                rows.loc[batch.index, column] = primary["batch_id"]
                rows.loc[batch.index, prefix + "run_id"] = primary["run_id"]
                if not prefix:
                    rows.loc[batch.index, "batch_warning_count"] = primary["warnings"]
                rows.loc[batch.index, prefix + "row_id"] = np.arange(1, len(batch)+1)
        if pilot:
            continue
        kind = point["circuit_class"]
        points[point["condition_id"]] = point
        rows[["row_id", "batch_warning_count"]] = rows[["row_id", "batch_warning_count"]].astype(int)
        if "port_row_id" in rows:
            rows["port_row_id"] = rows.port_row_id.astype(int)
        measures = {k: pd.concat(v, verify_integrity=True) for k,v in probes.items()}
        if check_nominal is not None and point["temperature_c"] == 25:
            check_nominal(rows, measures)
        frame = convert(kind, rows, measures)
        if "dc_row_id" in rows:
            frame["dc_row_id"] = frame.dc_row_id.astype(int)
            frame = frame.join(measures["bandgap_temp"])
        parts[kind].append(frame)
    history = batch_records(evidence)
    for name in ("condition_id", "elapsed_s", "warnings"):
        history[name] = [e[name] for e in evidence]
    return parts, points, history, correction_records(corrections, evidence)


def append_rows(rows, path):
    rows.to_csv(path, index=False, header=False, mode="a", compression=dict(method="gzip", compresslevel=6, mtime=0))
    if path.stat().st_size > 95e6:
        raise ValueError(f"{path.name} exceeds the repository limit")


def add_category(ds, folder, kind, parts, attempts, corrections):
    m = ds.manifest
    rows = pd.concat(parts, ignore_index=True)
    rows = derive(kind, rows)
    rows["stage"] = "benchmark"
    rows["specification"] = "not_run"
    rows["status"] = "completed"
    if kind in METRICS:
        rows = rows.join(response(kind, rows, rows.vdd_v))
        names = ("inp", "mir", "tail") if kind == PUMP else ("width", "mir", "vb")
        if kind == "voltageamp":
            names = ("width", "rk", "vb")
        if kind in radio.MASKS:
            masks = pd.DataFrame(index=rows.index)
            annotate(kind, rows, masks, {})
            rows = rows.join(masks)
        m["variables"][kind] = variable_units(names)
    if kind in SYSTEMS:
        m["variables"][kind] = variable_units(("width", "mir", "rk"))
    variables = m["variables"][kind]
    metrics = SYSTEMS.get(kind, ARRAY_DC) if kind in SPAN and "array_ports" not in m else TARGETS[kind]
    table = [*IDENTITY, *variables, *metrics, "functionality"]
    targets = rows[table]
    audit = rows[[*COLUMNS, *(name for name in rows if name not in table)]]
    if any(c.endswith("_reason") for c in audit):
        audit = audit.join(retune(kind, targets, variables))
    if kind in SPAN:
        audit = audit.rename(columns={"batch_id": "batch"}).drop(columns="batch_warning_count")
    if kind in ds.categories:
        prior = ds.table(kind)
        # Preserve the existing compressed members where the tabular schema is unchanged.
        # The verified copy in the staging area is independent of the live release.
        original = pd.read_csv(ds.file(kind, audit=True), nrows=0)
        if "family_group_id" not in original and kind != "ota":
            # Single-topology families use group_id directly.
            if rows.topology.nunique() != 1:
                raise ValueError("shared family needs an explicit group key")
            audit = audit.drop(columns="family_group_id")
        if set(audit) <= set(original):
            append_rows(audit.reindex(columns=original.columns), folder / f"{kind}_audit.csv.gz")
        else:
            old = pd.read_csv(ds.file(kind, audit=True), float_precision="round_trip", low_memory=False)
            write_table(pd.concat([old, audit], ignore_index=True), folder / f"{kind}_audit.csv.gz")
        append_rows(targets, folder / f"{kind}.csv.gz")
        targets = pd.concat([prior, targets], ignore_index=True)
    else:
        write_table(targets, folder / f"{kind}.csv.gz")
        write_table(audit, folder / f"{kind}_audit.csv.gz")
    m["rows_sha256"][kind] = order_hash(targets, variables)
    names = m["topologies"].setdefault(kind, [])
    names.extend(sorted(set(rows.topology) - set(names)))
    models = ds.load("models")
    jobs = attempts.groupby("topology")
    fixed = set(corrections.design_id)
    cells = []
    for (top, pdk), cell in rows.groupby(["topology", "pdk"]):
        local = jobs.get_group(top)
        events = local[local.condition_id.isin(cell.condition_id)]
        n = int(cell.functionality.eq("functional").sum())
        nominal = cell.temperature_c.eq(25) & cell.split.eq("train")
        cells.append(dict(category=kind, topology=top, pool=models[pdk]["pool"], pdk=pdk,
                          **cell.drop_duplicates("design_id").split.value_counts().to_dict(),
                          functional=n, nonfunctional=len(cell)-n, failed_attempts=events.status.ne("completed").sum(),
                          warnings=events.warnings.sum(), warning_attempts=events.warnings.gt(0).sum(),
                          recovered_rows=len(set(cell.design_id) & fixed), job_seconds=round(events.elapsed_s.sum(), 3),
                          nominal_train_functional=cell[nominal].functionality.eq("functional").sum(),
                          failures=f"response={len(cell)-n}" if n < len(cell) else ""))
    append(folder / "cells.csv", pd.DataFrame(cells))


def inventory(repo, phase, models, spaces=(SPACE, SKY_SPACE)):
    rows = {}
    for space in spaces:
        if space == PAIRED:
            continue
        config = read(repo / space)
        n = sum(config[s] for s in ("train", "validation", "test"))
        for name, spec in config["circuits"].items():
            if (spec["category"] in FIRST) == (phase == "phase1"):
                sky = space in (AMPLIFIERS, ampic.SPACE, interfaces.SPACE) or spec["category"] in RESPONSE
                pdks = ["sky130"] if sky else sorted(config.get("pdks", models))
                rows[name] = dict(category=spec["category"], pdks=pdks, designs=n, space=space)
                if space == ampic.SPACE:
                    rows[name]["license"] = spec["license"]
    if PAIRED in spaces:
        config, parents = paired_targets(repo)
        for name, spec in config["circuits"].items():
            if (spec["category"] in FIRST) != (phase == "phase1"):
                continue
            if (name not in rows or rows[name]["space"] != parents[name][0]
                    or set(rows[name]["pdks"]).intersection(config["pdks"])):
                raise ValueError(f"missing parent or duplicate target process for {name}")
            rows[name]["pdks"] = sorted(rows[name]["pdks"] + config["pdks"])
    return rows


def compare_pilot(folder, trials, parts):
    """Cross-check standalone qualification against the actual design and load in production."""
    for kind, blocks in parts.items():
        rows = pd.concat(blocks).set_index(COLUMNS, verify_integrity=True)
        subset = trials[trials["class"].eq(kind) & trials.rows.eq(1)]
        probes = PROBES[kind].split() if kind in RESPONSE else probe_names(kind)
        floors = {p: floor(p, primary_test(kind)) for p in probes}
        nominal = rows[rows.split.eq("train") & rows.temperature_c.eq(25)]
        wanted = nominal.groupby(["topology", "pdk"]).head(3)
        records = []
        for trial in subset.itertuples():
            path = folder / trial.run_id / trial.batch_id
            with (path / "rows.csv").open() as stream:
                mapping, = csv.DictReader(stream)
            measured = read(path / "attempt.json")["results"][mapping["row_id"]]
            records.append({**measured, **{name: mapping[name] for name in COLUMNS}})
        if len(records) != len(wanted) or len(wanted) != 3 * nominal.groupby(["topology", "pdk"]).ngroups:
            raise ValueError(f"incomplete standalone measurements for {kind}")
        pilot = pd.DataFrame(records).set_index(COLUMNS, verify_integrity=True)
        if set(pilot.index) != set(wanted.index):
            raise ValueError(f"wrong standalone design or condition for {kind}")
        grid = wanted.loc[pilot.index]
        derive_labels = response if kind in RESPONSE else transfer
        if not derive_labels(kind, pilot, grid.vdd_v).functionality.equals(
                derive_labels(kind, grid, grid.vdd_v).functionality):
            raise ValueError(f"standalone and production functionality disagree in {kind}")
        for trial, a, b in zip(subset.itertuples(), pilot.to_dict("records"), grid[list(probes)].to_dict("records")):
            if not agrees(a, b, floors):
                path = folder / trial.run_id / trial.batch_id
                raise ValueError(f"standalone and production responses disagree in {path}")


def compare_radio(folder, trials, parts):
    """Compare production AC and transient probes with all three standalone qualification designs."""
    for kind in radio.METRICS.keys() & parts.keys():
        rows = pd.concat(parts[kind]).set_index(COLUMNS, verify_integrity=True)
        nominal = rows[rows.split.eq("train") & rows.temperature_c.eq(25)]
        wanted = nominal.groupby(["topology", "pdk"]).head(3)
        measurements = defaultdict(dict)
        subset = trials[trials["class"].eq(kind) & trials.rows.eq(1)]
        for trial in subset.itertuples():
            path = folder / trial.run_id / trial.batch_id
            with (path / "rows.csv").open() as stream:
                mapping, = csv.DictReader(stream)
            identity = tuple(mapping[c] for c in COLUMNS)
            raw = read(path / "attempt.json")["results"][mapping["row_id"]]
            if raw.keys() & measurements[identity].keys():
                raise ValueError(f"duplicate standalone probe at {path}")
            measurements[identity].update(raw)
        if set(measurements) != set(wanted.index) or len(subset) != len(wanted) * len(tests(kind)):
            raise ValueError(f"wrong standalone measurements for {kind}")
        names = PROBES[kind].split()
        floors = {p: floor(p, kind + ("_rfac" if p.startswith("ac_") or p in ("noiseout", "half_power")
                                     else "_functional")) for p in names}
        for identity, single in measurements.items():
            actual = wanted.loc[identity, names].dropna().to_dict()
            if not agrees(single, actual, floors):
                raise ValueError(f"standalone and production probes disagree for {kind} {identity}")
        pilot = pd.DataFrame([measurements[i] for i in wanted.index], columns=names, index=wanted.index)
        if not radio.functioning(kind, pilot, wanted.vdd_v).equals(radio.functioning(kind, wanted, wanted.vdd_v)):
            raise ValueError(f"standalone and production labels disagree for {kind}")


def publish(repo, work, run, check, staged, jobs, followers=None):
    """Install one qualified campaign at a time. Both phases are always staged together."""
    pins = read(work / "runs/hspice" / run / "run.json")["inputs"]
    space = next(s for s in SPACES if s in pins)
    _, _, trials, _, _, qualification = replay_run(repo, work, check, True, space)
    parts, points, history, fixes, additions, record = replay_run(repo, work, run, False, space)
    if any(record[k] != qualification[k] for k in ("models", "inputs", "candidates")):
        raise ValueError("pilot and production inputs differ")
    if space in (PAIRED, CANDIDATE_SPACE, BLOCK_SPACE, RESPONSES, interfaces.SPACE, ampic.SPACE):
        compare_pilot(work / "runs/hspice", trials, {k: v for k, v in parts.items() if k in RESPONSE or k in SPAN})
    if space in (PAIRED, RADIO, interfaces.SPACE):
        compare_radio(work / "runs/hspice", trials, parts)
    campaign = dict(run=run, pilot=check, reuse=record["reuse"], pilot_reuse=qualification["reuse"],
                    models=record["models"], candidates=key(record["candidates"]), settings=record.get("settings", {}))
    sources = record["inputs"].copy()
    for path in ("configs/spaces/startup.json", "docs/sky130-circuits.csv", "docs/benchmark-circuits.csv",
                 "configs/benchmark_sources.json"):
        sources[path] = digest(repo / path)
    for phase in PHASES:
        ds = Dataset(phase, work / "data/releases")
        m, folder = ds.manifest, staged / phase
        graphs = ds.load("graphs")
        imported = m.setdefault("benchmarks", dict(campaigns={}, topologies={}))
        if space in imported["campaigns"] or (space != PAIRED and graphs.keys() & additions.keys()):
            raise ValueError("benchmark topologies already present")
        shutil.copytree(ds.folder, folder)
        imported["campaigns"][space] = campaign
        if space == PAIRED:
            roster = inventory(repo, phase, ds.load("models"), imported["campaigns"])
            new = {t: roster[t] for t in additions if t in roster}
            if any(graphs.get(t) != additions[t] for t in new):
                raise ValueError("paired target connectivity or sizing bindings changed")
            m["paired_holdouts"] = {s["category"]: t for t, s in new.items()}
        else:
            new = inventory(repo, phase, ds.load("models"), [space])
        imported["topologies"].update(new)
        if any(m["benches"].get(name, sha) != sha for name, sha in sources.items()):
            raise ValueError("conflicting source pins in the existing collection")
        m["benches"].update(sources)
        graphs.update({t: additions[t] for t in new})
        write_json(folder / "graphs.json", graphs)
        conditions = ds.load("conditions")
        conditions.update({cid: p for cid, p in points.items() if p["topology"] in new})
        (folder / "conditions.json").write_text(json.dumps(conditions, indent=1) + "\n")
        pilot_file = folder / "benchmark_pilot.csv"
        trials[trials.topology.isin(new)].to_csv(pilot_file, mode="a", header=not pilot_file.exists(), index=False)
        attempts = history[history.topology.isin(new)]
        append(folder / "attempts.csv", attempts)
        append(folder / "corrections.csv", fixes[fixes.topology.isin(new)])
        for kind in sorted({s["category"] for s in new.values()}):
            add_category(ds, folder, kind, parts[kind], attempts, fixes)
        if space == CANDIDATE_SPACE:
            from anakim.dataset.candidate_balance import roster
            m["candidate_balance"] = roster(graphs, pd.read_csv(folder / "cells.csv"), ds.load("models"),
                                            m["holdouts"], ds.roster, new)
        if followers and phase == "phase1":
            from anakim.dataset.followers import restore
            restore(repo, work, followers, folder, m, jobs)
        finish(folder, m, jobs)


def verify_benchmarks(repo, ds):
    """Recreate the design draw, bindings, PVT and HSPICE identifiers without simulator access."""
    graphs, models, points = (ds.load(k) for k in ("graphs", "models", "conditions"))
    models = original_models(ds.manifest, models)
    record = ds.manifest["benchmarks"]
    if not record["campaigns"] or record["campaigns"].keys() - set(SPACES):
        raise ValueError("unexpected benchmark source")
    new = inventory(repo, ds.phase, models, record["campaigns"])
    if CANDIDATE_SPACE in record["campaigns"]:
        from anakim.dataset.candidate_balance import design_index, roster
        additions = {t for t, s in new.items() if s["space"] == CANDIDATE_SPACE}
        prior = original_cells(ds)
        expected = roster(graphs, prior, models, ds.manifest["holdouts"],
                          ds.roster, additions)
        if ds.candidate_roster != expected:
            raise ValueError("changed four-size candidate selection")
        if "array_ports" in ds.manifest or "candidate_designs.csv" in ds.manifest["sha256"]:
            index = pd.read_csv(ds.folder / "candidate_designs.csv")
            counts = prior.groupby("category")[["train", "validation", "test"]].sum().sum(axis=1)
            pd.testing.assert_frame_equal(index, design_index(ds.folder, expected, models, original_counts=counts))
    if record["topologies"] != new or set(new).intersection(ds.roster):
        raise ValueError("benchmark roster or historical test population changed")
    configs = {s: read(repo / s) for s in record["campaigns"]}
    extensions = {(t, pdk) for names in configs.get(PAIRED, {}).get("sources", {}).values()
                  for t in names for pdk in configs[PAIRED]["pdks"]}
    if ds.manifest.get("paired_holdouts", {}) != {new[t]["category"]: t for t, _ in extensions if t in new}:
        raise ValueError("paired target holdouts changed")
    for space in configs:
        verify_simulation_pins(record["campaigns"][space]["models"], models)
    trials = pd.read_csv(ds.folder / "benchmark_pilot.csv")
    events = pd.read_csv(ds.folder / "attempts.csv", low_memory=False)
    events = original_attempts(ds.manifest, events)
    events = events[events.topology.isin(new)]
    for history in (events, trials):
        hashes = ("deck_sha256", "rows_sha256", "listing_sha256", "raw_sha256")
        if (history.duplicated(["run_id", "batch_id"]).any()
                or history.loc[history.status.eq("completed"), "batch_id"].duplicated().any()
                or not history.engine.eq("hspice").all()
                or not history.version.notna().all() or set(history.version) != set(events.version)
                or any(not history[c].str.fullmatch("[0-9a-f]{64}", na=False).all() for c in hashes)):
            raise ValueError("incomplete benchmark sweep evidence")
        for e in history.itertuples():
            p = points[e.condition_id]
            prefix = f"{e.topology}-{p['pdk']}-{p['corner']}-{p['temperature_c']}-"
            source = PAIRED if (e.topology, p["pdk"]) in extensions else new[e.topology]["space"]
            campaign = record["campaigns"][source]
            allowed = [campaign["pilot"], *campaign["pilot_reuse"]] if history is trials else [campaign["run"], *campaign["reuse"]]
            if (e.topology != p["topology"] or not e.batch_id.startswith(prefix) or e.run_id not in allowed
                    or e.bench not in tests(new[e.topology]["category"])):
                raise ValueError(f"invalid benchmark provenance {e.batch_id}")
    pvts = {p["device_condition_id"]: (p["pdk"], p["corner"], p["temperature_c"], p["vdd_v"])
            for p in points.values() if p.get("topology") not in new}
    attempts = {(e.run_id, e.batch_id): e for e in events.itertuples()}
    swing = events[events.batch_id.str.endswith(("-range-swing-batch", "-range-ramp-batch"))
                   & events.status.eq("completed")]
    rejected = set(events.loc[events.status.eq("rejected"), "batch_id"])
    expected_masks = set()
    for e in swing.itertuples():
        base, method, _ = e.batch_id.rsplit("-", 2)
        discarded = {base + "-batch", base + "-reverse"}
        if method == "ramp":
            discarded.update((base + "-swing-batch", base + "-swing-reverse"))
        if e.rows != 1 or e.bench != "opamp_range" or not discarded <= rejected:
            raise ValueError(f"missing rejected range attempts for {e.batch_id}")
        expected_masks.add((e.condition_id, int(base.rsplit("-", 2)[-2])))
    if "follower_run" in ds.manifest:
        from anakim.dataset.followers import verify
        expected_masks = verify(ds, expected_masks)
    seen, wanted = set(), set()
    draws = defaultdict(dict)
    for kind in sorted({s["category"] for s in new.values()}):
        fields = [*IDENTITY, *ds.variables(kind), "group_id", "family_group_id", "seed", "space_id", "run_id",
                  "batch_id", "row_id", "status", "specification", "stage"]
        if kind == "opamp" and expected_masks:
            fields.extend(["input_range_v_reason", "output_swing_v"])
        audit_fields = pd.read_csv(ds.file(kind, audit=True), nrows=0).columns
        if "family_group_id" not in audit_fields:
            fields.remove("family_group_id")
        if kind in SPAN:
            fields[fields.index("batch_id")] = "batch"
        frame = ds.table(kind, fields).rename(columns={"batch": "batch_id"})
        if "family_group_id" not in frame:
            frame["family_group_id"] = frame.group_id
        rows = frame[frame.topology.isin(new) & ~frame.stage.eq("extension")]
        if kind == "opamp" and expected_masks:
            mask = rows.input_range_v_reason.eq("unconfirmed_operating_point")
            offset = rows.groupby("condition_id").cumcount()
            if (set(zip(rows.condition_id[mask], offset[mask])) != expected_masks
                    or rows.output_swing_v[mask].isna().any()):
                raise ValueError("unconfirmed follower masks disagree with isolated sweep evidence")
        if (not rows.status.eq("completed").all() or not rows.specification.eq("not_run").all()
                or not rows.stage.eq("benchmark").all() or rows.groupby("family_group_id").split.nunique().ne(1).any()):
            raise ValueError(f"inconsistent benchmark status or split in {kind}")
        grouped = rows.groupby(["topology", "pdk"])
        if set(grouped.groups) != {(t, p) for t, s in new.items() if s["category"] == kind for p in s["pdks"]}:
            raise ValueError(f"missing or unexpected process cell in {kind}")
        for top, info in new.items():
            if info["category"] != kind:
                continue
            config = configs[info["space"]]
            spec = config["circuits"][top]
            dut = (repo / "circuits" / kind / top / "dut.sp").read_text()
            modules = info["space"] in (MODULE_SPACE, CANDIDATE_SPACE)
            git = modules or info["space"] == GIT_SPACE
            block = info["space"] == BLOCK_SPACE
            parse = radio_graph if info["space"] == RADIO else system_graph if modules else graph_for_git if git else graph_of
            graph = parse(kind, top, dut, spec["cluster"])
            if modules and (spec["transistors"] < 101 or tier(spec["transistors"]) != spec["scale"]
                            or sorted(set(graph["blocks"]) - {top}) != spec["modules"]):
                raise ValueError(f"unexpected system hierarchy or scale for {top}")
            count = transistor_count(graph)
            if block:
                if (kind not in RESPONSE or tier(count) != spec["scale"] or spec["scale"] not in ("simple", "medium")
                        or list(spec["ports"]) != graph["ports"] or graph["cluster"] != kind):
                    raise ValueError(f"invalid building block {top}")
            elif info["space"] == RESPONSES:
                if (kind not in RESPONSE or count < 2 or spec["cluster"] != kind
                        or list(spec["ports"]) != graph["ports"]):
                    raise ValueError(f"invalid response fixture {top}")
            elif info["space"] == ampic.SPACE:
                if (kind not in ("opamp", "biasref") or spec["license"] != "CC-BY-NC-4.0"
                        or spec["source"] != "ampic" or not top.startswith("ampic_")):
                    raise ValueError(f"invalid AMPICBench adaptation {top}")
            elif info["space"] == interfaces.SPACE:
                if (kind not in PROBES or count < 1 or spec["cluster"] != kind
                        or list(spec["ports"]) != graph["ports"]):
                    raise ValueError(f"invalid interface mapping {top}")
            elif info["space"] == RADIO:
                if (kind != KINDS[spec["member"].split("/")[-2]] or spec["cluster"] != kind
                        or [p for p in info["pdks"] if (top, p) not in extensions] != ["freepdk45", "sky130"]
                        or not 1 <= count <= 18):
                    raise ValueError(f"invalid AICircuit adaptation {top}")
            elif info["space"] == AMPLIFIERS:
                if kind not in ("opamp", "ldo") or not 0 < count < 20:
                    raise ValueError(f"invalid small amplifier {top}")
            elif count < (21 if git else 20):
                raise ValueError(f"undersized imported topology {top}")
            if graphs[top] != graph or count != spec["transistors"]:
                raise ValueError(f"unexpected imported graph {top}")
            base_test = primary_test(kind)
            path = inputs(repo, kind)[base_test]
            params = path.read_text().split(".DATA candidates rid ")[1].splitlines()[0].split()
            for pdk in info["pdks"]:
                cell = grouped.get_group((top, pdk))
                if info["space"] == interfaces.SPACE and kind in ("voltageamp", "mixer"):
                    frozen = radio_subset(repo, config, graph, pdk, models[pdk], params)
                elif (git or info["space"] in (AMPLIFIERS, RADIO)
                      or (info["space"] == ampic.SPACE and kind == "opamp")):
                    frozen = draw(repo, config, graph, pdk, models[pdk], params)
                else:
                    _, frozen = candidates(repo, config, graph, pdk, models[pdk])
                source = PAIRED if (top, pdk) in extensions else info["space"]
                draws[source][top + "/" + pdk] = key(frozen.to_dict("records"))
                loaded = top in configs[source].get("loaded_fixtures", {}).get(pdk, [])
                if "family_group_id" not in audit_fields:
                    frozen = frozen.drop(columns="family_group_id")
                if cell.condition_id.nunique() != 3 or set(cell.temperature_c) != {-40, 25, 125}:
                    raise ValueError(f"missing conditions in {top} {pdk}")
                for cid, part in cell.groupby("condition_id"):
                    point = points[cid]
                    if (point["topology"] != top or point["revision"] != models[pdk]["revision"]
                            or point["circuit_class"] != kind or point["analysis"] != ("dc" if base_test.endswith("_dc") else "tran")
                            or point.get("base_resistance_ohm", {}) != dict.fromkeys(spec.get("ballast", []), 10000)
                            or point.get("initialization") != ("zero_energy" if spec.get("startup") else None)
                            or point.get("cshunt_f") != (1e-14 if loaded else None)
                            or (point.get("runlvl"), point.get("delmax_s"), point.get("method")) != (
                                (6, 1e-12, "gear") if loaded else
                                (6, 5e-10, None) if spec.get("refined") else
                                (None, 2e-12, "gear") if spec.get("gear") else (None, None, None))
                            or point["testbench_rev"] != digest(path)
                            or pvts.get(point["device_condition_id"]) != (pdk, point["corner"], point["temperature_c"], point["vdd_v"])
                            or cid != key({k: v for k, v in point.items() if k != "condition_id"})):
                        raise ValueError(f"unverified benchmark condition {cid}")
                    pair = (spec["source"], kind, pdk, spec.get("startup", False), top in ("ag_active", "ag_qu_lec"))
                    if point["temperature_c"] == 25 and (info["space"] not in (SPACE, SKY_SPACE) or pair not in seen):
                        seen.add(pair)
                        for test in tests(kind):
                            for suffix in ("single-1", "single-2", "single-3", "batch", "reverse"):
                                wanted.add((cid, test, suffix, 1 if suffix.startswith("single") else 3))
                    if any(not np.array_equal(part[c], frozen[c]) for c in frozen):
                        raise ValueError(f"changed sizing or groups in {top} {pdk}")
                    for pair_id, batch in part.reset_index(drop=True).groupby(["run_id", "batch_id"]):
                        e = attempts[pair_id]
                        prefix = f"{top}-{pdk}-{point['corner']}-{point['temperature_c']}-"
                        offset = int(e.batch_id.removeprefix(prefix).split("-")[0])
                        if (e.condition_id != cid or e.rows != len(batch) or e.status != "completed"
                                or e.bench != base_test or not e.batch_id.endswith("-batch")
                                or not np.array_equal(batch.row_id, batch.index - offset + 1)):
                            raise ValueError(f"unverified functional row in {top} {pdk}")
    actual = {(e.condition_id, e.bench, e.batch_id.rsplit("-", 2)[-1] if e.rows == 3 else
               "single-" + e.batch_id.split("-")[-1], e.rows) for e in trials.itertuples()}
    if actual != wanted or len(trials) != len(wanted) or not trials.status.eq("completed").all():
        raise ValueError("incomplete single-run, batch or reverse qualification")
    return draws
