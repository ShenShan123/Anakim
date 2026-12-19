"""Collect the first HSPICE-only, three-condition OTA pilot."""

from concurrent.futures import ThreadPoolExecutor
import json
from pathlib import Path
import re

from anakim.dataset.ota import nominal_point, ota_template, pilot_conditions, point_label, topology
from anakim.dataset.qualification import CIRCUIT, snapshot
from anakim.design.ota import sample
from anakim.pdk.catalog import digest, inventory, model_lines
from anakim.simulation.pilot import curves, measure
from anakim.simulation.qualification import check_rc, passed, write_json


def collect(repo: Path, work: Path, version: str, jobs: int) -> None:
    import numpy
    import scipy

    if not re.fullmatch(r"[a-zA-Z0-9_-]+", version) or not work.is_absolute() or jobs < 1:
        raise ValueError("invalid run ID, workspace or job count")
    pilot = json.loads((repo / "configs/pilot.json").read_text())
    catalog, roots = inventory(repo, pilot)
    names = pilot["ota_dc"]["pdks"]
    if not names or len(set(names)) != len(names):
        raise ValueError("expected a nonempty list of distinct PDKs")
    for n in names:
        if catalog[n]["status"] != "ready":
            raise ValueError(f"{n}: {catalog[n]['status']}")
    settings = pilot["ota_qualification"]
    temps = settings["temperature_c_by_corner"]
    if (settings["vdd_ratio"] != 1 or temps.get("TT") != 25
            or len(temps) != pilot["pilot"]["pvt_points_per_design"]):
        raise ValueError("pilot requires the qualified points including nominal TT")
    sources = snapshot(repo, work, version, names, "prepare_ota.py")
    folder = work / "runs/hspice" / version
    report = work / "runs/experiments" / version
    data = work / "data"
    design_dir = data / "design" / version
    perf = data / "performance" / version
    devices = data / "pdk" / version
    dut = (sources / CIRCUIT / "dut.sp").read_text()
    bench = (sources / CIRCUIT / "tb_dc.sp").read_text()
    probe = (sources / "circuits/smoke/mos_dc.sp").read_text()
    graph = topology(dut)
    spaces = {n: json.loads((sources / f"configs/spaces/ota_5t/{n}.json").read_text()) for n in names}
    points = pilot_conditions(pilot, catalog, bench)
    write_json(data / "topology" / version / "graph.json", graph)
    write_json(devices / "catalog.json", catalog)
    write_json(perf / "conditions.json", points)
    first = {n: sample(n, catalog[n], graph, spaces[n], pilot)[0] for n in names}
    frozen = design_dir / "frozen.json"
    write_json(frozen, first)
    frozen_hash = digest(frozen)
    print(f"Frozen first wave {frozen_hash}", flush=True)

    rc = check_rc(work / "runs" / version, (sources / "circuits/smoke/rc_sweep.sp").read_text(),
                  ["hspice"])
    write_json(report / "rc.json", rc)
    if not passed(rc):
        raise RuntimeError(f"RC check failed in {rc[-1]['artifact']}")

    def characterize(point: dict) -> str:
        n, c = point["pdk"], point["corner"]
        label = point_label(point)
        pdk = catalog[n]
        cards = model_lines(n, pdk, roots[n], c, sources / "models" / label)
        header = (f"* Anakim {label}\n.temp {point['temperature_c']}\n.param vd={point['vdd_v']}\n"
                  f".option icsweep=0 measdgt=10 measfail=1\n{cards}\n")
        table = curves(folder / f"{label}-mos", pdk, spaces[n]["pilot_sizes"], point, header, probe)
        write_json(devices / f"{point['condition_id']}.json", table)
        return header + ota_template(pdk, dut, bench)

    with ThreadPoolExecutor(max_workers=jobs) as pool:
        templates = dict(zip([p["condition_id"] for p in points], pool.map(characterize, points)))
        print("Device checks passed", flush=True)

        def batch(point: dict, stage: str, designs: list[dict]) -> dict:
            label = f"{point_label(point)}-{stage}"
            payload = measure(folder, label, templates[point["condition_id"]], designs, point)
            print(f"{label} checked {len(designs)} rows", flush=True)
            return payload

        nominal = {p["pdk"]: pool.submit(batch, p, "initial", first[p["pdk"]])
                   for p in points if nominal_point(p)}
        records, adaptation = {}, {}
        for n in names:
            labels = {o["design_id"]: o["functionality"] for o in nominal[n].result()["observations"]}
            records[n], adaptation[n] = sample(n, catalog[n], graph, spaces[n], pilot, labels)
            if first[n] != records[n][:len(first[n])] or digest(frozen) != frozen_hash:
                raise ValueError(f"{n}: first wave changed during adaptation")
        write_json(design_dir / "adaptation.json", adaptation)
        write_json(design_dir / "designs.json", [d for n in names for d in records[n]])

        def finish(point: dict) -> None:
            n = point["pdk"]
            if nominal_point(point):
                initial = nominal[n].result()
                extra = batch(point, "extra", records[n][len(first[n]):])
                result = {k: initial[k] + extra[k] for k in ("observations", "attempts")}
            else:
                result = batch(point, "all", records[n])
            write_json(perf / f"{point['condition_id']}.json", result)

        list(pool.map(finish, points))

    files = [f for d in (sources, design_dir, devices, perf, data / "topology" / version)
             for f in d.rglob("*") if f.is_file()]
    files.append(report / "rc.json")
    write_json(report / "collection.json", {
        "run_id": version, "jobs": jobs, "frozen_sha256": frozen_hash,
        "numpy": numpy.__version__, "scipy": scipy.__version__,
        "sha256": {str(f.relative_to(work)): digest(f) for f in sorted(files)},
    })
    print(report / "collection.json")
