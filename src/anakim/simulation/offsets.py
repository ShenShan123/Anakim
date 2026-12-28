"""Resolve weak OTA offset brackets at the same sizing, bias and PVT."""

from concurrent.futures import ThreadPoolExecutor
import math

import pandas as pd

from anakim.dataset.dc_range import evidence
from anakim.dataset.phases import Dataset, TRANSFER_HOLDOUTS, transfer_sources
from anakim.dataset.release import read
from anakim.pdk.catalog import inventory, verify_simulation_pins
from anakim.performance.dc_range import close
from anakim.simulation.performance import bench, groups, header, raised_gmin, replay, template
from anakim.simulation.qualification import write_json
from anakim.simulation.range_check import KEYS, cards_for
from anakim.simulation.sweep import render_sweep, simulate

TEMPLATE = "circuits/ota/shared/tb_offset.sp"
CROSSINGS = ("first_null", "last_null")
CURRENTS = tuple(f"{sign}{i}" for sign in ("neg", "pos") for i in range(2, 8))
FIELDS = (*CROSSINGS, *CURRENTS)


def population(rows, audit, graphs, test_pdks):
    eligible = transfer_sources(graphs, TRANSFER_HOLDOUTS)
    return (rows.split.eq("train") & ~rows.pdk.isin(test_pdks) & rows.topology.isin(eligible)
            & audit.range_offset_v_outcome.eq("below_dc_resolution"))


def select(table, wanted):
    selected = table[wanted.loc[table.index]]
    if len(selected) == 1:
        control = table[table.split.eq("train") & ~wanted.loc[table.index]].iloc[:1]
        selected = pd.concat([selected, control])
    return selected


def resolve(samples, vd):
    """Require a single stable root and current on both sides beyond the 1 pA floor."""
    if len(samples) < 4:
        raise ValueError("both sweep orders required at both DC resolutions")
    for sample in samples:
        if not all(k in sample for k in CROSSINGS):
            return None
        root = sample["first_null"]
        if not (.2 <= abs(root) <= .7 and math.isclose(root, sample["last_null"], abs_tol=1e-10)):
            return None
        side = "neg" if root < 0 else "pos"
        anchors = [(i / 10, sample[side + str(i)]) for i in range(2, 8)]
        if not any(x < abs(root) < y and min(abs(a), abs(b)) > 1e-12 and a * b < 0
                   for x, a in anchors for y, b in anchors):
            return None
        if not close(root * vd, samples[0]["first_null"] * vd, 1e-6):
            return None
        if any(not close(sample[k], samples[0][k], 1e-12) for k in CURRENTS):
            return None
    return samples[0]["first_null"] * vd


def cases(repo, work, ds, run_id, models, roots, verify):
    rows = ds.table("ota", ["split", "pdk", "topology", "range_offset_v_outcome"])
    wanted = population(rows, rows, ds.load("graphs"), ds.manifest["test_pdks"])
    original = bench(repo, "ota_static").read_text()
    for key, params, table in groups(ds, repo, "ota_static", models):
        top, kit, corner, temp, vd = key
        selected = select(table, wanted)
        if selected.empty:
            continue
        stage = work / "data/sources" / run_id / f"{kit}-{corner}-{temp}"
        cards = cards_for(kit, corner, models, roots, stage, verify)
        deck = template(repo, "ota_static", key, models[kit], header(kit, corner, temp, vd, cards))
        deck = deck.removesuffix(original.replace("$top", top)) + (repo / TEMPLATE).read_text().replace("$top", top)
        yield f"{top}-{kit}-{corner}-{temp}", temp, params, selected, deck


def check(folder, case, verify):
    tag, temp, params, selected, deck = case
    batch = selected.reset_index(drop=True)
    batch.index += 1
    register, records = [], []
    fine = deck.replace("0.005 SWEEP", "0.0025 SWEEP").replace("dv=0.1", "dv=0.05")
    for level, source in (("fine", fine), ("base", deck)):
        for order, part in (("batch", batch), ("reverse", batch.iloc[::-1]), ("single", batch.iloc[:1])):
            name = f"{tag}-{level}-{order}"
            path = folder / name
            inputs, ids = part[params].to_dict("index"), part[KEYS].to_dict("index")
            rendered = render_sweep(source, inputs)
            if not verify and not (path / "attempt.json").exists():
                result = simulate(path, "hspice", rendered, inputs, FIELDS, temp, "dc", ids, CROSSINGS)
                write_json(path / "attempt.json", result)
            readings = replay(path, rendered, inputs, FIELDS, temp, "dc", ids, CROSSINGS)
            if raised_gmin(path):
                raise ValueError(f"raised GMINDC in {name}")
            register.append(evidence(folder, name))
            for rid, sample in readings.items():
                records.append(dict(**ids[rid], batch_id=name, row_id=rid, **sample))
    return register, records


def run(repo, work, run_id, jobs, *, verify=False):
    ds = Dataset("phase1", work / "data/releases")
    models, roots = inventory(repo, read(repo / "configs/pilot.json"), spice_only=True)
    pins = {name: model["sha256"] for name, model in models.items()}
    verify_simulation_pins(pins, ds.load("models"))
    folder = work / "runs/hspice" / run_id
    with ThreadPoolExecutor(jobs) as pool:
        tasks = [(case[0], pool.submit(check, folder, case, verify))
                 for case in cases(repo, work, ds, run_id, models, roots, verify)]
        register, samples = [], []
        for tag, task in tasks:
            events, readings = task.result()
            register.extend(events)
            samples.extend(readings)
            if not verify:
                print(tag, len(readings), flush=True)
    return register, samples, pins
