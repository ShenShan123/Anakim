"""Training-only ICsprout55 draws on characterized widths and existing passive grids."""

from math import prod
import random

import pandas as pd

from anakim.dataset.files import read
from anakim.dataset.ota import key
from anakim.design.systems import configuration
from anakim.design.transient import graph_for
from anakim.performance.arrays import SPAN
from anakim.simulation import reliability
from anakim.simulation.icsprout55 import KIT

SPACE = "configs/spaces/balance55.json"
SWITCHES = "configs/spaces/strict_switches.json"
INPUTS = (SPACE, SWITCHES, reliability.SPACE, "configs/spaces/phase5.json", "configs/spaces/phase5-v2.json",
          "configs/spaces/phase5-v3.json", "configs/spaces/scale.json", "configs/pilot.json",
          "src/anakim/simulation/reliability.py", "src/anakim/simulation/balance55.py")


def regulator(top, spec, dut, parent):
    """Keep series-device adaptations in the same family as the Miller regulator."""
    if (spec.get("parent") != "miller_pass" or spec["category"] != "ldo"
            or parent["class"] != "ldo" or parent["cluster"] != spec["parent"]):
        raise ValueError("unregistered regulator family")
    graph = graph_for("ldo", dict(topology=top, behavioral=parent["behavioral"]), dut)
    if graph["ports"] != parent["ports"]:
        raise ValueError("changed regulator port order")
    graph["cluster"] = parent["cluster"]
    return graph


def draw(repo, config, top, graph, kit, model, params):
    """Sample distinct width/passive combinations. Bias cannot create a second geometry."""
    spec = config["circuits"][top]
    kind = spec["category"]
    if (kit != KIT or model["size_unit"] != "nm" or model["length_nm"] != 100
            or graph["class"] != kind or config["pdks"] != [KIT]):
        raise ValueError("unexpected category or ICsprout55 model")
    widths = {p["size"] for p in graph["instances"].values() if "size" in p}
    pilot = read(repo / f"configs/spaces/ota_5t/{kit}.json")["pilot_sizes"]
    sizes = sorted(set(reliability.WIDTHS) - set(pilot))
    legal = read(repo / "configs/spaces/transient.json")["classes"]
    legal.update(configuration(repo, True, True)["classes"])
    levels = dict(legal.get(kind, {}).get("grid", {}))
    if kind in SPAN:
        levels["rk"] = read(repo / "configs/spaces/scale.json")["rk_kohm"]
    if kind == "ota":
        levels.update(minp=[1], mmir=[1], mtail=[1])
    if (not widths or set(spec.get("widths", {})) - widths
            or widths | levels.keys() != set(params) - {"vb"}):
        raise ValueError(f"unbound geometry for {top}")
    for field, choices in spec.get("levels", {}).items():
        if field not in levels or not set(choices) <= set(levels[field]):
            raise ValueError(f"illegal passive levels in {top}/{field}")
        levels[field] = choices
    for field in widths:
        lo, hi = spec.get("widths", {}).get(field, [200, 1000])
        levels[field] = [w for w in sizes if lo <= w <= hi]
    fields = [p for p in params if p != "vb"]
    grid = [levels[p] for p in fields]
    bias = spec.get("bias")
    if (("vb" in params) != bool(bias) or bias and not .25 <= bias[0] <= bias[1] <= .60
            or any(not choices or len(set(choices)) != len(choices) for choices in grid)):
        raise ValueError(f"invalid bias or empty grid in {top}")
    # The first two campaigns used only pilot widths. Rebuild the later draws from inputs alone.
    used = set()
    for prior in (reliability.SPACE, SWITCHES):
        previous = read(repo / prior)
        if top in previous["circuits"]:
            old = reliability.draw(repo, previous, top, graph, kit, model, params)
            used.update(old[fields].itertuples(index=False, name=None))
    seed = config["seed"]
    sid = key([seed, top, kit, fields, grid, bias, sorted(used)])
    rng = random.Random(sid)
    # Mixed-radix indexing avoids materializing billions of possible op-amp settings.
    count = prod(map(len, grid))
    requested = spec["train"]
    result = []
    for index in rng.sample(range(count), min(count, requested + len(used))):
        geometry = []
        for choices in grid:
            index, digit = divmod(index, len(choices))
            geometry.append(choices[digit])
        if tuple(geometry) in used:
            continue
        values = dict(zip(fields, geometry, strict=True))
        if bias:
            values["vb"] = round(rng.uniform(*bias), 6)
        group = key([graph["cluster"], kit, geometry])
        result.append(dict(values, split="train", seed=seed, space_id=sid, family_group_id=group,
                           group_id=key([graph["topology_id"], group]),
                           design_id=key([graph["topology_id"], model["revision"], values])))
        if len(result) == requested:
            break
    if len(result) != requested:
        raise ValueError(f"only {len(result)} fresh geometries available for {top}")
    return pd.DataFrame(result)
