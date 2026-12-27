"""Adapt AMPICBench under CC BY-NC 4.0 for noncommercial research."""

from hashlib import sha256
import json
from pathlib import Path

from anakim.dataset.files import read
from anakim.dataset.quality import wiring_signature
from anakim.design.benchmarks import blocks, flatten, graph_of, members
from anakim.design.scale import transistor_count
from anakim.design.snapshots import acquire_files
from anakim.design.source_audit import save

SPACE = "configs/spaces/ampic.json"
PINS = "configs/audit_sources.json"


def adapt(name, cells):
    """Flatten signal stages, retaining the global supply and the two local bias circuits."""
    amplifier = name not in ("bias_gen", "cascode_bias")
    top = "ampic_" + name
    ports = "ip im out bias vdd vss" if amplifier else "vdd vout1 vss"
    aliases = {"vdd": "vdd", "0": "vss", "vp": "ip", "vm": "im", "vout": "out", "vcm": "cm"}
    if not amplifier:
        aliases["vbiasn" if name == "bias_gen" else "vbias_4"] = "vout1"
    lines = ["* Adapted from V. Saxena, AMPICBench, CC BY-NC 4.0. See docs/source-audit.md.",
             f".subckt {top} {ports}"]
    if "vcm" in cells[name][0]:
        lines.append("Ecm cm vss vdd vss 0.65")
    stages = ["bias_gen", "cascode_bias", name] if amplifier else ["bias_gen", name]
    nets = {}
    for stage in dict.fromkeys(stages):

        def node(pin):
            if pin.endswith(".vdd"):
                return "vdd"
            if pin in aliases:
                return aliases[pin]
            return nets.setdefault(pin if pin in cells[stage][0] else stage + "." + pin, f"n{len(nets)}")

        for row in flatten(cells, stage):
            i = len(lines)
            letter = row[0].split(".")[-1][0]
            d, g = map(node, row[1:3])
            if letter == "x":
                s, b = map(node, row[3:5])
                model = {"nfet": "nmos", "pfet": "pmos"}[row[5].split("__")[1].split("_")[0]]
                width = "mir" if model == "pmos" else "width"
                if amplifier:
                    if g in ("ip", "im"):
                        width = "inp"
                    elif stage == "diffamp1" and row[0] == "xnm3":
                        # Size the lower tail sink separately, keeping the input pair matched.
                        width = "sink"
                    elif d == "out":
                        width = "drive" if model == "pmos" else "sink"
                    else:
                        width = "mir" if model == "pmos" else "tail"
                lines.append(f"${{prefix}}{i} {d} {g} {s} {b} ${{{model}}} ${{{width}}}")
            elif letter == "i":
                bias = "v(bias,vss)" if amplifier else "v(vdd,vss)*vb"
                lines.append(f"G{i} {d} {g} cur='{bias}*20u/vd'")
            elif letter == "r":
                lines.append(f"R{i} {d} {g} {float(row[3]):g}")
            elif letter == "c":
                lines.append(f"C{i} {d} {g} 'ccpf*1p'")
            else:
                raise ValueError(row)
    if amplifier and "ccpf" not in " ".join(lines):
        lines.append("Cout out vss 'ccpf*1p'")
    return "\n".join([*lines, f".ends {top}", ""])


def generate(repo, work, check=False):
    """Retain one representative per wiring after the shared compensation substitutions."""
    folder = work / "data/sources/benchmarks"
    pins = read(repo / PINS)
    acquire_files(folder, pins, False)
    archive, = pins
    seen = {}
    config = dict(seed=read(repo / "configs/spaces/sky_circuits.json")["seed"], train=8, validation=2, test=2, circuits={})
    for path, raw in members(folder / archive):
        if path == "LICENSE":
            save(repo / "docs/licenses/benchmarks/AMPICBench-CC-BY-NC-4.0.txt", raw.decode(), check)
        if not path.endswith("_cells.spice"):
            continue
        name = Path(path).stem.lower().removeprefix("sim_").removesuffix("_cells").removesuffix("_stb")
        top = "ampic_" + name
        dut = adapt(name, blocks(raw.decode()))
        kind = "biasref" if name in ("bias_gen", "cascode_bias") else "opamp"
        cluster = "compensated" if kind == "opamp" else kind
        graph = graph_of(kind, top, dut, cluster)
        # A resistor's pins can be interchanged. The hierarchical class-A example
        # reverses the series resistor of Opamp1 after flattening.
        signature = wiring_signature(graph)
        for ident, device in graph["instances"].items():
            if ident.startswith("R"):
                pins = device["terminals"]
                pins["+"], pins["-"] = pins["-"], pins["+"]
                signature = min(signature, wiring_signature(graph))
        ref = dict(member=path, sha256=sha256(raw).hexdigest())
        if signature in seen:
            seen[signature].setdefault("equivalent", []).append(ref)
            continue
        save(repo / f"circuits/{kind}/{top}/dut.sp", dut, check)
        record = dict(source="ampic", **ref, category=kind, cluster=cluster, license="CC-BY-NC-4.0",
                      transistors=transistor_count(graph))
        seen[signature] = record
        if kind == "biasref":
            record["ports"] = dict(vdd="supply_pos", vout1="output_v", vss="supply_neg")
        config["circuits"][top] = record
    if sum(1 + len(s.get("equivalent", ())) for s in seen.values()) != 9:
        raise ValueError("incomplete AMPICBench")
    save(repo / SPACE, json.dumps(config, indent=2) + "\n", check)
    return config
