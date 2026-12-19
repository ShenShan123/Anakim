"""Bind each transient DUT to its MOS models and freeze a geometry-disjoint Sobol grid."""

from pathlib import Path
import re
from string import Template

from anakim.dataset.ota import key


def graph_for(kind: str, circuit: dict, dut: str) -> dict:
    """Parse the flat templates, preserving controlled sources and fixed components."""
    ports = []
    devices = {}
    for line in dut.splitlines():
        if line.startswith(".subckt"):
            _, name, *ports = line.split()
            if name != circuit["topology"]:
                raise ValueError("wrong topology")
        elif line.startswith("${prefix}"):
            ident, d, g, s, b, model, size, *extra = line.split()
            devices[ident.removeprefix("${prefix}")] = {
                "terminals": {"d": d, "g": g, "s": s, "b": b}, "model": model[2:-1],
                "size": size[2:-1], "multiplicity": int(extra[0].split("=")[1]) if extra else 1}
        elif line and line[0] not in "*.":
            ident, *rest = line.split()
            roles = {"Q": ["collector", "base", "emitter"]}.get(ident[0], ["+", "-"])
            devices[ident] = {"terminals": dict(zip(roles, rest)), "definition": line}
    if not ports or not devices:
        raise ValueError("empty DUT")
    return {"topology_id": key(dut), "cluster": circuit["topology"], "class": kind,
            "ports": ports, "instances": devices, "behavioral": circuit["behavioral"]}


def load_circuit(root: Path, kind: str, config: dict) -> tuple[dict, str, str]:
    spec = config["classes"][kind]
    path = root / "circuits" / kind / spec["topology"]
    dut = (path / "dut.sp").read_text()
    bench = (path / "tb_tran.sp").read_text()
    if bench.split(".DATA candidates rid ")[1].splitlines()[0].split() != spec["parameters"]:
        raise ValueError(f"{kind}: sweep and parameter order disagree")
    return graph_for(kind, spec, dut), dut, bench


def render_dut(dut: str, graph: dict, pdk: dict) -> str:
    sizes = {v["size"] for v in graph["instances"].values() if "size" in v}
    geometry = {k: pdk["geometry"].format(size=k) for k in sizes}
    return Template(dut).substitute(prefix=pdk["prefix"], **pdk["models"], **geometry)


def transient_designs(name: str, pdk: dict, graph: dict, space: dict,
                      config: dict, pilot: dict, excluded: set[str] | None = None) -> list[dict]:
    from scipy.stats import qmc

    kind = graph["class"]
    spec = config["classes"][kind]
    settings = pilot["ota_dc"]
    seed = config["seed"] + 100 * list(config["classes"]).index(kind) + settings["pdks"].index(name)
    binding = {pdk["prefix"] + i: {"model": pdk["models"][v["model"]], "size": v["size"]}
               for i, v in graph["instances"].items() if "model" in v}
    sizes = {v["size"] for v in binding.values()}
    grid = {**spec["grid"], **{f: space["pilot_sizes"] for f in sizes}}
    if space["size_unit"] != pdk["size_unit"] or set(spec["parameters"]) - {"vb"} != set(grid):
        raise ValueError(f"{kind}/{name}: unbound parameter or size unit")
    for f, values in grid.items():
        if (not values or min(values) <= 0 or any(a > 0.9*b for a, b in zip(values, values[1:]))
                or (f in sizes and any(type(x) is not int for x in values))):
            raise ValueError(f"invalid discrete grid for {f}")
    lo, hi = config["bias_vdd"][name]
    if not 0 <= lo < hi <= 1:
        raise ValueError("invalid bias range")
    total = pilot["pilot"]["designs_per_topology_pdk"]
    test, val = settings["test_per_pdk"], settings["validation_per_pdk"]
    if min(test, val) < (0 if excluded else 1) or test + val >= total:
        raise ValueError("invalid split counts")
    units = {f: pdk["size_unit"] if f in sizes else config["units"][f] for f in spec["parameters"]}
    space_id = key([spec, space["pilot_sizes"], lo, hi])
    groups = set(excluded or ())
    records = []
    power = max(12, (total + len(groups) - 1).bit_length() + 2)
    for point in qmc.Sobol(len(spec["parameters"]), scramble=True, seed=seed).random_base2(power):
        parameters = {f: round(lo + float(x)*(hi-lo), 5) if f == "vb" else grid[f][int(x*len(grid[f]))]
                      for f, x in zip(spec["parameters"], point)}
        group = key([name, graph["cluster"], {f: parameters[f] for f in grid}])
        if group in groups:
            continue
        groups.add(group)
        d = {"pdk": name, "revision": pdk["revision"], "topology_id": graph["topology_id"],
             "parameters": parameters, "units": units, "length_nm": pdk["length_nm"], "bindings": binding}
        split = "test" if len(records) < test else "validation" if len(records) < test+val else "train"
        records.append(dict(d, design_id=key(d), group_id=group, split=split, seed=seed,
                            stage="scrambled_sobol", space_id=space_id))
        if len(records) == total:
            return records
    raise ValueError("insufficient distinct groups")


def tran_condition(point: dict, spec: dict, bench: str) -> dict:
    data = {k: point[k] for k in ("pdk", "revision", "corner", "temperature_c", "vdd_v")}
    data.update(testbench_rev=key(bench), stimulus=spec["stimulus"], load=spec["load"],
                device_condition_id=point["condition_id"], analysis="tran")
    return dict(data, condition_id=key(data))


def measure_names(bench: str) -> list[str]:
    return [m for m in re.findall(r"^\.measure tran (\w+) ", bench, re.MULTILINE) if m != "row_id"]
