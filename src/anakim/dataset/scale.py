"""Reconstruct and verify the scale expansion in the two existing category collections."""

import json
import shutil

import numpy as np
import pandas as pd

from anakim.dataset.files import original_attempts, original_cells, original_models
from anakim.dataset.ota import key
from anakim.dataset.phases import Dataset, IDENTITY, PHASES, variable_units
from anakim.dataset.quality import distinct_wiring
from anakim.dataset.release import read
from anakim.dataset.updates import batch_records, correction_records, finish, order_hash, write_table
from anakim.design.scale import circuits, roster
from anakim.pdk.catalog import digest
from anakim.performance.arrays import METRICS, ORIGINAL, SPAN, transfer
from anakim.simulation.performance import collect, raised_gmin
from anakim.simulation.qualification import write_json
from anakim.simulation.scale import PARAMS, batches, candidates, prepare


def replay_run(repo, work, run, pilot):
    folder, tasks, pins = prepare(repo, work, run, replay=True)
    record = read(folder / "run.json")
    if (not record["complete"] or record["pilot"] != pilot or record["errors"]
            or any(record[k] != v for k, v in pins.items())):
        raise ValueError(f"incomplete or changed collection {run}")
    evidence, corrections, parts, points = [], [], {}, {}
    for task in (tasks if pilot else batches(tasks, limit_step=record.get("limit_step"))):
        test, group, _, rows, _, start, point = task
        if pilot and group[3] != 25:
            continue
        kind = point["circuit_class"]
        proof = []
        raw = collect(folder, *task[:-1], pilot, [*record["reuse"], run], evidence=proof, corrections=corrections)
        for e in proof:
            path = folder.parent / e["run_id"] / e["batch_id"]
            if pilot and raised_gmin(path):
                raise ValueError(f"invalid pilot operating point {path}")
            attempt = read(path / "attempt.json")
            e.update(condition_id=point["condition_id"], listing_sha256=digest(path / "result.lis"),
                     elapsed_s=attempt["elapsed_s"], warnings=len(attempt["warnings"]))
        evidence.extend(proof)
        if pilot:
            continue
        points[point["condition_id"]] = point
        primary, = [e for e in proof if e["batch_id"].endswith("-batch") and e.get("status") != "rejected"
                    and "-finer-" not in e["batch_id"]]
        if raw.isna().any().any():
            raise ValueError(f"unresolved DC probe in {group} offset {start}")
        results = transfer(kind, raw, point["vdd_v"])
        frame = rows.join(raw).join(results)
        frame["family_group_id"] = frame.group_id
        frame["group_id"] = [key([group[0], g]) for g in frame.family_group_id]
        frame = frame.assign(batch=primary["batch_id"], run_id=primary["run_id"],
                             row_id=np.arange(1, len(rows)+1), status="completed",
                             specification="not_run", stage="scale")
        parts.setdefault(kind, []).append(frame)
    history = batch_records(evidence)
    for name in ("condition_id", "elapsed_s", "warnings"):
        history[name] = [e[name] for e in evidence]
    return parts, points, history, correction_records(corrections, evidence), record


def append(path, frame):
    if not frame.empty:
        frame.reindex(columns=pd.read_csv(path, nrows=0).columns).to_csv(path, mode="a", index=False, header=False)


def publish(repo, work, run, pilot, staged, jobs):
    """Replay the pilot and full grid, then stage both complete releases before the normal offline checks."""
    _, _, trials, _, qualification = replay_run(repo, work, pilot, True)
    parts, points, history, fixes, record = replay_run(repo, work, run, False)
    config = read(repo / "configs/spaces/scale.json")
    for k in ("inputs", "models", "candidates"):
        if record[k] != qualification[k]:
            raise ValueError("pilot and grid used different inputs")
    additions = {t: g for t, g, _ in circuits(repo, config)}
    for phase in PHASES:
        ds = Dataset(phase, work / "data/releases")
        folder = staged / phase
        m = ds.manifest
        if "scale" in m:
            raise ValueError("the transistor arrays are already published")
        shutil.copytree(ds.folder, folder)
        graphs = ds.load("graphs")
        models = ds.load("models")
        new = {k for k, spec in config["classes"].items() if spec["phase"] == phase}
        graphs.update({t: g for t, g in additions.items() if g["class"] in new})
        m["scale"] = roster(phase, graphs, config, m["holdouts"], pd.read_csv(folder / "cells.csv"))
        m["scale"].update(run=run, pilot=pilot, model_files=record["models"],
                          limit_step=record.get("limit_step"), reuse=record["reuse"])
        m["benches"].update(record["inputs"])
        m["benches"]["docs/scale-sources.csv"] = digest(repo / "docs/scale-sources.csv")
        write_json(folder / "graphs.json", graphs)
        phase_points = {cid: p for cid, p in points.items() if p["circuit_class"] in new}
        (folder / "conditions.json").write_text(json.dumps({**ds.load("conditions"), **phase_points}, indent=1) + "\n")
        trials[trials["class"].isin(new)].to_csv(folder / "scale_pilot.csv", index=False)
        attempts = history[history["class"].isin(new)]
        append(folder / "attempts.csv", attempts)
        append(folder / "corrections.csv", fixes[fixes.topology.isin(graphs)])
        cells = []
        for kind in sorted(new):
            rows = pd.concat(parts[kind], ignore_index=True).sort_values(
                ["topology", "pdk", "design_id", "temperature_c"], ignore_index=True)
            table = [*IDENTITY, *PARAMS, *METRICS, "functionality"]
            audit = ["design_id", "condition_id", *(c for c in rows if c not in table)]
            write_table(rows[table], folder / f"{kind}.csv.gz")
            write_table(rows[audit], folder / f"{kind}_audit.csv.gz")
            m["topologies"][kind] = sorted(rows.topology.unique())
            m["variables"][kind] = variable_units(PARAMS)
            m["rows_sha256"][kind] = order_hash(rows, PARAMS)
            for (top, pdk), cell in rows.groupby(["topology", "pdk"]):
                attempts_here = attempts[attempts.condition_id.isin(cell.condition_id)]
                failed = int(attempts_here.status.ne("completed").sum())
                n = int(cell.functionality.eq("functional").sum())
                nominal = cell.temperature_c.eq(25) & cell.split.eq("train")
                cells.append(dict(category=kind, topology=top, pool=models[pdk]["pool"], pdk=pdk,
                                  **cell.drop_duplicates("design_id").split.value_counts().to_dict(),
                                  functional=n, nonfunctional=len(cell)-n, failed_attempts=failed,
                                  warnings=int(attempts_here.warnings.sum()),
                                  warning_attempts=int(attempts_here.warnings.gt(0).sum()),
                                  recovered_rows=fixes[fixes.design_id.isin(cell.design_id)].design_id.nunique(),
                                  job_seconds=round(attempts_here.elapsed_s.sum(), 3),
                                  nominal_train_functional=cell[nominal].functionality.eq("functional").sum(),
                                  failures=f"dc_response={len(cell)-n}" if n < len(cell) else ""))
        append(folder / "cells.csv", pd.DataFrame(cells))
        finish(folder, m, jobs)


def verify_scale(repo, ds):
    """Rebuild templates, physical bindings, design groups, splits and raw row references offline."""
    config = read(repo / "configs/spaces/scale.json")
    graphs, models, points = (ds.load(k) for k in ("graphs", "models", "conditions"))
    scale = ds.manifest["scale"]
    models = original_models(ds.manifest, models)
    expected = roster(ds.phase, graphs, config, ds.manifest["holdouts"], original_cells(ds))
    if (any(scale[k] != v for k, v in expected.items()) or not distinct_wiring(graphs.values())
            or set(graphs) != {t for names in ds.manifest["topologies"].values() for t in names}):
        raise ValueError("inconsistent balanced topology inventory")
    for pdk, model in models.items():
        pins = scale["model_files"][pdk]
        if pdk == "sky130" and pins.get(".config/nodeinfo.json") is None:
            pins = dict(pins, **{".config/nodeinfo.json": model["sha256"][".config/nodeinfo.json"]})
        if pins != model["sha256"]:
            raise ValueError(f"wrong model bindings for {pdk}")
    attempts = pd.read_csv(ds.folder / "attempts.csv", low_memory=False)
    attempts = original_attempts(ds.manifest, attempts)
    attempts = attempts[attempts["class"].isin(SPAN) & ~attempts.topology.isin(ds.imported)].set_index(["run_id", "batch_id"])
    cells = pd.read_csv(ds.folder / "cells.csv").set_index(["topology", "pdk"])
    pilot = pd.read_csv(ds.folder / "scale_pilot.csv")
    hashes = ["deck_sha256", "rows_sha256", "raw_sha256", "listing_sha256"]
    if (not attempts.index.is_unique or attempts.version.isna().any()
            or any(not attempts[c].str.fullmatch("[0-9a-f]{64}", na=False).all() for c in hashes)):
        raise ValueError("incomplete scale sweep evidence")
    if (not pilot.status.eq("completed").all() or not pilot.engine.eq("hspice").all()
            or not pilot.analysis.eq("dc").all() or pilot.batch_id.duplicated().any()
            or pilot.version.isna().any() or set(pilot.version) != set(attempts.version)
            or any(not pilot[c].str.fullmatch("[0-9a-f]{64}", na=False).all() for c in hashes)):
        raise ValueError("incomplete qualification evidence")
    wanted = {}
    templates = {t: g for t, g, _ in circuits(repo, config)}
    pvts = {p["device_condition_id"]: (p["pdk"], p["corner"], p["temperature_c"], p["vdd_v"])
            for p in points.values() if p.get("circuit_class") not in SPAN}
    for kind in set(ds.categories).intersection(ORIGINAL):
        if ds.variables(kind) != tuple(PARAMS):
            raise ValueError(f"unexpected array units for {kind}")
        fields = [*IDENTITY, *PARAMS, "group_id", "family_group_id", "seed", "space_id", "run_id", "batch", "row_id"]
        rows = ds.table(kind, fields)
        if rows.groupby("family_group_id").split.nunique().ne(1).any():
            raise ValueError("related geometries cross splits")
        for top in ds.manifest["topologies"][kind]:
            if top in ds.imported:
                continue
            if graphs[top] != templates[top] or graphs[top]["class"] != kind:
                raise ValueError(f"changed topology {top}")
            for pdk, model in models.items():
                frozen = candidates(repo, config, graphs[top], pdk, model).rename(columns={"group_id": "family_group_id"})
                frozen["group_id"] = [key([top, g]) for g in frozen.family_group_id]
                cell = rows[rows.topology.eq(top) & rows.pdk.eq(pdk)]
                if set(cell.temperature_c) != {-40, 25, 125} or cell.condition_id.nunique() != 3:
                    raise ValueError(f"missing PVT {top} {pdk}")
                jobs = attempts[attempts.condition_id.isin(cell.condition_id)]
                summary = cells.loc[(top, pdk)]
                warnings = (summary.warning_attempts == jobs.warnings.gt(0).sum() if ds.phase == "phase1"
                            else summary.warnings == jobs.warnings.sum())
                if (not warnings or summary.failed_attempts != jobs.status.ne("completed").sum()
                        or not np.isclose(summary.job_seconds, jobs.elapsed_s.sum(), atol=.0005, rtol=0)):
                    raise ValueError(f"inconsistent simulation totals for {top} {pdk}")
                for cid, part in cell.groupby("condition_id"):
                    point = points[cid]
                    if (point["topology"] != top or point["revision"] != model["revision"]
                            or point["circuit_class"] != kind or point["analysis"] != "dc"
                            or pvts.get(point["device_condition_id"]) != (pdk, point["corner"], point["temperature_c"], point["vdd_v"])
                            or point["testbench_rev"] != ds.manifest["benches"][f"circuits/{kind}/shared/tb_dc.sp"]
                            or cid != key({k: v for k, v in point.items() if k != "condition_id"})):
                        raise ValueError(f"changed condition {cid}")
                    prefix = f"{top}-{pdk}-{point['corner']}-{point['temperature_c']}-"
                    if point["temperature_c"] == 25:
                        for tag in ("single-1", "single-2", "single-3", "batch", "reverse"):
                            wanted[prefix+"0-"+tag] = (cid, 1 if tag.startswith("single") else 3)
                    ordered = part.set_index("design_id").loc[frozen.design_id].reset_index()
                    if not ordered[frozen.columns].equals(frozen):
                        raise ValueError(f"changed assignments for {top} {pdk}")
                    for (run, batch), group in ordered.groupby(["run_id", "batch"]):
                        attempt = attempts.loc[(run, batch), :]
                        if (attempt.condition_id != cid or not batch.startswith(prefix)
                                or not batch.endswith("-batch") or attempt.status != "completed"
                                or attempt.rows != len(group)
                                or not np.array_equal(group.row_id, 1 + group.index - int(batch[len(prefix):].split("-")[0]))):
                            raise ValueError(f"wrong sweep identity {batch}")
    if wanted != {r.batch_id: (r.condition_id, r.rows) for r in pilot.itertuples()}:
        raise ValueError("qualification coverage mismatch")
