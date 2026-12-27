"""Regenerate the final source selections without running any upstream code."""

from hashlib import sha256
import json
import re

from anakim.dataset.files import read
from anakim.dataset.quality import distinct_wiring
from anakim.design.benchmarks import adapted, blocks, graph_of, templates
from anakim.design.scale import transistor_count

AMPLIFIERS = "configs/spaces/small_amplifiers.json"
RESPONSES = "configs/spaces/source_responses.json"
REGISTER = "docs/source-responses.csv"


def audit_spaces():
    from anakim.design import aicircuit, ampic, interfaces
    return (AMPLIFIERS, RESPONSES, ampic.SPACE, aicircuit.RADIO, interfaces.SPACE)


def parent_graphs(work):
    """Regenerate historical selections against their original roster, independent of later additions."""
    spaces = audit_spaces()
    for phase in ("phase1", "phase5"):
        root = work / "data/releases" / phase
        imported = read(root / "manifest.json").get("benchmarks", {}).get("topologies", {})
        for name, graph in read(root / "graphs.json").items():
            if imported.get(name, {}).get("space") not in spaces:
                yield name, graph


def small_amplifier(dut):
    """Separate the bias reference and mirror controls when an input device drives the output."""
    lines = dut.splitlines()
    for missing in ("mir", "drive", "sink"):
        token = "${" + missing + "}"
        if any(line.endswith(token) for line in lines):
            continue
        # Each small amplifier has a matched input pair, an output branch and a bias diode.
        # Give the diode its own width, then the second diode / internal load if needed.
        choices = []
        for i, line in enumerate(lines):
            if not line.startswith("${prefix}") or not line.endswith(("${tail}", "${mir}")):
                continue
            _, drain, gate, _, _, _, size = line.split()
            if sum(s.endswith(size) for s in lines) > 1:
                choices.append((drain != gate, gate != "ib", i))
        _, _, i = min(choices)
        lines[i] = lines[i].rsplit(" ", 1)[0] + " " + token
    if "ccpf" not in dut:
        lines.insert(-1, "Cout out vss 'ccpf*1p'")
    return "\n".join(lines) + "\n"


def amplifiers(folder):
    for source, path, raw, top, kind, dut in templates(folder):
        if source == "loadbench" and transistor_count(graph_of(kind, top, dut, top)) < 20:
            yield source, path, raw, top, kind, "compensated", small_amplifier(dut)
    gym = next((folder / "analoggym").glob("*/AnalogGym"))
    for name in ("ldo_1", "ldo_simple", "ldo_folded_cascode"):
        path = gym / f"Low Dropout Regulator/design_variables/{name}.txt"
        rows = blocks(path.read_text())[name][1]
        top = "ag_" + name
        aliases = dict(vinp="fb", vinn="vref", vreg="out", vss="vss", vdd="vdd", vb="bias", vb1="bias",
                       vb2="bias", vfb="fb", vout="out", ib="ib")
        inject = "Rtop out fb 100k\nRbot fb vss 400k"
        if name == "ldo_1":
            inject = "Gb vdd ib cur='v(bias,vss)*10u/vd'\nCout out vss 'ccpf*1p'"
        dut = adapted(top, "ldo", rows, aliases, "AnalogGym", inject)
        yield "analoggym", str(path.relative_to(gym)), path.read_bytes(), top, "ldo", "ag_basic", dut


def generate_amplifiers(repo, work, check=False):
    folder = work / "data/sources/benchmarks"
    config = dict(train=8, validation=2, test=2, circuits={})
    existing = {top: g for phase in ("phase1", "phase5")
                for top, g in read(work / "data/releases" / phase / "graphs.json").items()}
    for source, member, raw, top, kind, cluster, dut in amplifiers(folder):
        dut = dut.replace("docs/benchmarks.md", "docs/source-audit.md")
        # These three-stage signal paths contain an extra inversion after the mirror.
        # Close negative feedback on the first input of the source amplifier.
        if top.startswith("lb_threestage"):
            dut = re.sub(r"(?m)^(\$\{prefix\}\d+ \w+) (ip|im) ",
                         lambda m: m[1] + (" im " if m[2] == "ip" else " ip "), dut)
        graph = graph_of(kind, top, dut, cluster)
        existing[top] = graph
        config["circuits"][top] = dict(source=source, member=member, sha256=sha256(raw).hexdigest(),
                                       category=kind, cluster=cluster, transistors=transistor_count(graph))
        save(repo / f"circuits/{kind}/{top}/dut.sp", dut, check)
    if not distinct_wiring(existing.values()):
        raise ValueError("shared amplifier connectivity")
    save(repo / AMPLIFIERS, json.dumps(config, indent=2) + "\n", check)


def save(path, text, check):
    if check:
        if path.read_text() != text:
            raise ValueError(f"changed source adaptation {path}")
    else:
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(text)


def front_ends(folder):
    gym = next((folder / "analoggym").glob("*/AnalogGym"))
    path = gym / "Sensing Front End/topology.txt"
    text = path.read_text().lower()
    aliases = dict(gnd="vss", vdd="vdd", vout="vout1")
    ports = dict(vdd="supply_pos", vss="supply_neg", vout1="output_v")
    for index, (name, body) in enumerate(re.findall(r"(?ms)^subckt (\w+) gnd vdd vout(.*?)^ends", text), 1):
        devices = []
        for terminals, model in re.findall(r"(?m)^ +m\w* \(([^)]+)\) (\w+)", body):
            pins = [aliases.get(n, n) for n in terminals.split()]
            devices.append(({"nch_mac": "nmos", "pch_mac": "pmos"}[model], dict(zip("dgsb", pins, strict=True))))
        if len(devices) != len(re.findall(r"(?m)^ +m\w* ", body)):
            raise ValueError(name)
        yield f"gym_fe_{index:02}", name, devices, ports, sha256(path.read_bytes()).hexdigest()


def response_interface(family, parts, ports):
    """Bind previously unsupported single-ended or differential interfaces by their stimulus."""
    used = {n for _, pins in parts for n in pins.values()}
    ports = {p: role for p, role in ports.items() if p in used}
    rename = {}
    if family in ("comparator", "sample_hold"):
        rename = {"vlatch1": "vclk1", "vtrack1": "vclk2" if family == "comparator" else "vclk1",
                  "vhold1": "vclk2", "logicq1": "vout1", "logicq2": "vout2"}
    if family in ("oscillator", "vco") and "vin1" in ports and "vcont1" not in ports:
        rename["vin1"] = "vcont1"
    if family == "analog_subcircuit" and "vref1" in ports and "vout1" not in ports:
        rename["vref1"] = "vout1"
    if family in ("lna", "mixer", "power_amplifier", "transceiver", "rf_basic"):
        raise ValueError("requires_rf_fixture")
    if "iout1" in ports and "vin1" in ports and "vout1" not in ports:
        rename["iout1"] = "vout1"
    pins = {rename.get(n, n): role for n, role in ports.items()}
    if len(pins) != len(ports):
        raise ValueError("conflicting_controls")
    parts = [(k, {r: rename.get(n, n) for r, n in terms.items()}) for k, terms in parts]
    if family == "comparator":
        kind = "slicer"
    elif family in ("oscillator", "vco"):
        kind = "tuning"
    elif "vclk1" in pins:
        kind = "samplebank" if "vin1" in pins else "clockbank"
    elif "iout1" in rename:
        kind = "currentstage"
    elif "vin1" in pins:
        kind = "gainstage"
    elif family in ("analog_subcircuit", "bandgap_reference", "current_mirror_bias", "voltage_regulator",
                    "current_source", "power", "front_end"):
        kind = "biasref"
    else:
        raise ValueError("no_stimulus")
    if (any(p.startswith("vref") for p in pins) and kind != "slicer"
            or any(p.startswith("vin") for p in pins) and kind in ("biasref", "tuning")
            or any(p.startswith("vclk") for p in pins) and kind not in ("samplebank", "clockbank", "slicer")):
        raise ValueError("undriven_control")
    return kind, parts, pins


def generate_responses(repo, work, check=False):
    import pandas as pd
    from anakim.dataset.quality import connectivity, wiring_signature
    from anakim.design.benchmarks import canonical, sky_circuits, sky_template
    from anakim.design.blocks import winding_resistance
    from collections import Counter, defaultdict

    folder = work / "data/sources/benchmarks"
    parent = read(repo / "configs/spaces/sky_circuits.json")
    config = {k: parent[k] for k in ("seed", "train", "validation", "test")}
    circuits = config["circuits"] = {}
    seen = defaultdict(list)
    for top, graph in parent_graphs(work):
        seen[connectivity(graph)].append((top, graph))
    previous = {s["member"]: t for name in ("sky_circuits", "blocks")
                for t, s in read(repo / f"configs/spaces/{name}.json")["circuits"].items()
                if not s.get("driver")}
    by_code, audit = {}, []

    def consider(base, source, family, sha, devices, ports, count, rows=1):
        code = canonical(devices, ports)
        if code in by_code:
            by_code[code]["bases"] += 1
            by_code[code]["rows"] += rows
            return
        item = dict(base=base, source=source, family=family, transistors=count, bases=1, rows=rows, sha256=sha)
        by_code[code] = item
        audit.append(item)
        if base in previous:
            item.update(outcome="previous", topology=previous[base])
            return
        if source == "analoggym" and family != "front_end":
            item.update(outcome="direct_gym_source")
            return
        top = "gap_" + base.replace("ocb_sky130_", "ocb_").replace("analogtobi_", "at_")
        if not re.fullmatch(r"\w+", top):
            raise ValueError(top)
        try:
            kind, parts, pins = response_interface(family, devices, ports)
            used = Counter(n for _, terms in parts for n in terms.values())
            if any(used[n] < 2 for n in used.keys() - pins.keys() - {"diode", "0"}):
                raise ValueError("dangling_internal_net")
            roles, dut = sky_template(top, kind, parts, pins, split_polarity=True)
        except ValueError as exc:
            item.update(outcome=str(exc))
            return
        source_text = "AnalogGym" if family == "front_end" else "Analog Circuits SKY130"
        dut = f"* {source_text}, {base}. See docs/source-audit.md.\n" + dut.split("\n", 1)[1]
        if source == "analogtobi":
            dut = winding_resistance(dut)
        graph = graph_of(kind, top, dut, kind)
        same = seen[connectivity(graph)]
        for other, old in same:
            if wiring_signature(graph) == wiring_signature(old):
                item.update(outcome="shared_wiring", topology=other)
                return
        same.append((top, graph))
        save(repo / f"circuits/{kind}/{top}/dut.sp", dut, check)
        ballast = sorted({p["b"] for k, p in parts if k in ("npn", "pnp")
                          and p["b"].startswith("vb") and p["e"] in ("vdd", "vss")})
        item.update(outcome="adapted", topology=top, category=kind)
        circuits[top] = dict(source=source, member=base, sha256=sha, category=kind, cluster=kind,
                             transistors=count, ports=roles, startup=True, ballast=ballast)

    for row, counts, devices, ports, count in sky_circuits(folder / "sky130/with_testbench"):
        consider(row.base_circuit_id, row.source_dataset, row.topology, sha256(row.netlist_json.encode()).hexdigest(),
                 devices, ports, count, sum(counts.values()))
    for base, name, devices, ports, sha in front_ends(folder):
        consider(base, "analoggym", "front_end", sha, devices, ports, len(devices))
    save(repo / REGISTER, pd.DataFrame(audit).to_csv(index=False), check)
    save(repo / RESPONSES, json.dumps(config, indent=1) + "\n", check)
    print(Counter(s["category"] for s in circuits.values()))
