"""Source-only sampling between previously characterized ICsprout55 widths."""

from math import prod
import random

import pandas as pd

from anakim.dataset.files import read
from anakim.dataset.ota import key
from anakim.dataset.phases import TRANSFER_HOLDOUTS
from anakim.design.systems import configuration
from anakim.simulation.icsprout55 import KIT
from anakim.simulation.reliability import WIDTHS as COARSE

SPACE = "configs/spaces/quality.json"
WIDTHS = tuple(range(200, 1001))
NEW_WIDTHS = tuple(w for w in WIDTHS if w not in COARSE)


def draw(repo, config, top, graph, kit, model, params):
    """Draw without replacement on the original passive grids. Bias never creates a geometry."""
    spec = config["circuits"][top]
    kind = spec["category"]
    if (kit != KIT or config["pdks"] != [KIT] or graph["class"] != kind
            or graph["cluster"] in TRANSFER_HOLDOUTS.values()
            or model["length_nm"] != 100 or model["size_unit"] != "nm"):
        raise ValueError(f"unexpected quality source {top}/{kit}")

    legal = read(repo / "configs/spaces/transient.json")["classes"]
    legal.update(configuration(repo, True, True)["classes"])
    levels = dict(legal.get(kind, {}).get("grid", {}))
    if kind == "voltageamp":
        levels["rk"] = read(repo / "configs/spaces/scale.json")["rk_kohm"]
    if kind == "ota":
        levels.update(minp=[1], mmir=[1], mtail=[1])
    fields = [p for p in params if p != "vb"]
    widths = {part["size"] for part in graph["instances"].values() if "size" in part}
    if not widths or widths | levels.keys() != set(fields) or spec.get("widths", {}).keys() - widths:
        raise ValueError(f"unbound geometry in {top}")
    for name, values in spec.get("levels", {}).items():
        if name not in levels or set(values) - set(levels[name]):
            raise ValueError(f"off-grid levels in {top}/{name}")
        levels[name] = values
    for name in widths:
        lo, hi = spec.get("widths", {}).get(name, [200, 1000])
        if not 200 <= lo <= hi <= 1000:
            raise ValueError(f"invalid width range in {top}/{name}")
        levels[name] = [w for w in NEW_WIDTHS if lo <= w <= hi]
    grid = [levels[name] for name in fields]
    bias = spec.get("bias")
    if (("vb" in params) != bool(bias) or bias and not .25 <= bias[0] <= bias[1] <= .60
            or any(not options or len(set(options)) != len(options) for options in grid)):
        raise ValueError(f"invalid bias or grid in {top}")

    seed = config["seed"]
    sid = key([seed, top, kit, fields, grid, bias])
    rng = random.Random(sid)
    rows = []
    # Decode a sample of integer indices instead of enumerating the Cartesian product.
    for index in rng.sample(range(prod(map(len, grid))), spec["train"]):
        geometry = []
        for choices in grid:
            index, digit = divmod(index, len(choices))
            geometry.append(choices[digit])
        values = dict(zip(fields, geometry, strict=True))
        if bias:
            values["vb"] = round(rng.uniform(*bias), 6)
        group = key([graph["cluster"], kit, geometry])
        rows.append(dict(values, split="train", seed=seed, space_id=sid, family_group_id=group,
                         group_id=key([graph["topology_id"], group]),
                         design_id=key([graph["topology_id"], model["revision"], values])))
    return pd.DataFrame(rows)
