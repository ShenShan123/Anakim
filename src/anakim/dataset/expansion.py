"""Freeze the Phase 1 expansion, then collect checked HSPICE batches."""

from collections import defaultdict
from concurrent.futures import ThreadPoolExecutor, as_completed
import json
import math
from pathlib import Path
import re
import shutil

from anakim.dataset.audit import audit_pilot
from anakim.dataset.ota import pilot_conditions, point_label
from anakim.dataset.phase1 import check_files
from anakim.dataset.archive import CANDIDATES
from anakim.dataset.quality import connectivity, table
from anakim.dataset.qualification import snapshot
from anakim.dataset.release import read
from anakim.design.expansion import additions, candidates, circuit, operating_point
from anakim.design.systems import frozen_configuration, system
from anakim.design.transient import render_dut
from anakim.pdk.catalog import digest, inventory, model_lines
from anakim.simulation.multiplicity import check_multipliers
from anakim.simulation.pilot import measure
from anakim.simulation.qualification import check_rc, passed, write_json
from anakim.simulation.recovery import recover_transient
from anakim.simulation.refinement import refine


def baseline(work: Path, manifest: dict) -> dict:
    groups = defaultdict(list)
    for run in (manifest["ota_run"], manifest["transient_run"]):
        for d in read(work / "data/design" / run / "designs.json"):
            groups[d["topology_id"], d["pdk"]].append(d)
    return groups


def prior_groups(base: Path, cfg: dict) -> dict:
    manifest = read(base / "manifest.json")
    check_files(base, manifest)
    groups = defaultdict(list)
    for row in table(base, "splits"):
        groups[row["topology_id"], row["pdk"]].append({"group_id": row["group_id"]})
    for top, graph in read(base / "graphs.json").items():
        if top not in cfg["topologies"][graph["class"]]:
            raise ValueError(f"missing parent topology {top}")
    return groups


def pending_rows(rows: list[dict], published: dict, selected: int) -> list[dict]:
    """Require the exact frozen assignments and sizes before excluding measured rows."""
    for i, design in enumerate(rows):
        candidate = published.pop(design["design_id"])
        if (candidate["selected"] != str(int(i < selected))
                or any(candidate[k] != str(design[k]) for k in
                       ("pdk", "topology_id", "group_id", "split", "space_id", "seed", "stage"))
                or any(candidate[k] != str(v) for k, v in design["parameters"].items())):
            raise ValueError(f"changed frozen candidate {design['design_id']}")
    return rows[selected:]


def batch_limit(kind: str, top: str, pdk: str) -> int:
    """Keep the longest switching and PSP batches below the solver timeout."""
    if kind == "buck":
        if top in ("cmos_driver", "interleaved_pwm"):
            return 256 if pdk == "ihp_sg13g2" else 768
        return 512 if pdk == "ihp_sg13g2" else 1500
    if pdk == "ihp_sg13g2" or (kind == "opamp" and pdk == "freepdk45"):
        return 1024
    return 4096


def freeze(repo: Path, work: Path, version: str, jobs: int, collection: bool = False,
           remaining: bool = False) -> None:
    pilot = read(repo / "configs/pilot.json")
    name = "collection.json" if collection else "expansion.json"
    cfg = read(repo / "configs/spaces" / name)
    config = read(repo / "configs/spaces/transient.json")
    base = work / "data/releases" / cfg["base"]
    manifest = read(base / "manifest.json") if collection else audit_pilot(work, cfg["base"])
    check_files(repo, {"sha256": manifest["inputs_sha256"]})
    catalog, roots = inventory(repo, pilot)
    if catalog != read(base / "models.json") or any(p["status"] != "ready" for p in catalog.values()):
        raise ValueError("pilot model pins required")
    groups = prior_groups(base, cfg) if collection else baseline(work, manifest)
    if remaining:
        prior = base.parent / CANDIDATES["phase1"]
        grid = read(prior / "manifest.json")
        check_files(prior, grid)
        check_files(repo, {"sha256": grid["inputs_sha256"]})
        if grid["base_sha256"] != digest(base / "manifest.json") or grid["topologies"] != cfg["topologies"]:
            raise ValueError("unexpected Phase 1 candidate grid")
    sample = candidates if collection else additions
    sources = snapshot(repo, work, version, manifest["pdks"], "expand_phase1.py")
    for filename in ("transient.json", name):
        shutil.copyfile(repo / "configs/spaces" / filename, sources / "configs/spaces" / filename)
    for kind in cfg["topologies"]:
        shutil.copytree(repo / "circuits" / kind, sources / "circuits" / kind, dirs_exist_ok=True)
    data = work / "data"
    devices = prepare_models(sources, data, version, pilot, catalog, roots)
    graphs, tasks, points = {}, [], {}
    for kind, names in cfg["topologies"].items():
        if remaining:
            published = {r["design_id"]: r for r in table(prior, kind + "_candidates")}
        for top in names:
            graph, _, bench = circuit(sources, kind, top, config)
            graphs[top] = graph
            for pdk, model in catalog.items():
                old = groups.get((graph["topology_id"], pdk), [])
                rows = sample(sources, cfg, pilot, config, graph, pdk, model, old,
                              manifest["ota_adaptation"][pdk]["threshold_vdd_ratio"])
                if len({d["group_id"] for d in old + rows}) != cfg["designs_per_topology_pdk"]:
                    raise ValueError(f"duplicate group in {top}/{pdk}")
                if remaining:
                    rows = pending_rows(rows, published, cfg["measure_per_cell"])
                path = data / "design" / version / f"{top}-{pdk}.json"
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_text(json.dumps(rows, allow_nan=False))
                pieces = 1
                if remaining:
                    pieces = math.ceil(len(rows)/batch_limit(kind, top, pdk))
                elif collection:
                    rows = rows[:cfg["measure_per_cell"]]
                elif kind == "buck":
                    pieces = 4 if pdk == "ihp_sg13g2" else 2
                for pt in devices:
                    if pt["pdk"] != pdk:
                        continue
                    point = operating_point(pt, model, kind, bench, config)
                    cid = point["condition_id"]
                    points[cid] = point
                    for i in range(pieces):
                        tasks.append(dict(top=top, condition_id=cid, start=i*len(rows)//pieces,
                                          stop=(i+1)*len(rows)//pieces, label=f"{top}-{point_label(pt)}-{i}"))
        if remaining and published:
            raise ValueError(f"omitted candidates in {kind}")
    count = sum(map(len, cfg["topologies"].values()))
    expected = count * len(devices) * cfg.get("measure_per_cell", cfg["designs_per_topology_pdk"])
    if remaining:
        expected = grid["added_candidates"]*pilot["pilot"]["pvt_points_per_design"]-grid["observations"]
        # Leave short DC sweeps to fill available slots as the switching jobs finish.
        order = ("bandgap", "opamp", "buck", "ldo", "ota")
        tasks.sort(key=lambda t: (order.index(graphs[t["top"]]["class"]), t["start"], t["top"]))
        if any(t["start"] >= t["stop"] for t in tasks):
            raise ValueError("empty measurement batch")
    if (len(graphs) != count or len({connectivity(g) for g in graphs.values()}) != count
            or sum(t["stop"]-t["start"] for t in tasks) != expected - (0 if collection else manifest["observations"])
            or (collection and not read(base / "graphs.json").items() <= graphs.items())):
        raise ValueError("incomplete expansion")
    seal(work, version, jobs, prior if remaining else base, graphs, points, tasks)


def prepare_models(sources: Path, data: Path, version: str, pilot: dict, catalog: dict, roots: dict) -> list[dict]:
    devices = pilot_conditions(pilot, catalog, (sources / "circuits/ota/ota_5t/tb_dc.sp").read_text())
    headers = {}
    for pt in devices:
        pdk, label = pt["pdk"], point_label(pt)
        cards = model_lines(pdk, catalog[pdk], roots[pdk], pt["corner"], sources / "models" / label)
        headers[label] = (f"* Anakim {label}\n.temp {pt['temperature_c']}\n.param vd={pt['vdd_v']}\n"
                          f".option icsweep=0 measdgt=10 measfail=1\n{cards}\n")
    write_json(sources / "headers.json", headers)
    write_json(data / "pdk" / version / "catalog.json", catalog)
    return devices


def seal(work: Path, version: str, jobs: int, base: Path, graphs: dict, points: dict, tasks: list[dict]) -> None:
    import numpy
    import scipy

    data = work / "data"
    sources = data / "sources" / version
    report = work / "runs/experiments" / version
    write_json(data / "topology" / version / "graphs.json", graphs)
    write_json(data / "performance" / version / "conditions.json", points)
    write_json(report / "tasks.json", tasks)
    files = [f for domain in data.iterdir() for f in (domain / version).rglob("*") if f.is_file()]
    files += [base / "manifest.json", report / "tasks.json"]
    write_json(report / "frozen.json", dict(run_id=version, base=base.name, jobs=jobs,
               numpy=numpy.__version__, scipy=scipy.__version__,
               sha256={str(f.relative_to(work)): digest(f) for f in sorted(files)}))
    print(f"Frozen {len(tasks)} batches across {len(graphs)} topologies", flush=True)
    rc = check_rc(work / "runs" / version, (sources / "circuits/smoke/rc_sweep.sp").read_text(), ["hspice"])
    write_json(report / "rc.json", rc)
    if not passed(rc):
        raise RuntimeError(f"failed RC qualification in {rc[-1]['artifact']}")


def collect(repo: Path, work: Path, version: str, jobs: int, resume: bool, collection: bool = False,
            remaining: bool = False) -> None:
    if not work.is_absolute() or not re.fullmatch(r"[A-Za-z0-9_-]+", version) or jobs < 1:
        raise ValueError("invalid workspace, run ID or job count")
    collection = collection or remaining
    if not resume:
        freeze(repo, work, version, jobs, collection, remaining)
    spaces = work / "data/sources" / version / "configs/spaces"
    frozen = read(work / "runs/experiments" / version / "frozen.json")
    if (not (spaces / ("collection.json" if collection else "expansion.json")).exists()
            or remaining != (frozen["base"] == CANDIDATES["phase1"])):
        raise ValueError("run type differs from frozen configuration")
    run_tasks(repo, work, version, jobs, resume)


def run_tasks(repo: Path, work: Path, version: str, jobs: int, resume: bool) -> None:
    report = work / "runs/experiments" / version
    data = work / "data"
    folder = work / "runs/hspice" / version
    sources = data / "sources" / version
    systems = (sources / "configs/spaces/phase5.json").exists()
    perf = data / "performance" / version
    frozen = read(report / "frozen.json")
    check_files(work, frozen)
    if not passed(read(report / "rc.json")):
        raise RuntimeError("missing successful RC check")
    if not systems:
        check_multipliers(work, version, jobs, verify=resume)
    config = (frozen_configuration(sources)
              if systems else read(sources / "configs/spaces/transient.json"))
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
        graph, dut, bench = system(sources, kind, config, top) if systems else circuit(sources, kind, top, config)
        template = headers[point_label(point)] + render_dut(dut, graph, model) + bench
        if resume and kind != "ota" and (folder / f"{label}-reverse/attempt.json").exists():
            if systems and frozen["base"] == CANDIDATES["phase5"]:
                payload = refine(folder, label, template, bench, rows, point, kind)
            else:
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
    files = [report / "frozen.json", report / "rc.json", *sorted(perf.glob("*.json"))]
    if not systems:
        files.insert(2, report / "multiplicity.json")
    write_json(report / "collection.json", dict(run_id=version, jobs=jobs,
               sha256={str(f.relative_to(work)): digest(f) for f in files}))
