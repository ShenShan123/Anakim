"""Preserve subcircuit definitions and bind each physical instance by hierarchical path."""

from pathlib import Path
import re

from anakim.dataset.ota import key
from anakim.dataset.release import read
from anakim.design.transient import graph_for

# These sampling inputs are part of the archived hashes, including their filenames.
VARIANT_SPACE = "phase5-v2.json"
INTERFACE_SPACE = "phase5-v3.json"


def hierarchy(kind: str, spec: dict, dut: str) -> dict:
    blocks = {}
    for match in re.finditer(r"^\.subckt (\w+) .+?^\.ends \1$", dut, re.MULTILINE | re.DOTALL):
        name = match[1]
        if name in blocks:
            raise ValueError(f"repeated subcircuit {name}")
        block = graph_for(kind, {"topology": name, "behavioral": []}, match[0])
        for ident, instance in block["instances"].items():
            definition = instance.get("definition", "")
            if ident.startswith("X"):
                _, *nets, child = definition.split()
                if child not in blocks or len(nets) != len(blocks[child]["ports"]):
                    raise ValueError(f"unbound subcircuit or pin mismatch at {name}.{ident}")
                instance.update(block=child, terminals=dict(zip(blocks[child]["ports"], nets)))
            elif "v(" in definition:
                instance["control_nets"] = sorted({s for pair in re.findall(r"v\(([^)]+)\)", definition)
                                                   for s in pair.split(",")})
            elif ident.startswith("E") and len(definition.split()) == 6:
                # A linear VCVS has two explicit sense terminals before its gain.
                instance["control_nets"] = definition.split()[3:5]
        blocks[name] = {k: block[k] for k in ("ports", "instances")}
    top = spec["topology"]
    leaves, used = {}, set()

    def expand(name: str, path: str, pins: dict) -> None:
        used.add(name)
        for ident, inst in blocks[name]["instances"].items():
            terminals = {k: pins.get(v, path + v) for k, v in inst["terminals"].items()}
            if "block" in inst:
                expand(inst["block"], path + ident + ".", terminals)
            else:
                bound = dict(inst, terminals=terminals)
                if "control_nets" in inst:
                    bound["control_nets"] = [pins.get(v, path + v) for v in inst["control_nets"]]
                leaves[path + ident] = bound

    ports = blocks[top]["ports"]
    expand(top, "", {p: p for p in ports})
    if used != blocks.keys() or len(blocks) < 2 or len(blocks) != dut.count(".subckt "):
        raise ValueError("missing or unused system block")
    return {"class": kind, "topology_id": key(dut), "cluster": top, "ports": ports, "instances": leaves,
            "blocks": blocks, "behavioral": spec["behavioral"]}


def configuration(root: Path, expanded: bool, collection: bool = False) -> dict:
    spaces = root / "configs/spaces"
    config = read(spaces / "phase5.json")
    if expanded or collection:
        config.update(read(spaces / VARIANT_SPACE))
        if collection:
            extra = read(spaces / INTERFACE_SPACE)
            for kind, grid in extra.pop("grids").items():
                previous = config["classes"][kind]["grid"]
                if list(previous) != list(grid) or any(not set(v) <= set(grid[k]) for k, v in previous.items()):
                    raise ValueError(f"lost parent parameter or level in {kind}")
                config["classes"][kind]["grid"] = grid
            for field in ("classes", "variants", "units"):
                config[field].update(extra.pop(field))
            config.update(extra)
        if config["variants"].keys() != config["classes"].keys():
            raise ValueError("incomplete Phase 5 variant list")
    return config


def frozen_configuration(source: Path) -> dict:
    spaces = source / "configs/spaces"
    return configuration(source, (spaces / VARIANT_SPACE).exists(), (spaces / INTERFACE_SPACE).exists())


def topologies(config: dict) -> dict[str, tuple[str, int]]:
    """Keep v1 seeds stable and allocate a separate Sobol sequence to each variant."""
    result = {}
    for i, (kind, spec) in enumerate(config["classes"].items()):
        names = [spec["topology"], *config.get("variants", {}).get(kind, {})]
        for j, top in enumerate(names):
            if top in result:
                raise ValueError(f"duplicate topology {top}")
            result[top] = (kind, config["seed"] + 100*i + 1000*j)
    return result


def system(root: Path, kind: str, config: dict, top: str | None = None) -> tuple[dict, str, str]:
    spec = config["classes"][kind]
    base = spec["topology"]
    top = top or base
    folder = root / "circuits" / kind
    dut = (folder / top / "dut.sp").read_text()
    bench = (folder / base / "tb_tran.sp").read_text()
    if top != base:
        spec = dict(spec, topology=top, behavioral=config["variants"][kind][top])
        bench = bench.replace(base, top)
    graph = hierarchy(kind, spec, dut)
    params = bench.split(".DATA candidates rid ")[1].splitlines()[0].split()
    if params != ["width", *spec["grid"]] or f" {top}\n" not in bench:
        raise ValueError(f"{kind} bench mismatch")
    return graph, dut, bench


def designs(kind: str, config: dict, graph: dict, pdk: str, model: dict, space: dict, seed: int,
            original: list[dict] | None = None) -> list[dict]:
    from scipy.stats import qmc

    grid = {"width": space["pilot_sizes"], **config["classes"][kind]["grid"]}
    units = {k: model["size_unit"] if k == "width" else config["units"][k] for k in grid}
    if (space["size_unit"] != units["width"] or any(type(w) is not int for w in grid["width"])
            or any(min(v) <= 0 or any(a > 0.9*b for a, b in zip(v, v[1:])) for v in grid.values())):
        raise ValueError("invalid device sizes or system grid")
    bindings = {}
    for path, inst in graph["instances"].items():
        if "model" in inst:
            parent, _, leaf = path.rpartition(".")
            bindings[f"{parent}.{model['prefix']}{leaf}".lstrip(".")] = dict(
                model=model["models"][inst["model"]], size=inst["size"], multiplicity=inst["multiplicity"])
    if not bindings or {b["size"] for b in bindings.values()} != {"width"}:
        raise ValueError("unbound MOS sizing")
    rows = list(original or [])
    groups = {d["group_id"] for d in rows}
    total, test, val = (config[k] for k in ("designs_per_cell", "test", "validation"))
    measured = config.get("measure_per_cell")
    if not measured and graph["cluster"] != config["classes"][kind]["topology"]:
        test, val = config["new_test"], config["new_validation"]
    if min(test, val, total-test-val) < 1:
        raise ValueError("invalid system split")
    if measured and (measured % 16 or not 16 <= measured <= total or len(rows) not in (0, measured)):
        raise ValueError("invalid measured system prefix")
    space_id = key(grid)
    for point in qmc.Sobol(len(grid), scramble=True, seed=seed).random_base2(16 if measured else 10):
        params = {f: v[int(x*len(v))] for (f, v), x in zip(grid.items(), point)}
        group = key([pdk, graph["cluster"], params])
        if group in groups:
            continue
        groups.add(group)
        split = "train"
        if not original and len(rows) < test+val:
            split = "test" if len(rows) < test else "validation"
        record = dict(pdk=pdk, revision=model["revision"], topology_id=graph["topology_id"],
                      length_nm=model["length_nm"], bindings=bindings, units=units, parameters=params)
        rows.append(dict(record, group_id=group, design_id=key(record), split=split, seed=seed,
                         space_id=space_id, stage="scrambled_sobol"))
        if len(rows) == total:
            if not measured or original:
                return rows
            # Select before simulation, keeping training controls in each IHP batch.
            selected, remaining = [], []
            for split, quota in (("train", 13*measured//16), ("validation", measured//16), ("test", measured//8)):
                local = sorted((r for r in rows if r["split"] == split), key=lambda r: r["design_id"])
                if len(local) < quota:
                    raise ValueError("insufficient system candidates per split")
                selected.extend(local[:quota])
                remaining.extend(local[quota:])
            return selected + remaining
    raise ValueError("insufficient distinct system geometries")
