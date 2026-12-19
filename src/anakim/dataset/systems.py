"""Phase 5 system collection with the pinned Phase 1 device curves."""

from collections import Counter, defaultdict
import math
from pathlib import Path
import shutil
from tempfile import TemporaryDirectory

from anakim.dataset.audit import audit_rc
from anakim.dataset.expanded_release import checked_batch
from anakim.dataset.expansion import prepare_models, seal
from anakim.dataset.ota import pilot_conditions, point_label
from anakim.dataset.phase1 import attempt_record, check_files
from anakim.dataset.quality import table
from anakim.dataset.qualification import snapshot
from anakim.dataset.release import read, write_table
from anakim.design.systems import designs, system
from anakim.design.transient import measure_names, render_dut, tran_condition
from anakim.pdk.catalog import digest, inventory
from anakim.performance.benches import metrics
from anakim.simulation.qualification import write_json


def freeze(repo: Path, work: Path, run: str, jobs: int) -> None:
    pilot = read(repo / "configs/pilot.json")
    data = work / "data"
    base = data / "releases/phase1-v2"
    parent = read(base / "manifest.json")
    check_files(base, parent)
    models, roots = inventory(repo, pilot)
    if models != read(base / "models.json"):
        raise ValueError("system model revisions differ from device curves")
    source = snapshot(repo, work, run, parent["pdks"], "phase5.py")
    path = Path("configs/spaces/phase5.json")
    shutil.copyfile(repo / path, source / path)
    config = read(source / path)
    devices = prepare_models(source, data, run, pilot, models, roots)
    graphs, points, tasks = {}, {}, []
    for index, (kind, spec) in enumerate(config["classes"].items()):
        top = spec["topology"]
        folder = Path("circuits") / kind / top
        shutil.copytree(repo / folder, source / folder)
        graph, _, bench = system(source, kind, config)
        graphs[top] = graph
        for i, (pdk, model) in enumerate(models.items()):
            space = read(source / f"configs/spaces/ota_5t/{pdk}.json")
            rows = designs(kind, config, graph, pdk, model, space, config["seed"] + 100*index + i)
            write_json(data / "design" / run / f"{top}-{pdk}.json", rows)
        for device in devices:
            point = tran_condition(device, spec, bench)
            cid = point["condition_id"]
            points[cid] = point
            tasks.append(dict(top=top, condition_id=cid, start=0, stop=config["designs_per_cell"],
                              label=f"{top}-{point_label(point)}"))
    if len(points) != len(tasks) or len(graphs) != len(config["classes"]):
        raise ValueError("ambiguous topology or condition")
    seal(work, run, jobs, base, graphs, points, tasks)


def publish(work: Path, run: str, version: str) -> None:
    data = work / "data"
    source = data / "sources" / run
    folder = data / "releases" / version
    if folder.exists():
        raise FileExistsError(folder)
    report = work / "runs/experiments" / run
    frozen = read(report / "frozen.json")
    collected = read(report / "collection.json")
    for record in (frozen, collected):
        if record["run_id"] != run:
            raise ValueError("wrong system run")
        check_files(work, record)
    base = data / "releases" / frozen["base"]
    check_files(base, read(base / "manifest.json"))
    config = read(source / "configs/spaces/phase5.json")
    models = read(data / "pdk" / run / "catalog.json")
    if models != read(base / "models.json"):
        raise ValueError("wrong model revisions")
    headers = read(source / "headers.json")
    graphs = read(data / "topology" / run / "graphs.json")
    points = read(data / "performance" / run / "conditions.json")
    attempts = [dict(attempt_record(work, run, "rc", "", a), topology="", superseded_row_ids="")
                for a in audit_rc(work, run)]
    records, observations = {}, defaultdict(list)
    for task in read(report / "tasks.json"):
        top = task["top"]
        kind = graphs[top]["class"]
        graph, dut, bench = system(source, kind, config)
        point = points[task["condition_id"]]
        pdk = point["pdk"]
        rows = read(data / "design" / run / f"{top}-{pdk}.json")
        records[top, pdk] = rows
        template = headers[point_label(point)] + render_dut(dut, graph, models[pdk]) + bench
        observations[kind].extend(checked_batch(work, run, task, point, kind, template, rows, models[pdk], attempts))

    with TemporaryDirectory(dir=folder.parent) as tmp:
        out = Path(tmp)
        for name in ("models.json", "device_curves.csv"):
            shutil.copyfile(base / name, out / name)
        write_json(out / "graphs.json", graphs)
        write_json(out / "conditions.json", points)
        rows = [r for cell in records.values() for r in cell]
        write_json(out / "designs.json", rows)
        write_table(out / "attempts.csv", attempts)
        for kind, values in observations.items():
            write_table(out / f"{kind}.csv", values)
        inputs = {f.removeprefix(f"data/sources/{run}/"): h for f, h in frozen["sha256"].items()
                  if f.startswith((f"data/sources/{run}/circuits/", f"data/sources/{run}/configs/",
                                   f"data/sources/{run}/src/anakim/performance/"))}
        manifest = dict(release_id=version, purpose="phase5_systems", run_id=run,
                        base=frozen["base"], base_sha256=digest(base / "manifest.json"),
                        collection_sha256=digest(report / "collection.json"), frozen_sha256=digest(report / "frozen.json"),
                        inputs_sha256=inputs, sampling={k: frozen[k] for k in ("numpy", "scipy", "jobs")},
                        designs=len(rows), splits=Counter(r["split"] for r in rows),
                        observations=sum(map(len, observations.values())), conditions=len(points),
                        qualification="HSPICE schematic checks with ideal elements. See docs/collections.md.")
        write_table(out / "coverage.csv", audit(source, out, manifest))
        manifest["sha256"] = {p.name: digest(p) for p in sorted(out.iterdir())}
        write_json(out / "manifest.json", manifest)
        out.rename(folder)


def audit(repo: Path, folder: Path, manifest: dict) -> list[dict]:
    """Recreate every design, block binding, PVT join and functional decision offline."""
    check_files(repo, {"sha256": manifest["inputs_sha256"]})
    config = read(repo / "configs/spaces/phase5.json")
    models = read(folder / "models.json")
    graphs = read(folder / "graphs.json")
    points = read(folder / "conditions.json")
    devices = pilot_conditions(read(repo / "configs/pilot.json"), models,
                               (repo / "circuits/ota/ota_5t/tb_dc.sp").read_text())
    curves = Counter((r["condition_id"], r["model"], int(r["size"])) for r in table(folder, "device_curves"))
    attempts = {a["batch_id"]: a for a in table(folder, "attempts")}
    expected, seen, groups, stats = {}, set(), set(), defaultdict(Counter)
    for index, (kind, spec) in enumerate(config["classes"].items()):
        top = spec["topology"]
        graph, _, bench = system(repo, kind, config)
        if graphs[top] != graph:
            raise ValueError(f"changed hierarchy at {top}")
        for i, (pdk, model) in enumerate(models.items()):
            space = read(repo / f"configs/spaces/ota_5t/{pdk}.json")
            rows = designs(kind, config, graph, pdk, model, space, config["seed"] + 100*index + i)
            for d in rows:
                if d["group_id"] in groups or d["design_id"] in expected:
                    raise ValueError("duplicate system geometry")
                groups.add(d["group_id"])
                expected[d["design_id"]] = d
                stats[kind, pdk][d["split"]] += 1
        valid = {pt["condition_id"]: pt for pt in (tran_condition(device, spec, bench) for device in devices)}
        for row in table(folder, kind):
            did, cid, pdk = row["design_id"], row["condition_id"], row["pdk"]
            d, pt, a = expected[did], valid[cid], attempts[row["batch_id"]]
            if ((did, cid) in seen or points[cid] != pt or pt["pdk"] != pdk or d["pdk"] != pdk
                    or d["topology_id"] != graph["topology_id"] or row["topology"] != top or d["split"] != row["split"]
                    or row["pool"] != models[pdk]["pool"] or row["size_unit"] != models[pdk]["size_unit"]
                    or row["length_nm"] != str(d["length_nm"]) or a["condition_id"] != cid or a["engine"] != "hspice"
                    or row["status"] != "completed" or a["status"] != "completed" or a["class"] != kind
                    or row["run_id"] != manifest["run_id"] or a["run_id"] != row["run_id"]
                    or row["row_id"] in a["superseded_row_ids"].split()
                    or any(row[k] != str(pt[k]) for k in ("temperature_c", "corner", "vdd_v"))
                    or any(row[k] != str(v) for k, v in d["parameters"].items())):
                raise ValueError(f"invalid system observation {did}/{cid}")
            for binding in d["bindings"].values():
                if curves[pt["device_condition_id"], binding["model"], d["parameters"][binding["size"]]] != 5:
                    raise ValueError(f"missing system device curve {did}")
            raw = {f: float(row[f]) for f in measure_names(bench)}
            if (not all(map(math.isfinite, raw.values()))
                    or any(row[k] != str(v) for k, v in metrics(kind, raw, pt["vdd_v"]).items())):
                raise ValueError(f"changed system metric or label {did}/{cid}")
            stats[kind, pdk][row["functionality"]] += 1
            seen.add((did, cid))
    actual = read(folder / "designs.json")
    if (len(actual) != len(expected) or {d["design_id"]: d for d in actual} != expected
            or len(expected) != manifest["designs"]
            or Counter(r["split"] for r in expected.values()) != manifest["splits"]
            or len(seen) != 3*len(expected) or len(seen) != manifest["observations"]
            or len(points) != manifest["conditions"] or len(points) != len(devices)*len(graphs)):
        raise ValueError("system design, split or condition coverage changed")
    for a in attempts.values():
        if a["class"] == "rc":
            continue
        cell = stats[a["class"], points[a["condition_id"]]["pdk"]]
        cell["warnings"] += int(a["warnings"])
        cell["failed_attempts"] += int(a["status"] != "completed")
        cell["job_seconds"] += float(a["elapsed_s"])
    return [dict(circuit=kind, topology=config["classes"][kind]["topology"], pool=models[pdk]["pool"], pdk=pdk,
                 **{k: c[k] for k in ("train", "validation", "test", "functional", "nonfunctional",
                                      "warnings", "failed_attempts")}, job_seconds=round(c["job_seconds"], 3))
            for (kind, pdk), c in stats.items()]


def verify(repo: Path, folder: Path) -> None:
    manifest = read(folder / "manifest.json")
    check_files(folder, manifest)
    base = folder.parent / manifest["base"]
    if digest(base / "manifest.json") != manifest["base_sha256"]:
        raise ValueError("wrong device source")
    for name in ("models.json", "device_curves.csv"):
        if manifest["sha256"][name] != read(base / "manifest.json")["sha256"][name]:
            raise ValueError("changed device table")
    rows = audit(repo, folder, manifest)
    if [{k: str(v) for k, v in r.items()} for r in rows] != list(table(folder, "coverage")):
        raise ValueError("system coverage report differs")
    print(f"Verified {manifest['designs']} designs and {manifest['observations']} observations")
