"""Independent checks of disputed readings and regulators with no measured recovery crossing."""

from concurrent.futures import ThreadPoolExecutor
import math
from pathlib import Path
import re
from tempfile import TemporaryDirectory

import pandas as pd

from anakim.dataset.phases import Dataset, PHASES
from anakim.dataset.release import read
from anakim.pdk.catalog import digest, inventory, model_lines
from anakim.simulation.performance import (RAW, analysis_for, clean, groups, header, optional,
                                           raised_gmin, replay, template, windowed_slew)
from anakim.simulation.qualification import write_json
from anakim.simulation.sweep import render_sweep, simulate

CHECKS = {"phase1": ("ota_open", "opamp_step", "ldo_load"), "phase5": ("dac_tone",)}
KEYS = ["design_id", "condition_id"]


def settings(test, deck, level):
    """Keep the stimulus fixed. Check two Newton limits or two transient resolutions."""
    fine = level in ("fine", "tighter")
    if test == "ota_open":
        option = "dv=0.05" if fine else "dv=0.1"
    elif test == "ldo_load":
        # Measure the entire interval from the midpoint of the load edge to release.
        deck = deck.replace(".end\n", ".measure tran step_min min v(out) from=10.005u to=20u\n"
                            ".measure tran step_max max v(out) from=10.005u to=20u\n.end\n")
        option = {"base": "runlvl=5", "fine": "runlvl=6", "tight": "runlvl=6 delmax=2n",
                  "tighter": "runlvl=6 delmax=1n", "grid": "runlvl=6 delmax=2n",
                  "dense": "runlvl=6 delmax=1n"}[level]
        if level in ("grid", "dense"):
            # An electrically isolated, terminated source forces breakpoints during the fast
            # load response. Collinear points on the load itself are discarded by HSPICE.
            parts = 100 if level == "grid" else 200
            points = "\n".join(f"+ {10000 + i * 10 / parts:.7f}n {i % 2:.9f}" for i in range(1, 10 * parts + 1))
            grid = f"Rgrid grid 0 1meg\nVgrid grid 0 PWL(0 0 10u 0\n{points})\n"
            deck = deck.replace("Vstep load", grid + "Vstep load")
    else:
        step = 0.1 if test == "dac_tone" else 1.
        if level in ("tight", "tighter"):
            step = .05
        option = f"runlvl=6 delmax={step / (2 if fine else 1):g}n"
    return deck.replace(".option runlvl=5\n", "").replace(".ENDDATA\n", f".ENDDATA\n.option {option}\n")


def cases(ds, repo, test, models):
    """Keep the original design and PVT keys. Include a control for singleton sweeps."""
    if test == "ldo_load":
        if "confirmation_batch" in pd.read_csv(ds.file("ldo", audit=True), nrows=0):
            table = ds.table("ldo", [*KEYS, "confirmation_batch"])
            selected = table[table.confirmation_batch.notna()]
        else:
            table = ds.table("ldo", [*KEYS, "recovery_time_s"])
            selected = table[table.recovery_time_s.isna()]
    else:
        corrections = pd.read_csv(ds.folder / "corrections.csv")
        attempts = pd.read_csv(ds.folder / "attempts.csv", low_memory=False)
        selected = corrections[corrections.corrected.isna()].merge(
            attempts.loc[attempts.bench.eq(test), ["run_id", "batch_id"]],
            left_on=["run_id", "original_batch"], right_on=["run_id", "batch_id"], validate="many_to_one")
    pending = set(map(tuple, selected[KEYS].to_numpy()))
    for key, params, rows in groups(ds, repo, test, models):
        hits = [i for i, pair in zip(rows.index, rows[KEYS].itertuples(index=False, name=None)) if pair in pending]
        if not hits:
            continue
        pending.difference_update(map(tuple, rows.loc[hits, KEYS].to_numpy()))
        size = 256 if test == "ldo_load" else 1
        for pos in range(0, len(hits), size):
            targets = hits[pos:pos + size]
            use = list(targets)
            if len(use) == 1:
                use.append(next(i for i in rows.index if i != use[0]))
            yield key, params, pos, rows.loc[use], len(targets)
    if pending:
        raise ValueError(f"unknown rows for {test}")


def batches(repo, work, ds, test, run_id, models, roots, *, verify):
    cards = {}
    for key, params, pos, rows, count in cases(ds, repo, test, models):
        top, pdk, corner, temp, vd = key
        if key[1:] not in cards:
            staging = work / "data/sources" / run_id / f"{test}-{pdk}-{corner}-{temp}"
            if verify and pdk == "sky130":
                with TemporaryDirectory() as tmp:
                    fresh = Path(tmp) / "cards"
                    lines = model_lines(pdk, models[pdk], roots[pdk], corner, fresh)
                    for path in fresh.iterdir():
                        if digest(path) != digest(staging / path.name):
                            raise ValueError(f"changed {path.name}")
                    lines = lines.replace(str(fresh), str(staging))
            else:
                lines = model_lines(pdk, models[pdk], roots[pdk], corner, staging)
            cards[key[1:]] = header(pdk, corner, temp, vd, lines)
        deck = template(repo, test, key, models[pdk], cards[key[1:]])
        name = f"{top}-{pdk}-{corner}-{temp}-{pos}-{test}"
        yield name, test, temp, vd, rows, count, params, deck


def consistent(values, atol):
    return bool(values) and all(math.isfinite(x) and math.isclose(x, values[0], rel_tol=.001, abs_tol=atol)
                                for x in values)


def in_band(samples):
    """Certify zero recovery time by the extrema over the entire post-trigger interval."""
    if not samples:
        return False
    for s in samples:
        if not (0 < .99 * s["heavy"] <= s["step_min"] <= s["heavy"] <= s["step_max"] <= 1.01 * s["heavy"]):
            return False
        if max(s.get("step_lo", 0), s.get("step_hi", 0)) > 10.005e-6:
            return False
    return all(consistent([s[name] for s in samples], 1e-6) for name in ("heavy", "step_min", "step_max"))


def recovery(samples, *, verify_edges=True):
    """Report zero only with direct in-band evidence, or a reproducible final entry time."""
    if in_band(samples):
        return 0., None
    start = 10.005e-6
    last = [max(s.get("step_lo", 0), s.get("step_hi", 0)) for s in samples]
    if min(last) > 20e-6 - .05 * (20e-6 - start):
        return math.nan, "late_band_crossing"
    if verify_edges:
        for edge in ("step_lo", "step_hi"):
            values = [s[edge] for s in samples if edge in s]
            if values and (len(values) != len(samples) or not consistent(values, 1e-15)):
                return math.nan, "solver_disagreement"
    if min(last) > start and consistent([t - start for t in last], 1e-15):
        if max(last) <= 20e-6 - .05 * (20e-6 - start) and consistent([s["heavy"] for s in samples], 1e-6):
            return last[-1] - start, None
    return math.nan, "solver_disagreement"


def finest(readings, rid):
    if rid in readings.get(("grid", "batch"), {}):
        return "grid", "dense"
    if rid in readings.get(("tight", "batch"), {}):
        return "tight", "tighter"
    return "base", "fine"


def samples_for(readings, rid):
    """Both orders at the finest two resolutions available for this target, plus any isolated checks."""
    pair = finest(readings, rid)
    values = [readings[level, order][rid] for level in pair for order in ("batch", "reverse")]
    for level in pair:
        if rid in readings.get((level, "single"), {}):
            values.append(readings[level, "single"][rid])
    return values


def levels(test):
    if test == "ldo_load":
        return "base", "fine", "tight", "tighter", "grid", "dense"
    return ("base", "fine", "tight", "tighter") if test == "opamp_step" else ("base", "fine")


def checks(folder, case, *, verify=False):
    name, test, temp, vd, rows, count, params, base = case
    inputs = dict(enumerate(rows[params].to_dict("records"), 1))
    original = inputs
    ids = dict(enumerate(rows[KEYS].to_dict("records"), 1))
    analysis = analysis_for(test)
    readings, evidence = {}, []
    for level in levels(test):
        if test == "ldo_load" and level in ("tight", "grid"):
            # Tighten the step limit where the in-band verdict or its voltage extrema changed.
            disputed = []
            for i in range(1, count + 1):
                samples = samples_for(readings, i)
                if level == "grid":
                    retry = recovery(samples, verify_edges=False)[1] == "solver_disagreement"
                else:
                    retry = any(in_band([v]) for v in samples) and not in_band(samples)
                if retry:
                    disputed.append(i)
            if len(disputed) == 1:
                disputed.append(next(i for i in original if i != disputed[0]))
            inputs = {i: original[i] for i in disputed}
        if not inputs:
            continue
        source = settings(test, base, level)
        fields = re.findall(rf"^\.measure {analysis} (\w+)", source, re.M)[1:]
        orders = {"batch": inputs, "reverse": dict(reversed(inputs.items()))}
        if test != "ldo_load" or (name.endswith("-0-ldo_load") and len(inputs) > 1):
            first = next(iter(inputs))
            orders["single"] = {first: inputs[first]}
        for order, batch in orders.items():
            path = folder / f"{name}-{level}-{order}"
            deck = render_sweep(source, batch)
            if not verify and not (path / "attempt.json").exists():
                attempt = simulate(path, "hspice", deck, batch, fields, temp, analysis, ids, optional(deck))
                write_json(path / "attempt.json", attempt)
                if attempt["status"] != "completed":
                    raise RuntimeError(f"{path}: {attempt.get('error')}")
            attempt = read(path / "attempt.json")
            values = replay(path, deck, batch, fields, temp, analysis, ids, optional(deck), attempt=attempt)
            if raised_gmin(path):
                raise ValueError(f"raised GMINDC in {path}")
            if test == "opamp_step":
                values = windowed_slew(path, values)
            if clean(path, batch) != set(batch):
                raise ValueError(f"matrix rebuild in {path}")
            readings[level, order] = values
            evidence.append(dict(bench=test, run_id=folder.name, batch_id=path.name, rows=len(batch),
                                 engine=attempt["engine"], version=attempt["version"], deck_sha256=attempt["deck_sha256"],
                                 rows_sha256=digest(path / "rows.csv"), raw_sha256=digest(path / RAW[analysis]),
                                 listing_sha256=digest(path / "result.lis")))
    return readings, evidence


def execute(repo, work, run_id, jobs):
    folder = work / "runs/hspice" / run_id
    folder.mkdir(parents=True)
    models, roots = inventory(repo, read(repo / "configs/pilot.json"), spice_only=True)
    tasks = []
    with ThreadPoolExecutor(jobs) as pool:
        for phase in PHASES:
            ds = Dataset(phase, work / "data/releases")
            for test in CHECKS[phase]:
                for case in batches(repo, work, ds, test, run_id, models, roots, verify=False):
                    tasks.append((case[0], pool.submit(checks, folder, case)))
        for name, task in tasks:
            task.result()
            print(name, "completed", flush=True)
