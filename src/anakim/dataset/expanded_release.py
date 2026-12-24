"""Build the expanded release from the audited pilot and a complete HSPICE run."""

from collections import Counter
from concurrent.futures import ProcessPoolExecutor
from contextlib import contextmanager, nullcontext
import csv
import gzip
import io
from pathlib import Path
import re
import shutil
from tempfile import TemporaryDirectory
from typing import Iterator

from anakim.dataset.audit import audit_pilot, audit_rc, check_replays
from anakim.dataset.expansion import baseline, pending_rows, prior_groups
from anakim.dataset.ota import point_label
from anakim.dataset.phase1 import attempt_record, check_files
from anakim.dataset.archive import CANDIDATES, SOURCES
from anakim.dataset.quality import check_completion, coverage, table
from anakim.dataset.release import audit_point, read, write_table
from anakim.design.expansion import additions, candidates, circuit, operating_point
from anakim.design.transient import measure_names, render_dut
from anakim.pdk.catalog import digest
from anakim.simulation.multiplicity import check_multipliers
from anakim.simulation.qualification import write_json


@contextmanager
def compressed(path: Path, fields: list[str]) -> Iterator[csv.DictWriter]:
    with gzip.GzipFile(str(path), "wb", compresslevel=5, mtime=0) as stream:
        with io.TextIOWrapper(stream, newline="") as out:
            writer = csv.DictWriter(out, fieldnames=fields, lineterminator="\n")
            writer.writeheader()
            yield writer


def checked_batch(work: Path, run: str, task: dict, point: dict, kind: str, template: str,
                  rows: list[dict], model: dict, attempts: list[dict], payload: dict | None = None,
                  discard: int | None = None) -> Iterator[dict]:
    if payload is None:
        payload = read(work / "data/performance" / run / f"{task['label']}.json")
    local = {d["design_id"]: d for d in rows[task["start"]:task["stop"]]}
    observations = audit_point(work, run, point, local, payload, {}, kind, measure_names(template), discard)
    check_replays(work, payload, local, point, template, discard)
    warnings = {}
    for a in payload["attempts"]:
        if not Path(a["artifact"]).name.startswith(task["label"] + "-"):
            raise ValueError(f"misassigned batch at {task['label']}")
        attempt = attempt_record(work, run, kind, point["condition_id"], a)
        if discard is not None and discard in a["row_ids"]:
            attempt["superseded_row_ids"] = str(discard)
        elif attempt["batch_id"] in (task["label"] + "-batch", task["label"] + "-reverse"):
            attempt["superseded_row_ids"] = " ".join(map(str, payload.get("rejected_row_ids", [])))
        elif attempt["batch_id"] in (task["label"] + "-isolated-batch", task["label"] + "-isolated-reverse"):
            replaced = set(payload.get("paired_row_ids", [])) | set(payload.get("confirmed_row_ids", []))
            attempt["superseded_row_ids"] = " ".join(map(str, sorted(replaced)))
        elif "-isolated-pair-" in attempt["batch_id"]:
            rid = int(attempt["batch_id"].split("-")[-2])
            if rid in payload.get("confirmed_row_ids", []):
                attempt["superseded_row_ids"] = str(rid)
        attempt.setdefault("superseded_row_ids", "")
        attempts.append(dict(attempt, topology=task["top"]))
        warnings[a["artifact"]] = attempt["warnings"]
    for obs in observations:
        obs = obs.copy()
        d = local[obs["design_id"]]
        artifact = obs.pop("artifact")
        if kind == "buck":
            obs["power_ratio_valid"] = int(obs["power_ratio"] is not None)
        yield dict(topology=task["top"], pdk=d["pdk"], pool=model["pool"], split=d["split"],
                   size_unit=model["size_unit"], length_nm=d["length_nm"], **d["parameters"],
                   corner=point["corner"], temperature_c=point["temperature_c"], vdd_v=point["vdd_v"],
                   run_id=run, batch_id=Path(artifact).name, batch_warning_count=warnings[artifact], **obs)


def audit_class(work: Path, run: str, out: Path, kind: str, fields: list[str]) -> tuple[list, list, dict, int]:
    """Stream one class into a temporary file and return its provenance in deterministic order."""
    data = work / "data"
    sources = data / "sources" / run
    spaces = sources / "configs/spaces"
    supplement = (spaces / "collection.json").exists()
    cfg = read(spaces / ("collection.json" if supplement else "expansion.json"))
    pilot = read(sources / "configs/pilot.json")
    config = read(sources / "configs/spaces/transient.json")
    base = data / "releases" / cfg["base"]
    parent = read(base / "manifest.json")
    original = prior_groups(base, cfg) if supplement else baseline(work, parent)
    sample = candidates if supplement else additions
    models = read(base / "models.json")
    graphs = read(data / "topology" / run / "graphs.json")
    headers = read(sources / "headers.json")
    devices = [p for p in read(base / "conditions.json") if p["condition_id"] == p["device_condition_id"]]
    points = read(data / "performance" / run / "conditions.json")
    tasks = read(work / "runs/experiments" / run / "tasks.json")
    source = read(work / "runs/experiments" / run / "frozen.json")["base"]
    remaining = source == CANDIDATES["phase1"]
    if remaining:
        published = {r["design_id"]: r for r in table(data / "releases" / source, kind + "_candidates")}
    names = cfg["topologies"][kind]
    splits, attempts, conditions, observations = [], [], {}, 0
    old_rows = [] if supplement else list(table(base, kind))
    extra = ["minp", "mmir", "mtail"] if kind == "ota" else []
    columns = list(next(table(base, kind))) if supplement else ["topology", *old_rows[0], *extra]
    params = columns[columns.index("length_nm")+1:columns.index("corner")] + extra
    grid = (compressed(out / f"{kind}_candidates.csv.gz", [*fields, "topology", *params, "selected"])
            if supplement and not remaining else nullcontext())
    with compressed(out / f"{kind}.csv.gz", columns) as writer, grid as pool:
        for r in old_rows:
            writer.writerow(dict(r, topology=names[0], **dict.fromkeys(extra, 1)))
        for top in names:
            graph, dut, bench = circuit(sources, kind, top, config)
            if graph != graphs[top]:
                raise ValueError(f"connectivity changed for {top}")
            for pdk, model in models.items():
                old = original.get((graph["topology_id"], pdk), [])
                rows = read(data / "design" / run / f"{top}-{pdk}.json")
                expected = sample(sources, cfg, pilot, config, graph, pdk, model, old,
                                  parent["ota_adaptation"][pdk]["threshold_vdd_ratio"])
                if len(old) + len(expected) != cfg["designs_per_topology_pdk"]:
                    raise ValueError(f"wrong grid size at {top}/{pdk}")
                if remaining:
                    expected = pending_rows(expected, published, cfg["measure_per_cell"])
                if rows != expected:
                    raise ValueError(f"changed frozen candidates at {top}/{pdk}")
                n = len(rows) if remaining else cfg.get("measure_per_cell", len(rows))
                for i, d in enumerate(rows):
                    assignment = {f: kind if f == "class" else d[f] for f in fields}
                    if pool:
                        pool.writerow(dict(assignment, topology=top, **d["parameters"], selected=int(i < n)))
                    if i < n:
                        splits.append(assignment)
                rows = rows[:n]
                for device in devices:
                    if device["pdk"] != pdk:
                        continue
                    pt = operating_point(device, model, kind, bench, config)
                    cid = pt["condition_id"]
                    if pt != points[cid]:
                        raise ValueError(f"changed PVT or bench at {cid}")
                    conditions[cid] = dict(pt, circuit_class=kind)
                    template = headers[point_label(pt)] + render_dut(dut, graph, model) + bench
                    cursor = 0
                    for task in tasks:
                        if task["top"] != top or task["condition_id"] != cid:
                            continue
                        if task["start"] != cursor or task["stop"] <= cursor:
                            raise ValueError(f"batch gap or overlap at {top}/{cid}")
                        writer.writerows(checked_batch(work, run, task, pt, kind, template, rows,
                                                       model, attempts))
                        cursor = task["stop"]
                    if cursor != len(rows):
                        raise ValueError(f"missing observations at {top}/{cid}")
                    observations += cursor
            print(f"Audited {top}", flush=True)
    if remaining and published:
        raise ValueError(f"incomplete {kind} candidate audit")
    return splits, attempts, conditions, observations


def build(work: Path, run: str, version: str, out: Path) -> dict:
    report = work / "runs/experiments" / run
    data = work / "data"
    sources = data / "sources" / run
    frozen = read(report / "frozen.json")
    collection = read(report / "collection.json")
    if frozen["run_id"] != run or collection["run_id"] != run:
        raise ValueError("incorrect expansion run")
    check_files(work, frozen)
    check_files(work, collection)
    spaces = sources / "configs/spaces"
    supplement = (spaces / "collection.json").exists()
    cfg = read(spaces / ("collection.json" if supplement else "expansion.json"))
    base = data / "releases" / frozen["base"]
    remaining = frozen["base"] == CANDIDATES["phase1"]
    parent = read(base / "manifest.json") if supplement else audit_pilot(work, cfg["base"])
    models = read(base / "models.json")
    if models != read(data / "pdk" / run / "catalog.json"):
        raise ValueError("model revision changed")
    graphs = read(data / "topology" / run / "graphs.json")
    conditions = {p["condition_id"]: p for p in read(base / "conditions.json")
                  if not supplement or p["condition_id"] == p["device_condition_id"]}
    attempts = [] if supplement else [dict(a, superseded_row_ids="",
                     topology=cfg["topologies"][a["class"]][0] if a["class"] in cfg["topologies"] else "")
                for a in table(base, "attempts")]
    for a in audit_rc(work, run):
        attempts.append(dict(attempt_record(work, run, "rc", "", a), topology="", superseded_row_ids=""))
    for entry in check_multipliers(work, run, 1, verify=True):
        a = attempt_record(work, run, "multiplicity", entry["condition_id"], entry["attempt"])
        attempts.append(dict(a, topology=""))
    assignments = [] if supplement else list(table(base, "splits"))
    fields = list(next(table(base, "splits")))
    splits = Counter(d["split"] for d in assignments)
    observations = 0 if supplement else parent["observations"]
    with ProcessPoolExecutor(max_workers=len(cfg["topologies"])) as pool:
        jobs = [pool.submit(audit_class, work, run, out, kind, fields) for kind in cfg["topologies"]]
        with compressed(out / "splits.csv.gz", fields) as split_table:
            split_table.writerows(assignments)
            for job in jobs:
                rows, records, pts, count = job.result()
                split_table.writerows(rows)
                splits.update(d["split"] for d in rows)
                attempts.extend(records)
                conditions.update(pts)
                observations += count
    cells = sum(map(len, cfg["topologies"].values())) * len(models)
    expected = cells * cfg.get("measure_per_cell", cfg["designs_per_topology_pdk"])
    if remaining:
        expected = parent["added_candidates"] - parent["designs"]
    if len(graphs)*len(models) != cells or sum(splits.values()) != expected or observations != 3*expected:
        raise ValueError("section 1.7 budget mismatch")
    for name in ("models.json", "device_curves.csv"):
        shutil.copyfile(base / name, out / name)
    write_table(out / "attempts.csv", attempts)
    write_json(out / "graphs.json", graphs)
    write_json(out / "conditions.json", list(conditions.values()))
    inputs = {f.removeprefix(f"data/sources/{run}/"): sha for f, sha in frozen["sha256"].items()
              if f.startswith((f"data/sources/{run}/circuits/", f"data/sources/{run}/configs/"))}
    manifest = dict(release_id=version, purpose="phase1_expansion", base=frozen["base"], expansion_run=run,
                    base_sha256=digest(base / "manifest.json"), collection_sha256=digest(report / "collection.json"),
                    frozen_sha256=digest(report / "frozen.json"), classes=parent["classes"], pdks=parent["pdks"],
                    topologies=cfg["topologies"], conditions=len(conditions), device_points=parent["device_points"],
                    designs=sum(splits.values()), observations=observations, splits=splits,
                    sampling={k: frozen[k] for k in ("numpy", "scipy", "jobs")}, inputs_sha256=inputs,
                    ota_adaptation=parent["ota_adaptation"],
                    qualification="HSPICE replay at fixed solver settings. Transient accuracy is provisional.",
                    limitations="See docs/dataset.md for timestep sensitivity and changed buck labels.")
    if remaining:
        manifest.update(purpose="phase1_completion", designs_per_cell=parent["designs_per_cell"],
                        combined_designs=parent["candidates_including_base"],
                        combined_observations=3*parent["candidates_including_base"],
                        limitations="See docs/dataset.md for transient sensitivity and windowed power limits.")
    elif supplement:
        total = cells * cfg["designs_per_topology_pdk"]
        manifest.update(purpose="phase1_supplement", candidates_including_base=total,
                        added_candidates=total-parent["designs"], measured_per_cell=cfg["measure_per_cell"],
                        designs_per_cell=cfg["designs_per_topology_pdk"])
    write_json(out / "manifest.json", manifest)
    write_table(out / "coverage.csv", coverage(out))
    if remaining:
        check_completion(out)
    manifest["sha256"] = {p.name: digest(p) for p in sorted(out.iterdir()) if p.name != "manifest.json"}
    write_json(out / "manifest.json", manifest)
    return manifest


def publish(work: Path, run: str, version: str, verify: bool = False) -> Path:
    if not work.is_absolute() or not all(re.fullmatch(r"[A-Za-z0-9_-]+", v) for v in (run, version)):
        raise ValueError("invalid version or workspace")
    dest = work / "data/releases" / version
    if dest.exists() and not verify:
        raise FileExistsError(dest)
    with TemporaryDirectory(dir=dest.parent) as tmp:
        out = Path(tmp)
        manifest = build(work, run, version, out)
        if verify:
            recorded = read(dest / "manifest.json")
            if SOURCES["phase1"].get(version) == digest(dest / "manifest.json"):
                # Pinned manifests retain their original documentation links.
                manifest["limitations"] = recorded["limitations"]
            if manifest != recorded:
                raise ValueError("expanded release differs from source measurements")
            check_files(dest, manifest)
        else:
            out.rename(dest)
    return dest
