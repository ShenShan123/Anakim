"""Ingest source circuits without executing downloaded scripts or simulator control blocks."""

from collections import Counter
from hashlib import sha256
from pathlib import Path
import json
import re
import tarfile
import zipfile

from anakim.dataset.ota import key
from anakim.design.scale import transistor_count
from anakim.design.transient import graph_for
from anakim.pdk.catalog import digest


def canonical(devices, ports):
    """Canonical incidence graph with colored terminal vertices, including repeated connections."""
    from igraph import Graph

    labels, edges, nets = [], [], {}
    for kind, pins in devices:
        device = len(labels)
        labels.append("device:" + kind)
        for role, net in pins.items():
            if net not in nets:
                nets[net] = len(labels)
                labels.append("net:" + ports.get(net, ""))
            terminal = len(labels)
            labels.append("pin:" + role)
            edges.extend(((device, terminal), (terminal, nets[net])))
    palette = {k: i for i, k in enumerate(sorted(set(labels)))}
    g = Graph(len(labels), edges)
    g.vs["color"] = labels
    ordered = g.permute_vertices(g.canonical_permutation(color=[palette[k] for k in labels]))
    return key([ordered.vs["color"], sorted(ordered.get_edgelist())])


def members(archive):
    """Read only regular files. Strip the GitHub archive's commit directory."""
    with tarfile.open(archive) as tar:
        for f in tar:
            if f.isfile():
                name = f.name.split("/", 1)[1]
                if f.size < 2_000_000:
                    yield name, tar.extractfile(f).read()


def blocks(text):
    result = {}
    active = None
    for line in re.sub(r"\r?\n\s*\+", " ", text.lower()).splitlines():
        tokens = line.split("$")[0].strip().split()
        if not tokens or tokens[0].startswith("*"):
            continue
        if tokens[0] == ".subckt":
            active = tokens[1]
            if active in result:
                raise ValueError("repeated subcircuit " + active)
            result[active] = ([s for s in tokens[2:] if "=" not in s and s != "params:"], [])
        elif tokens[0] == ".ends":
            active = None
        elif active and not tokens[0].startswith("."):
            result[active][1].append(tokens)
    return result


def flatten(definitions, root):
    """Expand the actual DUT, without counting unused definitions or parallel fingers."""
    def expand(name, bindings, path, stack):
        if name in stack:
            raise ValueError("recursive hierarchy")
        for row in definitions[name][1]:
            call = next((i for i, token in enumerate(row) if "=" in token or token == "params:"), len(row))
            model = row[call-1]
            def net(s):
                return bindings.get(s, "0" if s == "0" else path + s)
            if row[0][0] == "x" and model in definitions:
                child = dict(zip(definitions[model][0], map(net, row[1:call-1]), strict=True))
                yield from expand(model, child, path + row[0] + ".", (*stack, name))
            else:
                yield [path + row[0], *(net(s) for s in row[1:call-1]), *row[call-1:]]
    yield from expand(root, {p: p for p in definitions[root][0]}, "", ())


def reference_circuits(archive, index):
    metadata = {task["id"]: task for task in map(json.loads, index.read_text().splitlines())}
    files = dict(members(archive))
    for name, raw in files.items():
        if not name.endswith("/solution/circuit.spi"):
            continue
        task = metadata.pop(name.split("/")[1])
        defs = blocks(raw.decode())
        called = {token for _, rows in defs.values() for r in rows for token in r[1:] if token in defs}
        roots = set(defs) - called
        roots -= {"fa_nand4", "sar4_dff_reset_x1", "sar4_dff_x1"}  # unreferenced library cells
        if len(roots) != 1:
            raise ValueError((name, roots))
        root, = roots
        parts = list(flatten(defs, root))
        count = sum(r[0].split(".")[-1].startswith(("m", "q")) or
                    any(re.match(r"sky130_fd_pr__(?:[pn]fet|[pn]np|npn)", s) for s in r) for r in parts)
        yield task, name, sha256(raw).hexdigest(), count, parts
    if metadata:
        raise ValueError("missing reference solutions")


def source_graph(record):
    """Use the actual device model, since some OCB PMOS types in the JSON say NMOS."""
    devices = []
    for part in record["devices"]:
        model = part.get("model") or ""
        kind = part["type"]
        if "pfet" in model:
            kind = "pmos"
        elif "nfet" in model:
            kind = "nmos"
        pins = {p["role"].lower(): p["net"].lower() for p in part["pins"]}
        if len(pins) != len(part["pins"]):
            pins = {p["role"].lower() + str(i): p["net"].lower() for i, p in enumerate(part["pins"])}
        devices.append((kind, pins))
    return devices


def sky_circuits(folder):
    """Collapse sweep siblings after checking the complete with_testbench snapshot."""
    import pandas as pd

    seen = {}
    for path in sorted(folder.glob("*.parquet")):
        frame = pd.read_parquet(path, engine="fastparquet")
        split = path.name.split("-")[0]
        for row in frame.itertuples():
            base = row.base_circuit_id
            if base not in seen:
                seen[base] = [row, Counter()]
            seen[base][1][split] += 1
    if sum(sum(c.values()) for _, c in seen.values()) != 130409:
        raise ValueError("incomplete SKY130 collection")
    for base, (row, counts) in sorted(seen.items()):
        graph = json.loads(row.netlist_json)
        devices = source_graph(graph)
        count = sum(k in ("nmos", "pmos", "npn", "pnp") for k, _ in devices)
        ports = {n["name"].lower(): n["role"] for n in graph["nets"] if n["external"]}
        ports.update(vdd="supply_pos", vss="supply_neg")
        yield row, counts, devices, ports, count


def adapted(top, kind, rows, aliases, source, inject=None):
    """Translate connectivity, retaining individual device terminals and sharing widths by role."""
    ports = {"opamp": "ip im out bias vdd vss", "ldo": "vref out bias vdd vss",
             "chargepump": "ip im a b out vdd vss"}[kind]
    nets = dict(aliases)
    def net(s):
        if s not in nets:
            nets[s] = f"n{len(nets)}"
        return nets[s]
    lines = [f"* Adapted from {source}, see docs/benchmarks.md for attribution and sizing changes.",
             f".subckt {top} {ports}"]
    if inject:
        lines.append(inject)
    for i, row in enumerate(rows, 1):
        name = row[0].split(".")[-1]
        ref = row[5] if len(row) > 5 else ""
        if name.startswith("x") and ("fet_" in ref or "od33ll_ckt" in ref):
            p = "pfet" in ref or ref.startswith("pod")
            d, g, s, b = map(net, row[1:5])
            factor = ""
            if kind == "chargepump":
                width = "inp" if g in ("ip", "im", "a", "b") else "mir" if p else "tail"
            elif g in ("ip", "im", "vref", "fb"):
                width = "inp"
            elif d == "out":
                width = "drive" if p or kind == "ldo" else "sink"
                if kind == "ldo":
                    factor = " M=8"
            elif g == "ib":
                width = "tail"
            else:
                width = "mir" if p else "tail"
            model = "pmos" if p else "nmos"
            lines.append(f"${{prefix}}{i} {d} {g} {s} {b} ${{{model}}} ${{{width}}}{factor}")
        elif name.startswith(("c", "xc")):
            lines.append(f"C{i} {net(row[1])} {net(row[2])} 'ccpf*1p'")
        elif name.startswith("xr"):
            lines.append(f"R{i} {net(row[1])} {net(row[2])} 10k")
        elif name.startswith("r"):
            if kind == "ldo":
                lines.append("Rtop out fb 100k" if "vout" in row[1:3] else "Rbot fb vss 400k")
            else:
                lines.append(f"R{i} {net(row[1])} {net(row[2])} 10k")
        elif name.startswith("i"):
            lines.append(f"G{i} {net(row[1])} {net(row[2])} cur='v(bias,vss)*10u/vd'")
        elif kind == "chargepump" and name in ("vlower", "vupper"):
            lines.append(f"V{i} {net(row[1])} {net(row[2])} 0")
        else:
            raise ValueError((top, row))
    lines.append(f".ends {top}")
    return "\n".join(lines) + "\n"


def templates(folder):
    """Read port polarity from the upstream feedback connection, never from measured gain."""
    with zipfile.ZipFile(folder / "loadbench/AllCombinedTestbenches.zip") as z:
        for name in sorted(z.namelist()):
            if not name.endswith(".cir"):
                continue
            raw = z.read(name)
            text = raw.decode().lower()
            call = re.search(r"(?m)^\s*xopamp net_ibias (inp inn|inn inp) out 0 vdd! (\w+)", text)
            pins = ("ip", "im") if call[1] == "inp inn" else ("im", "ip")
            aliases = dict(ibias="ib", in1=pins[0], in2=pins[1], out="out", sourcenmos="vss", sourcepmos="vdd")
            bias = "vdd ib" if re.search(r"(?m)^\s*ibias vdd! net_ibias ", text) else "ib vss"
            rows = blocks(text)[call[2]][1]
            top = "lb_" + Path(name).stem.lower().replace("simple", "").replace("opamp", "a")
            yield "loadbench", name, raw, top, "opamp", adapted(
                top, "opamp", rows, aliases, "LOADBench", f"Gb {bias} cur='v(bias,vss)*10u/vd'")
    gym = next(p for p in (folder / "analoggym").iterdir() if p.is_dir()) / "AnalogGym"
    for path in sorted((gym / "Amplifier/spice_netlist").iterdir()):
        if not path.stat().st_size:
            continue
        (_, rows), = blocks(path.read_text()).values()
        top = "ag_" + path.name.lower().removesuffix("_pin_3")
        aliases = dict(gnda="vss", vdda="vdd", vinp="ip", vinn="im", vout="out")
        yield "analoggym", str(path.relative_to(gym)), path.read_bytes(), top, "opamp", adapted(
            top, "opamp", rows, aliases, "AnalogGym")
    # SPICE is empty for Qu_LEC. Its Spectre view still defines the full amplifier.
    path = gym / "Amplifier/spectre_netlist/Qu_LEC_Pin_3"
    text = path.read_text().lower().split("\nsubckt qu_lecnohelp_pin_3 ")[1].split("\nends ")[0]
    rows = []
    for name, pins, model in re.findall(r"(?m)^ +([a-z0-9_]+) \(([^)]+)\) (\w+)", text):
        if name.startswith("m"):
            name, model = "x" + name, {"pch_ulvt_mac": "pfet_01v8", "nch_ulvt_mac": "nfet_01v8"}[model]
        rows.append([name, *pins.split(), model])
    yield "analoggym", str(path.relative_to(gym)), path.read_bytes(), "ag_qu_lec", "opamp", adapted(
        "ag_qu_lec", "opamp", rows, aliases, "AnalogGym")
    path = gym / "Low Dropout Regulator/spice_netlist/LDO_netlist.txt"
    aliases = dict(gnda="vss", vdda="vdd", vinp="fb", vinn="vref", vout="out", vfb="fb", ib="ib")
    yield "analoggym", str(path.relative_to(gym)), path.read_bytes(), "ag_basic", "ldo", adapted(
        "ag_basic", "ldo", blocks(path.read_text())["basic_ldo"][1], aliases, "AnalogGym",
        "Gb ib vss cur='v(bias,vss)*10u/vd'")
    path = gym / "Low Dropout Regulator/design_variables/ldo_2.txt"
    aliases = dict(gnd="vss", vdd="vdd", vinp="fb", vref="vref", vout="out", vfb="fb", ib="ib")
    yield "analoggym", str(path.relative_to(gym)), path.read_bytes(), "ag_active", "ldo", adapted(
        "ag_active", "ldo", blocks(path.read_text())["ldo_2"][1], aliases, "AnalogGym",
        "Gb vdd ib cur='v(bias,vss)*10u/vd'")
    path = gym / "Charge Pump/circuit/netlist"
    rows = flatten(blocks(path.read_text()), "pll_chargepump")
    aliases = dict(cp_out="out", dn="im", dnb="b", up="ip", upb="a", pd="vss", pdb="vdd", _net0="vdd",
                   vss33="vss", i5u="ib5", i10u="ib10")
    yield "analoggym", str(path.relative_to(gym)), path.read_bytes(), "ag_quench", "chargepump", adapted(
        "ag_quench", "chargepump", rows, aliases, "AnalogGym",
        "Gb5 vdd ib5 cur='5u*v(vdd,vss)/vd'\nGb10 vdd ib10 cur='10u*v(vdd,vss)/vd'")


def graph_of(kind, top, dut, cluster):
    graph = graph_for(kind, {"topology": top, "behavioral": ["Scaled bias currents"]}, dut)
    for part in graph["instances"].values():
        if "cur=" in part.get("definition", ""):
            part["control_nets"] = re.search(r"v\(([^)]+)\)", part["definition"])[1].split(",")
        if part.get("definition", "").startswith("Ecm "):
            part["control_nets"] = part["definition"].split()[3:5]
    graph["cluster"] = cluster
    if kind not in ("opamp", "ldo", "chargepump"):
        roles = dict(vin="vin", vout="out", vb="bias", vclk="track", vcont="sel",
                     ib="bias", iout="out", vref="vref", vcm="bias", vss="vss", vdd="vdd")
        graph["port_roles"] = {name: roles[name.rstrip("0123456789")] for name in graph["ports"]}
        if kind == "passbank" and "vdd" not in graph["ports"]:
            graph["port_roles"]["vin1"] = "vdd"
        if "vin2" in graph["ports"]:
            graph["port_roles"]["vin2"] = "im"
        if top.startswith(("blk_", "gap_", "port_at_")):
            # Classify the actual drive in the shared bench, including additional DC controls.
            for pin in graph["ports"]:
                if pin == "vin1" and kind in ("lcstage", "passbank"):
                    graph["port_roles"][pin] = "vdd"
                elif pin.startswith("vin") and pin not in ("vin1", "vin2"):
                    graph["port_roles"][pin] = "bias"
                elif pin.startswith("vcont") and not (pin == "vcont1" and kind in ("tuning", "lcstage")):
                    graph["port_roles"][pin] = "bias"
            if kind == "mixer":
                graph["port_roles"].update({p: role for p, role in (("vclk1", "a"), ("vclk2", "b"))
                                            if p in graph["ports"]})
            if not any("control_nets" in p for p in graph["instances"].values()):
                graph["behavioral"] = []
    return graph


def generate(repo, folder):
    """Generate portable DUTs and the source register for simulation."""
    config = dict(seed=20261227, train=24, validation=4, test=4, minimum=20, circuits={})
    seen = {}
    for src, path, raw, top, kind, dut in templates(folder):
        cluster = "compensated" if kind == "opamp" else top
        graph = graph_of(kind, top, dut, cluster)
        count = transistor_count(graph)
        if count < config["minimum"]:
            continue
        code = canonical([(v.get("model", i[0]), v["terminals"]) for i, v in graph["instances"].items()],
                         {p: p for p in graph["ports"]})
        if code in seen:
            raise ValueError(f"duplicate adaptation {top} and {seen[code]}")
        seen[code] = top
        spec = dict(source=src, member=path, sha256=sha256(raw).hexdigest(), category=kind,
                    cluster=cluster, transistors=count, connectivity=code)
        config["circuits"][top] = spec
        output = repo / "circuits" / kind / top / "dut.sp"
        output.parent.mkdir(parents=True, exist_ok=True)
        output.write_text(dut)
    (repo / "configs/spaces/benchmarks.json").write_text(json.dumps(config, indent=2) + "\n")


SKY_KINDS = {"switched_capacitor_sampler": "samplebank", "ldo": "passbank",
             "bandgap_reference": "biasref", "power_converter": "lcstage",
             "operational_amplifier": "gainstage", "output_stage": "gainstage",
             "high_perf_opamp": "gainstage", "cmos_opamp": "gainstage",
             "fully_differential_opamp": "gainstage", "continuous_time_filter": "gainstage",
             "sample_hold": "samplebank", "switched_capacitor": "samplebank",
             "comparator": "slicer", "vco": "tuning", "oscillator": "tuning",
             "current_mirror_bias": "biasref", "cmos_amplifier": "gainstage",
             "converter": "samplebank", "misc": "gainstage"}


def sky_template(top, kind, devices, ports, *, split_polarity=False):
    """External controls retain separate pins. Do not execute the original ngspice decks."""
    used = {n for _, pins in devices for n in pins.values()}
    if kind == "passbank" and "vdd" not in used and "vin1" in used:
        ports["vin1"] = "supply_pos"
    if not {"vss", "vout1"} <= used or not any(ports[n] == "supply_pos" for n in used & ports.keys()):
        raise ValueError("missing_supply_or_output")
    if kind in ("gainstage", "samplebank", "lcstage", "slicer") and "vin1" not in used:
        raise ValueError("missing_signal_input")
    if kind == "tuning" and "vcont1" not in used:
        raise ValueError("missing_tuning_port")
    if kind in ("samplebank", "clockbank") and "vclk1" not in used:
        raise ValueError("missing_clock")
    if kind == "passbank" and "vref1" not in used:
        raise ValueError("missing_reference")
    if any(not re.fullmatch(r"[a-z0-9_]+", s) for s in used):
        raise ValueError("unknown_net")
    roles = {n: r for n,r in sorted(ports.items()) if n in used}
    if any(not re.fullmatch(r"vdd|vss|vin\d+|vcm1|iout\d+|vout\d+|vclk\d+|vref\d+|vb\d+|ib\d+|vcont\d+", n) for n in roles):
        raise ValueError("unknown_port")
    if any(k not in ("nmos", "pmos", "res", "cap", "ind", "isrc", "npn", "pnp")
           and not (k=="other" and p.get("x2")=="diode") for k,p in devices):
        raise ValueError("unknown_device")
    mos = [i for i, (k, _) in enumerate(devices, 1) if k in ("nmos", "pmos")]
    single = not {"nmos", "pmos"} <= {k for k, _ in devices}
    if single and not (split_polarity and len(mos) >= (1 if kind == "voltageamp" else 2)):
        raise ValueError("missing_cmos_pair")
    if any(k in ("npn","pnp") and p.get("sub") not in ("0", "vss", "vdd", p["e"]) for k,p in devices):
        raise ValueError("independent_substrate")
    nodes = {n:n for n in roles}
    for n in sorted(used - roles.keys()):
        nodes[n] = f"n{len(nodes)}"
    body = [f"* Adapted from Analog Circuits SKY130. See docs/benchmarks.md for changes.",
            f".subckt {top} " + " ".join(roles)]
    for i,(k,pins) in enumerate(devices,1):
        p = {r:nodes[n] for r,n in pins.items()}
        if k in ("nmos", "pmos"):
            width = "width" if k=="nmos" else "mir"
            if single:
                width = "width" if i == mos[0] else "mir"
            body.append(f"${{prefix}}{i} {p['d']} {p['g']} {p['s']} {p['b']} ${{{k}}} ${{{width}}}")
        elif k in ("npn","pnp"):
            body.append(f"Q{i} {p['c']} {p['b']} {p['e']} external_{k}")
        elif k == "other":
            body.append(f"D{i} {p['x0']} {p['x1']} external_d")
            model = ".model external_d D is=1e-14 n=1 rs=1"
            if model not in body:
                body.append(model)
        elif k == "isrc":
            body.append(f"G{i} {p['p']} {p['n']} cur='v(vdd,vss)*vb*10u/vd'")
        else:
            letter, value = {"res":("R","10k"),"cap":("C","1p"),"ind":("L","1u")}[k]
            body.append(f"{letter}{i} {p['p']} {p['n']} {value}")
    for m in sorted({k for k,_ in devices} & {"npn","pnp"}):
        body.append(f".model external_{m} {m} is=1e-15 bf=100 eg=1.11 xti=3")
    body.append(f".ends {top}")
    return roles, "\n".join(body)+"\n"


def generate_sky(repo, folder):
    """Keep a record for every grouped SKY130 source, even if its bench cannot be ported."""
    import pandas as pd
    config = dict(seed=20261228, train=8, validation=2, test=2, minimum=20, circuits={})
    seen, audit = {}, []
    startups = set(json.loads((repo / "configs/spaces/startup.json").read_text()))
    for row, counts, devices, ports, n in sky_circuits(folder / "sky130/with_testbench"):
        base = row.base_circuit_id
        item = dict(base=base, upstream=row.source_dataset, category=row.topology, transistors=n,
                    rows=sum(counts.values()), failed=counts["failed"], source_id=row.circuit_id,
                    sha256=sha256(row.netlist_json.encode()).hexdigest(), outcome="small")
        audit.append(item)
        if n < config["minimum"]:
            continue
        code = item["connectivity"] = canonical(devices, ports)
        if code in seen:
            item.update(outcome="duplicate", duplicate_of=seen[code])
            continue
        seen[code] = base
        kind = SKY_KINDS.get(row.topology)
        if row.source_dataset == "analoggym":
            if kind != "biasref":
                item["outcome"] = "direct_gym_source"
                continue
            ports["vout1"] = ports.pop("vout")
            devices = [(k, {r: ("vout1" if n == "vout" else n) for r,n in p.items()}) for k,p in devices]
        # Bind only connections with an identified electrical role. Some current outputs
        # and latch outputs were tied to ideal sources in the generic upstream bench.
        aliases = {}
        if kind == "slicer":
            aliases = {"logicq1": "vout1", "logicq2": "vout2"}
        elif kind == "tuning" and "vin1" in ports and "vcont1" not in ports:
            aliases = {"vin1": "vcont1"}
        elif row.topology == "continuous_time_filter" and "iout1" in ports and "vin1" in ports:
            kind, aliases = "currentstage", {"iout1": "vout1"}
        elif base == "analogtobi_0981":
            kind = "biasref"  # rail response, no input signal port
        elif base == "analogtobi_0796":
            kind = "gainstage"  # data step, no clock port
        if aliases:
            devices = [(k, {r: aliases.get(n, n) for r,n in p.items()}) for k,p in devices]
            ports = {aliases.get(n,n):role for n,role in ports.items()}
        if not kind:
            item["outcome"] = "unmapped_interface"
            continue
        if kind == "samplebank" and "vin1" not in ports:
            kind = "clockbank"
        top = "sky_" + base.replace("ocb_sky130_","ocb_").replace("analogtobi_","at_")
        if not re.fullmatch(r"\w+", top):
            raise ValueError(top)
        try:
            roles, dut = sky_template(top, kind, devices, ports)
        except ValueError as exc:
            item.update(outcome=str(exc))
            continue
        path = repo / "circuits" / kind / top / "dut.sp"
        path.parent.mkdir(exist_ok=True, parents=True)
        path.write_text(dut)
        # A voltage source directly across a B-E junction drives effectively unlimited current.
        ballast = sorted({p["b"] for k,p in devices if k in ("npn", "pnp")
                          and p["b"].startswith("vb") and p["e"] in ("vdd", "vss")})
        item.update(outcome="adapted", topology=top, startup=top in startups)
        config["circuits"][top] = dict(source="sky130", member=base, category=kind, cluster=kind,
                                       transistors=n, sha256=item["sha256"], connectivity=code, ports=roles,
                                       startup=top in startups, ballast=ballast)
    audit = pd.DataFrame(audit)
    print(audit.outcome.value_counts())
    print(Counter(s["category"] for s in config["circuits"].values()))
    audit.to_csv(folder / "sky130/inventory.csv", index=False)
    audit[audit.transistors >= 20].to_csv(repo / "docs/sky130-circuits.csv", index=False)
    (repo / "configs/spaces/sky_circuits.json").write_text(json.dumps(config,indent=1)+"\n")


def register(repo, folder, *, evaluation=True):
    """Account for small DUTs, repeated views and the evaluation-only collection."""
    import pandas as pd

    inventory = []
    def record(source, member, category, n, sha, topology="", outcome=None):
        inventory.append(dict(source=source, member=member, category=category, transistors=n, sha256=sha,
                              outcome=outcome or ("small" if n < 20 else "adapted"), topology=topology))
    for src, member, raw, top, kind, dut in templates(folder):
        n = transistor_count(graph_of(kind, top, dut, top))
        record(src, member, kind, n, sha256(raw).hexdigest(), top if n >= 20 else "")
    gym = next((folder / "analoggym").glob("*/AnalogGym"))
    for path in sorted((gym / "Low Dropout Regulator/design_variables").glob("ldo_*.txt")):
        if path.name == "ldo_2.txt":
            continue
        (_, rows), = blocks(path.read_text()).values()
        n = sum("fet_" in " ".join(r) for r in rows)
        record("analoggym", str(path.relative_to(gym)), "ldo", n, digest(path))
    path = gym / "Sensing Front End/topology.txt"
    for name, body in re.findall(r"(?ms)^subckt (\w+)(.*?)^ends", path.read_text()):
        n = len(re.findall(r"(?m)^ *M\w* ", body))
        record("analoggym", str(path.relative_to(gym)) + "#" + name, "sensor", n, digest(path))
    path = gym / "Phase-Locked Loop/circuit/mylib.zip"
    record("analoggym", str(path.relative_to(gym)), "pll", None, digest(path), outcome="cadence_library")
    for name, raw in members(next((folder / "aicircuit").glob("*.tar.gz"))):
        if name.startswith("Simulation/Netlists/") and name.endswith("/netlist"):
            n = len(re.findall(rb"\) [np]mos ", raw))
            if not 0 < n < 20:
                raise ValueError("recheck AICircuit Spectre device counts")
            record("aicircuit", name, name.split("/")[2], n, sha256(raw).hexdigest())
    references = []
    for task, name, sha, n, _ in reference_circuits(next((folder / "adb").glob("*.tar.gz")), folder / "adb/tasks.jsonl"):
        record("adb", name, task["category"], n, sha, outcome="evaluation_only" if n >= 20 else "small")
        if n >= 20:
            for entry in task["reference_metrics"]:
                references.append(dict(task=task["id"], authors=json.dumps(task["authors"]), member=name,
                                       sha256=sha, source="reference", **entry))
    # The benchmark's task text, solutions and reference labels stay outside training.
    if evaluation:
        pd.DataFrame(references).to_csv(folder / "adb/evaluation.csv", index=False)
    ledger = pd.DataFrame(inventory).sort_values(["source", "member"])
    ledger["transistors"] = ledger.transistors.astype("Int64")
    ledger.to_csv(repo / "docs/benchmark-circuits.csv", index=False)
    print(ledger.groupby(["source", "outcome"]).size())


def check_novelty(repo, releases):
    """Check the actual portable graphs after device substitution across both phases."""
    seen = {}
    candidates = {}
    for name in ("benchmarks", "sky_circuits"):
        config = json.loads((repo / f"configs/spaces/{name}.json").read_text())
        for top, spec in config["circuits"].items():
            kind = spec["category"]
            dut = (repo / "circuits" / kind / top / "dut.sp").read_text()
            candidates[top] = graph_of(kind, top, dut, spec["cluster"])
    for phase in ("phase1", "phase5"):
        for top, graph in json.loads((releases / phase / "graphs.json").read_text()).items():
            if top in candidates and candidates[top] != graph:
                raise ValueError("changed published topology " + top)
            candidates[top] = graph
    for top, graph in candidates.items():
        parts = [(v.get("model", ident.split(".")[-1][0]),
                  {**v["terminals"], **{f"c{i}": n for i, n in enumerate(v.get("control_nets", []))}})
                 for ident, v in graph["instances"].items()]
        code = canonical(parts, {p: p for p in graph["ports"]})
        if code in seen:
            raise ValueError(f"duplicate portable circuit {top} and {seen[code]}")
        seen[code] = top
    print(f"{len(seen)} distinct portable circuits")


def source_measurements(folder):
    """Preserve native results and failure masks for traceability outside the HSPICE tables."""
    import pandas as pd

    base = folder / "sky130"
    index = pd.read_csv(base / "inventory.csv")
    index = index[index.transistors >= 20].set_index("base")
    parts = []
    fields = ["circuit_id", "base_circuit_id", "pdk", "sim_params", "converged", "error", "metrics"]
    for path in sorted((base / "with_testbench").glob("*.parquet")):
        all_rows = pd.read_parquet(path, engine="fastparquet", columns=fields)
        rows = all_rows[all_rows.base_circuit_id.isin(index.index)].copy()
        rows["source_split"] = path.name.split("-")[0]
        rows["selection"] = rows.base_circuit_id.map(index.outcome)
        rows["topology"] = rows.base_circuit_id.map(index.topology)
        # Preserve upstream names and units. A failed simulator invocation is never a zero.
        values = pd.DataFrame.from_records(rows.pop("metrics").map(json.loads).tolist(), index=rows.index)
        parts.append(rows.join(values.where(rows.converged)))
    archive = pd.concat(parts, ignore_index=True)
    counts = archive.groupby("base_circuit_id").size()
    if (not counts.reindex(index.index).eq(index.rows).all() or archive.circuit_id.duplicated().any()
            or not archive.converged.eq(archive.source_split.ne("failed")).all()):
        raise ValueError("inconsistent upstream measurements")
    archive.to_csv(base / "source_measurements.csv.gz", index=False, compression=dict(method="gzip", mtime=0))
    print(f"{len(archive)} source observations including {(~archive.converged).sum()} failures")
