"""Sampling and fixture binding for the Git circuit cohort."""

from itertools import product
import random

import pandas as pd

from anakim.dataset.ota import key
from anakim.dataset.release import read
from anakim.design.systems import configuration
from anakim.performance.arrays import SPAN

BASES = dict(
    bandgap="dual_pnp",
    buck="synchronous_pwm",
    sensor="bridge_readout",
    differential="dual_stage",
    filter="gm_c_biquad",
    adc="flash_3b",
    dac="r2r_3b",
    converter="flying_cap_2to1",
    sampler="tg_hold",
    mux="tg_mux",
    comparator="p_latch",
    delay="delay_pair",
)
PORTS = dict(
    biasref="out vdd 0",
    passbank="ref out bias vdd 0",
    gainstage="vin out bias vdd 0",
    currentstage="vin out bias vdd 0",
    lcstage="ctrl out bias vdd 0",
    slicer="vin ref out bias vdd 0",
    clockbank="clk bias out vdd 0",
    samplebank="vin clk out vdd 0",
    tuning="ctrl out vdd 0",
)


def primary(kind):
    return kind + ("_dc" if kind in SPAN or kind == "ota" else "_functional")


def bind_response(kind, top):
    ports = PORTS[kind]
    bias = "Ebias bias 0 vdd 0 'vb'\n" if "bias" in ports else ""
    return f"{bias}Xdut {ports} {top}"


def draw(repo, config, graph, pdk, model, params, *, bias=None):
    """Reuse original split assignments where a Git variant extends an imported family."""
    from anakim.simulation.benchmarks import candidates, SPACE

    kind, cluster = graph["class"], graph["cluster"]
    if bias is None and kind in ("opamp", "ldo", "chargepump"):
        _, parent = candidates(repo, read(repo / SPACE), graph, pdk, model)
        return pd.concat(
            [parent[parent.split.eq(s)].head(config[s]) for s in ("train", "validation", "test")],
            ignore_index=True,
        )
    transients = read(repo / "configs/spaces/transient.json")
    widths = read(repo / f"configs/spaces/ota_5t/{pdk}.json")
    if widths["size_unit"] != model["size_unit"] or len(set(widths["pilot_sizes"])) != 8:
        raise ValueError("incorrect size grid")
    sizes = {v["size"] for v in graph["instances"].values() if "size" in v}
    grid = {name: widths["pilot_sizes"] for name in params if name in sizes}
    if kind in BASES or kind in ("opamp", "ldo"):
        source = transients if kind in transients["classes"] else configuration(repo, True, True)
        grid.update(source["classes"][kind]["grid"])
    if kind in SPAN or kind == "voltageamp":
        grid["rk"] = read(repo / "configs/spaces/scale.json")["rk_kohm"]
    if kind == "ota":
        grid.update(minp=[1], mmir=[1], mtail=[1])
    if set(params) - {"vb"} != set(grid) or not sizes <= grid.keys() or any(min(x) <= 0 for x in grid.values()):
        raise ValueError(f"unbound sizing in {kind}")
    split = [s for s in ("train", "validation", "test") for _ in range(config[s])]
    if bias is None:
        bias = transients["bias_vdd"][pdk]
    sid = key([config["seed"], cluster, pdk, grid, bias, split])
    rng = random.Random(sid)
    result = []
    geometries = list(product(*grid.values()))
    if "extends" in config:
        parent = read(repo / config["extends"])
        prior = draw(repo, parent, graph, pdk, model, params)
        used = set(prior[list(grid)].itertuples(index=False, name=None))
        geometries = [g for g in geometries if g not in used]
        result.extend(prior.to_dict("records"))
        split = []
        for name in ("train", "validation", "test"):
            if config[name] < parent[name]:
                raise ValueError(f"cannot remove the frozen {name} designs")
            split.extend([name] * (config[name] - parent[name]))
    for s, geometry in zip(split, rng.sample(geometries, len(split)), strict=True):
        values = dict(zip(grid, geometry))
        if "vb" in params:
            values["vb"] = round(rng.uniform(*bias), 6)
        group = key([cluster, pdk, geometry])
        result.append(
            dict(
                values,
                split=s,
                seed=config["seed"],
                space_id=sid,
                family_group_id=group,
                group_id=key([graph["topology_id"], group]),
                design_id=key([graph["topology_id"], model["revision"], values]),
            )
        )
    return pd.DataFrame(result)
