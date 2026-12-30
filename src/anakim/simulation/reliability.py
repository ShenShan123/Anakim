"""Training draws on intermediate, independently characterized ICsprout55 widths."""

from itertools import product
import random

import pandas as pd

from anakim.dataset.files import read
from anakim.dataset.ota import key
from anakim.design.aicircuit import radio_graph
from anakim.design.benchmarks import graph_of
from anakim.design.systems import hierarchy
from anakim.design.transient import graph_for as flat_graph
from anakim.simulation.icsprout55 import KIT

SPACE = "configs/spaces/reliability.json"
WIDTHS = tuple(range(200, 1001, 10))


def graph_for(kind, top, dut, cluster):
    if kind in ("pa", "transmitter", "receiver"):
        return radio_graph(kind, top, dut, cluster)
    if kind == "opamp":
        return flat_graph(kind, dict(topology=top, behavioral=[]), dut)
    if kind in ("mux", "sampler"):
        blocks = ["Ideal unity-gain readout"] if kind == "sampler" else []
        return hierarchy(kind, dict(topology=top, behavioral=blocks), dut)
    graph = graph_of(kind, top, dut, cluster)
    if kind in ("rfstage", "samplebank", "lcstage", "clockbank", "biasref"):
        graph["behavioral"] = []
    return graph


def draw(repo, config, top, graph, kit, model, params):
    """Exclude pilot widths to keep all previous family geometries outside the draw."""
    spec = config["circuits"][top]
    kind = spec["category"]
    pilot = read(repo / f"configs/spaces/ota_5t/{KIT}.json")
    sizes = sorted(set(WIDTHS) - set(pilot["pilot_sizes"]))
    bindings = {part["size"] for part in graph["instances"].values() if "size" in part}
    if (kit != KIT or model["size_unit"] != "nm" or model["length_nm"] != 100
            or kind != graph["class"] or graph["cluster"] != (top if kind in ("mux", "sampler", "opamp") else kind)):
        raise ValueError(f"unmatched ICsprout55 geometry or topology {top}")
    bias = spec.get("bias", [.5, .5])
    if not .25 <= bias[0] <= bias[1] <= .60:
        raise ValueError("outside the ICsprout55 bias interval")
    seed = config["seed"]
    fields = [p for p in params if p != "vb"]
    if kind == "opamp":
        legal = read(repo / "configs/spaces/transient.json")["classes"][kind]["grid"]["ccpf"]
        if bindings != set(fields) - {"ccpf"} or not set(spec["ccpf"]) <= set(legal):
            raise ValueError("invalid amplifier compensation or width binding")
        # Moderate tail widths and larger output devices leave room for the follower step.
        grid = dict(inp=sizes[20::5], mir=sizes[10::5], tail=sizes[5:35:5],
                    drive=sizes[40::5], sink=sizes[30::5], ccpf=spec["ccpf"])
        options = list(product(*(grid[p] for p in fields)))
    elif kind in ("mux", "sampler"):
        legal = read(repo / "configs/spaces/phase5-v3.json")["classes"][kind]["grid"]
        levels = spec["levels"]
        if (bindings != {"width"} or fields != ["width", *legal] or levels.keys() != legal.keys()
                or any(not set(levels[p]) <= set(legal[p]) for p in legal)):
            raise ValueError(f"invalid {kind} switch or passive settings")
        options = list(product(sizes, *(levels[p] for p in legal)))
    else:
        if params != ["width", "mir", "vb"] or bindings != {"width", "mir"}:
            raise ValueError(f"invalid width binding in {top}")
        options = list(product(*[[w for w in sizes if w >= low] for low in spec.get("min_nm", [200, 200])]))
    sid = key([kit, seed, top, spec, options])
    rng = random.Random(sid)
    records = []
    for geometry in rng.sample(options, spec["train"]):
        v = dict(zip(fields, geometry, strict=True))
        if "vb" in params:
            v["vb"] = round(rng.uniform(*bias), 6)
        group = key([graph["cluster"], kit, geometry])
        records.append(dict(v, split="train", seed=seed, space_id=sid, family_group_id=group,
                            group_id=key([graph["topology_id"], group]),
                            design_id=key([graph["topology_id"], model["revision"], v])))
    return pd.DataFrame(records)
