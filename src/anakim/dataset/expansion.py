"""Freeze the Phase 1 expansion, then collect checked HSPICE batches."""

from collections import defaultdict
from concurrent.futures import ThreadPoolExecutor, as_completed
import json
from pathlib import Path
import re
import shutil

from anakim.dataset.audit import audit_pilot
from anakim.dataset.ota import pilot_conditions, point_label
from anakim.dataset.phase1 import check_files
from anakim.dataset.qualification import snapshot
from anakim.dataset.release import read
from anakim.design.expansion import additions, circuit, operating_point
from anakim.design.transient import render_dut
from anakim.pdk.catalog import digest, inventory, model_lines
from anakim.simulation.multiplicity import check_multipliers
from anakim.simulation.pilot import measure
from anakim.simulation.qualification import check_rc, passed, write_json
from anakim.simulation.recovery import recover_transient


def baseline(work: Path, manifest: dict) -> dict:
    groups = defaultdict(list)
    for run in (manifest["ota_run"], manifest["transient_run"]):
        for d in read(work / "data/design" / run / "designs.json"):
            groups[d["topology_id"], d["pdk"]].append(d)
    return groups


def freeze(repo: Path, work: Path, version: str, jobs: int) -> None:
    import numpy
    import scipy

    pilot = read(repo / "configs/pilot.json")
    cfg = read(repo / "configs/spaces/expansion.json")
    config = read(repo / "configs/spaces/transient.json")
    manifest = audit_pilot(work, cfg["base"])
    check_files(repo, {"sha256": manifest["inputs_sha256"]})
    catalog, roots = inventory(repo, pilot)
    base = work / "data/releases" / cfg["base"]
    if catalog != read(base / "models.json") or any(p["status"] != "ready" for p in catalog.values()):
        raise ValueError("pilot model pins required")
    groups = baseline(work, manifest)
    sources = snapshot(repo, work, version, manifest["pdks"], "expand_phase1.py")
    for filename in ("transient.json", "expansion.json"):
        shutil.copyfile(repo / "configs/spaces" / filename, sources / "configs/spaces" / filename)
    for kind in cfg["topologies"]:
        shutil.copytree(repo / "circuits" / kind, sources / "circuits" / kind, dirs_exist_ok=True)
    data = work / "data"
    report = work / "runs/experiments" / version
    devices = pilot_conditions(pilot, catalog, (sources / "circuits/ota/ota_5t/tb_dc.sp").read_text())
    headers = {}
    for pt in devices:
        pdk, label = pt["pdk"], point_label(pt)
        cards = model_lines(pdk, catalog[pdk], roots[pdk], pt["corner"], sources / "models" / label)
        headers[label] = (f"* Anakim {label}\n.temp {pt['temperature_c']}\n.param vd={pt['vdd_v']}\n"
                          f".option icsweep=0 measdgt=10 measfail=1\n{cards}\n")
    write_json(sources / "headers.json", headers)
    write_json(data / "pdk" / version / "catalog.json", catalog)
    graphs, tasks, points = {}, [], {}
    for kind, names in cfg["topologies"].items():
        for top in names:
            graph, _, bench = circuit(sources, kind, top, config)
            graphs[top] = graph
            for pdk, model in catalog.items():
                old = groups.get((graph["topology_id"], pdk), [])
                rows = additions(sources, cfg, pilot, config, graph, pdk, model, old,
                                 manifest["ota_adaptation"][pdk]["threshold_vdd_ratio"])
                if len({d["group_id"] for d in old + rows}) != cfg["designs_per_topology_pdk"]:
                    raise ValueError(f"duplicate group in {top}/{pdk}")
                path = data / "design" / version / f"{top}-{pdk}.json"
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_text(json.dumps(rows, allow_nan=False))
                pieces = 4 if kind == "buck" and pdk == "ihp_sg13g2" else 2 if kind == "buck" else 1
                for pt in devices:
                    if pt["pdk"] != pdk:
                        continue
                    point = operating_point(pt, model, kind, bench, config)
                    cid = point["condition_id"]
                    points[cid] = point
                    for i in range(pieces):
                        tasks.append(dict(top=top, condition_id=cid, start=i*len(rows)//pieces,
                                          stop=(i+1)*len(rows)//pieces, label=f"{top}-{point_label(pt)}-{i}"))
    if (len(graphs) != 20 or len({g["topology_id"] for g in graphs.values()}) != 20
            or sum(t["stop"]-t["start"] for t in tasks) + manifest["observations"] != 900000):
        raise ValueError("incomplete expansion")
    write_json(data / "topology" / version / "graphs.json", graphs)
    write_json(data / "performance" / version / "conditions.json", points)
    write_json(report / "tasks.json", tasks)
    files = [f for domain in data.iterdir() for f in (domain / version).rglob("*") if f.is_file()]
    files += [base / "manifest.json", report / "tasks.json"]
    write_json(report / "frozen.json", dict(run_id=version, base=cfg["base"], jobs=jobs,
               numpy=numpy.__version__, scipy=scipy.__version__,
               sha256={str(f.relative_to(work)): digest(f) for f in sorted(files)}))
    print(f"Frozen {len(tasks)} batches across {len(graphs)} topologies", flush=True)
    rc = check_rc(work / "runs" / version, (sources / "circuits/smoke/rc_sweep.sp").read_text(), ["hspice"])
    write_json(report / "rc.json", rc)
    if not passed(rc):
        raise RuntimeError(f"failed RC qualification in {rc[-1]['artifact']}")


def collect(repo: Path, work: Path, version: str, jobs: int, resume: bool) -> None:
    if not work.is_absolute() or not re.fullmatch(r"[A-Za-z0-9_-]+", version) or jobs < 1:
        raise ValueError("invalid workspace, run ID or job count")
    if not resume:
        freeze(repo, work, version, jobs)
    report = work / "runs/experiments" / version
    data = work / "data"
    folder = work / "runs/hspice" / version
    sources = data / "sources" / version
    perf = data / "performance" / version
    check_files(work, read(report / "frozen.json"))
    if not passed(read(report / "rc.json")):
        raise RuntimeError("missing successful RC check")
    check_multipliers(work, version, jobs, verify=resume)
    config = read(sources / "configs/spaces/transient.json")
    headers = read(sources / "headers.json")
    points = read(perf / "conditions.json")
    catalog = read(data / "pdk" / version / "catalog.json")
    if inventory(repo, read(sources / "configs/pilot.json"))[0] != catalog:
        raise ValueError("model inventory changed")
    graphs = read(data / "topology" / version / "graphs.json")
    tasks = read(report / "tasks.json")

    def run(task: dict) -> str:
        top, label = task["top"], task["label"]
        point = points[task["condition_id"]]
        model = catalog[point["pdk"]]
        kind = graphs[top]["class"]
        output = perf / f"{label}.json"
        if resume and output.exists():
            return f"{label} already measured"
        rows = read(data / "design" / version / f"{top}-{point['pdk']}.json")[task["start"]:task["stop"]]
        graph, dut, bench = circuit(sources, kind, top, config)
        template = headers[point_label(point)] + render_dut(dut, graph, model) + bench
        if resume and kind != "ota" and (folder / f"{label}-reverse/attempt.json").exists():
            payload = recover_transient(folder, label, template, rows, point, kind)
        else:
            attempt = label
            retry = 0
            while (folder / f"{attempt}-batch").exists():
                retry += 1
                attempt = f"{label}-retry{retry}"
            payload = measure(folder, attempt, template, rows, point, kind)
        output.with_suffix(".tmp").write_text(json.dumps(payload, allow_nan=False))
        output.with_suffix(".tmp").rename(output)
        return f"{label} checked {len(rows)} rows"

    failures = {}
    with ThreadPoolExecutor(max_workers=jobs) as pool:
        futures = {pool.submit(run, task): task["label"] for task in tasks}
        for i, future in enumerate(as_completed(futures), 1):
            if future.exception():
                label = futures[future]
                failures[label] = str(future.exception())
                print(f"FAILED {label} {failures[label]}", flush=True)
            else:
                print(f"{i}/{len(tasks)} {future.result()}", flush=True)
    if failures:
        write_json(report / "failures.json", failures)
        raise RuntimeError(f"{len(failures)} incomplete batches")
    check_files(work, read(report / "frozen.json"))
    files = [report / "frozen.json", report / "rc.json", report / "multiplicity.json", *sorted(perf.glob("*.json"))]
    write_json(report / "collection.json", dict(run_id=version, jobs=jobs,
               sha256={str(f.relative_to(work)): digest(f) for f in files}))
