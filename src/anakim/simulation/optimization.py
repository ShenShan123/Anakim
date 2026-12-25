"""Replay all primary and supplementary benches on focused training candidates."""

from concurrent.futures import ThreadPoolExecutor, as_completed
import re

import pandas as pd

from anakim.dataset.phases import Dataset
from anakim.dataset.release import read
from anakim.design.expansion import circuit
from anakim.design.optimization import EXTRA, PHASE, extend, propose
from anakim.design.systems import configuration, system
from anakim.design.transient import render_dut
from anakim.pdk.catalog import inventory
from anakim.simulation.performance import KEYS, TESTS, FULL_TESTS, category, collect, header, template
from anakim.simulation.range_check import cards_for


def bind_lengths(deck, kind, top, kit):
    """Use the original instances and matching groups. Change only the specified sizing fields."""
    extra = EXTRA[kind]
    if not extra:
        return deck
    scale = "0.001" if kit == "sky130" else "1e-9"
    if kind == "ota":
        folded = top == "folded_cascode"
        groups = {"mir": 2, "inp": 4 if folded else 2, "tail": 3 if folded else 1}
    elif kind == "comparator":
        groups = {"width": 8 if top == "equalized_latch" else 7}
    else:
        groups = {"drive": 1}
        deck, n = re.subn(r"^(X6 vdd gate out .*) M=8$", r"\1 M='mdrive'", deck, flags=re.M)
        if n != 1:
            raise ValueError("changed pass device")
    for size, expected in groups.items():
        name = "lch" if size == "width" else "l" + size
        match = rf" L=\S+ (?=(?:W|NFIN)='{size}['*])"
        deck, n = re.subn(match, f" L='{name}*{scale}' ", deck)
        if n != expected:
            raise ValueError(f"changed {top} binding for {size}")
    deck, n = re.subn(r"^\.DATA candidates rid .*", lambda m: m[0] + " " + " ".join(extra), deck, flags=re.M)
    if n != 1:
        raise ValueError("changed sweep header")
    return deck


def cases(repo, work, run_id, ds, kind, models, roots, verify, *, only_finalists=False):
    specs = read(repo / "configs/spaces/optimization.json")[kind]
    rows = ds.table(kind)
    tests = [t for t in (*TESTS, *FULL_TESTS) if category(t) == kind]
    if kind != "ota":
        tests.append(kind + "_functional")
    for (top, kit), cell in rows.groupby(["topology", "pdk"]):
        if kit not in specs.get(top, []):
            continue
        variables = ds.variables(kind)
        base = propose(repo, kind, top, kit, cell, variables)
        offset = len(base) // 3
        candidates = extend(repo, kind, top, kit, cell, variables, base)
        for key, batch in candidates.groupby(KEYS):
            _, _, corner, temp, vd = key
            stage = work / "data/sources" / run_id / f"{kit}-{corner}-{temp}"
            lines = cards_for(kit, corner, models, roots, stage, verify)
            prefix = header(kit, corner, temp, vd, lines)
            for test in tests:
                if test.endswith("_functional"):
                    if kind == "comparator":
                        graph, dut, bench = system(repo, kind, configuration(repo, True, True), top)
                    else:
                        graph, dut, bench = circuit(repo, kind, top, read(repo / "configs/spaces/transient.json"))
                    deck = prefix + render_dut(dut, graph, models[kit]) + bench
                else:
                    deck = template(repo, test, key, models[kit], prefix)
                params = deck.split(".DATA candidates rid ")[1].splitlines()[0].split()
                if set(params) != set(ds.variables(kind)):
                    raise ValueError(f"incomplete sizing in {test}")
                size = 4 if test == "opamp_step" else specs["budget"]
                if not only_finalists:
                    for start in range(0, offset, size):
                        yield test, key, params, batch.iloc[start:min(start + size, offset)], deck, start
                if len(batch) > offset:
                    yield (test, key, [*params, *EXTRA[kind]], batch.iloc[offset:],
                           bind_lengths(deck, kind, top, kit), offset)


def run(repo, work, run_id, jobs, kinds, pilot, only_finalists=False):
    folder = work / "runs/hspice" / run_id
    folder.mkdir(parents=True, exist_ok=True)
    models, roots = inventory(repo, read(repo / "configs/pilot.json"), spice_only=True)
    datasets = {phase: Dataset(phase, work / "data/releases") for phase in set(map(PHASE.get, kinds))}
    failures = []
    with ThreadPoolExecutor(jobs) as pool:
        pending = []
        for kind in kinds:
            ds = datasets[PHASE[kind]]
            for test, key, params, rows, deck, start in cases(
                    repo, work, run_id, ds, kind, models, roots, False, only_finalists=only_finalists):
                if pilot and not only_finalists and (key[3] != 25 or start):
                    continue
                pending.append(pool.submit(collect, folder, test, key, params, rows, deck, start, pilot, [run_id]))
        for task in as_completed(pending):
            if task.exception():
                failures.append(task.exception())
                print(repr(task.exception()), flush=True)
    if failures:
        raise failures[0]


def device_groups(repo):
    """Collect width (or fins), channel length and parallel count for both-polarity qualification."""
    result = {}
    for kind, circuits in read(repo / "configs/spaces/finalists.json").items():
        for top, kits in circuits.items():
            for kit, settings in kits.items():
                model = read(repo / "configs/pdks" / f"{kit}.json")
                devices = result.setdefault(kit, set())
                for p in settings:
                    for size in ("inp", "mir", "tail", "drive", "sink", "width"):
                        if size not in p:
                            continue
                        length = p.get("lch", p.get("l" + size, model["length_nm"]))
                        counts = [p.get("m" + size, 1)]
                        if kind == "comparator":
                            counts = [1, 2, 4]
                        elif kind == "opamp" and size in ("drive", "sink"):
                            counts = [1, 2]
                        devices.update((p[size], length, count) for count in counts)
    return result


def check_widths(repo, work, run_id, verify):
    """Check the additional device sizes at the same five gate voltages as qualification."""
    from anakim.dataset.ota import device_template
    from anakim.simulation.range_check import run_batch
    from anakim.simulation.performance import agrees

    models, roots = inventory(repo, read(repo / "configs/pilot.json"), spice_only=True)
    cfg = read(repo / "configs/spaces/optimization.json")["ldo"]
    probe = (repo / "circuits/smoke/mos_dc.sp").read_text().replace(
        ".param rid=1", ".DATA candidates rid width\n.ENDDATA").replace(
        ".dc Vstep 0 1 0.25", ".dc Vstep 0 1 0.25 SWEEP DATA=candidates")
    folder = work / "runs/hspice" / run_id
    groups = device_groups(repo)
    for kit in sorted(set(cfg["extra_width_nm"]) | set(groups)):
        model = models[kit]
        extra = cfg["extra_width_nm"].get(kit, [])
        sizes = cfg["drive_fins"] if model["size_unit"] == "fin" else extra
        if not all(type(s) is int and 0 < s <= 96000 for s in sizes):
            raise ValueError("invalid size for device qualification")
        modes = []
        if kit in cfg["extra_width_nm"]:
            modes.append(("width", pd.DataFrame(dict(width=sizes)), probe, model))
        if kit in groups:
            geometry = re.sub(r"L=\S+", "L='glen*" + ("0.001" if kit == "sky130" else "1e-9") + "'",
                              model["geometry"]) + " M='copies'"
            batch = pd.DataFrame(sorted(groups[kit]), columns=["width", "glen", "copies"])
            modes.append(("sizing", batch, probe.replace("rid width", "rid width glen copies"),
                          dict(model, geometry=geometry)))
        qual = read(repo / "configs/pilot.json")["ota_qualification"]
        points = qual["overrides"].get(kit, qual["temperature_c_by_corner"].items())
        for corner, temp in points:
            stage = work / "data/sources" / run_id / f"{kit}-{corner}-{temp}"
            lines = cards_for(kit, corner, models, roots, stage, verify)
            for mode, sizes_frame, source, mapping in modes:
                batch = sizes_frame.assign(design_id="", condition_id="")
                batch.index += 1
                deck = header(kit, corner, temp, model["nominal_vdd_v"], lines)
                deck += device_template(dict(mapping, probe_size="width"), source)
                tag = f"{mode}-{kit}-{corner}-{temp}"
                checks = {}
                for order, rows in (("batch", batch), ("reverse", batch.iloc[::-1]), ("single", batch.iloc[-1:])):
                    name = tag + "-" + order
                    data = run_batch(folder, name, deck, rows, list(sizes_frame), temp, verify=verify)
                    for i, row in data.items():
                        if not agrees(row, checks.setdefault(i, row), dict.fromkeys(row, 1e-11)):
                            raise ValueError(f"changed width probe in {name}")
                        for polarity in ("n", "p"):
                            currents = [row[polarity + str(j)] for j in range(5)]
                            if currents[-1] <= 0 or any(a >= b for a, b in zip(currents, currents[1:])):
                                raise ValueError(f"non-increasing current in {name} row {i}")
                    yield name


def follow_up(repo, folder, case, raw, results, verify):
    """Use the same clamp extension and in-band recovery tests as the original population."""
    from anakim.dataset.dc_range import replay_case
    from anakim.simulation.confirmation import checks, recovery, samples_for
    from anakim.simulation.performance import bench
    from anakim.simulation.range_check import detail, screen

    test, key, params, batch, deck, start = case
    top, kit, corner, temp, vd = key
    tag = f"{top}-{kit}-{corner}-{temp}-{start}"
    if test == "ldo_load":
        hits = batch[results.recovery_time_s.isna()]
        count = len(hits)
        if not count:
            return []
        if count == 1:
            hits = pd.concat([hits, batch[results.recovery_time_s.notna()].iloc[:1]])
        name = f"recheck-{tag}-ldo_load"
        args = name, test, temp, vd, hits, count, params, deck
        readings, proof = checks(folder, args, verify=verify)
        for i, idx in enumerate(hits.index[:count], 1):
            value, reason = recovery(samples_for(readings, i))
            if not reason:
                results.at[idx, "recovery_time_s"] = value
        return proof

    wanted = {"offset_v": set(results.index[results.offset_v.isna()]),
              "p1db_v": set(results.index[results.p1db_v.isna() & (raw.i_11 > raw.i_9)])}
    hits = batch[batch.index.isin(set.union(*wanted.values()))]
    count = len(hits)
    if not count:
        return []
    if count == 1:
        hits = pd.concat([hits, batch[~batch.index.isin(hits.index)].iloc[:1]])
    original = bench(repo, test)
    standard = original.read_text().replace("$top", top)
    wider = original.with_name("tb_clamp_range.sp").read_text().replace("$top", top)
    if "linp" in params:
        for suffix in (standard, wider):
            if suffix.count(".DATA candidates rid ") != 1:
                raise ValueError("changed clamp sweep")
        standard, wider = (re.sub(r"^\.DATA candidates rid .*", lambda m: m[0] + " " + " ".join(EXTRA["ota"]),
                                  s, flags=re.M) for s in (standard, wider))
    if not deck.endswith(standard):
        raise ValueError("unrecognized OTA static bench")
    source = deck.removesuffix(standard) + wider
    args = f"ota-range-{tag}", params, hits, count, source, temp, vd
    if not verify:
        screen(folder, args)
        detail(folder, args, wanted)
        detail(folder, args, wanted, tighten=True)
    records, proof = replay_case(folder, args, wanted)
    for idx, record in records.items():
        for metric in wanted:
            if metric in record:
                results.at[idx, metric] = record[metric]
    return proof


def supplement_search(repo, work, run_id, kinds, jobs):
    from anakim.dataset.updates import physical

    models, roots = inventory(repo, read(repo / "configs/pilot.json"), spice_only=True)
    folder = work / "runs/hspice" / run_id
    ds = Dataset("phase1", work / "data/releases")
    with ThreadPoolExecutor(jobs) as pool:
        tasks = []
        for kind in kinds:
            if kind not in ("ldo", "ota"):
                continue
            for case in cases(repo, work, run_id, ds, kind, models, roots, True):
                test, key, params, batch, deck, start = case
                if test in ("ota_static", "ldo_load"):
                    raw = collect(folder, *case, False, [run_id], evidence=[], corrections=[])
                    results = physical(test, raw, key[-1], batch)
                    tasks.append(pool.submit(follow_up, repo, folder, case, raw, results, False))
        print(sum(len(t.result()) for t in tasks), "additional checks", flush=True)
