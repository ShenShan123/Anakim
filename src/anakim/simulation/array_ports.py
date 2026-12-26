"""Measure the loaded small-signal output at the DC midpoint of each released array."""

from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from anakim.dataset.ota import key
from anakim.dataset.phases import Dataset, PHASES
from anakim.dataset.release import read
from anakim.design.transient import render_dut
from anakim.pdk.catalog import digest, inventory
from anakim.performance.arrays import SPAN
from anakim.simulation.performance import collect, header
from anakim.simulation.qualification import write_json
from anakim.simulation.range_check import cards_for
from anakim.simulation.scale import PARAMS, snapshot


def prepare(repo, work, run, pilot, *, verify=False):
    models, roots = inventory(repo, read(repo / "configs/pilot.json"), spice_only=True)
    for kit, model in models.items():
        if model["status"] != "ready":
            raise ValueError(f"missing pinned simulation files for {kit}")
    headers, sources, assignments, tasks = {}, {}, {}, []
    for phase in PHASES:
        ds = Dataset(phase, work / "data/releases")
        graphs, points = ds.load("graphs"), ds.load("conditions")
        for kind in sorted(set(ds.categories) & SPAN.keys()):
            base = Path("circuits") / kind
            bench = base / "shared/tb_port.sp"
            sources[str(bench)] = digest(repo / bench)
            fixture = (repo / bench).read_text()
            fields = ["topology", "pdk", "corner", "temperature_c", "vdd_v", "design_id",
                      "condition_id", "split", *PARAMS]
            rows = ds.table(kind, fields)
            for top, frame in rows.groupby("topology"):
                path = base / top / "dut.sp"
                sources[str(path)] = digest(repo / path)
                if ds.manifest["benches"].get(str(path)) != sources[str(path)]:
                    raise ValueError(f"changed DC schematic {top}")
                dut = (repo / path).read_text()
                for cid, cell in frame.groupby("condition_id"):
                    p = points[cid]
                    kit, corner, temp, vd = (p[k] for k in ("pdk", "corner", "temperature_c", "vdd_v"))
                    if (p["topology"] != top or p["revision"] != models[kit]["revision"]
                            or not cell[["pdk", "corner", "temperature_c", "vdd_v"]].eq([kit, corner, temp, vd]).all().all()):
                        raise ValueError(f"unmatched DC condition {cid}")
                    cell = cell.sort_values("design_id")
                    assignments[cid] = key(cell[["design_id", "split", *PARAMS]].to_dict("records"))
                    if pilot and temp != 25:
                        continue
                    device = p["device_condition_id"]
                    if device not in headers:
                        staging = work / "data/sources" / run / f"{kit}-{corner}-{temp}"
                        cards = cards_for(kit, corner, models, roots, staging, verify)
                        headers[device] = header(kit, corner, temp, vd, cards)
                    text = fixture.replace("$top", top)
                    deck = headers[device] + render_dut(dut, graphs[top], models[kit]) + text
                    group = (top, kit, corner, temp, vd)
                    size = len(cell) if pilot else 24
                    for start in range(0, len(cell), size):
                        tasks.append((kind + "_port", group, PARAMS, cell.iloc[start:start+size], deck, start, cid))
    pins = dict(inputs=sources, models={k: m["sha256"] for k, m in models.items()},
                assignments=assignments, pilot=pilot)
    if verify:
        if any(digest(work / "data/sources" / run / f) != h for f, h in sources.items()):
            raise ValueError("changed array bench snapshot")
    else:
        snapshot(repo, work, run, sources)
    return tasks, pins


def run_ports(repo, work, run, pilot, jobs, reuse):
    folder = work / "runs/hspice" / run
    folder.mkdir(parents=True)
    tasks, pins = prepare(repo, work, run, pilot)
    record = dict(**pins, reuse=reuse, complete=False)
    write_json(folder / "run.json", record)

    def execute(task):
        try:
            collect(folder, *task[:-1], pilot, reuse)
        except (OSError, RuntimeError, ValueError) as exc:
            print("FAILED", task[0], task[1], exc, flush=True)
            return str(exc)

    with ThreadPoolExecutor(jobs) as pool:
        errors = [e for e in pool.map(execute, tasks) if e]
    write_json(folder / "run.json", dict(record, complete=not errors, errors=errors))
    if errors:
        raise RuntimeError(f"{len(errors)} unresolved array port sweeps")
