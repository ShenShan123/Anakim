"""Stream the cumulative Phase 5 release one category at a time."""

from collections import Counter, defaultdict
from concurrent.futures import ProcessPoolExecutor
import gzip
import json
import math
from pathlib import Path
import shutil
from tempfile import TemporaryDirectory

from anakim.dataset.expanded_release import checked_batch, compressed
from anakim.dataset.ota import key, point_label
from anakim.dataset.phase1 import check_files
from anakim.dataset.archive import CANDIDATES
from anakim.dataset.quality import table
from anakim.dataset.release import read, write_table
from anakim.design.systems import configuration, designs, system, topologies
from anakim.design.transient import measure_names, render_dut
from anakim.pdk.catalog import digest
from anakim.performance.interfaces import agrees, metrics
from anakim.simulation.qualification import write_json
from anakim.simulation.refinement import FACTORS, disputed, finer


def checked_refinement(work: Path, run: str, task: dict, point: dict, kind: str, template: str, bench: str,
                       rows: list[dict], model: dict, attempts: list[dict], payload: dict,
                       points: dict, repairs: list[dict]) -> list[dict]:
    """Retain every original attempt, but emit only the validated replacement for the disputed design."""
    local = rows[task["start"]:task["stop"]]
    original = payload["attempts"]
    rid, control = disputed(original, local, kind, point["vdd_v"])
    d = local[rid-1]
    if payload["superseded"] != rid or len(payload["refinements"]) != len(FACTORS):
        raise ValueError("incomplete refinement evidence")
    baseline = list(payload["observations"])
    baseline[rid-1] = dict(design_id=d["design_id"], row_id=rid, artifact=original[0]["artifact"])
    old = dict(attempts=original, observations=baseline)
    accepted = list(checked_batch(work, run, task, point, kind, template, rows, model, attempts, old, rid))
    pair = [d, local[control-1]]
    checks = []
    for factor, replay in zip(FACTORS, payload["refinements"]):
        updated, pt = finer(bench, point, factor)
        points[pt["condition_id"]] = pt
        test = dict(task, start=0, stop=2, label=f"{task['label']}-fine{factor}")
        deck = template.removesuffix(bench) + updated
        if factor == FACTORS[-1] and payload["observations"][rid-1] != replay["observations"][0]:
            raise ValueError("incorrect replacement observation")
        result = list(checked_batch(work, run, test, pt, kind, deck, pair, model, attempts, replay))
        checks.append(result[0])
    signals = measure_names(bench)
    raw = [{f: row[f] for f in signals} for row in checks]
    if (len(accepted) != len(local)-1 or any(row["design_id"] != d["design_id"] for row in checks)
            or not agrees(kind, point["vdd_v"], *raw)):
        raise ValueError("unconfirmed refinement")
    primary = original[0]["results"][str(rid)]
    reference = next(a for a in original[1:3] if str(rid) in a["results"]
                     and not agrees(kind, point["vdd_v"], primary, a["results"][str(rid)]))
    other = reference["results"][str(rid)]
    for f in signals:
        if not math.isclose(primary[f], other[f], rel_tol=1e-3, abs_tol=1e-11 if f == "i_vdd" else 1e-6):
            repairs.append(dict(topology=task["top"], design_id=d["design_id"], run_id=run,
                                original_condition_id=point["condition_id"], original_batch=task["label"]+"-batch",
                                original_row_id=rid, disputed_check=Path(reference["artifact"]).name,
                                control_design_id=pair[1]["design_id"], signal=f, original=primary[f], check=other[f],
                                comparison_condition_id=checks[0]["condition_id"], comparison=raw[0][f],
                                condition_id=checks[1]["condition_id"], corrected=raw[1][f]))
    accepted.insert(rid-1, checks[-1])
    return accepted


def export_category(work: Path, run: str, out: Path, kind: str, inherited: list[dict]) -> tuple[list, dict, list]:
    """Require contiguous batches, raw HSPICE evidence and the exact frozen candidate complement."""
    data = work / "data"
    source = data / "sources" / run
    base = data / "releases" / CANDIDATES["phase5"]
    config = configuration(source, True, True)
    models = read(base / "models.json")
    points = read(base / "conditions.json")
    headers = read(source / "headers.json")
    tasks = defaultdict(list)
    for task in read(work / "runs/experiments" / run / "tasks.json"):
        tasks[task["top"], task["condition_id"]].append(task)
    attempts, extra, repairs = [], {}, []
    fields = list(next(table(base, kind)))
    with (compressed(out / f"{kind}.csv.gz", fields) as writer,
          gzip.GzipFile(str(out / f"{kind}_designs.jsonl.gz"), "wb", mtime=0, compresslevel=5) as records):
        writer.writerows(table(base, kind))
        for d in inherited:
            records.write((json.dumps(d, allow_nan=False) + "\n").encode())
        for top, (category, _) in topologies(config).items():
            if category != kind:
                continue
            graph, dut, bench = system(source, kind, config, top)
            pending = {r["design_id"]: r for r in table(base, top + "_candidates") if r["selected"] == "0"}
            for pdk, model in models.items():
                rows = read(data / "design" / run / f"{top}-{pdk}.json")
                for d in rows:
                    frozen = pending.pop(d["design_id"])
                    if d["pdk"] != pdk or any(frozen[k] != str(v) for k, v in d["parameters"].items()):
                        raise ValueError(f"changed system sizing at {top}/{pdk}")
                    records.write((json.dumps(d, allow_nan=False) + "\n").encode())
                for cid, point in points.items():
                    if point["pdk"] != pdk or (top, cid) not in tasks:
                        continue
                    template = headers[point_label(point)] + render_dut(dut, graph, model) + bench
                    cursor = 0
                    for task in tasks[top, cid]:
                        if task["start"] != cursor or not cursor < task["stop"] <= len(rows):
                            raise ValueError(f"batch gap or overlap at {top}/{cid}")
                        payload = read(data / "performance" / run / f"{task['label']}.json")
                        if "refinements" in payload:
                            writer.writerows(checked_refinement(work, run, task, point, kind, template, bench,
                                                               rows, model, attempts, payload, extra, repairs))
                        else:
                            writer.writerows(checked_batch(work, run, task, point, kind, template, rows,
                                                          model, attempts, payload))
                        cursor = task["stop"]
                    if cursor != len(rows):
                        raise ValueError(f"incomplete system batch at {top}/{cid}")
            if pending:
                raise ValueError(f"omitted frozen candidates at {top}")
            print(f"Audited HSPICE evidence for {top}", flush=True)
    return attempts, extra, repairs


def by_class(base: Path, graphs: dict) -> dict[str, list[dict]]:
    kinds = {g["topology_id"]: g["class"] for g in graphs.values()}
    records = defaultdict(list)
    for d in read(base / "designs.json"):
        records[kinds[d["topology_id"]]].append(d)
    return records


def audit_category(repo: Path, out: Path, run: str, kind: str, inherited: list[dict],
                   old_count: int, attempts: dict) -> list[dict]:
    """Recreate the Sobol population and join every raw measurement by design, condition and attempt."""
    base = out.parent / CANDIDATES["phase5"]
    config = configuration(repo, True, True)
    models = read(out / "models.json")
    graphs = read(out / "graphs.json")
    points = read(out / "conditions.json")
    original_points = read(base / "conditions.json")
    curves = Counter((r["condition_id"], r["model"], int(r["size"])) for r in table(out, "device_curves"))
    original = defaultdict(list)
    for d in inherited[:old_count]:
        original[d["topology_id"], d["pdk"]].append(d)
    repairs = defaultdict(list)
    if (out / "corrections.csv").exists():
        for correction in table(out, "corrections"):
            if graphs[correction["topology"]]["class"] == kind:
                repairs[correction["design_id"], correction["condition_id"]].append(correction)
    expected, valid, stats = {}, {}, defaultdict(Counter)
    groups = set()
    with gzip.open(out / f"{kind}_designs.jsonl.gz", "rt") as stream:
        for d in inherited:
            if json.loads(next(stream)) != d:
                raise ValueError("changed parent design")
        for top, (category, seed) in topologies(config).items():
            if category != kind:
                continue
            graph, _, bench = system(repo, kind, config, top)
            if graphs[top] != graph:
                raise ValueError(f"changed graph at {top}")
            revision, signals = key(bench), measure_names(bench)
            for cid, pt in original_points.items():
                if pt["testbench_rev"] == revision:
                    valid[cid] = (top, signals)
            for i, (pdk, model) in enumerate(models.items()):
                space = read(repo / f"configs/spaces/ota_5t/{pdk}.json")
                rows = designs(kind, config, graph, pdk, model, space, seed+i,
                               original.pop((graph["topology_id"], pdk), []))
                pending = sorted(rows[config["measure_per_cell"]:], key=lambda d: d["design_id"])
                for d in pending:
                    if json.loads(next(stream)) != d:
                        raise ValueError(f"changed sizing, split or binding at {top}/{pdk}")
                for d in rows:
                    if d["group_id"] in groups or d["design_id"] in expected:
                        raise ValueError("duplicate system design or group")
                    groups.add(d["group_id"])
                    expected[d["design_id"]] = d
                    stats[top, pdk][d["split"]] += 1
        if original or next(stream, None) is not None:
            raise ValueError(f"incomplete design join for {kind}")
    if any(expected[d["design_id"]] != d for d in inherited):
        raise ValueError("changed measured prefix")
    seen, identities = set(), set()
    previous = iter(table(base, kind))
    for row in table(out, kind):
        parent = next(previous, None)
        if parent is not None and row != parent:
            raise ValueError(f"changed {kind} parent observation")
        did, cid, pdk = row["design_id"], row["condition_id"], row["pdk"]
        d, pt = expected[did], points[cid]
        physical = cid
        if cid not in original_points:
            corrections = repairs.pop((did, cid))
            physical = corrections[0]["original_condition_id"]
            for correction in corrections:
                label = correction["original_batch"].removesuffix("-batch")
                control = expected[correction["control_design_id"]]
                if (d["split"] != "train" or control["split"] != "train" or d == control
                        or control["pdk"] != pdk or control["topology_id"] != d["topology_id"]
                        or physical != correction["original_condition_id"]
                        or row[correction["signal"]] != correction["corrected"]
                        or row["row_id"] != "1" or row["batch_id"] != f"{label}-fine{FACTORS[-1]}-batch"):
                    raise ValueError(f"wrong corrected result for {did}")
        top, fields = valid[physical]
        a = attempts[row["run_id"], row["batch_id"]]
        identity = (row["run_id"], row["batch_id"], row["row_id"])
        if ((did, physical) in seen or identity in identities or pt["pdk"] != pdk or d["pdk"] != pdk
                or (parent is None and row["run_id"] != run) or row["topology"] != top
                or d["topology_id"] != graphs[top]["topology_id"] or d["split"] != row["split"]
                or row["length_nm"] != str(d["length_nm"]) or row["pool"] != models[pdk]["pool"]
                or row["size_unit"] != models[pdk]["size_unit"] or row["status"] != "completed"
                or a["condition_id"] != cid or a["class"] != kind or a["engine"] != "hspice"
                or a["topology"] != top or a["status"] != "completed" or a["warnings"] != row["batch_warning_count"]
                or row["row_id"] in a["superseded_row_ids"].split()
                or any(row[k] != str(pt[k]) for k in ("temperature_c", "corner", "vdd_v"))
                or any(row[k] != str(v) for k, v in d["parameters"].items())):
            raise ValueError(f"incorrect observation or evidence at {did}/{cid}")
        for binding in d["bindings"].values():
            if curves[pt["device_condition_id"], binding["model"], d["parameters"][binding["size"]]] != 5:
                raise ValueError(f"uncharacterized device at {did}")
        raw = {f: float(row[f]) for f in fields}
        if (not all(map(math.isfinite, raw.values()))
                or any(row[k] != str(v) for k, v in metrics(kind, raw, pt["vdd_v"]).items())):
            raise ValueError(f"invalid metric or label at {did}/{cid}")
        stats[top, pdk][row["functionality"]] += 1
        seen.add((did, physical))
        identities.add(identity)
    if repairs or next(previous, None) is not None or len(seen) != 3*len(expected):
        raise ValueError(f"incomplete condition coverage for {kind}")
    for a in attempts.values():
        cell = stats[a["topology"], points[a["condition_id"]]["pdk"]]
        cell["warnings"] += int(a["warnings"])
        cell["failed_attempts"] += int(a["status"] != "completed")
        cell["job_seconds"] += float(a["elapsed_s"])
    return [dict(circuit=kind, topology=top, pool=models[pdk]["pool"], pdk=pdk,
                 **{k: c[k] for k in ("train", "validation", "test", "functional", "nonfunctional",
                                      "warnings", "failed_attempts")}, job_seconds=round(c["job_seconds"], 3))
            for (top, pdk), c in stats.items()]


def audit(repo: Path, folder: Path, manifest: dict) -> list[dict]:
    """Verify the complete collection without HSPICE or local run files."""
    base = folder.parent / CANDIDATES["phase5"]
    parent = read(base / "manifest.json")
    check_files(base, parent)
    check_files(repo, {"sha256": parent["inputs_sha256"]})
    graphs = read(folder / "graphs.json")
    inherited = by_class(base, graphs)
    run = manifest["run_id"]
    if (manifest["base"] != base.name or manifest["base_sha256"] != digest(base / "manifest.json")
            or manifest["inputs_sha256"] != parent["inputs_sha256"] or graphs != read(base / "graphs.json")
            or manifest["topologies"] != parent["topologies"] or manifest["designs"] != parent["candidates"]
            or manifest["inherited_designs"] != parent["designs"] or manifest["splits"] != parent["candidate_splits"]
            or manifest["designs_per_cell"] != parent["designs_per_cell"]
            or manifest["observations"] != 3*manifest["designs"]):
        raise ValueError("wrong system population or parent")
    attempts = defaultdict(dict)
    original = iter(table(base, "attempts"))
    for a in table(folder, "attempts"):
        old = next(original, None)
        identity = a["run_id"], a["batch_id"]
        if (identity in attempts[a["class"]] or (old is not None and a != old)
                or (old is None and a["run_id"] != run)):
            raise ValueError(f"wrong attempt identity at {identity}")
        attempts[a["class"]][identity] = a
    if next(original, None) is not None:
        raise ValueError("missing parent attempts")
    config = configuration(repo, True, True)
    points = read(base / "conditions.json")
    repairs = list(table(folder, "corrections")) if (folder / "corrections.csv").exists() else []
    if len(repairs) != manifest["corrections"]:
        raise ValueError("wrong correction count")
    for r in repairs:
        top = r["topology"]
        kind = graphs[top]["class"]
        _, _, bench = system(repo, kind, config, top)
        original_pt = points[r["original_condition_id"]]
        for name, factor in zip(("comparison_condition_id", "condition_id"), FACTORS):
            _, pt = finer(bench, original_pt, factor)
            if pt["condition_id"] != r[name]:
                raise ValueError("wrong refinement bench revision")
            points[r[name]] = pt
        initial = attempts[kind][run, r["original_batch"]]
        other = attempts[kind][run, r["disputed_check"]]
        tol = 1e-11 if r["signal"] == "i_vdd" else 1e-6
        if (r["run_id"] != run or initial["condition_id"] != r["original_condition_id"]
                or other["condition_id"] != r["original_condition_id"]
                or r["original_row_id"] not in initial["superseded_row_ids"].split()
                or r["original_row_id"] not in other["superseded_row_ids"].split()
                or math.isclose(float(r["original"]), float(r["check"]), rel_tol=1e-3, abs_tol=tol)
                or not math.isclose(float(r["comparison"]), float(r["corrected"]), rel_tol=1e-3, abs_tol=tol)):
            raise ValueError("invalid correction or convergence")
    if points != read(folder / "conditions.json") or len(points) != manifest["conditions"]:
        raise ValueError("wrong operating conditions")
    old_classes = configuration(repo, True)["classes"]
    with ProcessPoolExecutor(max_workers=len(inherited)) as pool:
        jobs = [pool.submit(audit_category, repo, folder, run, kind, inherited[kind],
                            len(inherited[kind]) if kind in old_classes else 0, attempts[kind])
                for kind in config["classes"]]
        rows = [cell for job in jobs for cell in job.result()]
    if (len(rows) != len(graphs)*len(read(folder / "models.json"))
            or any(sum(r[k] for r in rows) != count for k, count in manifest["splits"].items())
            or sum(r["functional"]+r["nonfunctional"] for r in rows) != manifest["observations"]):
        raise ValueError("incomplete system coverage")
    return rows


def publish(work: Path, run: str, folder: Path, frozen: dict, attempts: list[dict]) -> None:
    data = work / "data"
    source = data / "sources" / run
    report = work / "runs/experiments" / run
    base = data / "releases" / CANDIDATES["phase5"]
    parent = read(base / "manifest.json")
    check_files(source, {"sha256": parent["inputs_sha256"]})
    graphs = read(data / "topology" / run / "graphs.json")
    points = read(data / "performance" / run / "conditions.json")
    if graphs != read(base / "graphs.json") or points != read(base / "conditions.json"):
        raise ValueError("changed hierarchy or PVT catalog")
    inherited = by_class(base, graphs)
    attempts = list(table(base, "attempts")) + attempts
    repairs = []
    with TemporaryDirectory(dir=folder.parent) as tmp:
        out = Path(tmp)
        for name in ("models.json", "device_curves.csv", "graphs.json"):
            shutil.copyfile(base / name, out / name)
        with ProcessPoolExecutor(max_workers=len(inherited)) as pool:
            jobs = [pool.submit(export_category, work, run, out, kind, rows) for kind, rows in inherited.items()]
            for job in jobs:
                records, extra, corrections = job.result()
                attempts.extend(records)
                points.update(extra)
                repairs.extend(corrections)
        write_json(out / "conditions.json", points)
        write_table(out / "attempts.csv", attempts)
        if repairs:
            write_table(out / "corrections.csv", repairs)
        manifest = dict(release_id=folder.name, purpose="phase5_completion", run_id=run, base=base.name,
                        base_sha256=digest(base / "manifest.json"), inputs_sha256=parent["inputs_sha256"],
                        frozen_sha256=digest(report / "frozen.json"), collection_sha256=digest(report / "collection.json"),
                        sampling={k: frozen[k] for k in ("numpy", "scipy", "jobs")}, topologies=parent["topologies"],
                        designs_per_cell=parent["designs_per_cell"], inherited_designs=parent["designs"],
                        designs=parent["candidates"], splits=parent["candidate_splits"],
                        observations=3*parent["candidates"], conditions=len(points), corrections=len(repairs),
                        qualification="Schematic HSPICE. See docs/dataset.md for timestep sensitivity and corrections.")
        write_table(out / "coverage.csv", audit(source, out, manifest))
        manifest["sha256"] = {p.name: digest(p) for p in sorted(out.iterdir())}
        write_json(out / "manifest.json", manifest)
        out.rename(folder)
