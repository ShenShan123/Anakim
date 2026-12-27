"""Translate the nine AICircuit transistor cores to portable, explicitly loaded HSPICE DUTs."""

from hashlib import sha256
import json
import re

from anakim.dataset.files import read
from anakim.design.benchmarks import members
from anakim.design.scale import transistor_count
from anakim.design.source_audit import save
from anakim.design.transient import graph_for

RADIO = "configs/spaces/aicircuit.json"
KINDS = {"CSVA": "voltageamp", "CVA": "voltageamp", "TSVA": "voltageamp",
         "LNA": "lna", "Mixer": "mixer", "PA": "pa", "VCO": "vco",
         "Receiver": "receiver", "Transmitter": "transmitter"}


def radio_graph(kind, top, dut, cluster):
    graph = graph_for(kind, {"topology": top, "behavioral": ["Ideal bias sources"]}, dut)
    graph["cluster"] = cluster
    parts = graph["instances"]
    for name, part in parts.items():
        if name.startswith("K"):
            # K names inductors, not electrical nets. Preserve dot orientation of both windings.
            a, b = part["terminals"].values()
            part["windings"] = [a, b]
            part["terminals"] = dict(zip(("primary+", "primary-", "secondary+", "secondary-"),
                                         [*parts[a]["terminals"].values(), *parts[b]["terminals"].values()],
                                         strict=True))
    return graph


def translate(name, raw):
    """Parse just the passive and MOS rows of explicitly named Spectre subcircuits."""
    text = raw.decode().replace("\\\n", " ").replace("\\+", "p").replace("\\-", "m").lower()
    blocks = dict(re.findall(r"(?ms)^subckt (\w+) [^\n]*\n(.*?)^ends", text))
    lines = []

    def core(cell, prefix, aliases, values, controls, mult=1):
        nodes = {"vdd": "vdd", "gnd": "vss", "0": "vss", **aliases}
        body = blocks[cell] if cell else text
        for ident, terminals, model, args in re.findall(r"(?m)^ *(\w+) \(([^)]+)\) (\w+)(.*)$", body):
            nets = [nodes.get(n, prefix + n) for n in terminals.split()]
            if model in ("nmos", "pmos"):
                size = "mir" if ident in controls else "width"
                lines.append(f"${{prefix}}{prefix}{ident} {' '.join(nets)} ${{{model}}} ${{{size}}} M={mult}")
            elif model in ("capacitor", "inductor", "resistor"):
                param = re.search(r"[clr]=(\S+)", args)[1]
                param = re.sub(r"_(lna|vco|pa|mixer|amp)$", "", param)
                value = values.get(param, param)
                if not re.fullmatch(r"\d+(?:\.\d+)?[kfpnu]?", value):
                    raise ValueError(f"unknown component value {value}")
                ref = ident[0].upper() + prefix + ident[1:]
                if model == "inductor":
                    # The driven PA and the free-running transmitter use different damping.
                    loss = 1 if prefix != "p" else (50 if name == "Transmitter" else 12)
                    lines.append(f"R{ref} {nets[0]} w{ref} {loss}")
                    nets[0] = "w" + ref
                if prefix == "l" and param == "r1":
                    value = "'10k/vb'"
                lines.append(f"{ref} {' '.join(nets)} {value}")
            elif model == "isource":
                current = "200u" if prefix == "v" else "20u"
                lines.append(f"G{prefix}{ident} {' '.join(nets)} cur='vb*{current}'")
            elif model != "vsource":
                raise ValueError(f"unexpected component {ident} {model}")
        for ident, a, b in re.findall(r"(?m)^ *k(\d+) mutual_inductor .*ind1=l(\d+) ind2=l(\d+)", body):
            lines.append(f"K{prefix}{ident} L{prefix}{a} L{prefix}{b} 0.88")

    ports = "ip im op om vdd vss"
    differential = dict(vinp="ip", vinm="im", voutp="op", voutm="om")
    if name in ("CSVA", "CVA", "TSVA"):
        aliases = dict(differential, vin="ip", vout="op")
        if name == "CSVA":
            ports = "ip op vdd vss"
        if name == "CVA":
            aliases["vbias"] = "bias"
            lines.append("Vb bias vss 'vd*0.78'")
        if name == "TSVA":
            for i, scale in enumerate(("0.78", "0.28", "1-vb", "vb", "vb"), 1):
                lines.append(f"Vb{i} avb{i} vss 'vd*({scale})'")
        core("", "a", aliases, {"rd": "10k", "c0": "1p", "c1": "200f"}, [])
    if name in ("LNA", "Receiver"):
        if name == "LNA":
            ports = "ip op vdd vss"
        core("lna", "l", dict(vin="ip", vout="op", vinp="ip", vinm="im", voutp="lp", voutm="lm"),
             dict(r1="20k", r2="10k", r3="2k", ls="1n", lg="5n", ld="10n", c1="10p", c2="10p"),
             ("n1", "n4"), 8)
    if name in ("Mixer", "Receiver"):
        ports = "ip im a b op om vdd vss"
        rx = name == "Receiver"
        core("gilbert_cell", "m", dict(rfp="rp" if rx else "ip", rfm="rm" if rx else "im",
                                        lop="a", lom="b", ifp="fp" if rx else "op", ifm="fm" if rx else "om"),
             dict(r="5k", c="100f"), ("n0", "n1", "n2", "n3"), 4)
        if rx:
            for pol in "pm":
                lines.extend([f"Rdc{pol} l{pol} vss 1g", f"Cmix{pol} l{pol} r{pol} 10p", f"Rmix{pol} r{pol} cm 10k",
                              f"Rf{pol} f{pol} x{pol} 1k", f"Cf{pol} x{pol} vss 100f"])
            lines.extend(["Vcm cm vss '0.5*vd'", "Vcas cas vss '0.8*vd'"])
            core("cascode", "c", dict(vinp="xp", vinm="xm", voutp="op", voutm="om", vbias="cas"),
                 dict(rd="5k"), ("n0", "n2"), 4)
    if name in ("VCO", "Transmitter"):
        tx = name == "Transmitter"
        ports = "sel a b op om vdd vss" if tx else "sel op om vdd vss"
        core("cross_coupled_vco_schematic" if tx else "vco", "v",
             dict(vcont="sel", outp="a", outm="b", voutp="tp" if tx else "op", voutm="tm" if tx else "om"),
             dict(c1="1p", rp="10k", l1="20n"), ("n2", "n3", "n4", "n5", "n7", "n9"), 8)
        if tx:
            # Terminate the differential PA input in 50 ohms across the two arms.
            for pol in "pm":
                lines.extend([f"Cmatch{pol} t{pol} p{pol} 10p", f"Rmatch{pol} t{pol} vss 10k", f"Rdc{pol} p{pol} vss 25"])
    if name in ("PA", "Transmitter"):
        tx = name == "Transmitter"
        lines.extend(["Vg bg vss 'vd*vb'", "Vcas cas vss 'vd*0.82'"])
        core("diff_twostage_pa_schematic" if tx else "diff_twostage_pa", "p",
             dict(differential, vinp="pp" if tx else "ip", vinm="pm" if tx else "im",
                  vbias="cas", vbias2="cas", vinbias="bg", vinbias2="bg"),
             {p: "1n" if p == "lm" else "10n" for p in ("l1p", "l1s", "l2p", "l2s", "l3p", "l3s", "lm")},
             ("n4", "n5", "n6", "n7"), 8)
        # Tune the drain tanks near 1 GHz and suppress out-of-band resonances.
        for node in (7, 8, 15, 16):
            lines.append(f"Cdrain{node} pnet{node} vss 2p")
    top = "ai_" + name.lower()
    return "\n".join(["* Adapted from AICircuit. See docs/source-audit.md.", f".subckt {top} {ports}",
                      *lines, f".ends {top}", ""])


def generate(repo, work, check=False):
    base = work / "data/sources/benchmarks"
    archive, = (path for path in read(repo / "configs/benchmark_sources.json")["files"]
                if path.startswith("aicircuit/") and path.endswith(".tar.gz"))
    files = dict(members(base / archive))
    save(repo / "docs/licenses/benchmarks/AICircuit-MIT.txt", files["LICENSE"].decode(), check)
    config = dict(seed=20261230, train=24, validation=4, test=4, pdks=["sky130", "freepdk45"], circuits={})
    for name, kind in KINDS.items():
        path = f"Simulation/Netlists/{name}/netlist"
        raw = files[path]
        top = "ai_" + name.lower()
        dut = translate(name, raw)
        graph = radio_graph(kind, top, dut, kind)
        n = transistor_count(graph)
        if n != len(re.findall(rb"\) [np]mos ", raw)):
            raise ValueError(f"missing devices in {name}")
        config["circuits"][top] = dict(source="aicircuit", member=path, sha256=sha256(raw).hexdigest(),
                                        category=kind, transistors=n, cluster=kind)
        save(repo / f"circuits/{kind}/{top}/dut.sp", dut, check)
    save(repo / RADIO, json.dumps(config, indent=2) + "\n", check)
