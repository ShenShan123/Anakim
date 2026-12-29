"""Frozen training additions for PMOS input pairs and a current-mode bandgap."""

from concurrent.futures import ThreadPoolExecutor
from io import StringIO
from itertools import product
import random
import re
import time

import numpy as np
import pandas as pd

from anakim.dataset.ota import key
from anakim.dataset.release import read
from anakim.design.git_circuits import SPACE as GIT_SPACE
from anakim.pdk.catalog import digest
from anakim.simulation.git_circuits import draw
from anakim.simulation.performance import clean, optional, raised_gmin, verify_inputs
from anakim.simulation.qualification import write_json
from anakim.simulation.sweep import invoke, measurements, render_sweep, simulate

SPACE = "configs/spaces/analog_extension.json"
TEMPERATURES = tuple(range(-40, 126, 15))
RAMP_COLUMNS = [f"ramp_v_{i}" for i in range(len(TEMPERATURES))]


def additional_draw(repo, config, graph, pdk, model, params):
    """Return only the new designs. Reserve all validation and test geometries in the family."""
    from anakim.simulation.benchmarks import SPACE as BENCHMARK_SPACE, candidates

    kind = graph["class"]
    if kind == "bandgap":
        return draw(repo, config, graph, pdk, model, params)
    git = read(repo / GIT_SPACE)
    if kind == "ota":
        # Both OTAs use the same widths, multiplicities, bias and family partitions.
        extended = draw(repo, dict(config, extends=GIT_SPACE, validation=git["validation"], test=git["test"]),
                        graph, pdk, model, params)
        return extended.iloc[sum(git[s] for s in ("train", "validation", "test")):].reset_index(drop=True)
    if kind != "ldo":
        raise ValueError("unsupported extension category")
    # The Git variant used a subset of the AnalogGym draws. Supply its remaining
    # parent training rows before adding the same unseen widths to both variants.
    parent = read(repo / BENCHMARK_SPACE)
    fields, prior = candidates(repo, parent, graph, pdk, model)
    if fields != params:
        raise ValueError("unexpected LDO sizing order")
    shared = prior[prior.split.eq("train")]
    dims = [p for p in params if p not in ("vb", "ccpf")]
    widths = read(repo / f"configs/spaces/ota_5t/{pdk}.json")["pilot_sizes"]
    grid = read(repo / "configs/spaces/transient.json")
    used = set(prior[dims].itertuples(index=False, name=None))
    options = [w for w in product(widths, repeat=len(dims)) if w not in used]
    seed = config["seed"]
    sid = key([seed, graph["cluster"], pdk, prior.space_id.iloc[0], config["train"]])
    rng = random.Random(sid)
    result = []
    for sizes in rng.sample(options, config["train"] - len(shared)):
        v = dict(zip(dims, sizes), vb=round(rng.uniform(*grid["bias_vdd"][pdk]), 6),
                 ccpf=rng.choice(grid["classes"][kind]["grid"]["ccpf"]))
        group = key([graph["cluster"], pdk, sizes])
        result.append(dict(v, group_id=key([graph["topology_id"], group]), family_group_id=group,
                           design_id=key([graph["topology_id"], model["revision"], v]),
                           split="train", space_id=sid, seed=seed))
    base = (repo / "circuits" / kind / graph["cluster"] / "dut.sp").read_text()
    previous = parent["train"] if key(base) == graph["topology_id"] else git["train"]
    return pd.concat([shared.iloc[previous:], pd.DataFrame(result)], ignore_index=True)


def waveform_measurements(test, listing):
    """Read the same intervals as the shared transient benches on their printed time grid."""
    step, count = {"ota_pulse": (1e-10, 31), "ldo_functional": (1e-8, 201),
                   "bandgap_functional": (5e-9, 201)}[test]
    _, text = re.split(r"(?m)^ +out +vdd *$", listing)
    trace = np.loadtxt(StringIO(text.split("\ny\n")[0]))
    if (trace.shape != (count, 3) or not np.isfinite(trace).all()
            or not np.allclose(trace[:, 0], step * np.arange(count), rtol=0, atol=1e-16)):
        raise ValueError("incomplete or nonfinite waveform")
    v = trace[:, 1]

    def average(i, j):
        return (v[i:j] + v[i+1:j+1]).mean() / 2

    if test == "ota_pulse":
        values = dict(pre_v=v[4], post_v=v[-1])
    elif test == "ldo_functional":
        values = dict(before_v=average(80, 99), after_v=average(180, 200))
    else:
        values = dict(ref_v=average(160, 200))
    return trace, values


def check_waveforms(repo, work, run, pilot, jobs, verify):
    """Confirm a training singleton per topology and process using printed output samples."""
    from anakim.design.transient import measure_names
    from anakim.simulation.benchmarks import prepare
    from anakim.simulation.performance import agrees, replay

    folder, tasks, pins, _ = prepare(repo, work, run, True, replay=verify, space=SPACE)
    prior = work / "runs/hspice" / pilot
    record = read(prior / "run.json")
    if not record["complete"] or any(record[k] != v for k, v in pins.items()):
        raise ValueError("missing or mismatched pilot")

    def trace_task(task):
        test, (top, kit, corner, temp, _), params, rows, deck, _, point = task
        row = rows[rows.split.eq("train")].iloc[:1]
        batch = {1: row[params].to_dict("records")[0]}
        ids = {1: row[["design_id", "condition_id"]].to_dict("records")[0]}
        suffix = "tran" if test == "ota_pulse" else "functional"
        label = f"{top}-{kit}-{corner}-{temp}-0-{suffix}-single-1"
        candidates = [prior.parent / s / label for s in [*record["reuse"], pilot]]
        source = next(p for p in candidates if (p / "attempt.json").exists())
        template = render_sweep(deck, batch)
        fields = measure_names(template)
        single = replay(source, template, batch, fields, temp, "tran", ids, ())[1]
        probe = ".option numdgt=10 ingold=2\n.print tran v(out) v(vdd)\n.end\n"
        probe_deck = template.replace(".end\n", probe)
        path = folder / label
        if not verify:
            attempt = simulate(path, "hspice", probe_deck, batch, fields, temp, "tran", ids)
            write_json(path / "attempt.json", attempt)
        actual = replay(path, probe_deck, batch, fields, temp, "tran", ids, ())[1]
        if (single.keys() != actual.keys() or raised_gmin(path) or not clean(path, batch)
                or any(not np.isclose(single[k], actual[k], rtol=1e-8, atol=0.) for k in single)):
            raise ValueError(f"trace changed the pilot reading or operating point at {label}")
        trace, calculated = waveform_measurements(test, (path / "result.lis").read_text(errors="replace"))
        measured = {k: actual[k] for k in calculated}
        if not agrees(measured, calculated):
            raise ValueError(f"waveform and measurement disagree at {label}: {measured} vs {calculated}")
        samples = pd.DataFrame(trace, columns=["time_s", "output_v", "vdd_v"]).assign(batch_id=label)
        checks = [dict(topology=top, pdk=kit, batch_id=label, **ids[1], metric=k, measured_v=measured[k],
                       waveform_v=calculated[k]) for k in measured]
        return samples, checks

    cases = [t for t in tasks if t[0] in ("ota_pulse", "bandgap_functional", "ldo_functional")]
    if len(cases) != len(pins["candidates"]):
        raise ValueError("missing transient bench")
    with ThreadPoolExecutor(jobs) as pool:
        samples, checks = zip(*pool.map(trace_task, cases))
    frames = {"samples": pd.concat(samples), "measurements": pd.DataFrame(sum(checks, []))}
    for name, frame in frames.items():
        path = folder / f"{name}.csv"
        if verify:
            if path.read_text() != frame.to_csv(index=False):
                raise ValueError(f"changed waveform record {path}")
        else:
            frame.to_csv(path, index=False)
    print(len(frames["samples"]), "samples", len(frames["measurements"]), "comparisons")


def _temperature_ramps(folder, task, verify):
    """Repeat the startup bench at each temperature used by the nominal DC sweep."""
    _, (top, kit, corner, _, _), params, rows, template, _, _ = task
    line = ".temp " + " ".join(map(str, TEMPERATURES)) + "\n"
    if template.count(".temp 25\n") != 1:
        raise ValueError("unexpected temperature directive")
    deck = template.replace(".temp 25\n", line)
    keys = ["design_id", "condition_id"]
    batch = dict(enumerate(rows[params].to_dict("records"), 1))
    ids = dict(enumerate(rows[keys].to_dict("records"), 1))
    if not rows.split.iloc[0] == "train":
        raise ValueError("expected a training singleton")
    cases = {"single": {1: batch[1]}, "batch": batch, "reverse": dict(reversed(batch.items()))}
    readings, proofs = {}, {}
    for tag, inputs in cases.items():
        path = folder / f"{top}-{kit}-{corner}-ramps-{tag}"
        rendered = render_sweep(deck, inputs)
        mapping = pd.DataFrame([dict(run_id=folder.name, batch_id=path.name, row_id=i,
                                     **ids[i], **inputs[i]) for i in inputs])
        command = ["hspice", "-i", "deck.sp", "-o", "result"]
        if not verify:
            path.mkdir()
            (path / "deck.sp").write_text(rendered)
            mapping.to_csv(path / "rows.csv", index=False)
            start = time.monotonic()
            invoke(command, path, rendered, 1200)
            elapsed = time.monotonic() - start
        log = path / "result.lis"
        text = log.read_text(errors="replace")
        if ("job concluded" not in text or "**error**" in text or raised_gmin(path)
                or set(inputs) != clean(path, inputs)):
            raise ValueError(f"unverified temperature ramp at {path}")
        raw = [path / f"result.mt{i}" for i in range(len(TEMPERATURES))]
        version = re.search(r"HSPICE -- (\S+ \S+) ", text)[1]
        levels = []
        for p, temp in zip(raw, TEMPERATURES, strict=True):
            source = p.read_text()
            if f"VERSION='{version}'" not in source.splitlines()[0]:
                raise ValueError(f"unmatched ramp version at {path}")
            values = measurements(source, inputs, ["final", "below", "above"], temp, optional(rendered))
            levels.append([values[i]["final"] for i in sorted(inputs)])
        readings[tag] = np.array(levels).T
        hashes = dict(deck_sha256=digest(path / "deck.sp"), rows_sha256=digest(path / "rows.csv"),
                      listing_sha256=digest(log), raw_sha256=key({p.name: digest(p) for p in raw}))
        proof = dict(engine="hspice", command=command, artifact="/".join(path.parts[-4:]),
                     analysis="tran", row_ids=list(inputs), version=version, **hashes,
                     warnings=sum("warning" in x.lower() for x in text.splitlines()), status="completed")
        if not verify:
            write_json(path / "attempt.json", dict(proof, elapsed_s=round(elapsed, 3)))
        attempt = read(path / "attempt.json")
        if any(attempt[k] != v for k, v in proof.items()):
            raise ValueError(f"changed ramp evidence at {path}")
        verify_inputs(path, rendered, inputs, "tran", ids, attempt)
        proofs[tag] = hashes
    for tag in ("single", "reverse"):
        if not np.allclose(readings[tag], readings["batch"][:len(readings[tag])], rtol=1e-3, atol=1e-6):
            raise ValueError(f"temperature ramp depends on ordering in {kit}")
    frame = pd.DataFrame(readings["batch"], columns=RAMP_COLUMNS)
    frame[keys] = rows[keys].to_numpy()
    return frame.assign(pdk=kit, ramp_run=folder.name, ramp_batch=f"{top}-{kit}-{corner}-ramps-batch",
                        row_id=list(batch), version=version, **proofs["batch"], all_orders_sha256=key(proofs))


def temperature_ramps(repo, work, run, jobs, verify):
    """Collect and verify all nominal-corner supply startups without changing the released fixture."""
    from anakim.simulation.benchmarks import prepare

    folder, tasks, pins, _ = prepare(repo, work, run, True, replay=verify, space=SPACE)
    selected = [t for t in tasks if t[0] == "bandgap_start" and t[1][0] == "current_sum"]
    if len(selected) != len(pins["models"]):
        raise ValueError("expected one current-mode reference per process")
    pins = dict(pins, temperatures=list(TEMPERATURES))
    if not verify:
        write_json(folder / "run.json", dict(pins, complete=False))
    with ThreadPoolExecutor(jobs) as pool:
        frames = list(pool.map(lambda t: _temperature_ramps(folder, t, verify), selected))
    result = pd.concat(frames, ignore_index=True)
    record = dict(pins, complete=True, evidence=key(result.to_dict("records")))
    if verify:
        if read(folder / "run.json") != record:
            raise ValueError("changed supply ramp inputs or measurements")
    else:
        write_json(folder / "run.json", record)
    return result


def disputed_temperature(table):
    """Check the three raw DC statistics independently of any published dispute flag."""
    ramp = table[RAMP_COLUMNS].to_numpy(dtype=float)
    average = ((ramp[:, :-1] + ramp[:, 1:]) / 2).mean(axis=1)
    stats = np.column_stack([ramp.min(axis=1), ramp.max(axis=1), average])
    dc = table[["ref_min", "ref_max", "ref_mean"]].to_numpy(dtype=float)
    if not np.isfinite(stats).all() or not np.isfinite(dc).all():
        raise ValueError("missing temperature qualification value")
    if not np.allclose(stats, table[["ramp_min", "ramp_max", "ramp_mean"]], rtol=1e-12, atol=1e-15):
        raise ValueError("incorrect startup voltage statistics")
    return (np.abs(stats - dc) > np.maximum(1e-6, 1e-3 * np.maximum(np.abs(stats), np.abs(dc)))).any(axis=1)


def temperature_review(repo, work, rows, ramp_run="analog-ramps"):
    """Retain each measured DC quantity and audit it against a separate physical startup."""
    levels = temperature_ramps(repo, work, ramp_run, 1, True)
    ids = ["design_id", "condition_id", "pdk"]
    frame = rows[[*ids, "ref_min", "ref_max", "ref_mean"]].merge(levels, on=ids, validate="one_to_one")
    if len(frame) != len(rows) or len(frame) != len(levels):
        raise ValueError("temperature review did not match all nominal designs")
    ramp = frame[RAMP_COLUMNS].to_numpy()
    frame["ramp_min"] = ramp.min(axis=1)
    frame["ramp_max"] = ramp.max(axis=1)
    frame["ramp_mean"] = ((ramp[:, :-1] + ramp[:, 1:]) / 2).mean(axis=1)
    frame["disputed"] = disputed_temperature(frame)
    paths = ("circuits/bandgap/shared/tb_start.sp", "circuits/bandgap/shared/tb_temp.sp",
             "scripts/collect_analog_extension.py", "src/anakim/simulation/analog_extension.py")
    return frame, {p: digest(repo / p) for p in paths}
