"""Phase 5 system collection with the pinned Phase 1 device curves."""

from collections import Counter, defaultdict
from itertools import islice
import json
import math
from pathlib import Path
import shutil
from tempfile import TemporaryDirectory

from anakim.dataset import system_completion
from anakim.dataset.audit import audit_rc
from anakim.dataset.expanded_release import checked_batch, compressed
from anakim.dataset.expansion import pending_rows, prepare_models, seal
from anakim.dataset.ota import pilot_conditions, point_label
from anakim.dataset.phase1 import attempt_record, check_files
from anakim.dataset.archive import CANDIDATES
from anakim.dataset.quality import connectivity, table
from anakim.dataset.qualification import snapshot
from anakim.dataset.release import read, write_table
from anakim.design.systems import (INTERFACE_SPACE, VARIANT_SPACE, configuration, designs,
                                   frozen_configuration, system, topologies)
from anakim.design.transient import measure_names, render_dut, tran_condition
from anakim.pdk.catalog import digest, inventory
from anakim.performance.interfaces import metrics
from anakim.simulation.qualification import write_json


def candidate(top: str, design: dict, selected: bool) -> dict:
    fields = ("design_id", "group_id", "topology_id", "pdk", "split", "seed", "space_id", "stage")
    return dict(topology=top, **{k: design[k] for k in fields}, **design["parameters"], selected=int(selected))


def remaining_limit(kind: str, pdk: str) -> int:
    """Bound the longest transients using v2/v3 timings and the 600 s solver timeout."""
    if pdk == "ihp_sg13g2":
        return {"converter": 32, "filter": 64, "adc": 64, "dac": 128}.get(kind, 256)
    return {"converter": 128, "filter": 256, "adc": 512}.get(kind, 1024)


def freeze(repo: Path, work: Path, run: str, jobs: int, expanded: bool = False, collection: bool = False,
           remaining: bool = False) -> None:
    pilot = read(repo / "configs/pilot.json")
    data = work / "data"
    collection = collection or remaining
    expanded = expanded or collection
    config = configuration(repo, expanded, collection)
    base = data / "releases" / (config.get("base") or read(repo / "configs/spaces/collection.json")["base"])
    parent = read(base / "manifest.json")
    check_files(base, parent)
    models, roots = inventory(repo, pilot)
    if models != read(base / "models.json"):
        raise ValueError("system model revisions differ from device curves")
    inherited = defaultdict(list)
    if expanded:
        verify(repo, base)
        for d in read(base / "designs.json"):
            inherited[d["topology_id"], d["pdk"]].append(d)
    if remaining:
        grid = base.parent / CANDIDATES["phase5"]
        manifest = read(grid / "manifest.json")
        check_files(grid, manifest)
        check_files(repo, {"sha256": manifest["inputs_sha256"]})
        if manifest["base_sha256"] != digest(base / "manifest.json") or models != read(grid / "models.json"):
            raise ValueError("wrong Phase 5 grid parent or model revision")
        measured = {d["design_id"]: d for d in read(grid / "designs.json")}
    source = snapshot(repo, work, run, list(models), "phase5.py")
    path = Path("configs/spaces/phase5.json")
    shutil.copyfile(repo / path, source / path)
    if expanded:
        extra = path.with_name(VARIANT_SPACE)
        shutil.copyfile(repo / extra, source / extra)
    if collection:
        extra = path.with_name(INTERFACE_SPACE)
        shutil.copyfile(repo / extra, source / extra)
        (data / "design" / run).mkdir(parents=True)
    devices = prepare_models(source, data, run, pilot, models, roots)
    graphs, points, tasks = {}, {}, []
    for top, (kind, seed) in topologies(config).items():
        spec = config["classes"][kind]
        folder = Path("circuits") / kind / top
        shutil.copytree(repo / folder, source / folder)
        graph, _, bench = system(source, kind, config, top)
        graphs[top] = graph
        counts = {}
        candidates = []
        if remaining:
            published = {r["design_id"]: r for r in table(grid, top + "_candidates")}
        for i, (pdk, model) in enumerate(models.items()):
            space = read(source / f"configs/spaces/ota_5t/{pdk}.json")
            original = inherited.pop((graph["topology_id"], pdk), [])
            rows = designs(kind, config, graph, pdk, model, space, seed + i, original if collection else None)
            if original != rows[:len(original)] or len(original) >= len(rows):
                raise ValueError(f"parent design or split changed at {top}/{pdk}")
            if remaining:
                n = config["measure_per_cell"]
                for d in rows[:n]:
                    if measured.pop(d["design_id"]) != d:
                        raise ValueError(f"changed measured design at {top}/{pdk}")
                rows = pending_rows(rows, published, n)
                # The published remainder is split-ordered. Mix without changing assignments.
                rows.sort(key=lambda d: d["design_id"])
                limit = remaining_limit(kind, pdk)
                if any(not any(d["split"] == "train" for d in rows[j:j+limit]) for j in range(0, len(rows), limit)):
                    raise ValueError(f"missing replay control at {top}/{pdk}")
            elif collection:
                n = config["measure_per_cell"]
                candidates.extend(candidate(top, d, j < n) for j, d in enumerate(rows))
                rows = rows[:n]
            if not remaining:
                rows = rows[len(original):]
            counts[pdk] = len(rows)
            path = data / "design" / run / f"{top}-{pdk}.json"
            if remaining:
                path.write_text(json.dumps(rows, allow_nan=False))
            elif rows:
                write_json(path, rows)
        if remaining and published:
            raise ValueError(f"unaccounted candidates at {top}")
        if candidates:
            with compressed(data / "design" / run / f"{top}_candidates.csv.gz", list(candidates[0])) as out:
                out.writerows(candidates)
        for device in devices:
            point = tran_condition(device, spec, bench)
            cid = point["condition_id"]
            points[cid] = point
            n = counts[point["pdk"]]
            if not n:
                continue
            # Bound the long PSP transients and leave a training control in each sweep.
            limit = 32 if point["pdk"] == "ihp_sg13g2" else n
            if remaining:
                limit = remaining_limit(kind, point["pdk"])
            for start in range(0, n, limit):
                label = f"{top}-{point_label(point)}"
                if n > limit:
                    label += f"-{start}"
                tasks.append(dict(top=top, condition_id=cid, start=start, stop=min(start+limit, n), label=label))
    if (inherited or len(points) != len(devices)*len(graphs)
            or len({connectivity(g) for g in graphs.values()}) != len(graphs)):
        raise ValueError("ambiguous topology or condition")
    if remaining:
        expected = (manifest["candidates"] - manifest["designs"])*pilot["pilot"]["pvt_points_per_design"]
        if (measured or graphs != read(grid / "graphs.json") or points != read(grid / "conditions.json")
                or sum(t["stop"]-t["start"] for t in tasks) != expected):
            raise ValueError("Phase 5 grid coverage or conditions changed")
        base = grid
        tasks.sort(key=lambda t: (t["start"], graphs[t["top"]]["class"] != "mux"))
    elif expanded and not collection:
        # Start slow cases early. Compile PSP on a small sensor batch before the long transients.
        def priority(task: dict) -> int:
            kind = graphs[task["top"]]["class"]
            ihp = points[task["condition_id"]]["pdk"] == "ihp_sg13g2"
            if ihp and kind == "sensor" and task["start"] == 0:
                return 0
            if kind in ("converter", "filter"):
                return 1 if ihp else 2
            return 3

        tasks.sort(key=priority)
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
    parent = read(base / "manifest.json")
    check_files(base, parent)
    config = frozen_configuration(source)
    expanded = "variants" in config
    models = read(data / "pdk" / run / "catalog.json")
    if models != read(base / "models.json"):
        raise ValueError("wrong model revisions")
    headers = read(source / "headers.json")
    graphs = read(data / "topology" / run / "graphs.json")
    points = read(data / "performance" / run / "conditions.json")
    attempts = [dict(attempt_record(work, run, "rc", "", a), topology="", superseded_row_ids="")
                for a in audit_rc(work, run)]
    if base.name == CANDIDATES["phase5"]:
        system_completion.publish(work, run, folder, frozen, attempts)
        return
    records, observations = {}, defaultdict(list)
    if expanded:
        attempts = list(table(base, "attempts")) + attempts
        for kind in parent.get("topologies", config["classes"]):
            observations[kind].extend(table(base, kind))
    for task in read(report / "tasks.json"):
        top = task["top"]
        kind = graphs[top]["class"]
        graph, dut, bench = system(source, kind, config, top)
        point = points[task["condition_id"]]
        pdk = point["pdk"]
        if (top, pdk) not in records:
            records[top, pdk] = read(data / "design" / run / f"{top}-{pdk}.json")
        rows = records[top, pdk]
        template = headers[point_label(point)] + render_dut(dut, graph, models[pdk]) + bench
        observations[kind].extend(checked_batch(work, run, task, point, kind, template, rows, models[pdk], attempts))

    with TemporaryDirectory(dir=folder.parent) as tmp:
        out = Path(tmp)
        for name in ("models.json", "device_curves.csv"):
            shutil.copyfile(base / name, out / name)
        write_json(out / "graphs.json", graphs)
        write_json(out / "conditions.json", points)
        rows = [r for cell in records.values() for r in cell]
        if expanded:
            rows = read(base / "designs.json") + rows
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
                        qualification="HSPICE schematic checks with ideal elements. See docs/dataset.md.")
        if expanded:
            manifest.update(topologies={k: [spec["topology"], *config["variants"][k]]
                                        for k, spec in config["classes"].items()},
                            designs_per_cell=config["designs_per_cell"])
        if "measure_per_cell" in config:
            splits = Counter()
            for top in graphs:
                name = f"{top}_candidates.csv.gz"
                shutil.copyfile(data / "design" / run / name, out / name)
                splits.update(r["split"] for r in table(out, top + "_candidates"))
            manifest.update(candidates=sum(splits.values()), candidate_splits=splits,
                            measured_per_cell=config["measure_per_cell"],
                            inherited_designs=parent["designs"])
        write_table(out / "coverage.csv", audit(source, out, manifest))
        manifest["sha256"] = {p.name: digest(p) for p in sorted(out.iterdir())}
        write_json(out / "manifest.json", manifest)
        out.rename(folder)


def audit(repo: Path, folder: Path, manifest: dict) -> list[dict]:
    """Recreate every design, block binding, PVT join and functional decision offline."""
    check_files(repo, {"sha256": manifest["inputs_sha256"]})
    expanded = f"configs/spaces/{VARIANT_SPACE}" in manifest["inputs_sha256"]
    collection = f"configs/spaces/{INTERFACE_SPACE}" in manifest["inputs_sha256"]
    config = configuration(repo, expanded, collection)
    models = read(folder / "models.json")
    graphs = read(folder / "graphs.json")
    points = read(folder / "conditions.json")
    devices = pilot_conditions(read(repo / "configs/pilot.json"), models,
                               (repo / "circuits/ota/ota_5t/tb_dc.sp").read_text())
    curves = Counter((r["condition_id"], r["model"], int(r["size"])) for r in table(folder, "device_curves"))
    inherited_runs = {}
    originals = defaultdict(list)
    candidate_splits = Counter()
    if expanded:
        base = folder.parent / config["base"]
        parent = read(base / "manifest.json")
        check_files(base, parent)
        previous = read(base / "designs.json")
        if (manifest["base"] != base.name or manifest["run_id"] == parent["run_id"]
                or manifest["designs_per_cell"] != config["designs_per_cell"]
                or manifest["topologies"] != {k: [spec["topology"], *config["variants"][k]]
                                              for k, spec in config["classes"].items()}
                or read(folder / "designs.json")[:len(previous)] != previous):
            raise ValueError("changed Phase 5 parent assignments or variant budget")
        if collection:
            for d in previous:
                originals[d["topology_id"], d["pdk"]].append(d)
            if (manifest["inherited_designs"] != len(previous)
                    or manifest["measured_per_cell"] != config["measure_per_cell"]
                    or manifest["candidates"] != len(graphs)*len(models)*config["designs_per_cell"]):
                raise ValueError("changed system candidate budget")
        for name in ("attempts", *parent.get("topologies", config["classes"])):
            original = list(table(base, name))
            if list(islice(table(folder, name), len(original))) != original:
                raise ValueError(f"changed Phase 5 parent table {name}")
            if name != "attempts":
                inherited_runs.update({r["design_id"]: r["run_id"] for r in original})
    attempts = {}
    for a in table(folder, "attempts"):
        identity = (a["run_id"], a["batch_id"])
        if identity in attempts:
            raise ValueError(f"duplicate system attempt {identity}")
        attempts[identity] = a
    expected, seen, groups, stats = {}, set(), set(), defaultdict(Counter)
    valid = {}
    for top, (kind, seed) in topologies(config).items():
        spec = config["classes"][kind]
        graph, _, bench = system(repo, kind, config, top)
        if graphs[top] != graph:
            raise ValueError(f"changed hierarchy at {top}")
        if collection:
            candidates = table(folder, top + "_candidates")
        for i, (pdk, model) in enumerate(models.items()):
            space = read(repo / f"configs/spaces/ota_5t/{pdk}.json")
            original = originals.pop((graph["topology_id"], pdk), [])
            rows = designs(kind, config, graph, pdk, model, space, seed + i, original)
            if collection:
                n = config["measure_per_cell"]
                candidate_splits.update(d["split"] for d in rows)
                for j, d in enumerate(rows):
                    expected_row = {k: str(v) for k, v in candidate(top, d, j < n).items()}
                    if next(candidates, None) != expected_row:
                        raise ValueError(f"changed frozen system candidate at {top}/{pdk}/{j}")
                rows = rows[:n]
            for d in rows:
                if d["group_id"] in groups or d["design_id"] in expected:
                    raise ValueError("duplicate system geometry")
                groups.add(d["group_id"])
                expected[d["design_id"]] = d
                stats[top, pdk][d["split"]] += 1
        if collection and next(candidates, None) is not None:
            raise ValueError(f"extra system candidate at {top}")
        for device in devices:
            pt = tran_condition(device, spec, bench)
            valid[pt["condition_id"]] = (top, pt, measure_names(bench))
    if collection and (originals or candidate_splits != manifest["candidate_splits"]):
        raise ValueError("changed system candidate assignments")
    if len({connectivity(g) for g in graphs.values()}) != len(graphs) or valid.keys() != points.keys():
        raise ValueError("duplicate connectivity or changed system conditions")
    for kind in config["classes"]:
        for row in table(folder, kind):
            did, cid, pdk = row["design_id"], row["condition_id"], row["pdk"]
            top, pt, fields = valid[cid]
            graph = graphs[top]
            d, a = expected[did], attempts[row["run_id"], row["batch_id"]]
            if ((did, cid) in seen or points[cid] != pt or pt["pdk"] != pdk or d["pdk"] != pdk
                    or d["topology_id"] != graph["topology_id"] or row["topology"] != top or d["split"] != row["split"]
                    or row["pool"] != models[pdk]["pool"] or row["size_unit"] != models[pdk]["size_unit"]
                    or row["length_nm"] != str(d["length_nm"]) or a["condition_id"] != cid or a["engine"] != "hspice"
                    or row["status"] != "completed" or a["status"] != "completed" or a["class"] != kind
                    or row["run_id"] != inherited_runs.get(did, manifest["run_id"])
                    or graph["class"] != kind or a["topology"] != top or a["warnings"] != row["batch_warning_count"]
                    or row["row_id"] in a["superseded_row_ids"].split()
                    or any(row[k] != str(pt[k]) for k in ("temperature_c", "corner", "vdd_v"))
                    or any(row[k] != str(v) for k, v in d["parameters"].items())):
                raise ValueError(f"invalid system observation {did}/{cid}")
            for binding in d["bindings"].values():
                if curves[pt["device_condition_id"], binding["model"], d["parameters"][binding["size"]]] != 5:
                    raise ValueError(f"missing system device curve {did}")
            raw = {f: float(row[f]) for f in fields}
            if (not all(map(math.isfinite, raw.values()))
                    or any(row[k] != str(v) for k, v in metrics(kind, raw, pt["vdd_v"]).items())):
                raise ValueError(f"changed system metric or label {did}/{cid}")
            stats[top, pdk][row["functionality"]] += 1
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
        cell = stats[a["topology"], points[a["condition_id"]]["pdk"]]
        cell["warnings"] += int(a["warnings"])
        cell["failed_attempts"] += int(a["status"] != "completed")
        cell["job_seconds"] += float(a["elapsed_s"])
    return [dict(circuit=graphs[top]["class"], topology=top, pool=models[pdk]["pool"], pdk=pdk,
                 **{k: c[k] for k in ("train", "validation", "test", "functional", "nonfunctional",
                                      "warnings", "failed_attempts")}, job_seconds=round(c["job_seconds"], 3))
            for (top, pdk), c in stats.items()]


def verify(repo: Path, folder: Path) -> None:
    manifest = read(folder / "manifest.json")
    check_files(folder, manifest)
    base = folder.parent / manifest["base"]
    if digest(base / "manifest.json") != manifest["base_sha256"]:
        raise ValueError("wrong device source")
    for name in ("models.json", "device_curves.csv"):
        if manifest["sha256"][name] != read(base / "manifest.json")["sha256"][name]:
            raise ValueError("changed device table")
    check = system_completion.audit if manifest["purpose"] == "phase5_completion" else audit
    rows = check(repo, folder, manifest)
    if [{k: str(v) for k, v in r.items()} for r in rows] != list(table(folder, "coverage")):
        raise ValueError("system coverage report differs")
    print(f"Verified {manifest['designs']} designs and {manifest['observations']} observations")
