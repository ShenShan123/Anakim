"""Build a versioned OTA qualification snapshot and retain replay evidence."""

from collections import Counter
from concurrent.futures import ThreadPoolExecutor
import json
from pathlib import Path
import shutil

from anakim.dataset.ota import condition, designs, device_template, ota_template, rows_for, topology
from anakim.pdk.catalog import digest, model_lines
from anakim.performance.ota import compare_ota, observations
from anakim.simulation.qualification import check_devices, check_rc, check_sweep, passed, write_json

CIRCUIT = Path("circuits/ota/ota_5t")


def snapshot(repo: Path, work: Path, version: str, pdks: list[str], entry: str) -> Path:
    """Reserve a fresh run and pin the portable inputs before invoking a solver."""
    report = work / "runs/experiments" / version
    data = work / "data"
    sources = data / "sources" / version
    if any((d / version).exists() for base in (data, work / "runs") for d in base.glob("*")):
        raise FileExistsError(f"run ID already exists: {version}")
    report.mkdir(parents=True)
    files = [Path("configs/pilot.json"), Path("circuits/smoke/rc_sweep.sp"),
             Path("circuits/smoke/mos_dc.sp"), CIRCUIT / "dut.sp", CIRCUIT / "tb_dc.sp",
             Path("scripts") / entry, *(p.relative_to(repo) for p in (repo / "configs/pdks").glob("*.json"))]
    files += [p.relative_to(repo) for p in (repo / "src/anakim").rglob("*.py")]
    files += [Path(f"configs/spaces/ota_5t/{n}.json") for n in pdks]
    for file in files:
        (sources / file).parent.mkdir(parents=True, exist_ok=True)
        shutil.copyfile(repo / file, sources / file)
    return sources


def check_point(root: Path, sources: Path, name: str, pdk: dict, path: Path,
                records: list[dict], point: dict, engines: list[str]) -> dict:
    corner, temp = point["corner"], point["temperature_c"]
    label = f"{name}-{corner}"
    print(f"{label} starting", flush=True)
    cards = model_lines(name, pdk, path, corner, sources / "models" / label)
    title = f"* Anakim {label}\n.temp {temp}\n.param vd={point['vdd_v']}\n"
    header = f"{title}.option icsweep=0 measdgt=10 measfail=1\n{cards}\n"
    probe = device_template(pdk, (sources / "circuits/smoke/mos_dc.sp").read_text())
    decks = {"hspice": header + probe}
    if name in ("sky130", "gf180mcu"):
        native = cards
        if name == "sky130":
            native = f".lib '{path}/libs.tech/ngspice/sky130.lib.spice' {pdk['corners'][corner]}"
            if pdk.get("spice_only"):
                # Same two unadapted 1.8 V devices, without unrelated cell includes.
                paths = [path / f.format(corner=pdk["corners"][corner]) for f in pdk["files"]]
                native = ".option scale=1u\n.param mc_mm_switch=0 mc_pr_switch=0\n"
                native += "\n".join(f".include '{f}'" for f in paths[:-1])
        decks["ngspice"] = f"{title}{native}\n{probe}"
    if "finesim" in engines:
        decks["finesim"] = header + probe
    devices = check_devices(root, label, decks, temp)
    attempts = []
    ids = {i: {"design_id": d["design_id"], "condition_id": point["condition_id"]}
           for i, d in enumerate(records, start=1)}
    if passed(devices):
        dut, bench = [(sources / CIRCUIT / f).read_text() for f in ("dut.sp", "tb_dc.sp")]
        attempts = check_sweep(root, label, header + ota_template(pdk, dut, bench),
                               rows_for(records), ["i_lo", "i_hi", "i_vdd"], temp, engines,
                               ids, compare_ota, {})
    ok = passed(devices) and passed(attempts)
    print(f"{label} {'passed' if ok else 'failed'}", flush=True)
    return {"passed": ok, "devices": devices, "attempts": attempts,
            "observations": observations(ids, attempts, point["vdd_v"])}


def qualify(repo: Path, work: Path, version: str, catalog: dict, roots: dict[str, Path],
            pdks: list[str], corners: list[str], finesim: bool, jobs: int) -> bool:
    pilot = json.loads((repo / "configs/pilot.json").read_text())
    settings = pilot["ota_qualification"]
    temperatures = settings["temperature_c_by_corner"]
    grid = pilot["candidate_grid"]
    if settings["vdd_ratio"] != 1 or 1 not in grid["vdd_ratios"]:
        raise ValueError("the qualification fixtures require nominal supply")
    for c in corners:
        if c not in grid["corners"] or temperatures[c] not in grid["temperatures_c"]:
            raise ValueError(f"condition {c} outside the pilot grid")
        if any(c not in catalog[n]["corners"] for n in pdks):
            raise ValueError(f"unmapped model corner {c}")
    root = work / "runs" / version
    report = work / "runs/experiments" / version
    data = work / "data"
    sources = snapshot(repo, work, version, pdks, "qualify.py")
    graph = topology((sources / CIRCUIT / "dut.sp").read_text())
    bench = (sources / CIRCUIT / "tb_dc.sp").read_text()
    records = {n: designs(n, catalog[n], json.loads((sources / f"configs/spaces/ota_5t/{n}.json").read_text()),
                          graph) for n in pdks}
    points = [condition(n, catalog[n], bench, c, temperatures[c]) for n in pdks for c in corners]
    write_json(data / "topology" / version / "graph.json", graph)
    write_json(data / "design" / version / "designs.json", [d for ds in records.values() for d in ds])
    write_json(data / "pdk" / version / "catalog.json", catalog)
    write_json(data / "performance" / version / "conditions.json", points)
    engines = ["hspice", "finesim"] if finesim else ["hspice"]
    rc = check_rc(root, (sources / "circuits/smoke/rc_sweep.sp").read_text(), engines)
    write_json(report / "rc.json", rc)
    if not passed(rc):
        raise RuntimeError(f"RC check failed: {rc[-1]}")

    def run(point: dict) -> dict:
        n = point["pdk"]
        return check_point(root, sources, n, catalog[n], roots[n], records[n], point, engines)

    with ThreadPoolExecutor(max_workers=jobs) as executor:
        results = list(executor.map(run, points))
    summary = {}
    for point, result in zip(points, results):
        name = point["pdk"]
        cid = point["condition_id"]
        summary[cid] = {
            "pdk": name, "corner": point["corner"], "passed": result["passed"],
            "functionality": Counter(obs["functionality"] for obs in result["observations"]),
            "execution": Counter(obs["status"] for obs in result["observations"]),
        }
        write_json(data / "pdk" / version / f"{cid}.json", result["devices"])
        write_json(data / "performance" / version / f"{cid}.json",
                   {"attempts": result["attempts"], "observations": result["observations"]})
    hashes = {str(f.relative_to(work)): digest(f) for d in data.iterdir()
              for f in (d / version).rglob("*") if f.is_file()}
    options = {"run_id": version, "pdk": pdks, "corners": corners, "finesim": finesim, "jobs": jobs}
    write_json(report / "manifest.json", {"purpose": "qualification_only", "run": options,
                                          "checks": summary, "sha256": hashes})
    print(report / "manifest.json")
    return all(r["passed"] for r in results)
