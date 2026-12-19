"""Assemble a portable Phase 1 release from locally replayed HSPICE measurements."""

from collections import Counter
import csv
from pathlib import Path
import re
import tempfile

from anakim.dataset.ota import pilot_conditions
from anakim.dataset.qualification import CIRCUIT
from anakim.dataset.release import audit_point, read, write_table
from anakim.design.transient import load_circuit, measure_names, tran_condition, transient_designs
from anakim.pdk.catalog import digest
from anakim.simulation.qualification import write_json


def check_files(root: Path, manifest: dict) -> None:
    for name, checksum in manifest["sha256"].items():
        if digest(root / name) != checksum:
            raise ValueError(f"checksum mismatch: {name}")


def attempt_record(work: Path, run: str, kind: str, cid: str, a: dict) -> dict:
    path = work / a["artifact"]
    suffix = {"tran": "mt0", "dc": "ms0", "ac": "ma0"}[a["analysis"]]
    raw = path / f"result.{suffix}"
    return {"run_id": run, "batch_id": path.name, "class": kind, "condition_id": cid,
            "engine": a["engine"], "version": a["version"], "analysis": a["analysis"],
            "status": a["status"], "rows": len(a["row_ids"]), "elapsed_s": a["elapsed_s"],
            "warnings": len(a.get("warnings", [])), "deck_sha256": a["deck_sha256"],
            "rows_sha256": digest(path / "rows.csv"), "raw_sha256": digest(raw) if raw.exists() else ""}


def publish(work: Path, ota: str, transient: str, version: str) -> Path:
    """Require full cross-product coverage and audit evidence before making any files visible."""
    if not work.is_absolute() or not all(re.fullmatch(r"[A-Za-z0-9_-]+", v) for v in (ota, transient, version)):
        raise ValueError("invalid workspace or version")
    data = work / "data"
    release = data / "releases" / version
    if release.exists():
        raise FileExistsError(release)
    previous = data / "releases" / ota
    dc = read(previous / "manifest.json")
    tran = read(work / "runs/experiments" / transient / "collection.json")
    if dc["run_id"] != ota or tran["run_id"] != transient or dc["purpose"] != "ota_dc_pilot":
        raise ValueError("wrong source versions")
    check_files(work, dc)
    check_files(work, tran)
    sources = data / "sources" / transient
    pilot = read(sources / "configs/pilot.json")
    config = read(sources / "configs/spaces/transient.json")
    catalog = read(data / "pdk" / ota / "catalog.json")
    if (catalog != read(data / "pdk" / transient / "catalog.json")
            or pilot != read(data / "sources" / ota / "configs/pilot.json")):
        raise ValueError("process revisions or pilot settings differ")
    inputs = {}
    for run, collection in ((ota, dc), (transient, tran)):
        for f, checksum in collection["sha256"].items():
            path = f.removeprefix(f"data/sources/{run}/")
            if path.startswith(("circuits/", "configs/", "src/anakim/performance/")):
                if inputs.setdefault(path, checksum) != checksum:
                    raise ValueError(f"source mismatch across runs: {path}")
    names = pilot["ota_dc"]["pdks"]
    kinds = pilot["circuit_classes"]
    n = pilot["pilot"]["designs_per_topology_pdk"]
    grids = {p: read(sources / f"configs/spaces/ota_5t/{p}.json") for p in names}
    devices = pilot_conditions(pilot, catalog, (sources / CIRCUIT / "tb_dc.sp").read_text())
    graphs = read(data / "topology" / transient / "graphs.json")
    graphs["ota"] = read(data / "topology" / ota / "graph.json")
    groups = {}
    fields = {"ota": None}
    points = {"ota": devices}
    dc_rows = read(data / "design" / ota / "designs.json")
    for p in names:
        groups["ota", p] = [d for d in dc_rows if d["pdk"] == p]
    for k, spec in config["classes"].items():
        graph, _, bench = load_circuit(sources, k, config)
        if graphs[k] != graph:
            raise ValueError(f"{k}: changed connectivity")
        fields[k] = measure_names(bench)
        points[k] = [tran_condition(pt, spec, bench) for pt in devices]
        for p in names:
            groups[k, p] = transient_designs(p, catalog[p], graph, grids[p], config, pilot)
    frozen = data / "design" / transient / "designs.json"
    reproduced = [d for (k, _), rows in groups.items() if k != "ota" for d in rows]
    if digest(frozen) != tran["frozen_sha256"] or reproduced != read(frozen):
        raise ValueError("transient candidates differ from frozen sampling")
    if ([p for k in config["classes"] for p in points[k]] != read(data / "performance" / transient / "conditions.json")
            or devices != read(data / "performance" / ota / "conditions.json")):
        raise ValueError("changed test conditions")

    tables = {k: [] for k in kinds}
    conditions, assignments, attempts = [], [], []
    coverage = {}
    for (kind, name), designs in groups.items():
        for d in designs:
            assignments.append({"class": kind, "pdk": name, **{k: d[k] for k in
                                ("design_id", "topology_id", "group_id", "space_id", "stage", "seed", "split")}})
        if len(designs) != n:
            raise ValueError(f"{kind}/{name}: design budget mismatch")
    if any(len({d[k] for d in assignments}) != len(assignments) for k in ("group_id", "design_id")):
        raise ValueError("duplicate design or group across partitions")
    for kind in kinds:
        run = ota if kind == "ota" else transient
        coverage[kind] = {}
        for point in points[kind]:
            name, cid = point["pdk"], point["condition_id"]
            conditions.append(dict(point, circuit_class=kind, device_condition_id=point.get("device_condition_id", cid)))
            local = {d["design_id"]: d for d in groups[kind, name]}
            payload = read(data / "performance" / run / f"{cid}.json")
            observations = audit_point(work, run, point, local, payload, {}, kind, fields[kind])
            stats = coverage[kind].setdefault(name, Counter(designs=n))
            stats.update(o["functionality"] for o in observations)
            stats["observations"] += len(observations)
            stats["failed_attempts"] += sum(a["status"] != "completed" for a in payload["attempts"])
            stats["warning_attempts"] += sum(bool(a.get("warnings")) for a in payload["attempts"])
            batch = {a["artifact"]: a for a in payload["attempts"]}
            for a in payload["attempts"]:
                attempts.append(attempt_record(work, run, kind, cid, a))
            for obs in observations:
                d = local[obs["design_id"]]
                path = obs["artifact"]
                targets = {k: v for k, v in obs.items() if k != "artifact"}
                if kind == "buck":
                    targets["power_ratio_valid"] = int(targets["power_ratio"] is not None)
                tables[kind].append({"pdk": name, "pool": catalog[name]["pool"], "split": d["split"],
                                     "size_unit": catalog[name]["size_unit"], "length_nm": d["length_nm"],
                                     **d["parameters"], "corner": point["corner"],
                                     "temperature_c": point["temperature_c"], "vdd_v": point["vdd_v"],
                                     "run_id": run, "batch_id": Path(path).name,
                                     "batch_warning_count": len(batch[path]["warnings"]), **targets})
    for pt in devices:
        cid = pt["condition_id"]
        lut = read(data / "pdk" / ota / f"{cid}.json")
        attempts.append(attempt_record(work, ota, "device", cid, lut["attempt"]))
    for run in (ota, transient):
        for a in read(work / "runs/experiments" / run / "rc.json"):
            attempts.append(attempt_record(work, run, "rc", "", a))

    for graph in graphs.values():
        for instance in graph["instances"].values():
            line = instance.get("definition", "")
            if line.startswith(("E", "G")):
                instance["control_nets"] = sorted(set(re.findall(r"v\((\w+)", line)))
    with tempfile.TemporaryDirectory(dir=release.parent) as tmp:
        out = Path(tmp)
        for kind, rows in tables.items():
            write_table(out / f"{kind}.csv", rows)
        write_table(out / "splits.csv", assignments)
        write_table(out / "attempts.csv", attempts)
        write_json(out / "graphs.json", graphs)
        write_json(out / "conditions.json", conditions)
        write_json(out / "models.json", catalog)
        (out / "device_curves.csv").write_text((previous / "device_curves.csv").read_text())
        manifest = {
            "release_id": version, "purpose": "phase1_schematic_pilot", "ota_run": ota,
            "transient_run": transient, "classes": kinds, "pdks": names,
            "designs": len(assignments), "observations": sum(map(len, tables.values())),
            "splits": Counter(d["split"] for d in assignments), "coverage": coverage,
            "device_points": dc["device_points"], "conditions": len(conditions),
            "sampling": {run: {k: record[k] for k in ("frozen_sha256", "scipy", "jobs")}
                         for run, record in ((ota, dc), (transient, tran))},
            "numpy": dc["numpy"],
            "ota_adaptation": read(data / "design" / ota / "adaptation.json"),
            "inputs_sha256": inputs,
            "sha256": {f.name: digest(f) for f in sorted(out.iterdir())},
        }
        write_json(out / "manifest.json", manifest)
        verify(out)
        out.rename(release)
    return release


def verify(folder: Path) -> dict:
    """Verify the portable data alone, without PDKs, simulator or raw work directories."""
    manifest = read(folder / "manifest.json")
    check_files(folder, manifest)
    with (folder / "splits.csv").open(newline="") as stream:
        splits = list(csv.DictReader(stream))
    owners = {r["design_id"]: r for r in splits}
    if (len(owners) != len(splits) or len({d["group_id"] for d in splits}) != len(splits)
            or len(owners) != manifest["designs"] or Counter(d["split"] for d in splits) != manifest["splits"]):
        raise ValueError("inconsistent split assignments")
    points = {p["condition_id"]: p for p in read(folder / "conditions.json")}
    if len(points) != manifest["conditions"]:
        raise ValueError("duplicate or missing conditions")
    expected = {(did, cid) for did, d in owners.items() for cid, pt in points.items()
                if d["class"] == pt["circuit_class"] and d["pdk"] == pt["pdk"]}
    if len(expected) != manifest["observations"]:
        raise ValueError("incorrect design–condition budget")
    for kind in manifest["classes"]:
        with (folder / f"{kind}.csv").open(newline="") as stream:
            for row in csv.DictReader(stream):
                did, cid = row["design_id"], row["condition_id"]
                if kind == "buck" and int(row["power_ratio_valid"]) != int(bool(row["power_ratio"])):
                    raise ValueError(f"incorrect power ratio mask: {did} {cid}")
                if ((did, cid) not in expected or owners[did]["class"] != kind
                        or owners[did]["split"] != row["split"] or owners[did]["pdk"] != row["pdk"]
                        or row["corner"] != points[cid]["corner"] or float(row["vdd_v"]) != points[cid]["vdd_v"]
                        or float(row["temperature_c"]) != points[cid]["temperature_c"]):
                    raise ValueError(f"invalid observation in {kind}: {did} {cid}")
                expected.remove((did, cid))
    if expected:
        raise ValueError("incomplete design–condition coverage")
    return manifest
