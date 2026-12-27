"""Independent checks of portable Phase 1 rows and section 1.7 coverage counts."""

from collections import Counter, defaultdict
from collections.abc import Iterator
import csv
import gzip
import math
from pathlib import Path

from anakim.dataset.ota import key
from anakim.dataset.phase1 import check_files
from anakim.dataset.release import read
from anakim.pdk.catalog import digest


def table(folder: Path, name: str) -> Iterator[dict[str, str]]:
    path = folder / f"{name}.csv"
    with (path.open(newline="") if path.exists() else gzip.open(f"{path}.gz", "rt", newline="")) as stream:
        yield from csv.DictReader(stream)


def connectivity(graph: dict) -> tuple:
    """A differing per-net terminal signature rules out an isomorphic duplicate."""
    nets = defaultdict(list)
    for ident, device in graph["instances"].items():
        # Hierarchical paths start with a block call. The leaf identifies the component.
        kind = device.get("model", ident.rsplit(".", 1)[-1][0])
        for role, net in device["terminals"].items():
            nets[net].append((kind, role))
        for net in device.get("control_nets", []):
            nets[net].append((kind, "control"))
    return tuple(sorted((net if net in graph["ports"] else "", tuple(sorted(roles)))
                        for net, roles in nets.items()))


def wiring_signature(graph):
    """Refine terminal counts by the adjacent devices. Ignore names except at external pins."""
    nets = defaultdict(list)
    devices = []
    for ident, device in graph["instances"].items():
        kind = device.get("model", ident.rsplit(".", 1)[-1][0])
        pins = {**device["terminals"], **{f"control{i}": n
                for i, n in enumerate(device.get("control_nets", []))}}
        devices.append((kind, sorted(pins.items())))
        for role, net in pins.items():
            nets[net].append((kind, role))
    labels = {net: (net if net in graph["ports"] else "", tuple(sorted(terms)))
              for net, terms in nets.items()}
    # Keep the palette with each round so that equal ranks across graphs imply equal labels.
    signature = []
    for _ in range(3):
        palette = sorted(set(labels.values()))
        signature.append(tuple(palette))
        ranks = {color: i for i, color in enumerate(palette)}
        neighbors = defaultdict(list)
        for kind, pins in devices:
            color = (kind, tuple((role, ranks[labels[net]]) for role, net in pins))
            for role, net in pins:
                neighbors[net].append((role, color))
        labels = {n: (ranks[labels[n]], tuple(sorted(edges))) for n, edges in neighbors.items()}
    return tuple(signature), tuple(sorted(labels.values()))


def distinct_wiring(graphs):
    """Only refine ambiguous signatures. Distinct terminal counts already exclude a duplicate."""
    groups = defaultdict(list)
    for graph in graphs:
        groups[connectivity(graph)].append(graph)
    return all(len(group) == 1 or len({wiring_signature(g) for g in group}) == len(group)
               for group in groups.values())


def failures(kind: str, row: dict[str, str]) -> list[str]:
    """Independently apply the data guide. A nonfunctional observation can fail several tests."""
    v = float(row["vdd_v"])
    r = {k: float(x) for k, x in row.items() if k.endswith(("_v", "_a", "_w", "_s"))
         or k in ("sw_lo", "sw_hi", "step_gain")}

    def require(field: str, value: float) -> None:
        if not math.isclose(float(row[field]), value, rel_tol=1e-12, abs_tol=1e-18):
            raise ValueError(f"{field} mismatch for {row['design_id']} at {row['condition_id']}")

    if not all(map(math.isfinite, r.values())) or v <= 0:
        raise ValueError("invalid numeric observation")
    require("supply_power_w", v * r["idd_a"])
    if kind == "ota":
        tests = {"low_gm": r["gm_s"] < 1e-6}
    else:
        span = r["high_v"] - r["low_v"]
        mean = r[{"buck": "avg_v", "bandgap": "ref_v"}.get(kind, "after_v")]
        if span < 0 or not r["low_v"]-1e-6 <= mean <= r["high_v"]+1e-6:
            raise ValueError(f"transient mean outside extrema for {row['design_id']}")
        if kind == "opamp":
            require("step_gain", (r["after_v"] - r["before_v"]) / (0.1*v))
            require("tracking_error_v", r["after_v"] - 0.7*v)
            tests = {"tracking": abs(r["before_v"]/v - 0.6) > 0.05 or abs(r["tracking_error_v"]) > 0.05*v,
                     "step_gain": abs(r["step_gain"] - 1) > 0.3, "settling": span > 0.02*v}
        elif kind == "ldo":
            require("load_regulation_v", r["before_v"] - r["after_v"])
            require("droop_v", r["before_v"] - r["dip_v"])
            tests = {"regulation": any(abs(r[k]/v - 0.7) > 0.05 for k in ("before_v", "after_v")),
                     "settling": span > 0.03*v}
        elif kind == "bandgap":
            require("delta_vbe_v", r["vbe1_v"] - r["vbe8_v"])
            tests = {"reference": not 0.1 < r["ref_v"] < 0.95*v,
                     "delta_vbe": r["delta_vbe_v"] <= 0.01, "settling": span > 0.001}
        elif kind == "buck":
            cycle_mean = sum(r[f"cy{i}_v"] for i in range(1, 6))/5
            if r["rms_v"] < abs(mean)-1e-6 or abs(cycle_mean-mean) > 1e-6:
                raise ValueError(f"inconsistent buck observation window for {row['design_id']}")
            require("ripple_v", span)
            require("load_power_w", r["rms_v"]**2 / 2000)
            valid = r["supply_power_w"] > 0
            if row["power_ratio_valid"] != str(int(valid)) or bool(row["power_ratio"]) != valid:
                raise ValueError("incorrect power ratio mask")
            if valid:
                require("power_ratio", r["load_power_w"] / r["supply_power_w"])
            tests = {"cycle_mean": any(abs(r[f"cy{i}_v"]/v - 0.5) > 0.075 for i in range(1, 6)),
                     "ripple": span > 0.2*v, "switch_span": r["sw_hi"] - r["sw_lo"] < 0.6*v,
                     "input_power": not valid}
        else:
            raise ValueError(f"unknown circuit class {kind}")
    return [k for k, failed in tests.items() if failed]


def coverage(folder: Path) -> list[dict]:
    manifest = read(folder / "manifest.json")
    models = read(folder / "models.json")
    graphs = read(folder / "graphs.json")
    points = {p["condition_id"]: p for p in read(folder / "conditions.json")}
    ids = {g["topology_id"]: g for g in graphs.values()}
    if len(ids) != len(graphs) or len({connectivity(g) for g in graphs.values()}) != len(graphs):
        raise ValueError("ambiguous topology identity or connectivity, review for duplicates")
    if len(points) != manifest["conditions"]:
        raise ValueError("duplicate or missing PVT combinations")
    owners, groups, seen = {}, set(), defaultdict(set)
    counts = defaultdict(Counter)
    for d in table(folder, "splits"):
        did, group = d["design_id"], d["group_id"]
        if did in owners or group in groups or d["split"] not in ("train", "validation", "test"):
            raise ValueError(f"duplicate or invalid split assignment {did}")
        graph = ids[d["topology_id"]]
        cell = (d["class"], graph["cluster"], d["pdk"])
        owners[did] = (cell, d["split"], group)
        groups.add(group)
        counts[cell][d["split"]] += 1
    attempts = {}
    for a in table(folder, "attempts"):
        ident = (a["run_id"], a["batch_id"])
        if ident in attempts or a["engine"] != "hspice":
            raise ValueError(f"invalid attempt {ident}")
        attempts[ident] = a
        if a["class"] in manifest["classes"]:
            p = points[a["condition_id"]]
            graph = graphs[a.get("topology", a["class"])]
            stats = counts[a["class"], graph["cluster"], p["pdk"]]
            stats["job_seconds"] += float(a["elapsed_s"])
            stats["failed_attempts"] += int(a["status"] != "completed")
            stats["warning_attempts"] += int(int(a["warnings"]) > 0)
            if a["batch_id"].endswith("-batch") and "-isolated" not in a["batch_id"]:
                stats["recovered_rows"] += len(a.get("superseded_row_ids", "").split())
    curves = defaultdict(dict)
    for r in table(folder, "device_curves"):
        curve_id = (r["condition_id"], r["model"], r["size"])
        pt = points[r["condition_id"]]
        model = models[pt["pdk"]]
        voltage = float(r["abs_vgs_v"])
        if (r["pdk"] != pt["pdk"] or float(r["abs_vds_v"]) != pt["vdd_v"]/2 or float(r["vbs_v"]) != 0
                or int(r["length_nm"]) != model["length_nm"] or r["size_unit"] != model["size_unit"]
                or voltage in curves[curve_id] or not math.isfinite(float(r["id_a"]))):
            raise ValueError(f"invalid device curve {curve_id}")
        curves[curve_id][voltage] = float(r["id_a"])
    for curve_id, curve in curves.items():
        voltages = [points[curve_id[0]]["vdd_v"]*i/4 for i in range(5)]
        if sorted(curve) != voltages or any(curve[a] >= curve[b] for a, b in zip(voltages, voltages[1:])):
            raise ValueError(f"incomplete or non-increasing device curve {curve_id}")
    if len(curves)*5 != manifest["device_points"]:
        raise ValueError("device coverage changed")
    signatures = {}
    for kind in manifest["classes"]:
        for row in table(folder, kind):
            did, cid = row["design_id"], row["condition_id"]
            pt, model = points[cid], models[row["pdk"]]
            graph = graphs[row.get("topology", kind)]
            cell = (kind, graph["cluster"], row["pdk"])
            a = attempts[row["run_id"], row["batch_id"]]
            device = pt["device_condition_id"]
            if (owners[did][:2] != (cell, row["split"]) or device in seen[did]
                    or pt["circuit_class"] != kind or pt["pdk"] != row["pdk"]
                    or any(points[device][k] != pt[k] for k in ("pdk", "corner", "temperature_c", "vdd_v"))
                    or pt["corner"] != row["corner"] or pt["temperature_c"] != float(row["temperature_c"])
                    or pt["vdd_v"] != float(row["vdd_v"]) or pt["revision"] != model["revision"]
                    or model["pool"] != row["pool"] or model["size_unit"] != row["size_unit"]
                    or model["length_nm"] != int(row["length_nm"]) or row["specification"] != "not_run"
                    or a["condition_id"] != cid or a["status"] != "completed" or row["status"] != "completed"
                    or a["class"] != kind or a.get("topology", graph["cluster"]) != graph["cluster"]
                    or a["warnings"] != row["batch_warning_count"]
                    or row["row_id"] in a.get("superseded_row_ids", "").split()):
                raise ValueError(f"invalid observation {did} {cid}")
            fields = list(row)
            inputs = fields[fields.index("length_nm")+1:fields.index("corner")]
            if kind == "ota" and "minp" in row:
                inputs += ["minp", "mmir", "mtail"]
            signature = tuple(row[f] for f in inputs)
            if not seen[did]:
                signatures[did] = signature
                if kind == "ota":
                    geometry = [int(row[f])*int(row.get("m"+f, 1)) for f in ("inp", "mir", "tail")]
                else:
                    geometry = {f: (float(row[f]) if "." in row[f] else int(row[f])) for f in inputs if f != "vb"}
                if key([row["pdk"], graph["cluster"], geometry]) != owners[did][2]:
                    raise ValueError(f"incorrect geometry group for {did}")
            elif signature != signatures[did]:
                raise ValueError(f"changed design parameters across PVT for {did}")
            seen[did].add(device)
            for instance in graph["instances"].values():
                if "model" in instance:
                    name = model["models"][instance["model"]]
                    if (device, name, row[instance["size"]]) not in curves:
                        raise ValueError(f"missing device binding for {did}")
            reasons = failures(kind, row)
            if row["functionality"] != ("nonfunctional" if reasons else "functional"):
                raise ValueError(f"functional label mismatch for {did} {cid}")
            stats = counts[cell]
            stats.update(f"fail_{r}" for r in reasons)
            stats[row["functionality"]] += 1
            if row["split"] == "train" and pt["corner"] == "TT" and pt["temperature_c"] == 25:
                stats["nominal_train_functional"] += int(not reasons)
            if kind == "ota":
                stats["negative_gm"] += int(float(row["gm_s"]) < 0)
            else:
                stats["rail_excursion"] += int(float(row["low_v"]) < -0.01*pt["vdd_v"]
                                               or float(row["high_v"]) > 1.01*pt["vdd_v"])
            if kind == "buck":
                stats["ratio_undefined"] += int(not row["power_ratio"])
                stats["ratio_above_one"] += int(float(row["power_ratio"] or 0) > 1)
    if (len(owners) != manifest["designs"] or seen.keys() != owners.keys()
            or Counter(d[1] for d in owners.values()) != manifest["splits"]
            or any(len(cids) != 3 for cids in seen.values()) or 3*len(owners) != manifest["observations"]):
        raise ValueError("missing designs or PVT observations")
    report = []
    for (kind, top, pdk), stats in counts.items():
        report.append(dict(circuit=kind, topology=top, pool=models[pdk]["pool"], pdk=pdk,
                           **{k: stats[k] for k in ("train", "validation", "test", "functional", "nonfunctional",
                              "nominal_train_functional", "failed_attempts", "warning_attempts", "recovered_rows",
                              "negative_gm", "rail_excursion", "ratio_undefined", "ratio_above_one")},
                           job_seconds=round(stats["job_seconds"], 3),
                           failures=" ".join(f"{k[5:]}={stats[k]}" for k in sorted(stats) if k.startswith("fail_"))))
    return report


def check_candidates(folder: Path) -> None:
    """The supplement must extend every parent cell without resampling any group."""
    manifest = read(folder / "manifest.json")
    base = folder.parent / manifest["base"]
    if digest(base / "manifest.json") != manifest["base_sha256"]:
        raise ValueError("changed parent release")
    graphs = read(folder / "graphs.json")
    if not read(base / "graphs.json").items() <= graphs.items():
        raise ValueError("parent connectivity changed")
    totals, measured = Counter(), Counter()
    groups, designs = set(), set()
    selected = {r["design_id"]: r for r in table(folder, "splits")}
    for row in table(base, "splits"):
        totals[row["topology_id"], row["pdk"]] += 1
        groups.add(row["group_id"])
        designs.add(row["design_id"])
    inherited = set(totals)
    parent_count = len(designs)
    for kind in manifest["classes"]:
        values = {}
        for row in table(folder, kind):
            fields = list(row)
            params = fields[fields.index("length_nm")+1:fields.index("corner")]
            if kind == "ota":
                params.extend(["minp", "mmir", "mtail"])
            values[row["design_id"]] = {f: row[f] for f in params}
        for d in table(folder, kind + "_candidates"):
            graph = graphs[d["topology"]]
            cell = (d["topology_id"], d["pdk"])
            did = d["design_id"]
            if kind == "ota":
                geometry = [int(d[f])*int(d["m"+f]) for f in ("inp", "mir", "tail")]
            else:
                geometry = {f: float(d[f]) if "." in d[f] else int(d[f]) for f in params if f != "vb"}
            if (d["class"] != kind or graph["class"] != kind or graph["topology_id"] != cell[0]
                    or d["split"] not in ("train", "validation", "test")
                    or (cell in inherited and d["split"] != "train")
                    or d["group_id"] != key([d["pdk"], graph["cluster"], geometry])
                    or d["group_id"] in groups or did in designs or d["selected"] != str(int(did in selected))):
                raise ValueError(f"invalid or overlapping candidate {did}")
            groups.add(d["group_id"])
            designs.add(did)
            totals[cell] += 1
            if did in selected:
                if any(d[k] != v for k, v in (selected[did] | values[did]).items()):
                    raise ValueError(f"measured candidate changed {did}")
                measured[cell] += 1
    cells = {(g["topology_id"], p) for g in graphs.values() for p in manifest["pdks"]}
    if (set(totals) != cells or set(measured) != cells or set(totals.values()) != {manifest["designs_per_cell"]}
            or set(measured.values()) != {manifest["measured_per_cell"]}
            or len(designs) != manifest["candidates_including_base"]
            or len(designs)-parent_count != manifest["added_candidates"] or sum(measured.values()) != len(selected)):
        raise ValueError("incomplete candidate or measurement grid")


def check_completion(folder: Path) -> None:
    """Require one three-condition result set per previously unselected design."""
    manifest = read(folder / "manifest.json")
    grid = folder.parent / manifest["base"]
    parent = read(grid / "manifest.json")
    base = grid.parent / parent["base"]
    if (digest(grid / "manifest.json") != manifest["base_sha256"]
            or parent["purpose"] != "phase1_supplement"
            or manifest["designs"] != parent["added_candidates"] - parent["designs"]
            or manifest["combined_designs"] != parent["candidates_including_base"]
            or manifest["combined_observations"] != 3 * manifest["combined_designs"]):
        raise ValueError("incorrect Phase 1 parent or completion budget")
    check_files(grid, parent)
    check_files(base, read(base / "manifest.json"))
    check_candidates(grid)
    for name in ("graphs.json", "models.json", "device_curves.csv", "conditions.json"):
        if digest(folder / name) != parent["sha256"][name]:
            raise ValueError(f"changed Phase 1 reference {name}")
    splits = table(folder, "splits")
    for kind in manifest["topologies"]:
        pending = {}
        for d in table(grid, kind + "_candidates"):
            if d["selected"] == "1":
                continue
            assignment = next(splits, None)
            if not assignment or any(d[k] != v for k, v in assignment.items()):
                raise ValueError(f"missing or changed candidate split {d['design_id']}")
            pending[d["design_id"]] = {k: v for k, v in d.items() if k not in assignment and k != "selected"}
        counts = Counter()
        for row in table(folder, kind):
            did = row["design_id"]
            if did not in pending or any(row[k] != v for k, v in pending[did].items()):
                raise ValueError(f"unexpected or changed candidate {did}")
            counts[did] += 1
        if counts.keys() != pending.keys() or set(counts.values()) != {3}:
            raise ValueError(f"missing or repeated candidate measurements for {kind}")
    if next(splits, None) is not None:
        raise ValueError("extra Phase 1 completion assignments")


def combined_coverage(folders: tuple[Path, ...]) -> list[dict]:
    """Aggregate disjoint Phase 1 counts without counting a topology–PDK cell twice."""
    keys = ("circuit", "topology", "pool", "pdk")
    totals = defaultdict(Counter)
    failures = defaultdict(Counter)
    for folder in folders:
        for row in coverage(folder):
            cell = tuple(row.pop(k) for k in keys)
            for reason in row.pop("failures").split():
                name, count = reason.split("=")
                failures[cell][name] += int(count)
            totals[cell].update(row)
    report = []
    for cell, counts in sorted(totals.items()):
        if (sum(counts[k] for k in ("train", "validation", "test")) != 4096
                or counts["functional"] + counts["nonfunctional"] != 3 * 4096):
            raise ValueError(f"incomplete Phase 1 cell {cell}")
        counts["job_seconds"] = round(counts["job_seconds"], 3)
        reasons = " ".join(f"{k}={n}" for k, n in sorted(failures[cell].items()))
        report.append(dict(zip(keys, cell), **counts, failures=reasons))
    if len(report) != 30 * 6:
        raise ValueError("incomplete Phase 1 grid")
    return report
