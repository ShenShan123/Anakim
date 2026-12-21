"""Numerical sensitivity probes kept separate from benchmark attempts."""

from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import re

from anakim.dataset.ota import point_label, rows_for
from anakim.dataset.release import read, write_table
from anakim.design.expansion import circuit
from anakim.design.systems import frozen_configuration, system
from anakim.design.transient import measure_names, render_dut
from anakim.performance.ota import compare_ota, ota_metrics
from anakim.performance.interfaces import agrees, metrics
from anakim.simulation.qualification import write_json
from anakim.simulation.sweep import render_sweep, simulate


def diagnostic_option(kind: str) -> str:
    if kind == "ota":
        return "reltol=1e-5 abstol=1e-13 vntol=1e-7"
    step = {"opamp": "0.2n", "ldo": "1n", "bandgap": "0.5n", "buck": "0.1n"}[kind]
    return f"delmax={step}"


def probe(work: Path, version: str, run: str, jobs: int, filter_leakage: bool = False,
          batch_control: bool = False) -> None:
    """Select the same eight training designs by ID at all conditions without reading outcomes."""
    data = work / "data"
    sources = data / "sources" / version
    systems = (sources / "configs/spaces/phase5.json").exists()
    config = (frozen_configuration(sources)
              if systems else read(sources / "configs/spaces/transient.json"))
    models = read(data / "pdk" / version / "catalog.json")
    graphs = read(data / "topology" / version / "graphs.json")
    points = read(data / "performance" / version / "conditions.json")
    headers = read(sources / "headers.json")
    tasks = read(work / "runs/experiments" / version / "tasks.json")
    if filter_leakage:
        tasks = [t for t in tasks if t["top"] == "gm_c_biquad"]
        if not systems or not tasks:
            raise ValueError("filter probe needs a Phase 5 system run")
    report = work / "runs/experiments" / run
    report.mkdir(parents=True)
    selected = {}
    for task in tasks:
        top = task["top"]
        pdk = points[task["condition_id"]]["pdk"]
        cell = f"{top}-{pdk}"
        if cell not in selected:
            designs = read(data / "design" / version / f"{cell}.json")
            train = [d for d in designs if d["split"] == "train"]
            selected[cell] = sorted(train, key=lambda d: d["design_id"])[:8]
    write_json(report / "selected.json", selected)

    def measure(task: dict) -> None:
        cid, top = task["condition_id"], task["top"]
        kind, pt = graphs[top]["class"], points[cid]
        pdk = pt["pdk"]
        rows = selected[f"{top}-{pdk}"]
        header = headers[point_label(pt)]
        if systems:
            graph, dut, bench = system(sources, kind, config, top)
            if filter_leakage:
                dut = dut.replace(".ends section", "Rbp_leak bp cm 1g\nRlp_leak lp cm 1g\n.ends section")
            elif not batch_control:
                step, = re.findall(r"delmax=([\d.]+)n", bench)
                bench = bench.replace(f"delmax={step}n", f"delmax={float(step)/2:g}n")
        else:
            graph, dut, bench = circuit(sources, kind, top, config)
            if not batch_control:
                header = header.replace(".option icsweep", f".option {diagnostic_option(kind)}\n.option icsweep")
        template = header + render_dut(dut, graph, models[pdk]) + bench
        fields = ["i_lo", "i_hi", "i_vdd"] if kind == "ota" else measure_names(bench)
        params = rows_for(rows)
        ids = {i: {"design_id": d["design_id"], "condition_id": cid} for i, d in enumerate(rows, 1)}
        path = work / "runs/hspice" / run / f"{top}-{point_label(pt)}"
        result = simulate(path, "hspice", render_sweep(template, params), params, fields,
                          pt["temperature_c"], pt["analysis"], ids)
        write_json(path / "attempt.json", result)
        if result["status"] != "completed":
            raise RuntimeError(f"incomplete sensitivity probe {path}")

    with ThreadPoolExecutor(max_workers=jobs) as pool:
        list(pool.map(measure, (t for t in tasks if t["start"] == 0)))


def compare(work: Path, version: str, run: str, filter_leakage: bool = False) -> None:
    """Compare diagnostic currents or transient signals to their exact primary rows."""
    perf = work / "data/performance" / version
    graphs = read(work / "data/topology" / version / "graphs.json")
    points = read(perf / "conditions.json")
    tasks = read(work / "runs/experiments" / version / "tasks.json")
    if filter_leakage:
        tasks = [t for t in tasks if t["top"] == "gm_c_biquad"]
    report = work / "runs/experiments" / run
    selected = read(report / "selected.json")
    comparisons = []
    for task in tasks:
        top, cid = task["top"], task["condition_id"]
        pt, kind = points[cid], graphs[top]["class"]
        path = work / "runs/hspice" / run / f"{top}-{point_label(pt)}"
        probe = read(path / "attempt.json")
        rows = selected[f"{top}-{pt['pdk']}"]
        values = {d["design_id"]: probe["results"][str(i)] for i, d in enumerate(rows, 1)}
        payload = read(perf / f"{task['label']}.json")
        attempts = {a["artifact"]: a for a in payload["attempts"]}
        for o in payload["observations"]:
            did = o["design_id"]
            if did not in values:
                continue
            ref = attempts[o["artifact"]]["results"][str(o["row_id"])]
            raw, vd = values[did], pt["vdd_v"]
            if kind == "ota":
                alternate = ota_metrics(raw, vd)
                ok = compare_ota(ref, raw)
            else:
                alternate = metrics(kind, raw, vd)
                ok = agrees(kind, vd, ref, raw)
            comparisons.append(dict(circuit=kind, topology=top, pdk=pt["pdk"], design_id=did, condition_id=cid,
                                    original=o["functionality"], diagnostic=alternate["functionality"],
                                    within_tolerance=int(ok)))
    expected = 8 * len({(t["top"], t["condition_id"]) for t in tasks})
    if len(comparisons) != expected or len({(r["design_id"], r["condition_id"]) for r in comparisons}) != expected:
        raise ValueError("missing or duplicate sensitivity comparisons")
    write_table(report / "comparison.csv", comparisons)
