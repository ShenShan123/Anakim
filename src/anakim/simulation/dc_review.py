"""Cross-check FreePDK3 DC operating points at smaller Newton steps on the frozen grid."""

from concurrent.futures import ThreadPoolExecutor
from pathlib import Path
import re

import numpy as np
import pandas as pd

from anakim.dataset.phases import Dataset
from anakim.dataset.release import read
from anakim.design.systems import configuration, system
from anakim.design.transient import render_dut
from anakim.pdk.catalog import inventory, model_lines
from anakim.simulation.performance import collect, groups, header, template
from anakim.simulation.qualification import write_json
from anakim.simulation.sweep import render_sweep, simulate, variants

BENCHES = {"differential_dc": "phase5", "ldo_dc": "phase1", "opamp_dc": "phase1", "sensor_dc": "phase5"}
PDK = "freepdk3"


def cases(repo, work, datasets, tests, limit):
    models, roots = inventory(repo, read(repo / "configs/pilot.json"), spice_only=True)
    model = models[PDK]
    for test in tests:
        ds = datasets[BENCHES[test]]
        for key, params, rows in groups(ds, repo, test, [PDK]):
            _, pdk, corner, temp, vd = key
            cards = model_lines(pdk, model, roots[pdk], corner, None)
            deck = template(repo, test, key, model, header(pdk, corner, temp, vd, cards))
            if "kcltest=1" not in deck or "dv=" in deck or deck.count("\n.dc ") != 1:
                raise ValueError(f"unexpected DC settings in {test}")
            deck = deck.replace("\n.dc ", f"\n.option dv={limit}\n.dc ")
            yield test, key, params, rows, deck


def run(repo: Path, work: Path, version: str, jobs: int, tests, limit):
    datasets = {p: Dataset(p, work / "data/releases") for p in set(BENCHES.values())}
    folder = work / "runs/hspice" / version
    folder.mkdir()

    def check(case):
        test, key, params, rows, deck = case
        collect(folder, test, key, params, rows, deck, 0, False)

    with ThreadPoolExecutor(jobs) as pool:
        list(pool.map(check, cases(repo, work, datasets, tests, limit)))
    write_json(folder / "run.json", dict(benches=tests, dv=limit, pdk=PDK,
               datasets={p: ds.manifest["rows_sha256"] for p, ds in datasets.items()}))


# Express the tolerance on each output change in volts before dividing by the stimulus.
METRICS = {"differential_dc": ("dc_gain", .016), "ldo_dc": ("line_regulation", .008),
           "sensor_dc": ("dc_sensitivity_v", .02), "opamp_dc": ("dc_error_v", 1.)}
KEYS = ["design_id", "condition_id"]


def screen(repo, work, datasets, versions):
    """Replay both orders at each Newton limit and select materially different readings."""
    from anakim.dataset.updates import supplement

    results, evidence = {}, []
    for version, limit in zip(versions, ("0.05", "0.025"), strict=True):
        folder = work / "runs/hspice" / version
        info = read(folder / "run.json")
        if (info["dv"] != limit or info["pdk"] != PDK or info["benches"] != list(BENCHES)
                or info["datasets"] != {p: ds.manifest["rows_sha256"] for p, ds in datasets.items()}):
            raise ValueError(f"wrong DC screen in {version}")
        for test, key, params, rows, deck in cases(repo, work, datasets, BENCHES, limit):
            corrections = []
            raw = collect(folder, test, key, params, rows, deck, 0, False, [version],
                          evidence=evidence, corrections=corrections)
            if corrections or raw.isna().any().any() or key[-1] != .8:
                raise ValueError(f"inspect DC sweep disagreement at {key}")
            values = supplement(test, raw, key[-1]).iloc[:, 0]
            results.setdefault((test, key), []).append(values)
    for test, phase in BENCHES.items():
        metric, span = METRICS[test]
        ds = datasets[phase]
        kind = test.split("_")[0]
        cols = [metric] + (["before_v", "after_v"] if kind == "differential" else [])
        original = ds.table(kind, cols)
        for (name, key), values in results.items():
            if name != test:
                continue
            readings = pd.concat([original.loc[values[0].index, metric], *values], axis=1)
            if readings.isna().any().any():
                raise ValueError(f"missing DC screen values in {key}")
            delta = readings.max(axis=1) - readings.min(axis=1)
            changed = delta > np.maximum(.001 * readings.abs().max(axis=1), 1e-6 / span)
            yield test, key, readings.index[changed], evidence
            if kind == "differential":
                # Matched halves at equal and opposite inputs. This flags possible bad
                # operating points for new transient runs, never a replacement value.
                pair = original.loc[readings.index]
                suspect = (pair.before_v + pair.after_v).abs() > .001 * key[-1]
                if suspect.any():
                    yield "differential_functional", key, pair.index[suspect], evidence


def followups(repo, work, datasets, versions):
    """Confirm candidates with two tighter paired sweeps and an independent single."""

    models, roots = inventory(repo, read(repo / "configs/pilot.json"), spice_only=True)
    model = models[PDK]
    frames = {}
    for test, key, selected, evidence in screen(repo, work, datasets, versions):
        kind = test.split("_")[0]
        top, pdk, corner, temp, vd = key
        transient = test.endswith("_functional")
        if not len(selected):
            continue
        if kind not in frames:
            frames[kind] = datasets[BENCHES[kind + "_dc"]].table(kind)
        rows = frames[kind]
        cell = rows[rows.topology.eq(top) & rows.pdk.eq(pdk) & rows.temperature_c.eq(temp)]
        # Include a control even when the candidate would otherwise be simulated alone.
        batch = rows.loc[selected.append(cell.index.difference(selected)[:1])]
        cards = model_lines(pdk, model, roots[pdk], corner, None)
        prefix = header(pdk, corner, temp, vd, cards)
        if transient:
            graph, dut, bench = system(repo, kind, configuration(repo, True, True), top)
            deck = prefix + render_dut(dut, graph, model) + bench
        else:
            deck = template(repo, test, key, model, prefix)
        params = deck.split(".DATA candidates rid ")[1].splitlines()[0].split()
        analysis = "tran" if transient else "dc"
        fields = re.findall(rf"^\.measure {analysis} (\w+)", deck, re.M)[1:]
        ids = dict(enumerate(batch[KEYS].to_dict("records"), 1))
        inputs = dict(enumerate(batch[params].to_dict("records"), 1))
        for setting, limit in (("tight", "0.0125"), ("fine", "0.00625")):
            option = f".option kcltest=1 itl1=5000 absvdc=1e-12 relvdc=1e-11 dv={limit}"
            if transient:
                step = "0.25n" if setting == "tight" else "0.125n"
                source = deck.replace(".option delmax=0.5n", option + f" runlvl=6 delmax={step}")
            else:
                option += " absi=1e-14 reli=1e-7 converge=" + ("1" if setting == "tight" else "2")
                source = re.sub(r"^\.option kcltest=1 .*", option, deck, flags=re.M)
            if option not in source:
                raise ValueError(f"changed solver options for {test}")
            for order, subset in variants(inputs).items():
                if len(subset) == 1 and (setting == "tight" or len(inputs) in subset):
                    continue
                name = f"{top}-{pdk}-{corner}-{temp}-{analysis}-{setting}-{order}"
                yield (test, name, render_sweep(source, subset), subset, fields, temp, analysis, ids,
                       batch, selected, evidence)


def confirm(repo, work, version, jobs, screens):

    datasets = {p: Dataset(p, work / "data/releases") for p in set(BENCHES.values())}
    folder = work / "runs/hspice" / version
    folder.mkdir()

    def check(case):
        test, name, deck, subset, fields, temp, analysis, ids, *_ = case
        path = folder / name
        attempt = simulate(path, "hspice", deck, subset, fields, temp, analysis, ids)
        write_json(path / "attempt.json", attempt)
        if attempt["status"] != "completed":
            raise ValueError(f"failed {test} at {path}")
        print(name, len(subset), "completed", flush=True)

    with ThreadPoolExecutor(jobs) as pool:
        list(pool.map(check, followups(repo, work, datasets, screens)))
    write_json(folder / "run.json", dict(screens=screens))
