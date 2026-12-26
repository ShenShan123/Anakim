"""Select and adapt small Git-sourced cores and their driven medium variants."""

from collections import Counter
from concurrent.futures import ThreadPoolExecutor
from hashlib import sha256
import json
import re

from anakim.dataset.quality import connectivity
from anakim.dataset.files import read
from anakim.design.benchmarks import SKY_KINDS, canonical, graph_of, sky_circuits, sky_template
from anakim.design.git_circuits import BUF, Circuit, load_library
from anakim.design.scale import tier, transistor_count
from anakim.design.snapshots import acquire_files

SPACE = "configs/spaces/blocks.json"
REGISTER = "docs/block-sources.csv"
NATIVE = "configs/block_sources.json"
DRIVER = BUF + ".spice"
# The first full sweeps had order-dependent currents (642, 1074) or automatic
# integration method changes (758). Qualify the tighter deck at all three PVTs.
REFINED = {"blk_at_0642", "blk_at_0758", "blk_at_1074"}


def original_devices(text):
    """Parse only AnalogToBi device lines. Instance labels can repeat in the source."""
    models = {"nmos4": ("nmos", "d g s b"), "pmos4": ("pmos", "d g s b"),
              "npn": ("npn", "c b e sub"), "pnp": ("pnp", "c b e sub"),
              "resistor": ("res", "p n"), "capacitor": ("cap", "p n"),
              "inductor": ("ind", "p n"), "diode": ("other", "x0 x1")}
    result = []
    for line in text.lower().splitlines():
        if not line.strip():
            continue
        match = re.fullmatch(r"\s*\w+\s*\(([^)]+)\)\s*(\w+)\s*", line)
        if not match or match[2] not in models:
            raise ValueError(f"unrecognized device {line}")
        kind, roles = models[match[2]]
        pins = dict(zip(roles.split(), match[1].split(), strict=True))
        if match[2] == "diode":
            pins["x2"] = "diode"
        result.append((kind, pins))
    return result


def original_files(repo, work, download):
    pins = read(repo / NATIVE)
    folder = work / "data/sources/blocks" / pins["revision"]
    base = f"https://raw.githubusercontent.com/{pins['repository']}/{pins['revision']}/Dataset"

    def acquire(number):
        path = f"{number}.cir"
        pin = dict(url=f"{base}/{number}/{path}", sha256=pins["sha256"][number])
        acquire_files(folder, {path: pin}, download)
        return f"analogtobi_{int(number):04}", folder / path

    with ThreadPoolExecutor(4) as pool:
        return dict(pool.map(acquire, pins["sha256"]))


def interface(source, family, devices, ports):
    """Accept only circuits whose stimulus and load can be bound by an existing bench."""
    kind = SKY_KINDS.get(family)
    if not kind:
        raise ValueError("unmapped_interface")
    rename = {}
    if source == "analoggym":
        rename["vout"] = "vout1"
    if kind == "slicer":
        rename.update(logicq1="vout1", logicq2="vout2")
    if family == "continuous_time_filter" and "iout1" in ports and "vout1" not in ports:
        kind, rename["iout1"] = "currentstage", "vout1"
    ports = {rename.get(n, n): role for n, role in ports.items()}
    devices = [(k, {r: rename.get(n, n) for r, n in pins.items()}) for k, pins in devices]
    # AnalogToBi 801 includes C4 from VOUT1 to itself. HSPICE drops this element.
    devices = [(k, pins) for k, pins in devices if k != "cap" or pins["p"] != pins["n"]]
    if kind == "samplebank" and "vin1" not in ports:
        kind = "clockbank"
    used = Counter(n for _, pins in devices for n in pins.values())
    for prefix, kinds in (("vclk", {"clockbank", "samplebank", "slicer"}),
                          ("vref", {"passbank", "lcstage", "slicer"}),
                          ("vin", {"gainstage", "samplebank", "slicer", "currentstage", "passbank", "lcstage"})):
        if kind not in kinds and any(n.startswith(prefix) for n in ports.keys() & used.keys()):
            raise ValueError("undriven_control")
    if kind == "lcstage" and "vcont1" not in used:
        raise ValueError("missing_control")
    if kind in ("passbank", "lcstage") and "vin2" in used:
        raise ValueError("undriven_control")
    if any(used[n] < 2 for n in used.keys() - ports.keys() - {"0", "diode"}):
        raise ValueError("dangling_internal_net")
    return kind, devices, ports


def driven(kind, devices, roles):
    """Use both clock phases or two local feedback paths around a two-inverter buffer."""
    if kind == "samplebank" and {"vclk1", "vclk2"} <= roles.keys():
        pins = {"vclk1": "phase1", "vclk2": "phase2"}
    elif kind == "gainstage" and "vout2" not in roles:
        pins = {"vout1": "coreout"}
    else:
        return
    body = [(k, {r: pins.get(n, n) for r, n in terms.items()}) for k, terms in devices]
    ports, mos = Circuit.library[BUF]
    for i, (external, internal) in enumerate(pins.items()):
        start, end = (external, internal) if kind == "samplebank" else ("drive", external)
        net = dict(zip(ports, [start, "vss", "vss", "vdd", "vdd", end], strict=True))
        for nodes, model in mos:
            terms = [net.setdefault(n, f"buf{i}_{len(net)}") for n in nodes]
            body.append((model, dict(zip("dgsb", terms, strict=True))))
        if kind == "gainstage":
            middle, = (n for p, n in net.items() if p not in ports)
            for a, b in ((internal, start), (start, middle), (middle, end)):
                body.append(("res", dict(p=a, n=b)))
    return body


def winding_resistance(dut):
    """Model 1 ohm per winding in AnalogToBi 1182, which has two ideal inductor loops."""
    def series(match):
        name, a, b = match.groups()
        return f"{name} {a} wire{name} 1u\nR{name} wire{name} {b} 1"

    return re.sub(r"^(L\d+) (\w+) (\w+) 1u$", series, dut, flags=re.M)


def generate(repo, work, download=False, check=False):
    import pandas as pd

    folder = work / "data/sources/benchmarks"
    files = read(repo / "configs/benchmark_sources.json")["files"]
    acquire_files(folder, {n: p for n, p in files.items() if n.startswith("sky130/with_testbench/")}, download)
    originals = original_files(repo, work, download)
    load_library(repo, work, download, members=[DRIVER, "LICENSE"])
    # Match the earlier response geometries, including their family-wide assignments.
    parent = read(repo / "configs/spaces/sky_circuits.json")
    config = {k: parent[k] for k in ("seed", "train", "validation", "test")}
    config["circuits"] = {}
    seen = {connectivity(g): top for phase in ("phase1", "phase5")
            for top, g in read(work / "data/releases" / phase / "graphs.json").items()
            if not top.startswith("blk_")}
    selected, audit = {}, []

    def save(path, text):
        if check:
            if path.read_text() != text:
                raise ValueError(f"changed block adaptation {path}")
        else:
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(text)

    def add(top, kind, parts, ports, record):
        try:
            roles, dut = sky_template(top, kind, parts, ports)
        except ValueError as exc:
            if record["variant"] != "core":
                raise
            record.update(outcome=str(exc))
            return None
        base, variant = record["base"], record["variant"]
        dut = dut.replace("See docs/benchmarks.md for changes.", f"{base}, {variant}. See docs/blocks.md.")
        if base == "analogtobi_1182":
            dut = winding_resistance(dut)
        graph = graph_of(kind, top, dut, kind)
        count = transistor_count(graph)
        signature = connectivity(graph)
        if signature in seen:
            record.update(outcome="shared_terminal_signature", duplicate_of=seen[signature])
            return None
        seen[signature] = top
        save(repo / f"circuits/{kind}/{top}/dut.sp", dut)
        ballast = sorted({p["b"] for k, p in parts if k in ("npn", "pnp")
                          and p["b"].startswith("vb") and p["e"] in ("vdd", "vss")})
        config["circuits"][top] = dict(source=record["upstream"], member=base, sha256=record["sha256"],
                                       category=kind, cluster=kind, transistors=count, scale=tier(count),
                                       driver=DRIVER if variant != "core" else None, ports=roles,
                                       startup=True, ballast=ballast)
        if top in REFINED:
            config["circuits"][top]["refined"] = True
        record.update(outcome="adapted", topology=top, category=kind, transistors=count)
        return roles

    for row, _, devices, ports, n in sky_circuits(folder / "sky130/with_testbench"):
        # OCB uses three MOS per transconductance cell. Cover all two- and three-cell cores.
        source, base = row.source_dataset, row.base_circuit_id
        if not 0 < n < 20 or (source == "ocb" and n > 9):
            continue
        code = canonical(devices, ports)
        if code in selected:
            selected[code]["siblings"] += 1
            continue
        if base in originals:
            pins = {p: p for p in ports}
            native = original_devices(originals[base].read_text())
            if canonical(native, pins) != canonical(devices, pins):
                raise ValueError(f"altered Git connectivity for {base}")
        item = dict(base=base, upstream=source, family=row.topology, siblings=1, variant="core",
                    transistors=n, sha256=sha256(row.netlist_json.encode()).hexdigest())
        selected[code] = item
        audit.append(item)
        top = "blk_" + base.replace("ocb_sky130_", "ocb_").replace("analogtobi_", "at_")
        if not re.fullmatch(r"\w+", top):
            raise ValueError(top)
        try:
            kind, devices, ports = interface(source, row.topology, devices, ports)
        except ValueError as exc:
            item.update(outcome=str(exc))
            continue
        roles = add(top, kind, devices, ports, item)
        if not roles:
            continue
        composite = driven(kind, devices, roles)
        if composite:
            size = sum(k in ("nmos", "pmos", "npn", "pnp") for k, _ in composite)
            if 21 <= size <= 100:
                variant = "clock" if kind == "samplebank" else "output"
                entry = dict(item, variant=variant, topology="", transistors=size)
                audit.append(entry)
                add(top + "_" + variant, kind, composite, ports, entry)
    if {s["member"] for s in config["circuits"].values() if s["source"] == "analogtobi"} != originals.keys():
        raise ValueError("unverified AnalogToBi selection")
    save(repo / REGISTER, pd.DataFrame(audit).to_csv(index=False))
    save(repo / SPACE, json.dumps(config, indent=1) + "\n")
    print(Counter((s["scale"], s["category"]) for s in config["circuits"].values()))
    return config
