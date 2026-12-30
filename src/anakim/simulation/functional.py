"""Independent training draws for functional circuit adaptations on the seven characterized kits."""

from itertools import product
import random

import pandas as pd

from anakim.dataset.files import read
from anakim.dataset.ota import key
from anakim.design.aicircuit import radio_graph
from anakim.design.benchmarks import graph_of
from anakim.design.git_circuits import graph_for_git
from anakim.simulation import analog_extension, icsprout55
from anakim.simulation.icsprout55 import KIT

SPACE = "configs/spaces/functional.json"


def graph_for(kind, top, dut, cluster):
    if kind in ("receiver", "transmitter"):
        return radio_graph(kind, top, dut, cluster)
    if kind in ("ldo", "bandgap"):
        graph = graph_for_git(kind, top, dut, cluster)
        if top == "pmos_input":
            graph["behavioral"] = ["Ideal reference and bias"]
        return graph
    return graph_of(kind, top, dut, cluster)


def reserved(repo, graph, kit, model, params):
    """Recreate the parent geometry groups, including validation and test, without reading labels."""
    from anakim.simulation.benchmarks import SPACE as BENCHMARKS, candidates

    if kit == KIT:
        if graph["cluster"] in ("ag_basic", "current_sum"):
            return set()
        prior = icsprout55.additional_draw(repo, read(repo / icsprout55.SPACE), graph, kit, model, params)
    else:
        cfg = read(repo / analog_extension.SPACE)
        prior = analog_extension.additional_draw(repo, cfg, graph, kit, model, params)
        if graph["class"] == "ldo":
            _, old = candidates(repo, read(repo / BENCHMARKS), graph, kit, model)
            prior = pd.concat([old, prior])
    return set(prior[[p for p in params if p != "vb"]].itertuples(index=False, name=None))


def draw(repo, config, top, graph, kit, model, params):
    """Oversample promising regions on the registered width grid. Preserve all original bounds."""
    spec = config["circuits"][top]
    kind = spec["category"]
    if (kind != graph["class"] or graph["cluster"] != spec["cluster"] or kit not in config["pdks"]
            or spec.get("kit_only") and kit != KIT or spec.get("ports", graph["ports"]) != graph["ports"]):
        raise ValueError(f"wrong functional source or port order for {top}/{kit}")
    grid = read(repo / "configs/spaces/transient.json")
    space = read(repo / f"configs/spaces/ota_5t/{kit}.json")
    sizes = space["pilot_sizes"]
    if space["size_unit"] != model["size_unit"] or len(set(sizes)) != 8 or sizes != sorted(sizes):
        raise ValueError("invalid functional sizing grid")
    fields = [p for p in params if p != "vb"]
    widths = {v["size"] for v in graph["instances"].values() if "size" in v}
    choices = {p: sizes for p in widths}
    bias = read(repo / icsprout55.SPACE)["bias_vdd"] if kit == KIT else grid["bias_vdd"][kit]
    if kind == "bandgap":
        choices.update(biasw=sizes[:3], branch=sizes[-2:], rbk=[120, 180, 270], kptat=[6, 8, 10, 12])
        if kit == "asap7":
            choices.update(biasw=sizes[1:3], rbk=[180, 270, 390])
    elif top == "pmos_input":
        choices.update(inp=sizes[3:], tail=sizes[2:], ccpf=[.1, .18, .30])
        bias = [.50, .58]
    elif kind == "ldo":
        choices.update(inp=sizes[4:], mir=sizes[3:], drive=sizes[1:6], ccpf=[.68, 1., 1.5])
        bias = [.14, .23] if kit == "freepdk3" else [bias[0], (bias[0] + bias[1]) / 2]
    elif kind in ("receiver", "transmitter"):
        minimum = 3 if kind == "transmitter" else 2
        choices.update(width=sizes[minimum+2:], mir=sizes[minimum:])
        bias = [.56, .60]
    elif kind == "currentport":
        bias = [.52, .60]
    legal = grid["classes"].get(kind, {}).get("grid", {})
    if (set(fields) != choices.keys() or not 0 <= bias[0] < bias[1] <= 1
            or any(not set(choices[p]) <= set(sizes if p in widths else legal[p]) for p in fields)):
        raise ValueError(f"out of range or unbound sizing in {top}")
    used = reserved(repo, graph, kit, model, params)
    options = [v for v in product(*(choices[p] for p in fields)) if v not in used]
    seed = config["seed"]
    sid = key([seed, spec["cluster"], kit, fields, options, bias, spec["train"]])
    rng = random.Random(sid)
    records = []
    for geometry in rng.sample(options, spec["train"]):
        v = dict(zip(fields, geometry))
        if "vb" in params:
            v["vb"] = round(rng.uniform(*bias), 6)
        group = key([spec["cluster"], kit, geometry])
        records.append(dict(v, split="train", seed=seed, space_id=sid, family_group_id=group,
                            group_id=key([graph["topology_id"], group]),
                            design_id=key([graph["topology_id"], model["revision"], v])))
    return pd.DataFrame(records)
