"""Audit an OTA collection against solver evidence before exporting its tables."""

from collections import Counter, defaultdict
import csv
import json
from pathlib import Path
import re
import shutil

from anakim.dataset.ota import nominal_point, pilot_conditions, point_label, topology
from anakim.dataset.qualification import CIRCUIT
from anakim.design.ota import geometry, sample
from anakim.pdk.catalog import digest
from anakim.performance.interfaces import agrees, metrics
from anakim.performance.ota import compare_ota, ota_metrics
from anakim.simulation.qualification import write_json
from anakim.simulation.sweep import measurements


def read(path: Path) -> dict | list:
    return json.loads(path.read_text())


def write_table(path: Path, rows: list[dict]) -> None:
    with path.open("w", newline="") as stream:
        writer = csv.DictWriter(stream, fieldnames=list(rows[0]), lineterminator="\n")
        writer.writeheader()
        writer.writerows(rows)


def check_ids(designs: list[dict], frozen: dict, spaces: dict) -> None:
    seen = set()
    groups = {(n, geometry(f)) for n, space in spaces.items() for f in space["fixtures"]}
    held = {d["design_id"]: d for wave in frozen.values() for d in wave if d["split"] != "train"}
    for d in designs:
        did = d["design_id"]
        group = (d["pdk"], geometry(d["parameters"]))
        if did in seen or group in groups:
            raise ValueError(f"duplicate or qualification geometry: {did}")
        seen.add(did)
        groups.add(group)
    if {d["design_id"]: d for d in designs if d["split"] != "train"} != held:
        raise ValueError("holdouts changed after freezing")


def audit_curves(work: Path, version: str, point: dict, lut: dict, sizes: list[int],
                 pdk: dict, hashes: dict) -> None:
    attempt = lut["attempt"]
    path = work / attempt["artifact"]
    if (path.parent != work / "runs/hspice" / version or attempt["status"] != "completed"
            or attempt != read(path / "attempt.json") or digest(path / "deck.sp") != attempt["deck_sha256"]
            or lut["condition_id"] != point["condition_id"] or lut["length_nm"] != pdk["length_nm"]
            or lut["size_unit"] != pdk["size_unit"] or lut["abs_vds_v"] != point["vdd_v"] / 2
            or lut["vbs_v"] != 0 or lut["abs_vgs_v"] != [point["vdd_v"] * i / 4 for i in range(5)]):
        raise ValueError(f"incorrect device characterization in {path}")
    expected = {i: {"sz": size} for i, size in enumerate(sizes, 1)}
    keys = [f"{kind}{i}" for kind in "np" for i in range(5)]
    raw = measurements((path / "result.ms0").read_text(), expected, keys, point["temperature_c"])
    curves = [{"row_id": rid, "size": expected[rid]["sz"], "model": model,
               "id_a": [values[f"{kind[0]}{i}"] for i in range(5)]}
              for rid, values in raw.items() for kind, model in pdk["models"].items()]
    if curves != lut["curves"]:
        raise ValueError(f"device lookup mismatch in {path}")
    for f in ("deck.sp", "rows.csv", "result.ms0", "attempt.json"):
        hashes[str((path / f).relative_to(work))] = digest(path / f)


def isolation_evidence(kind: str, vd: float, obs: dict, checks: list[tuple], payload: dict) -> list[tuple]:
    """Reconstruct every escalation and accept only independently reproduced rows."""
    rid = obs["row_id"]
    paired = rid in payload.get("paired_row_ids", [])
    confirmed = rid in payload.get("confirmed_row_ids", [])
    pair = f"isolated-pair-{rid}"
    confirm = f"isolated-confirm-{rid}"
    single = f"isolated-single-{rid}"
    final = confirm if confirmed else pair if paired else "isolated"
    prefix = obs["artifact"].removesuffix(f"-{final}-batch")
    raw = {path.removeprefix(prefix + "-"): values for path, i, values in checks if i == rid}
    roles = {"batch", "reverse", "isolated-batch", "isolated-reverse", single}
    if paired:
        roles.update((f"{pair}-batch", f"{pair}-reverse"))
    if confirmed:
        roles.update((f"{confirm}-batch", f"{confirm}-reverse", f"{confirm}-single-{rid}"))
    if len(checks) != len(roles) or set(raw) != roles or agrees(kind, vd, raw["batch"], raw["reverse"]):
        raise ValueError(f"invalid isolation evidence at row {rid}")

    def stable(group: str) -> bool:
        return all(agrees(kind, vd, raw[f"{group}-batch"], raw[k])
                   for k in (f"{group}-reverse", single))

    previous = pair if paired else "isolated"
    agrees_original = any(agrees(kind, vd, raw[f"{previous}-batch"], raw[k]) for k in ("batch", "reverse"))
    needs_pair = not stable("isolated")
    needs_confirmation = not stable(previous) or not agrees_original
    if paired != needs_pair or confirmed != needs_confirmation:
        raise ValueError(f"inconsistent isolation escalation at row {rid}")
    accepted = [f"{final}-batch", f"{final}-reverse", single]
    if confirmed:
        accepted.append(f"{confirm}-single-{rid}")
        earlier = roles.difference(accepted)
        if not any(agrees(kind, vd, raw[accepted[0]], raw[k]) for k in earlier):
            raise ValueError(f"no earlier sweep corroborates confirmation at row {rid}")
    return [(k, rid, raw[k]) for k in accepted]


def audit_point(work: Path, version: str, point: dict, designs: dict, payload: dict,
                hashes: dict, kind: str = "ota", fields: list[str] | None = None,
                discard: int | None = None) -> list[dict]:
    """Join original solver rows to the accepted attempt by batch and row, never position."""
    cid = point["condition_id"]
    dc = kind == "ota"
    vd = point["vdd_v"]
    analysis = "dc" if dc else "tran"
    filename = "result.ms0" if dc else "result.mt0"
    fields = ["i_lo", "i_hi", "i_vdd"] if dc else fields
    if not fields:
        raise ValueError("missing measurement names")
    evidence = defaultdict(list)
    for attempt in payload["attempts"]:
        path = work / attempt["artifact"]
        if (path.parent != work / "runs/hspice" / version or attempt["engine"] != "hspice"
                or attempt["analysis"] != analysis or attempt != read(path / "attempt.json")
                or digest(path / "deck.sp") != attempt["deck_sha256"]):
            raise ValueError(f"invalid HSPICE evidence in {path}")
        if attempt["status"] != "completed":
            continue
        with (path / "rows.csv").open(newline="") as stream:
            rows = list(csv.DictReader(stream))
        if [int(r["row_id"]) for r in rows] != attempt["row_ids"]:
            raise ValueError(f"changed row map in {path}")
        expected = {}
        for row in rows:
            rid = int(row["row_id"])
            if (row["condition_id"] != cid or row["run_id"] != version or row["batch_id"] != path.name
                    or row["design_id"] not in designs or rid in expected):
                raise ValueError(f"incorrect row identity in {path}")
            expected[rid] = designs[row["design_id"]]["parameters"]
            if any(float(row[k]) != v for k, v in expected[rid].items()):
                raise ValueError(f"wrong sizing in {path}")
        raw = measurements((path / filename).read_text(), expected, fields, point["temperature_c"])
        for row in rows:
            rid = int(row["row_id"])
            if raw[rid] != attempt["results"][str(rid)]:
                raise ValueError(f"solver result changed in {path}")
            evidence[row["design_id"]].append((attempt["artifact"], rid, raw[rid]))
        for f in ("deck.sp", "rows.csv", filename, "attempt.json"):
            hashes[str((path / f).relative_to(work))] = digest(path / f)
    observations = payload["observations"]
    if Counter(o["design_id"] for o in observations) != Counter(designs.keys()):
        raise ValueError(f"expected exactly one observation per design at {cid}")
    for o in observations:
        checks = evidence[o["design_id"]]
        accepted = [raw for artifact, rid, raw in checks if (artifact, rid) == (o["artifact"], o["row_id"])]
        if discard is not None and o["row_id"] == discard:
            if (dc or len(accepted) != 1 or any(i != discard for _, i, _ in checks)
                    or all(agrees(kind, vd, raw, accepted[0]) for _, _, raw in checks)):
                raise ValueError("cannot discard an undisputed or unidentified row")
            continue
        if not dc and o["row_id"] in payload.get("rejected_row_ids", []):
            checks = isolation_evidence(kind, vd, o, checks, payload)
        if (o["condition_id"] != cid or o["status"] != "completed" or len(accepted) != 1
                or len({a for a, _, _ in checks}) < 2
                or not all(compare_ota(raw, accepted[0]) if dc else agrees(kind, vd, raw, accepted[0])
                           for _, _, raw in checks)):
            raise ValueError(f"missing or inconsistent replay at {cid}")
        derived = ota_metrics(accepted[0], vd) if dc else metrics(kind, accepted[0], vd)
        if any(o[k] != v for k, v in derived.items()):
            raise ValueError(f"derived metric or label changed at {cid}")
    return [o for o in observations if o["row_id"] != discard]


def release(work: Path, version: str) -> Path:
    if not re.fullmatch(r"[a-zA-Z0-9_-]+", version) or not work.is_absolute():
        raise ValueError("invalid run ID or workspace")
    data = work / "data"
    dest = data / "releases" / version
    if dest.exists():
        raise FileExistsError(f"release already exists: {version}")
    report = work / "runs/experiments" / version
    manifest = read(report / "collection.json")
    if manifest["run_id"] != version:
        raise ValueError("collection run ID mismatch")
    hashes = manifest["sha256"]
    for path, expected in hashes.items():
        if digest(work / path) != expected:
            raise ValueError(f"collection checksum mismatch: {path}")
    sources = data / "sources" / version
    design_dir = data / "design" / version
    perf = data / "performance" / version
    devices = data / "pdk" / version
    pilot = read(sources / "configs/pilot.json")
    names = pilot["ota_dc"]["pdks"]
    catalog = read(devices / "catalog.json")
    graph = read(data / "topology" / version / "graph.json")
    bench = (sources / CIRCUIT / "tb_dc.sp").read_text()
    if graph != topology((sources / CIRCUIT / "dut.sp").read_text()):
        raise ValueError("topology does not match the pinned DUT")
    spaces = {n: read(sources / f"configs/spaces/ota_5t/{n}.json") for n in names}
    frozen = read(design_dir / "frozen.json")
    designs = read(design_dir / "designs.json")
    check_ids(designs, frozen, spaces)
    if (set(d["pdk"] for d in designs) != set(names)
            or digest(design_dir / "frozen.json") != manifest["frozen_sha256"]):
        raise ValueError("process coverage or first wave changed")
    points = read(perf / "conditions.json")
    if points != pilot_conditions(pilot, catalog, bench):
        raise ValueError("inconsistent PVT or testbench")
    rows = []
    device_rows = []
    summary = {}
    adaptation = read(design_dir / "adaptation.json")
    for n in names:
        pdk = catalog[n]
        local = {d["design_id"]: d for d in designs if d["pdk"] == n}
        nominal = {}
        stats = {"pool": pdk["pool"], "designs": len(local), "conditions": {},
                 "splits": Counter(d["split"] for d in local.values()),
                 "stages": Counter(d["stage"] for d in local.values())}
        for p in points:
            if p["pdk"] != n:
                continue
            cid = p["condition_id"]
            lut = read(devices / f"{cid}.json")
            audit_curves(work, version, p, lut, spaces[n]["pilot_sizes"], pdk, hashes)
            for curve in lut["curves"]:
                for voltage, current in zip(lut["abs_vgs_v"], curve["id_a"]):
                    device_rows.append({"pdk": n, "condition_id": cid, "model": curve["model"],
                                        "size": curve["size"], "size_unit": lut["size_unit"],
                                        "length_nm": lut["length_nm"], "abs_vgs_v": voltage,
                                        "abs_vds_v": lut["abs_vds_v"], "vbs_v": lut["vbs_v"],
                                        "id_a": current})
            payload = read(perf / f"{cid}.json")
            obs = audit_point(work, version, p, local, payload, hashes)
            warnings = {a["artifact"]: len(a["warnings"]) for a in payload["attempts"]
                        if a["status"] == "completed"}
            stats["conditions"][point_label(p)] = {
                "functionality": Counter(o["functionality"] for o in obs),
                "status": Counter(o["status"] for o in obs),
                "failed_attempts": sum(a["status"] != "completed" for a in payload["attempts"]),
                "warning_attempts": sum(bool(a["warnings"]) for a in payload["attempts"]),
            }
            if nominal_point(p):
                nominal = {o["design_id"]: o["functionality"] for o in obs}
            for o in obs:
                d = local[o["design_id"]]
                rows.append({"pdk": n, "pool": pdk["pool"], "split": d["split"],
                             "size_unit": d["size_unit"], "length_nm": d["length_nm"], **d["parameters"],
                             "corner": p["corner"], "temperature_c": p["temperature_c"], "vdd_v": p["vdd_v"],
                             "batch_warning_count": warnings[o["artifact"]], **o})
        expected, decision = sample(n, pdk, graph, spaces[n], pilot, nominal)
        if (sample(n, pdk, graph, spaces[n], pilot)[0] != frozen[n]
                or expected != list(local.values()) or decision != adaptation[n]):
            raise ValueError(f"cannot reproduce {n} candidates from frozen inputs and training labels")
        stats["nominal_train"] = Counter(nominal[k] for k in local if local[k]["split"] == "train")
        summary[n] = stats

    dest.mkdir(parents=True)
    splits = {d["design_id"]: {"split": d["split"], "group_id": d["group_id"]} for d in designs}
    write_json(dest / "splits.json", splits)
    write_table(dest / "observations.csv", rows)
    write_table(dest / "device_curves.csv", device_rows)
    shutil.copyfile(__file__, dest / "release.py")
    for path in [*sorted(dest.iterdir()), report / "collection.json"]:
        hashes[str(path.relative_to(work))] = digest(path)
    manifest.update(purpose="ota_dc_pilot", designs=len(designs), observations=len(rows), coverage=summary,
                    topology_id=graph["topology_id"], device_points=len(device_rows),
                    domain_versions={name: version for name in ("topology", "design", "pdk", "performance")},
                    metrics={"gm_s": "S", "idd_a": "A", "supply_power_w": "W"})
    write_json(dest / "manifest.json", manifest)
    return dest
