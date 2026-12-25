"""Observe slow training responses beyond their deadlines without changing the benchmark."""

from concurrent.futures import ThreadPoolExecutor
import re

import pandas as pd

from anakim.dataset.phases import Dataset
from anakim.dataset.release import read
from anakim.pdk.catalog import digest, inventory
from anakim.simulation.confirmation import consistent
from anakim.simulation.performance import (KEYS, bench, clean, finer, floor, header, optional,
                                           raised_gmin, replay, template)
from anakim.simulation.qualification import write_json
from anakim.simulation.range_check import cards_for
from anakim.simulation.sweep import render_sweep, simulate

# Times in seconds, measured from t=0. The original 5% settling guard stays fixed.
WINDOWS = {
    "settling_time_s": ("opamp_step", 100.5e-9, 10e-6, 40e-6),
    "slew_rise_vps": ("opamp_step", 15e-6, 20e-6, 30e-6),
    "slew_fall_vps": ("opamp_step", 20e-6, 25e-6, 35e-6),
    "delay_small_s": ("comparator_edges", 80.1e-9, 130e-9, 580.1e-9),
    "startup_time_s": ("ldo_load", 25e-9, 10e-6, 40e-6),
    "recovery_time_s": ("ldo_load", 10.005e-6, 20e-6, 50e-6),
}


def extended(deck, metric):
    """Hold the stimulus after the edge under test. Do not stretch earlier pulses."""
    _, start, _, end = WINDOWS[metric]
    if metric == "delay_small_s":
        return deck.replace(".tran 0.05n 130n", ".tran 0.05n 580.1n")
    source, _ = deck.split(".tran ", 1)
    opamp = metric.startswith(("settling", "slew"))
    if opamp and metric != "slew_fall_vps":
        cut = "10u" if metric == "settling_time_s" else "20u"
        source, count = re.subn(rf"^(Vin vin 0 PWL.*) {cut} .*", r"\1)", source, flags=re.M)
        if count != 1:
            raise ValueError("changed follower step")
    if not opamp:
        step = "Vstep load 0 0" if metric == "startup_time_s" else "Vstep load 0 PWL(0 0 10u 0 10.01u 1)"
        source, count = re.subn(r"^Vstep load .*", step, source, flags=re.M)
        if count != 1:
            raise ValueError("changed regulator load")
    source += (f".tran {2 if opamp else 10}n {end:g} SWEEP DATA=candidates\n"
               ".measure tran row_id param='rid'\n")
    if metric.startswith("slew"):
        edge = "rise" if metric == "slew_rise_vps" else "fall"
        levels = [.56, .74] if edge == "rise" else [.74, .56]
        for name, level in zip(("first_at", "last_at"), levels):
            source += f".measure tran {name} when v(out)='{level}*vd' {edge}=1 td={start:g}\n"
    else:
        if opamp:
            source += ".measure tran initial avg v(out) from=50n to=99n\n"
        for name, mode in (("final", "avg"), ("bottom", "min"), ("peak", "max")):
            source += f".measure tran {name} {mode} v(out) from={end-1e-6:g} to={end:g}\n"
        tol = "0.001*vd" if opamp else "0.01*final"
        for name, sign in (("below", "-"), ("above", "+")):
            source += (f".measure tran {name} when v(out)='final{sign}{tol}' "
                       f"cross=last from={start:g} to={end:g}\n")
    return source + ".end\n"


def classify(metric, samples, vd):
    """Return a diagnostic outcome and duration. Never infer a success from a missing crossing."""
    test, start, end, stop = WINDOWS[metric]
    slew = metric.startswith("slew")
    fields = (["small_s"] if test == "comparator_edges" else ["first_at", "last_at"] if slew
              else ["final", "bottom", "peak", "below", "above"] + (["initial"] if test == "opamp_step" else []))

    for field in fields:
        values = [r[field] for r in samples if field in r]
        if values and (len(values) != len(samples) or not consistent(values, floor(field))):
            return "unstable", None

    def reading(row):
        if test == "comparator_edges":
            if "small_s" not in row:
                return "absent", None
            duration = row["small_s"]
            at, cutoff = start + duration, end
            if duration < -1e-10:
                return "early", None
        elif slew:
            if not {"first_at", "last_at"} <= row.keys():
                return "absent", None
            at, cutoff = row["last_at"], end
            if not start <= row["first_at"] < at:
                return "invalid_pair", None
            duration = at - row["first_at"]
        else:
            opamp = test == "opamp_step"
            if opamp and row["final"] - row["initial"] <= .05 * vd:
                return "step_too_small", None
            tol = .001 * vd if opamp else .01 * row["final"]
            at = max(row.get("above", 0), row.get("below", 0))
            if (at > stop - .05 * (stop - start) or row["bottom"] < row["final"] - tol
                    or row["peak"] > row["final"] + tol):
                return "unsettled", None
            if at < start:
                return "absent", None
            duration, cutoff = at - start, end - .05 * (end - start)
        if at > stop:
            raise ValueError("crossing after simulation stop")
        return ("late" if at > cutoff else "within_cutoff"), duration

    if len(samples) < 2:
        raise ValueError("independent checks required")
    outcomes, durations = zip(*(reading(row) for row in samples))
    if len(set(outcomes)) != 1 or (durations[0] is not None and not consistent(durations, 1e-15)):
        return "unstable", None
    return outcomes[0], durations[-1]


def targets(ds, kind, repo, rows=None):
    metrics = [m for m, (t, *_) in WINDOWS.items() if t.startswith(kind + "_")]
    if rows is None:
        columns = [*KEYS, "split", "design_id", "condition_id", *ds.variables(kind), *metrics]
        audit = [m + "_reason" for m in metrics] if kind == "ldo" else ["retune_design_id", "retune_outcome"]
        rows = ds.table(kind, columns + audit)
    if kind == "ldo":
        kits = read(repo / "configs/spaces/optimization.json")["ldo"]["nmos_pass"]
        chosen = rows.topology.eq("nmos_pass") & rows.pdk.isin(kits)
    else:
        pending = rows[rows.split.eq("train") & rows.retune_outcome.isin(["partial", "no_improvement"])]
        chosen = rows.design_id.isin(pending.retune_design_id.fillna(pending.design_id))
    rows = rows[rows.split.eq("train")]
    for key, cell in rows.groupby(KEYS):
        cell = cell.sort_values("design_id")
        for metric in metrics:
            mask = cell[metric + "_reason"].eq("late_band_crossing") if kind == "ldo" else cell[metric].isna()
            hits = cell[chosen.loc[cell.index] & mask]
            size = 4 if kind == "opamp" else 128
            for pos in range(0, len(hits), size):
                batch = hits.iloc[pos:pos+size]
                count = len(batch)
                if count == 1:
                    control = cell[cell[metric].notna()].iloc[:1]
                    batch = pd.concat([batch, control])
                if len(batch) < 2:
                    raise ValueError(f"no training control for {key}")
                yield key, metric, batch, count, pos


def sweep(folder, tag, base, temp, params, batch, level, order, verify):
    inputs = dict(enumerate(batch[params].to_dict("records"), 1))
    ids = dict(enumerate(batch[["design_id", "condition_id"]].to_dict("records"), 1))
    if order == "single":
        inputs = {1: inputs[1]}
    if order == "reverse":
        inputs = dict(reversed(inputs.items()))
    path = folder / f"{tag}-{level}-{order}"
    deck = render_sweep(base if level == "base" else finer(base), inputs)
    fields = re.findall(r"^\.measure tran (\w+)", deck, re.M)[1:]
    if not verify and not (path / "attempt.json").exists():
        attempt = simulate(path, "hspice", deck, inputs, fields, temp, "tran", ids, optional(deck))
        write_json(path / "attempt.json", attempt)
    attempt = read(path / "attempt.json")
    raw = replay(path, deck, inputs, fields, temp, "tran", ids, optional(deck), attempt=attempt)
    if raised_gmin(path) or clean(path, inputs) != set(inputs):
        raise ValueError(f"solver change in {path}")
    return raw, dict(run_id=folder.name, batch_id=path.name, rows=len(inputs), version=attempt["version"],
                     deck_sha256=attempt["deck_sha256"], rows_sha256=digest(path / "rows.csv"),
                     raw_sha256=digest(path / "result.mt0"), listing_sha256=digest(path / "result.lis"))


def observe(repo, work, run_id, ds, kind, jobs, *, verify=False):
    folder = work / "runs/hspice" / run_id
    models, roots = inventory(repo, read(repo / "configs/pilot.json"), spice_only=True)
    records, evidence = [], []
    with ThreadPoolExecutor(jobs) as pool:
        pending = {}
        for key, metric, batch, count, pos in targets(ds, kind, repo):
            top, kit, corner, temp, vd = key
            test = WINDOWS[metric][0]
            stage = work / "data/sources" / run_id / f"{kit}-{corner}-{temp}"
            lines = cards_for(kit, corner, models, roots, stage, verify)
            deck = extended(template(repo, test, key, models[kit], header(kit, corner, temp, vd, lines)), metric)
            params = bench(repo, test).read_text().split(".DATA candidates rid ")[1].splitlines()[0].split()
            tag = f"{top}-{kit}-{corner}-{temp}-{metric}-{pos}"
            orders = ["batch", "reverse"] + (["single"] if pos == 0 else [])
            pending[tag] = (metric, batch, count, vd, [
                pool.submit(sweep, folder, tag, deck, temp, params, batch, level, order, verify)
                for level in ("base", "fine") for order in orders])
        for tag, (metric, batch, count, vd, tasks) in pending.items():
            results = []
            for task in tasks:
                values, proof = task.result()
                results.append(values)
                evidence.append(proof)
            for rid, row in enumerate(batch.iloc[:count].itertuples(), 1):
                outcome, duration = classify(metric, [s[rid] for s in results if rid in s], vd)
                records.append(dict(design_id=row.design_id, condition_id=row.condition_id, metric=metric,
                                    batch=tag, row_id=rid, outcome=outcome, duration_s=duration))
    return pd.DataFrame(records).astype({"duration_s": float}), pd.DataFrame(evidence)
