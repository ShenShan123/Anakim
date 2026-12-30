"""Freeze and replay HSPICE measurements for adapted benchmark circuits."""

from concurrent.futures import ProcessPoolExecutor, ThreadPoolExecutor
from functools import partial
from itertools import product
from pathlib import Path
import random
import re
from tempfile import TemporaryDirectory

import pandas as pd

from anakim.dataset.ota import key
from anakim.dataset.release import read
from anakim.design import ampic, interfaces
from anakim.design.benchmarks import graph_of
from anakim.design.aicircuit import RADIO, radio_graph
from anakim.design.source_audit import AMPLIFIERS, RESPONSES, REGISTER as RESPONSE_REGISTER
from anakim.design.blocks import NATIVE, REGISTER, SPACE as BLOCK_SPACE
from anakim.design.git_circuits import SPACE as GIT_SPACE, PINS, graph_for_git
from anakim.design.modules import SPACE as MODULE_SPACE, CANDIDATE_SPACE, system_graph
from anakim.performance import radio
from anakim.performance.arrays import SPAN
from anakim.performance.benchmarks import RESPONSE
from anakim.simulation import analog_extension, balance55, functional, icsprout55, quality, references, reliability
from anakim.simulation.git_circuits import BASES, primary, draw, bind_response
from anakim.design.transient import render_dut
from anakim.pdk.catalog import digest, inventory, model_lines
from anakim.simulation.performance import (FULL_TESTS, TESTS, NOMINAL, bench, break_loop, category, collect, finer, header)
from anakim.simulation.qualification import write_json
from anakim.simulation.scale import snapshot

SPACE = "configs/spaces/benchmarks.json"
SKY_SPACE = "configs/spaces/sky_circuits.json"
PAIRED = "configs/spaces/paired_targets.json"
STRICT_SWITCHES = balance55.SWITCHES
# Some campaigns pin their parent spaces too. Select the most specific match first.
SPACES = (PAIRED, interfaces.SPACE, ampic.SPACE, RADIO, AMPLIFIERS, RESPONSES, BLOCK_SPACE,
          CANDIDATE_SPACE, MODULE_SPACE, GIT_SPACE, SKY_SPACE, SPACE)
BASE = {"opamp": "miller_2stage", "ldo": "pmos_feedback", "chargepump": "shared"}


def tests(kind):
    if kind in radio.AMPLIFIERS:
        return [primary(kind), kind + "_rfac"]
    if kind in SPAN:
        return [primary(kind)]
    base = [] if kind == "ota" else [primary(kind)]
    return [*base, *(t for t in (*TESTS, *FULL_TESTS) if category(t) == kind)]


def inputs(repo, kind):
    functional = repo / "circuits" / kind / BASE.get(kind, BASES.get(kind, "shared")) / "tb_tran.sp"
    return {t: functional if t.endswith("_functional") else bench(repo, t) for t in tests(kind)}


def candidates(repo, config, graph, pdk, model):
    """All related amplifiers draw the same settings. Every geometry has a single split."""
    kind = graph["class"]
    space = read(repo / f"configs/spaces/ota_5t/{pdk}.json")
    grid = read(repo / "configs/spaces/transient.json")
    sizes = space["pilot_sizes"]
    if space["size_unit"] != model["size_unit"] or len(set(sizes)) != 8 or min(sizes) <= 0:
        raise ValueError("invalid characterized size grid")
    params = ["width", "mir", "vb"] if kind not in BASE else ["inp", "mir", "tail"] if kind == "chargepump" else grid["classes"][kind]["parameters"]
    dims = [s for s in params if s not in ("vb", "ccpf")]
    if {p["size"] for p in graph["instances"].values() if "size" in p} != set(dims):
        raise ValueError(f"unbound parameter in {graph['topology_id']}")
    split = [s for s in ("train", "validation", "test") for _ in range(config[s])]
    seed = config["seed"]
    sid = key([seed, graph["cluster"], pdk, space, grid, split])
    rng = random.Random(sid)
    choices = rng.sample(list(product(sizes, repeat=len(dims))), len(split))
    result = []
    for s, widths in zip(split, choices):
        v = dict(zip(dims, widths))
        if kind not in BASE:
            v["vb"] = round(rng.uniform(*grid["bias_vdd"][pdk]), 6)
        elif kind != "chargepump":
            v.update(vb=round(rng.uniform(*grid["bias_vdd"][pdk]), 6),
                     ccpf=rng.choice(grid["classes"][kind]["grid"]["ccpf"]))
        group = key([graph["cluster"], pdk, widths])
        result.append(dict(v, group_id=key([graph["topology_id"], group]), family_group_id=group,
                           design_id=key([graph["topology_id"], model["revision"], v]),
                           split=s, space_id=sid, seed=seed))
    return params, pd.DataFrame(result)


def radio_subset(repo, config, graph, kit, model, params):
    """Reuse the same AICircuit family partitions across differently sourced signal paths."""
    parent = draw(repo, read(repo / RADIO), graph, kit, model, params)
    return pd.concat([parent[parent.split.eq(s)].head(config[s]) for s in ("train", "validation", "test")],
                     ignore_index=True)


def radio_connections(top, spec):
    kind = spec["category"]
    aliases = dict(vdd="vdd", vss="0", vin1="ip", vin2="im", vclk1="a", vclk2="b",
                   vout1="sensed" if kind == "rfstage" else "op", vout2="om")
    lines = []
    if kind == "voltageamp":
        aliases["vin1"] = "drive"
        lines.append("Edrive drive cm vin 0 1")
    if "vout2" not in spec["ports"]:
        lines.append("Vzero om 0 0")
    for pin in spec["ports"]:
        if pin in aliases:
            continue
        if pin.startswith("ib"):
            lines.extend([f"I{pin} vdd {pin} 'vb*10u'", f"R{pin} {pin} 0 100k"])
        elif pin.startswith(("vb", "vcont")):
            lines.append(f"E{pin} {pin} 0 vdd 0 'vb'")
        else:
            raise ValueError(f"unbound RF pin {pin}")
        aliases[pin] = pin
    pins = " ".join(aliases[p] for p in spec["ports"])
    return "\n".join([*lines, f"Xdut {pins} {top}"])


def connections(top, spec):
    kind = spec["category"]
    lines, pins = [], []
    for pin, role in spec["ports"].items():
        if role == "supply_pos":
            net = "vdd"
        elif pin == "vss":
            net = "0"
        elif pin.startswith("vout"):
            net = "out" if pin == "vout1" else pin
        elif kind == "currentport" and pin in ("vin1", "vin2"):
            net = "vin" if pin == "vin1" else "opposite"
            if pin == "vin2":
                lines.extend(["Ibar 0 opposite PWL(0 5u 100n 5u 101n 1u)", "Rbar opposite mid 100k"])
        elif pin.startswith("vin"):
            net = "vin" if kind in ("samplebank", "gainstage", "slicer", "currentstage") else "vdd"
            if pin == "vin2":
                net = "opposite"
                lines.append("Eopp opposite 0 vol='vd-v(vin)'")
            elif int(pin[3:]) > 2:
                net = pin
                lines.append(f"V{pin} {pin} 0 'vd/2'")
        elif pin.startswith("iout"):
            net = pin
            lines.append(f"R{pin} {pin} 0 10k")
        elif pin == "vcm1":
            net = "cm"
            lines.append("Vcm cm 0 'vd/2'")
        elif pin.startswith("vref"):
            net = "ref"
        elif pin.startswith("vclk"):
            net = "clk" if int(pin[4:]) % 2 else "bar"
        elif pin == "vcont1" and kind in ("tuning", "lcstage"):
            net = "ctrl"
        elif pin.startswith("ib"):
            net = pin
            lines.extend([f"I{pin} vdd {pin} 'vb*10u'", f"R{pin} {pin} 0 100k"])
        elif pin.startswith(("vb", "vcont")):
            net = pin
            source = pin
            if pin in spec.get("ballast", []):
                source = "src_" + pin
                lines.append(f"R{pin} {source} {pin} 10k")
            lines.append(f"E{pin} {source} 0 vdd 0 'vb'")
        else:
            raise ValueError(f"unbound pin {pin}")
        pins.append(net)
    return "\n".join([*lines, "Xdut " + " ".join([*pins, top])])


def paired_targets(repo):
    """Keep the parent fixtures, seeds, geometry draws and split budgets on the two new kits."""
    from anakim.dataset.endpoints import TEST_PDKS

    config = read(repo / PAIRED)
    if (tuple(config["pdks"]) != TEST_PDKS or
            config["loaded_fixtures"] != {p: ["ai_pa", "ai_transmitter"] for p in TEST_PDKS}):
        raise ValueError("unexpected paired processes or loads")
    parents, circuits = {}, {}
    for source, names in config["sources"].items():
        if source not in (RADIO, interfaces.SPACE, RESPONSES, BLOCK_SPACE):
            raise ValueError("unsupported parent fixture")
        parent = read(repo / source)
        for name in names:
            spec = parent["circuits"][name]
            if name in circuits or spec["category"] not in (*RESPONSE, *radio.METRICS):
                raise ValueError(f"invalid paired fixture {name}")
            parents[name] = (source, parent)
            circuits[name] = spec
    if sorted(c["category"] for c in circuits.values()) != sorted((*RESPONSE, *radio.METRICS)):
        raise ValueError("expected one paired fixture per missing category")
    return config | {"circuits": circuits}, parents


def loaded_fixture(text, test):
    """Use the same 10 fF per-node load in both AC and transient analyses."""
    if test.endswith("_rfac"):
        updated, count = re.subn(r"\.option kcltest=1", ".option cshunt=10f kcltest=1", text)
    else:
        updated, count = re.subn(r"\.option method=gear runlvl=\d delmax=\d+p",
                                 ".option cshunt=10f method=gear runlvl=6 delmax=1p", text)
    if count != 1:
        raise ValueError(f"unknown fixture options in {test}")
    return updated


def bind_bench(file, test, params, top, spec, source, dut, graph, model, *, loaded=False, git=False, dc_controls=False):
    """Use identical DUT rendering and port connections for each process."""
    kind = spec["category"]
    text = file.read_text().replace("$top", top)
    if loaded:
        text = loaded_fixture(text, test)
    if dc_controls:
        # Avoid repeated pseudo-transient fallbacks at high-gain operating points.
        text = re.sub(r"^\.option kcltest=1 .*",
                      ".option kcltest=1 itl1=300 absvdc=1e-10 relvdc=1e-9 "
                      "dv=0.025 converge=1 absi=1e-14 reli=1e-7", text, flags=re.M)
    if source == interfaces.SPACE and kind in radio.METRICS:
        if spec.get("gear"):
            if test.endswith("_functional"):
                text = text.replace("runlvl=5 delmax=4p", "method=gear runlvl=5 delmax=2p pivot=1")
            else:
                text = text.replace("kcltest=1", "kcltest=1 pivot=1")
        text = text.replace(f"Xdut ip im a b op om vdd 0 {top}", "$connections")
        text = text.replace("$connections", radio_connections(top, spec))
    elif kind == "voltageamp":
        connection = (f"Edrive drive cm vin 0 1\nXdut drive op vdd 0 {top}\nVzero om 0 0"
                      if top == "ai_csva" else f"Xdut ip im op om vdd 0 {top}")
        text = text.replace("$connections", connection)
    elif kind in RESPONSE:
        text = text.replace("$connections", bind_response(kind, top) if git else connections(top, spec))
        if spec.get("startup"):
            text = text.replace("500n SWEEP", "500n UIC SWEEP")
        if spec.get("refined"):
            text = finer(text)
            if ".option runlvl=6 delmax=0.5n" not in text:
                raise ValueError(f"unexpected transient controls for {top}")
    elif test.endswith("_functional"):
        text = text.replace(BASE.get(kind, BASES.get(kind, "shared")) + "\n", top + "\n")
    if text.split(".DATA candidates rid ")[1].splitlines()[0].split() != params:
        raise ValueError(f"{test} columns do not match {params}")
    body = break_loop(dut) if test == "ldo_loop" else dut
    if kind == "ota":
        body = re.sub(r"(\$\{(inp|mir|tail)\})$", r"\1 M='m\2'", body, flags=re.M)
    return render_dut(body, graph, model) + text


def prepare(repo, work, run, pilot, replay=False, *, space=SPACE):
    if space == icsprout55.SPACE:
        return icsprout55.prepare(repo, work, run, pilot, replay)
    analog = space == analog_extension.SPACE
    reference = space == references.SPACE
    balance = space in (balance55.SPACE, quality.SPACE) or reference
    infill = space in (reliability.SPACE, STRICT_SWITCHES) or balance
    recovery = space == functional.SPACE or infill
    if space not in SPACES and not (analog or recovery):
        raise ValueError(f"unknown benchmark space {space}")
    sky = space in (SKY_SPACE, BLOCK_SPACE, AMPLIFIERS, RESPONSES, ampic.SPACE, interfaces.SPACE)
    git = space == GIT_SPACE
    modules = space in (MODULE_SPACE, CANDIDATE_SPACE)
    config, parents = paired_targets(repo) if space == PAIRED else (read(repo / space), {})
    folder = work / "runs/hspice" / run
    if not replay:
        folder.mkdir(parents=True)
    models, roots = inventory(repo, read(repo / "configs/pilot.json"), spice_only=True,
                              additional=(icsprout55.KIT,) if recovery else ())
    if analog or infill:
        models = {k: models[k] for k in config["pdks"]}
    prior = work / "data/releases/phase1"
    devices = {p["device_condition_id"]: p for p in read(prior / "conditions.json").values()}
    catalog = read(prior / "models.json")
    paths = {repo / space, repo / "configs/spaces/transient.json", *(repo / "configs/spaces/ota_5t").glob("*.json")}
    if reference:
        paths.update(repo / p for p in ("src/anakim/simulation/references.py", "configs/pilot.json"))
    elif balance:
        paths.update(repo / p for p in balance55.INPUTS)
        if space == quality.SPACE:
            paths.add(repo / "src/anakim/simulation/quality.py")
        released = {t: g for phase in ("phase1", "phase5")
                    for t, g in read(work / "data/releases" / phase / "graphs.json").items()}
    elif infill:
        paths.update(repo / p for p in ("configs/pilot.json", "configs/spaces/phase5-v3.json",
                                         "src/anakim/simulation/reliability.py"))
    elif recovery:
        paths.update(repo / p for p in (SPACE, GIT_SPACE, analog_extension.SPACE, icsprout55.SPACE,
                                        "configs/pilot.json", "src/anakim/simulation/functional.py"))
    elif analog:
        paths = {repo / p for p in (space, SPACE, GIT_SPACE, "configs/spaces/transient.json")}
        paths.update(repo / f"configs/spaces/ota_5t/{kit}.json" for kit in models)
    elif space == PAIRED:
        paths.update(repo / p for p in (*config["sources"], "configs/spaces/scale.json",
                                         "configs/benchmark_sources.json"))
    elif space == interfaces.SPACE:
        paths.update(repo / p for p in (RADIO, RESPONSES, RESPONSE_REGISTER, interfaces.REPORT,
                                         "configs/spaces/scale.json", "configs/benchmark_sources.json"))
    elif space == ampic.SPACE:
        paths.update(repo / p for p in (SPACE, SKY_SPACE, ampic.PINS))
    elif space == RADIO:
        paths.update(repo / p for p in ("configs/spaces/scale.json", "configs/benchmark_sources.json"))
    elif space == AMPLIFIERS:
        paths.update(repo / p for p in (SPACE, "configs/benchmark_sources.json"))
    elif space == RESPONSES:
        paths.update(repo / p for p in (SKY_SPACE, BLOCK_SPACE, RESPONSE_REGISTER, "configs/benchmark_sources.json"))
    elif space == BLOCK_SPACE:
        paths.update(repo / p for p in (PINS, SKY_SPACE, NATIVE, REGISTER, "configs/benchmark_sources.json"))
    elif modules:
        paths.update((repo / PINS, repo / "configs/spaces/scale.json"))
        if space == CANDIDATE_SPACE:
            paths.add(repo / MODULE_SPACE)
    elif git:
        paths.update(repo / path for path in (PINS, SPACE, "configs/spaces/scale.json",
                     "configs/spaces/phase5.json", "configs/spaces/phase5-v2.json", "configs/spaces/phase5-v3.json"))
        paths.update(repo / m for spec in config["circuits"].values() for m in spec["members"] if m.startswith("circuits/"))
    headers, tasks, frozen, graphs = {}, [], {}, {}
    for cid, p in devices.items():
        if (sky and p["pdk"] != "sky130") or p["pdk"] not in config.get("pdks", models):
            continue
        kit, corner, temp, vd = (p[k] for k in ("pdk", "corner", "temperature_c", "vdd_v"))
        model = models[kit]
        if model["status"] != "ready" or any(model[k] != catalog[kit][k] for k in
                ("revision", "geometry", "models", "length_nm", "size_unit")):
            raise ValueError(f"unexpected model {kit}")
        staging = work / "data/sources" / run / f"{kit}-{corner}-{temp}"
        with TemporaryDirectory() as tmp:
            path = Path(tmp) / "cards" if replay else staging
            cards = model_lines(kit, model, roots[kit], corner, path)
            if replay and path.exists():
                if any(digest(f) != digest(staging / f.name) for f in path.iterdir()):
                    raise ValueError("changed model card")
                cards = cards.replace(str(path), str(staging))
        headers[cid] = header(kit, corner, temp, vd, cards)
    if len(headers) != (1 if sky else len(config.get("pdks", models)))*3:
        raise ValueError("wrong device PVT count")
    qualified = set()
    for top, spec in config["circuits"].items():
        source, sampling = parents.get(top, (space, config))
        kind = spec["category"]
        path = repo / "circuits" / kind / top / "dut.sp"
        dut = path.read_text()
        parse = radio_graph if source == RADIO else system_graph if modules else graph_for_git if git else graph_of
        if analog and spec["source"] != "analoggym":
            parse = graph_for_git
        if infill:
            spec = dict(spec, cluster=kind, source=top)
            parse = reliability.graph_for
        elif recovery:
            parse = functional.graph_for
            if "ports" in spec:
                spec = dict(spec, ports={p: "supply_pos" if p == "vdd" else "" for p in spec["ports"]})
        if reference:
            graph = references.reference_graph(repo, top, dut)
        elif balance and spec.get("new"):
            graph = balance55.regulator(top, spec, dut, released[spec["parent"]])
        else:
            graph = released[top] if balance else parse(kind, top, dut, spec["cluster"])
        graphs[top] = graph
        if balance and graph["topology_id"] != key(dut):
            raise ValueError(f"changed circuit source for {top}")
        if infill:
            spec["ports"] = {p: "supply_pos" if p == "vdd" else "" for p in graph["ports"]}
            if kind == "rfstage":
                source = interfaces.SPACE
        files = inputs(repo, kind)
        if balance and kind in SPAN:
            files[kind + "_port"] = path.parent.parent / "shared/tb_port.sp"
        paths.update([path, *files.values()])
        for kit, model in models.items():
            if recovery and spec.get("kit_only") and kit != icsprout55.KIT:
                continue
            if kit not in config.get("pdks", models) or (space != PAIRED and not recovery
                    and (sky or kind in RESPONSE) and kit != "sky130"):
                continue
            if recovery or analog:
                params = files[primary(kind)].read_text().split(".DATA candidates rid ")[1].splitlines()[0].split()
                sampler = reliability if infill else functional
                if balance:
                    sampler = {quality.SPACE: quality, references.SPACE: references}.get(space, balance55)
                rows = (sampler.draw(repo, sampling, top, graph, kit, model, params) if recovery else
                        analog_extension.additional_draw(repo, sampling, graph, kit, model, params))
            elif source == interfaces.SPACE and kind in ("voltageamp", "mixer"):
                params = files[primary(kind)].read_text().split(".DATA candidates rid ")[1].splitlines()[0].split()
                rows = radio_subset(repo, sampling, graph, kit, model, params)
            elif git or modules or source in (AMPLIFIERS, RADIO) or (source == ampic.SPACE and kind == "opamp"):
                params = files[primary(kind)].read_text().split(".DATA candidates rid ")[1].splitlines()[0].split()
                rows = draw(repo, sampling, graph, kit, model, params)
            else:
                params, rows = candidates(repo, sampling, graph, kit, model)
            frozen[top + "/" + kit] = key(rows.to_dict("records"))
            if balance and pilot:
                rows = rows.head(3)
            startup = spec.get("startup", False)
            pair = (spec["source"], kind, kit, startup, top in ("ag_active", "ag_qu_lec"))
            if pilot and space in (SPACE, SKY_SPACE) and pair in qualified:
                continue
            qualified.add(pair)
            for cid, p in devices.items():
                if p["pdk"] != kit or (pilot and p["temperature_c"] != 25):
                    continue
                point = {k: p[k] for k in ("pdk", "corner", "temperature_c", "vdd_v", "revision")}
                point.update(circuit_class=kind, analysis="dc" if primary(kind).endswith("_dc") else "tran", device_condition_id=cid,
                             testbench_rev=digest(files[primary(kind)]), topology=top)
                if spec.get("ballast"):
                    point["base_resistance_ohm"] = dict.fromkeys(spec["ballast"], 10000)
                if startup:
                    point["initialization"] = "zero_energy"
                if recovery and kind == "tuning":
                    point.update(runlvl=6, delmax_s=2e-11)
                if spec.get("gear"):
                    point.update(method="gear", delmax_s=2e-12)
                if spec.get("refined"):
                    point.update(runlvl=6, delmax_s=5e-10)
                loaded = top in config.get("loaded_fixtures", {}).get(kit, [])
                if loaded:
                    point.update(cshunt_f=1e-14, method="gear", runlvl=6, delmax_s=1e-12)
                point["condition_id"] = key(point)
                group = (top, kit, p["corner"], p["temperature_c"], p["vdd_v"])
                batch = rows.assign(topology=top, **{k: point[k] for k in
                                    ("condition_id", "pdk", "corner", "temperature_c", "vdd_v")})
                for test, file in files.items():
                    if test in NOMINAL and group[3] != 25:
                        continue
                    deck = headers[cid] + bind_bench(file, test, params, top, spec, source, dut, graph, model,
                                                     loaded=loaded, git=git,
                                                     dc_controls=modules and kind in config["dc_controls"].get(kit, []))
                    if recovery and kind == "tuning":
                        deck = deck.replace("runlvl=5 delmax=1n", "runlvl=6 delmax=20p").replace(".tran 1n", ".tran 20p")
                    if recovery and test in ("ldo_dc", "ldo_supply"):
                        deck = solver_deck(test, deck, "bounded")
                    if recovery and not reference and test == "bandgap_temp" and kit == "ihp_sg13g2":
                        deck = solver_deck(test, deck, "startup")
                    if analog and test == "bandgap_temp" and kit == "ihp_sg13g2":
                        # Default Newton steps raised GMINDC on a nominal pilot singleton.
                        deck = solver_deck(test, deck, "pivot")
                    tasks.append((test, group, params, batch, deck, 0, point))
    pins = dict(inputs={str(p.relative_to(repo)): digest(p) for p in sorted(paths)},
                models={p: m["sha256"] for p, m in models.items()}, candidates=frozen, pilot=pilot)
    if not replay:
        snapshot(repo, work, run, pins["inputs"])
    elif any(digest(work / "data/sources" / run / name) != h for name, h in pins["inputs"].items()):
        raise ValueError("changed source snapshot")
    return folder, tasks, pins, graphs


def solver_deck(test, deck, solver):
    if solver is None:
        return deck
    if test == "ota_open" and solver == "adaptive" and ".option unwrap=1" in deck:
        return deck.replace(".option unwrap=1", ".option unwrap=1 converge=100")
    if test == "bandgap_temp" and solver in ("startup", "startup_alt") and ".subckt current_sum " in deck:
        # Initialize Newton on the conducting branch. The node voltages remain free.
        e8 = 0.61 if solver == "startup" else 0.6
        initial = f".nodeset v(xdut.e1)=0.65 v(xdut.sense)=0.65 v(xdut.e8)={e8}"
        deck = deck.replace(".dc temp", initial + "\n.dc temp")
        solver = "adaptive"
    if test.startswith("bandgap") and solver in ("adaptive", "limited"):
        controls = "itl1=150 itl2=100 converge=100" if solver == "adaptive" else "itl1=200 itl2=100 dv=0.1"
        adjusted, count = re.subn(r"^\.option kcltest=1 itl1=.*? absvdc=",
                                  f".option kcltest=1 {controls} absvdc=", deck, flags=re.M)
        if count == 1:
            return adjusted
    if solver == "pivot" and test in ("pa_functional", "pa_rfac", "chargepump_functional"):
        # Use the same matrix ordering from the first row in both directions.
        return deck.replace(".ENDDATA\n", ".ENDDATA\n.option pivot=1\n", 1)
    if solver == "pivot" and test in ("bandgap_temp", "bandgap_supply") and "itl1=5000" in deck:
        return deck.replace("itl1=5000", "itl1=400 itl2=300 pivot=1 absi=1e-14 reli=1e-7")
    if solver == "damped" and test in ("bandgap_temp", "bandgap_supply") and "itl1=5000" in deck:
        return deck.replace("itl1=5000", "itl1=5000 dv=0.1")
    if solver == "bounded" and test in ("ota_static", "ldo_dc", "ldo_supply"):
        extra = "" if "dv=0.1" in deck else " dv=0.1"
        if "itl1=5000" in deck:
            return deck.replace("itl1=5000", "itl1=120 itl2=100" + extra)
    if solver == "limited" and test == "rdac_dc" and "itl1=120 " in deck:
        return deck.replace("itl1=120 absvdc=1e-10 relvdc=1e-9",
                            "itl1=300 absvdc=1e-10 relvdc=1e-9 dv=0.1")
    if solver == "tight":
        option = ".option kcltest=1 itl1=500 absvdc=1e-12 relvdc=1e-11 dv=0.0125 absi=1e-14 reli=1e-7 converge=1"
        deck, count = re.subn(r"^\.option kcltest=1 .*", option, deck, flags=re.M)
        if count == 0 and test == "opamp_functional":
            return deck.replace(".ENDDATA\n", f".ENDDATA\n{option}\n")
        if count == 1:
            return deck
    if solver == "tracking" and test in ("opamp_dc", "opamp_open"):
        return deck.replace(".ENDDATA\n", ".ENDDATA\n.nodeset v(out)='vd*0.65'\n")
    if test == "opamp_range":
        if solver in ("endpoints", "endpoints_fine"):
            # Only the two extremes of the open-loop response are probed. Bias identical
            # independent copies there so the open loop never has to converge at zero input.
            top = re.search(r"^Xfree ip im free bias vdd 0 (\w+)$", deck, re.M)[1]
            start, end = deck.index("Vcm cm 0"), deck.index(".DATA candidates")
            deck = (deck[:start] + "Vlo lo 0 'vd*0.60'\nVhi hi 0 'vd*0.70'\n"
                    f"Xneg lo hi neg bias vdd 0 {top}\nXpos hi lo pos bias vdd 0 {top}\n" + deck[end:])
            deck = deck.replace("v(free) at=0", "v(neg) at=0").replace("v(free) at=1", "v(pos) at=1")
            solver = "limited" if solver == "endpoints" else "fine"
        if solver == "continuation":
            # The same 21 probes with smaller voltage increments between operating points.
            return (deck.replace(".dc Vs 0 1 0.05 ", ".dc Vs 0 1 0.005 ")
                    .replace("itl1=5000", "itl1=150 itl2=100"))
        options = {
            "limited": "itl1=250 itl2=100",
            "newton": "itl1=250 itl2=75 converge=2",
            "damped": "itl1=250 itl2=75 converge=1",
            "fine": "itl1=250 itl2=75 converge=2 absi=1e-14 reli=1e-7",
        }
        if solver in options and "itl1=5000" in deck:
            limit = {"fine": "0.00625", "damped": "0.025"}.get(solver, "0.1")
            return deck.replace("itl1=5000", options[solver]).replace("dv=0.1", f"dv={limit}")
    raise ValueError(f"unsupported solver setting {solver} on {test}")


def refinements(tasks, settings):
    """Change solver controls or batch length only on an identified test and PVT."""
    matched = set()
    for test, group, params, rows, deck, start, point in tasks:
        name = "/".join(map(str, (test, *group[:4])))
        if name not in settings:
            yield test, group, params, rows, deck, start, point
            continue
        matched.add(name)
        options = settings[name]
        size = options.get("batch", len(rows))
        solver = options.get("solver")
        if (options.keys() - {"batch", "solver", "overrides", "isolate", "cuts"} or type(size) != int
                or not 1 <= size <= len(rows)):
            raise ValueError(f"invalid retry for {name}")
        overrides = options.get("overrides", {})
        isolate = set(options.get("isolate", []))
        blocks = range(0, len(rows), size)
        if isolate - set(blocks) or (isolate and test != "opamp_range"):
            raise ValueError(f"invalid isolation for {name}")
        offsets = [i for block in blocks for i in range(block, min(block + size, len(rows)),
                                                       1 if block in isolate else size)]
        if "cuts" in options:
            cuts = options["cuts"]
            if ("batch" in options or isolate or not isinstance(cuts, list)
                    or any(type(i) != int or not 0 < i < len(rows) for i in cuts)
                    or sorted(set(cuts)) != cuts):
                raise ValueError(f"invalid batch boundaries for {name}")
            offsets = [0, *cuts]
        if overrides.keys() - {str(i) for i in offsets}:
            raise ValueError(f"unknown offset in {name}")
        for offset, end in zip(offsets, offsets[1:] + [len(rows)]):
            adjusted = solver_deck(test, deck, overrides.get(str(offset), solver))
            yield test, group, params, rows.iloc[offset:end], adjusted, start+offset, point
    if matched != settings.keys():
        raise ValueError(f"unmatched retries {settings.keys()-matched}")


def execute_sweep(folder, pilot, reuse, task):
    try:
        # A persistently oscillating follower can require millions of time steps per design.
        timeout = {"opamp_step": 21600, "opamp_range": 3600}.get(task[0]) if not pilot else None
        collect(folder, *task[:-1], pilot, reuse, timeout=timeout, recover_swing=True)
    except Exception as exc:
        failure = f"{task[0]} {task[1]} {exc}"
        print("FAILED", failure, flush=True)
        return failure


def run_sweeps(repo, work, run, jobs, pilot, reuse, *, space=SPACE, settings=None):
    folder, tasks, pins, _ = prepare(repo, work, run, pilot, space=space)
    if settings and pilot:
        raise ValueError("use the unmodified pilot for qualification")
    if space in (balance55.SPACE, quality.SPACE) and not pilot:
        # Keep coarse and reverse sweeps on the same boundaries. Long transients need smaller batches.
        caps = (read(repo / space)["batches"] if space == quality.SPACE
                else read(repo / "configs/spaces/balance55_batches.json"))
        defaults = {"/".join(map(str, (test, *group[:4]))): {"batch": caps.get(test, caps["default"])}
                    for test, group, _, rows, *_ in tasks if len(rows) > caps.get(test, caps["default"])}
        settings = defaults | (settings or {})
    tasks = list(refinements(tasks, settings or {}))
    record = dict(**pins, reuse=reuse, complete=False, settings=settings or {})
    write_json(folder / "run.json", record)
    tasks.sort(key=lambda t: (t[1][1] != "ihp_sg13g2" or t[0] != "opamp_open", t[0] not in ("opamp_step", "chargepump_functional")))
    if space in (RADIO, icsprout55.SPACE, functional.SPACE, reliability.SPACE):
        # Launch the long cold-corner, fast-process transmitter measurements first.
        tasks.sort(key=lambda t: (t[0] != "transmitter_functional", t[1][1] != "freepdk45", t[1][2] != "FF"))
    if space in (MODULE_SPACE, CANDIDATE_SPACE):
        tasks.sort(key=lambda t: (t[1][1] not in ("ihp_sg13g2", "freepdk3"), -len(t[4])))
    if space in (balance55.SPACE, quality.SPACE):
        # Check regulators and amplifiers early, then spread expensive transients across workers.
        tasks.sort(key=lambda t: (t[5] != 0, t[0].split("_")[0] not in ("ldo", "opamp"),
                                  t[0] not in ("buck_load", "adc_tone", "converter_load"), t[5]))
    if space == quality.SPACE:
        # Spread the long RF and converter transients over the run.
        sizes = {top: spec["train"] for top, spec in read(repo / space)["circuits"].items()}
        tasks.sort(key=lambda t: (t[5] / sizes[t[1][0]], t[0] != "transmitter_functional"))
    # A fresh collection waits on HSPICE. Reusing large campaigns primarily parses saved measurements.
    executor = ProcessPoolExecutor if reuse and space in (quality.SPACE, references.SPACE) else ThreadPoolExecutor
    with executor(jobs) as pool:
        run_task = partial(execute_sweep, folder, pilot, reuse)
        failures = [e for e in pool.map(run_task, tasks) if e]
    write_json(folder / "run.json", dict(record, complete=not failures, errors=failures))
    if failures:
        raise RuntimeError(f"{len(failures)} unresolved sweeps")
