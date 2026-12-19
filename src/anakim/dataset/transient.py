"""Freeze and collect the transient portion of Phase 1, one checked point at a time."""

from concurrent.futures import ThreadPoolExecutor, as_completed
import json
from pathlib import Path
import re
import shutil

from anakim.dataset.ota import pilot_conditions, point_label
from anakim.dataset.qualification import snapshot
from anakim.design.transient import load_circuit, render_dut, tran_condition, transient_designs
from anakim.pdk.catalog import digest, inventory, model_lines
from anakim.simulation.pilot import measure
from anakim.simulation.qualification import check_rc, passed, write_json


def collect(repo: Path, work: Path, version: str, jobs: int) -> None:
    import scipy

    if not re.fullmatch(r"[a-zA-Z0-9_-]+", version) or not work.is_absolute() or jobs < 1:
        raise ValueError("invalid workspace, run ID or job count")
    pilot = json.loads((repo / "configs/pilot.json").read_text())
    config = json.loads((repo / "configs/spaces/transient.json").read_text())
    names = pilot["ota_dc"]["pdks"]
    kinds = list(config["classes"])
    catalog, roots = inventory(repo, pilot)
    if set(catalog) != set(names) or any(catalog[n]["status"] != "ready" for n in names):
        raise ValueError("need all six pinned model installations")
    if set(kinds) != set(pilot["circuit_classes"]) - {"ota"}:
        raise ValueError("incomplete topology coverage")
    data = work / "data"
    report = work / "runs/experiments" / version
    folder = work / "runs/hspice" / version
    sources = snapshot(repo, work, version, names, "prepare_transients.py")
    shutil.copyfile(repo / "configs/spaces/transient.json", sources / "configs/spaces/transient.json")
    for kind in kinds:
        path = Path("circuits") / kind / config["classes"][kind]["topology"]
        (sources / path).mkdir(parents=True)
        for filename in ("dut.sp", "tb_tran.sp"):
            shutil.copyfile(repo / path / filename, sources / path / filename)
    circuits = {kind: load_circuit(sources, kind, config) for kind in kinds}
    spaces = {n: json.loads((sources / f"configs/spaces/ota_5t/{n}.json").read_text()) for n in names}
    records = {(k, n): transient_designs(n, catalog[n], circuits[k][0], spaces[n], config, pilot)
               for k in kinds for n in names}
    devices = pilot_conditions(pilot, catalog, (sources / "circuits/ota/ota_5t/tb_dc.sp").read_text())
    tasks = [(k, tran_condition(p, config["classes"][k], circuits[k][2])) for k in kinds for p in devices]
    frozen = data / "design" / version / "designs.json"
    perf = data / "performance" / version
    write_json(frozen, [d for ds in records.values() for d in ds])
    frozen_hash = digest(frozen)
    write_json(perf / "conditions.json", [p for _, p in tasks])
    write_json(data / "topology" / version / "graphs.json", {k: circuits[k][0] for k in kinds})
    write_json(data / "pdk" / version / "catalog.json", catalog)
    print(f"Frozen {len(records)} groups: {frozen_hash}", flush=True)
    rc = check_rc(work / "runs" / version, (sources / "circuits/smoke/rc_sweep.sp").read_text(), ["hspice"])
    write_json(report / "rc.json", rc)
    if not passed(rc):
        raise RuntimeError(f"RC failed in {rc[-1]['artifact']}")

    def run(kind: str, point: dict) -> None:
        name, corner = point["pdk"], point["corner"]
        label = f"{kind}-{point_label(point)}"
        pdk = catalog[name]
        cards = model_lines(name, pdk, roots[name], corner, sources / "models" / label)
        graph, dut, bench = circuits[kind]
        header = (f"* Anakim {label}\n.temp {point['temperature_c']}\n.param vd={point['vdd_v']}\n"
                  f".option icsweep=0 measdgt=10 measfail=1\n{cards}\n")
        deck = header + render_dut(dut, graph, pdk) + bench
        result = measure(folder, label, deck, records[kind, name], point, kind)
        write_json(perf / f"{point['condition_id']}.json", result)
        print(f"{label} checked {len(result['observations'])} rows", flush=True)

    failures = []
    with ThreadPoolExecutor(max_workers=jobs) as pool:
        futures = [pool.submit(run, k, p) for k, p in tasks]
        for future in as_completed(futures):
            if future.exception():
                failures.append(str(future.exception()))
                print(failures[-1], flush=True)
    if failures:
        write_json(report / "failures.json", failures)
        raise RuntimeError(f"{len(failures)} incomplete conditions")
    if digest(frozen) != frozen_hash:
        raise ValueError("frozen design file changed during collection")
    files = [f for d in (sources, frozen.parent, perf, data / "topology" / version, data / "pdk" / version)
             for f in d.rglob("*") if f.is_file()]
    files.append(report / "rc.json")
    write_json(report / "collection.json", {
        "run_id": version, "jobs": jobs, "scipy": scipy.__version__, "frozen_sha256": frozen_hash,
        "sha256": {str(f.relative_to(work)): digest(f) for f in sorted(files)},
    })
