"""Reproducible additions to the frozen five-class pilot."""

from pathlib import Path
import re

from anakim.dataset.ota import condition, key
from anakim.dataset.release import read
from anakim.design.ota import geometry
from anakim.design.transient import graph_for, tran_condition, transient_designs


def circuit(root: Path, kind: str, name: str, config: dict) -> tuple[dict, str, str]:
    """Reuse the pinned class stimulus, changing only the subcircuit and OTA sizing fields."""
    path = root / "circuits" / kind
    spec = config["classes"].get(kind, {"topology": "ota_5t", "behavioral": []})
    base = spec["topology"]
    dut = (path / name / "dut.sp").read_text()
    bench = (path / base / ("tb_dc.sp" if kind == "ota" else "tb_tran.sp")).read_text()
    bench = bench.replace(" " + base + "\n", " " + name + "\n")
    graph = graph_for(kind, dict(spec, topology=name), dut)
    if name == "buffered_pass":
        graph["behavioral"] = [*graph["behavioral"], "Ideal unity gate buffer, 2 kohm output resistance"]
    for instance in graph["instances"].values():
        line = instance.get("definition", "")
        if line.startswith(("E", "G")):
            nets = re.findall(r"v\(([^)]+)\)", line)
            instance["control_nets"] = sorted({s for pair in nets for s in pair.split(",")})
        if kind == "ota" and "size" in instance:
            instance["multiplicity"] = "m" + instance["size"]
    if kind == "ota":
        dut = re.sub(r"(\$\{(inp|mir|tail)\})$", r"\1 M='m\2'", dut, flags=re.MULTILINE)
        bench = bench.replace("rid inp mir tail vb", "rid inp mir tail vb minp mmir mtail")
    return graph, dut, bench


def operating_point(device: dict, pdk: dict, kind: str, bench: str, config: dict) -> dict:
    if kind != "ota":
        return tran_condition(device, config["classes"][kind], bench)
    point = condition(device["pdk"], pdk, bench, device["corner"], device["temperature_c"])
    return dict(point, analysis="dc", device_condition_id=device["condition_id"])


def ota_additions(name: str, model: dict, graph: dict, space: dict, cfg: dict, seed: int,
                  held: list[dict], threshold: float) -> list[dict]:
    """Count effective size triples once, excluding qualification and all pilot geometries."""
    from scipy.stats import qmc

    sizes = space["pilot_sizes"]
    choices = [(s, 1) for s in sizes] + [(sizes[-1], m) for m in cfg["ota_max_size_multipliers"]]
    widths = [s*m for s, m in choices]
    if (any(type(m) is not int or m < 1 for m in widths)
            or any(a > 0.9*b for a, b in zip(widths, widths[1:]))):
        raise ValueError("invalid OTA width or multiplicity grid")
    seen = {geometry(f) for f in space["fixtures"]}
    excluded = {d["group_id"] for d in held if "parameters" not in d}
    seen.update(geometry(d["parameters"]) for d in held if "parameters" in d)
    fields = ("inp", "mir", "tail")
    bindings = {model["prefix"] + i: {"model": model["models"][v["model"]], "size": v["size"],
                                      "multiplicity": v["multiplicity"]}
                for i, v in graph["instances"].items() if "model" in v}
    units = {**dict.fromkeys(fields, model["size_unit"]), **dict.fromkeys(["minp", "mmir", "mtail"], "count"),
             "vb": "V/V"}
    records = []
    target = cfg["designs_per_topology_pdk"] - len(held)
    sid = key([space, choices, threshold])
    for point in qmc.Sobol(4, scramble=True, seed=seed).random_base2(15):
        chosen = [choices[int(x*len(choices))] for x in point[:3]]
        triple = tuple(s*m for s, m in chosen)
        group = key([name, graph["cluster"], triple])
        if triple in seen or group in excluded:
            continue
        seen.add(triple)
        i = len(records)
        # The pilot threshold was fitted on the original nominal training wave only.
        if i < target * 0.5:
            stage, (lo, hi) = "scrambled_sobol", space["broad_bias_range"]
        elif i < target * 0.6:
            stage, (lo, hi) = "full_range", space["bias_range"]
        elif i < target * 0.85:
            stage = "adaptive"
            lo, hi = (0, threshold) if i % 2 else (threshold, 1)
        else:
            stage, lo, hi = "boundary", max(0, threshold - 0.03), min(1, threshold + 0.03)
        params = {f: s for f, (s, _) in zip(fields, chosen)}
        params["vb"] = round(lo + float(point[3])*(hi-lo), 5)
        params.update({"m"+f: m for f, (_, m) in zip(fields, chosen)})
        record = dict(pdk=name, revision=model["revision"], topology_id=graph["topology_id"],
                      bindings=bindings, parameters=params, units=units, length_nm=model["length_nm"])
        split = "train"
        if not held and i < cfg["new_test"] + cfg["new_validation"]:
            split = "test" if i < cfg["new_test"] else "validation"
        records.append(dict(record, design_id=key(record), group_id=group,
                            seed=seed, stage=stage, space_id=sid, split=split))
        if len(records) == target:
            return records
    raise ValueError("insufficient distinct OTA geometries")


def additions(root: Path, cfg: dict, pilot: dict, config: dict, graph: dict,
              pdk: str, model: dict, original: list[dict], threshold: float) -> list[dict]:
    kind, top = graph["class"], graph["cluster"]
    index = cfg["topologies"][kind].index(top)
    seed = cfg["seed"] + 1000*(index+1)
    space = read(root / f"configs/spaces/ota_5t/{pdk}.json")
    if (index == 0) != bool(original):
        raise ValueError(f"{top}: missing or unexpected pilot rows")
    if kind == "ota":
        seed += pilot["ota_dc"]["pdks"].index(pdk)
        return ota_additions(pdk, model, graph, space, cfg, seed, original, threshold)
    settings = pilot["ota_dc"]
    if index:
        spec = dict(config["classes"][kind], topology=top)
        if kind == "bandgap":
            grid = spec["grid"]
            spec["grid"] = dict(grid, kptat=grid["kptat"] + cfg["additional_kptat"])
        config = dict(config, seed=seed, classes={**config["classes"], kind: spec})
        settings = dict(settings, test_per_pdk=cfg["new_test"], validation_per_pdk=cfg["new_validation"])
    counts = dict(pilot["pilot"], designs_per_topology_pdk=cfg["designs_per_topology_pdk"])
    records = transient_designs(pdk, model, graph, space, config, dict(pilot, pilot=counts, ota_dc=settings))
    if records[:len(original)] != original:
        raise ValueError(f"{kind}/{pdk}: pilot assignments changed")
    return records[len(original):]


def candidates(root: Path, cfg: dict, pilot: dict, config: dict, graph: dict,
               pdk: str, model: dict, original: list[dict], threshold: float) -> list[dict]:
    """Add disjoint groups to a portable release. Order the qualification sample first."""
    kind, top = graph["class"], graph["cluster"]
    seed = cfg["seed"] + 1000 * (1 + cfg["topologies"][kind].index(top))
    space = read(root / f"configs/spaces/ota_5t/{pdk}.json")
    settings = pilot["ota_dc"]
    if kind == "ota":
        seed += settings["pdks"].index(pdk)
        rows = ota_additions(pdk, model, graph, space, cfg, seed, original, threshold)
    else:
        spec = dict(config["classes"][kind], topology=top)
        if kind == "bandgap":
            grid = spec["grid"]
            spec["grid"] = dict(grid, kptat=grid["kptat"] + cfg["additional_kptat"])
        config = dict(config, seed=seed, classes={**config["classes"], kind: spec})
        settings = dict(settings, test_per_pdk=0 if original else cfg["new_test"],
                        validation_per_pdk=0 if original else cfg["new_validation"])
        counts = dict(pilot["pilot"], designs_per_topology_pdk=cfg["designs_per_topology_pdk"]-len(original))
        rows = transient_designs(pdk, model, graph, space, config, dict(pilot, pilot=counts, ota_dc=settings),
                                 {r["group_id"] for r in original})
    n = cfg["measure_per_cell"]
    if n < 16 or n % 16 or n > len(rows):
        raise ValueError("invalid qualification budget")
    quotas = {"train": n} if original else {"train": 13*n//16, "validation": n//16, "test": n//8}
    selected, remaining = [], []
    for row in sorted(rows, key=lambda r: r["design_id"]):
        if quotas[row["split"]]:
            quotas[row["split"]] -= 1
            selected.append(row)
        else:
            remaining.append(row)
    if any(quotas.values()):
        raise ValueError("insufficient candidates per split")
    return selected + remaining
