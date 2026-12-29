"""Freeze the ICsprout55 source cells before collecting any circuit outcomes."""

from anakim.dataset.files import read
from anakim.dataset.ota import condition, key
from anakim.dataset.performance import FINAL_TARGETS
from anakim.dataset.phases import PHASES, TRANSFER_HOLDOUTS, Dataset
from anakim.pdk.catalog import digest, inventory, model_lines
from anakim.performance.arrays import SPAN
from anakim.simulation.git_circuits import draw, primary
from anakim.simulation.performance import NOMINAL, header
from anakim.simulation.scale import snapshot

SPACE = "configs/spaces/icsprout55.json"
SOLVERS = "configs/spaces/icsprout55_solvers.json"
KIT = "icsprout55"


def additional_draw(repo, config, graph, pdk, model, params):
    """One fixed partition per geometry. Never use performance or functionality in the draw."""
    kind = graph["class"]
    entries = [s for s in config["circuits"].values() if s["category"] == kind]
    if pdk != KIT or not entries or any(s != entries[0] for s in entries):
        raise ValueError("expected a common sizing budget per ICsprout55 category")
    space = read(repo / f"configs/spaces/ota_5t/{pdk}.json")
    bias = space["broad_bias_range"] if kind == "ota" else config["bias_vdd"]
    if not 0 <= bias[0] < bias[1] <= 1:
        raise ValueError("invalid bias bounds")
    return draw(repo, dict(entries[0], seed=config["seed"]), graph, pdk, model, params, bias=bias)


def prepare(repo, work, run, pilot, replay=False):
    """Reuse the original graph, unit system and fixtures, including both array measurements."""
    from anakim.simulation.benchmarks import PAIRED, bind_bench, inputs, paired_targets

    config = read(repo / SPACE)
    circuits = config["circuits"]
    if (config["pdks"] != [KIT] or {v["category"] for v in circuits.values()} != FINAL_TARGETS.keys()
            or not set(TRANSFER_HOLDOUTS.values()) <= circuits.keys()):
        raise ValueError("incomplete ICsprout55 coverage")
    settings = read(repo / "configs/pilot.json")
    catalog, roots = inventory(repo, settings, additional=(KIT,))
    model = catalog[KIT]
    paired, parents = paired_targets(repo)
    paths = {repo / name for name in (SPACE, PAIRED, *paired["sources"], "configs/pilot.json",
             f"configs/pdks/{KIT}.json", f"configs/spaces/ota_5t/{KIT}.json", "configs/spaces/transient.json",
             "configs/spaces/phase5.json", "configs/spaces/phase5-v2.json", "configs/spaces/phase5-v3.json",
             "configs/spaces/scale.json", "circuits/ota/ota_5t/tb_dc.sp")}
    folder = work / "runs/hspice" / run
    if not replay:
        folder.mkdir(parents=True)
    devices, headers, tasks, frozen, graphs = {}, {}, [], {}, {}
    fixture = (repo / "circuits/ota/ota_5t/tb_dc.sp").read_text()
    for corner, temp in settings["ota_qualification"]["temperature_c_by_corner"].items():
        device = condition(KIT, model, fixture, corner, temp)
        cards = model_lines(KIT, model, roots[KIT], corner, work / "data/sources" / run / corner)
        cid = device["condition_id"]
        devices[cid] = device
        headers[cid] = header(KIT, corner, temp, device["vdd_v"], cards)

    for phase in PHASES:
        ds = Dataset(phase, work / "data/releases")
        source = ds.load("graphs")
        for top, cell in circuits.items():
            kind = cell["category"]
            if kind not in ds.categories:
                continue
            graph = graphs[top] = source[top]
            path = repo / "circuits" / kind / top / "dut.sp"
            dut = path.read_text()
            files = inputs(repo, kind)
            if kind in SPAN:
                files[kind + "_port"] = path.parent.parent / "shared/tb_port.sp"
            if (graph["class"] != kind or key(dut) != graph["topology_id"] or
                    any(ds.manifest["benches"].get(str(f.relative_to(repo))) != digest(f)
                        for f in (path, *files.values()))):
                raise ValueError(f"changed schematic or bench for {top}")
            paths.update([path, *files.values()])
            bench = files[primary(kind)]
            params = bench.read_text().split(".DATA candidates rid ")[1].splitlines()[0].split()
            if set(params) != set(ds.variables(kind)):
                raise ValueError(f"unbound parameters for {top}")
            rows = additional_draw(repo, config, graph, KIT, model, params)
            frozen[f"{top}/{KIT}"] = key(rows.to_dict("records"))
            spec = paired["circuits"].get(top, cell)
            parent = parents[top][0] if top in parents else SPACE
            loaded = top in config["loaded_fixtures"]
            decks = {name: bind_bench(file, name, params, top, spec, parent, dut, graph, model, loaded=loaded)
                     for name, file in files.items()}
            for cid, device in devices.items():
                if pilot and device["temperature_c"] != 25:
                    continue
                point = {k: device[k] for k in ("pdk", "corner", "temperature_c", "vdd_v", "revision")}
                point.update(circuit_class=kind, topology=top, device_condition_id=cid,
                             testbench_rev=digest(bench), analysis="dc" if primary(kind).endswith("_dc") else "tran")
                if spec.get("startup"):
                    point["initialization"] = "zero_energy"
                if loaded:
                    point.update(cshunt_f=1e-14, method="gear", runlvl=6, delmax_s=1e-12)
                point["condition_id"] = key(point)
                group = (top, KIT, point["corner"], point["temperature_c"], point["vdd_v"])
                batch = rows.assign(topology=top, **{k: point[k] for k in
                                    ("condition_id", "pdk", "corner", "temperature_c", "vdd_v")})
                for name, deck in decks.items():
                    if name in NOMINAL and point["temperature_c"] != 25:
                        continue
                    tasks.append((name, group, params, batch, headers[cid] + deck, 0, point))
    if graphs.keys() != circuits.keys() or len(devices) != 3:
        raise ValueError("incomplete ICsprout55 design or operating-point roster")
    pins = dict(inputs={str(p.relative_to(repo)): digest(p) for p in sorted(paths)},
                models={KIT: model["sha256"]}, candidates=frozen, pilot=pilot)
    if not replay:
        snapshot(repo, work, run, pins["inputs"])
    elif any(digest(work / "data/sources" / run / name) != sha for name, sha in pins["inputs"].items()):
        raise ValueError("changed ICsprout55 snapshot")
    return folder, tasks, pins, graphs
