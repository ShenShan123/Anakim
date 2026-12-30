"""Additional fractional bandgaps on the original seven device grids."""

from itertools import product
import random

import pandas as pd

from anakim.dataset.files import read
from anakim.dataset.ota import key
from anakim.design.transient import graph_for

SPACE = "configs/spaces/references.json"


def reference_graph(repo, top, dut):
    parent = read(repo / "configs/spaces/transient.json")["classes"]["bandgap"]
    graph = graph_for("bandgap", dict(parent, topology=top), dut)
    if (graph["ports"] != ["out", "vdd", "vss"]
            or {v["size"] for v in graph["instances"].values() if "size" in v} != {"biasw", "branch"}):
        raise ValueError(f"unexpected reference interface in {top}")
    return graph


def draw(repo, config, top, graph, kit, model, params):
    """Use the same passive levels and a branch-to-bias width ratio from one half to two."""
    spec = config["circuits"][top]
    space = read(repo / f"configs/spaces/ota_5t/{kit}.json")
    legal = read(repo / "configs/spaces/transient.json")["classes"]["bandgap"]
    if (graph["class"] != "bandgap" or spec["category"] != "bandgap" or not spec["new"]
            or graph["cluster"] != top or kit not in config["pdks"] or space["size_unit"] != model["size_unit"]
            or params != legal["parameters"] or any(not set(config[p]) <= set(bounds)
                                                   for p, bounds in legal["grid"].items())):
        raise ValueError("invalid bandgap draw")
    sizes = space["pilot_sizes"]
    grid = [(a, b, r, k) for a, b, r, k in product(sizes, sizes, config["rbk"], config["kptat"])
            if .5 <= b / a <= 2]
    seed = config["seed"]
    sid = key([seed, top, kit, grid])
    rows = []
    for geometry in random.Random(sid).sample(grid, spec["train"]):
        values = dict(zip(params, geometry, strict=True))
        group = key([graph["cluster"], kit, geometry])
        rows.append(dict(values, split="train", seed=seed, space_id=sid, family_group_id=group,
                         group_id=key([graph["topology_id"], group]),
                         design_id=key([graph["topology_id"], model["revision"], values])))
    return pd.DataFrame(rows)
