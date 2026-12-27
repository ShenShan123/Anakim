"""Second pass over the SKY130 interfaces that the standard step fixtures cannot drive."""

from collections import Counter, defaultdict
import csv
from hashlib import sha256
import io
import json
import re

from anakim.dataset.files import read
from anakim.dataset.quality import connectivity, wiring_signature
from anakim.design.benchmarks import graph_of, sky_circuits, sky_template
from anakim.design.blocks import winding_resistance
from anakim.design.source_audit import REGISTER, RESPONSES, parent_graphs, save

SPACE = "configs/spaces/source_interfaces.json"
REPORT = "docs/source-interfaces.csv"
RF = ("rf_basic", "lna", "power_amplifier", "transceiver", "mixer")


def interface(family, devices, ports):
    """Keep driven ports explicit. Require identifiable outputs and a matching stimulus."""
    used = Counter(n for _, pins in devices for n in pins.values())
    ports = {n: role for n, role in ports.items() if n in used}
    mos = sum(k in ("nmos", "pmos") for k, _ in devices)
    if not mos:
        raise ValueError("no_characterized_mos")
    if "vout1" not in ports and "iout1" not in ports:
        raise ValueError("no_observable_output")
    if not {"vdd", "vss"} <= ports.keys():
        raise ValueError("missing_supply")
    if any(used[n] < 2 for n in used.keys() - ports.keys() - {"diode", "0"}):
        raise ValueError("dangling_internal_net")
    rename = {}
    if "vout1" not in ports:
        rename["iout1"] = "vout1"
    if family in RF:
        if "vlo1" in ports:
            if not ({"vin1", "vrf1"} & ports.keys()):
                raise ValueError("no_identifiable_rf_input")
            kind = "mixer"
            rename.update(vrf1="vin1", vrf2="vin2", vlo1="vclk1", vlo2="vclk2")
        elif "vin1" in ports:
            kind = "rfstage"
        else:
            raise ValueError("no_identifiable_rf_input")
        if any(p in ports for p in ("vin3", "vin4", "vlo3")):
            raise ValueError("multichannel_rf")
    elif "iin1" in ports or ("ib1" in ports and "iout1" in ports and "vin1" not in ports):
        if "vin1" in ports or "vclk1" in ports or "iin3" in ports:
            raise ValueError("mixed_stimulus")
        kind = "currentport"
        if "iin1" not in ports:
            rename["ib1"] = "vin1"
        rename.update(iin1="vin1", iin2="vin2")
    elif family in ("oscillator", "vco") and "vb1" in ports and "vcont1" not in ports:
        kind = "tuning"
        rename["vb1"] = "vcont1"
    elif "vin1" in ports:
        if "vclk1" in ports or "vtrack1" in ports:
            kind = "samplebank"
            rename.update(vtrack1="vclk1", vtrack2="vclk2")
        elif mos == 1:
            kind = "voltageamp"
        else:
            kind = "gainstage"
    elif "vclk1" in ports:
        kind = "clockbank"
    elif family in ("oscillator", "vco"):
        raise ValueError("no_voltage_tuning_control")
    elif "iout1" in rename:
        raise ValueError("no_current_stimulus")
    else:
        kind = "biasref"
    if mos < 2 and kind != "voltageamp":
        raise ValueError("insufficient_width_controls")
    for name in ports:
        if name.startswith("vref") or name == "vcm2":
            rename[name] = "vb" + str(100 + sorted(ports).index(name))
        if name.startswith("iref"):
            rename[name] = "ib" + str(100 + sorted(ports).index(name))
    pins = {rename.get(n, n): role for n, role in ports.items()}
    if len(pins) != len(ports) or any(a != b and a in ports and b in used for a, b in rename.items()):
        raise ValueError("ambiguous_controls")
    if any(p.startswith("vin") for p in pins) and kind in ("biasref", "tuning", "clockbank"):
        raise ValueError("undriven_input")
    if any(p.startswith("vclk") for p in pins) and kind not in ("mixer", "clockbank", "samplebank"):
        raise ValueError("undriven_clock")
    parts = [(k, {r: rename.get(n, n) for r, n in terms.items()}) for k, terms in devices]
    return kind, parts, pins


def generate(repo, work, check=False):
    root = work / "data"
    config = {k: v for k, v in read(repo / RESPONSES).items() if k != "circuits"}
    circuits = config["circuits"] = {}
    with (repo / REGISTER).open() as stream:
        pending = {r["base"]: r for r in csv.DictReader(stream)
                   if r["source"] == "analogtobi" and r["outcome"] not in ("adapted", "previous", "shared_wiring")}
    seen = defaultdict(list)
    for name, graph in parent_graphs(work):
        seen[connectivity(graph)].append((name, graph))
    # Regeneration must also work against the pre-audit parent.
    for name, spec in read(repo / RESPONSES)["circuits"].items():
        kind = spec["category"]
        dut = (repo / "circuits" / kind / name / "dut.sp").read_text()
        graph = graph_of(kind, name, dut, kind)
        seen[connectivity(graph)].append((name, graph))
    report = io.StringIO()
    writer = csv.writer(report, lineterminator="\n")
    writer.writerow(["base", "family", "outcome", "topology", "category"])
    for row, _, devices, ports, count in sky_circuits(root / "sources/benchmarks/sky130/with_testbench"):
        base, family = row.base_circuit_id, row.topology
        if base not in pending:
            continue
        record = pending.pop(base)
        if sha256(row.netlist_json.encode()).hexdigest() != record["sha256"]:
            raise ValueError(f"changed source {base}")
        top = base.replace("analogtobi_", "port_at_")
        if not re.fullmatch("port_at_[0-9]+", top):
            raise ValueError(top)
        try:
            kind, parts, pins = interface(family, devices, ports)
            roles, dut = sky_template(top, kind, parts, pins, split_polarity=True)
        except ValueError as exc:
            writer.writerow([base, family, str(exc), "", ""])
            continue
        dut = f"* Analog Circuits SKY130, {base}. See docs/source-audit.md.\n" + dut.split("\n", 1)[1]
        dut = winding_resistance(dut)
        if kind in ("rfstage", "mixer"):
            dut = re.sub(r"^(L\d+ .* )1u$", r"\g<1>5n", dut, flags=re.M)
        graph = graph_of(kind, top, dut, kind)
        same = seen[connectivity(graph)]
        duplicate = next((t for t, g in same if wiring_signature(g) == wiring_signature(graph)), None)
        if duplicate:
            writer.writerow([base, family, "shared_wiring", duplicate, kind])
            continue
        same.append((top, graph))
        save(repo / f"circuits/{kind}/{top}/dut.sp", dut, check)
        circuits[top] = dict(source="analogtobi", member=base, sha256=record["sha256"], category=kind,
                             cluster=kind, transistors=count, ports=roles,
                             startup=kind not in ("voltageamp", "rfstage", "mixer"))
        if base == "analogtobi_0591":
            # Cross-coupled drain tanks stalled on the fifth nominal transient.
            circuits[top]["gear"] = True
        writer.writerow([base, family, "adapted", top, kind])
    if pending:
        raise ValueError("unexamined interface")
    save(repo / REPORT, report.getvalue(), check)
    save(repo / SPACE, json.dumps(config, indent=1) + "\n", check)
    print(Counter(s["category"] for s in circuits.values()))
