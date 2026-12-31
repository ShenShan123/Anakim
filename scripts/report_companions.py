"""Check independent companion runs and recover physical targets only for matching port IDs."""

from concurrent.futures import ProcessPoolExecutor
import json
import re

import numpy as np
import pandas as pd

from measure_ports import CELL, REPO, TEMPS, companion, companion_tests, read, template, warmup
from report_tuning import inspect, run, write
from anakim.dataset.performance import FINAL_TARGETS
from anakim.dataset.specifications import check_metric, limits
from anakim.dataset.updates import physical
from anakim.performance import arrays, radio
from anakim.simulation.analog_extension import TEMPERATURES, RAMP_COLUMNS, disputed_temperature
from anakim.simulation.performance import NOMINAL, analysis_for, bench, disputed, floor, optional

KEY = ["design_id", "temperature_c"]
POINT = [*KEY, "test"]
MODES = ("primary", "check")


def extract(task):
    path, job, _, _, _, _, _ = task
    log, proofs, points, waves = inspect(task)
    log["test"] = "ramp" if job.get("ramp") else job["test"]
    values = {p[1]: p[-1] for p in points}
    traces = {w[1]: w[5:] for w in waves}
    cases = []
    for (_, index, top, sha, reason), cell in zip(proofs, job["cells"], strict=True):
        record = dict(batch=path.name, circuit=index, topology=top, design_id=cell["design_id"],
                      raw_sha256=sha, excluded=reason)
        if not reason:
            name, signal, measured, estimate, count = traces[top]
            record.update(raw=json.dumps(values[top], allow_nan=False), metric=name, signal=signal,
                          measured=measured, estimate=estimate, samples=count)
            tol = 1e-11 if signal.startswith("i(") else 1e-6
            if not np.isclose(estimate, measured, rtol=1e-3, atol=tol):
                record.update(excluded="trace")
            if job["test"] == "ldo_loop" and signal != "lstb(db)":
                record.update(excluded="undriven_output")
        cases.append(record)
    return log, cases


def replay(todo, readers):
    logs, cases = [], []
    with ProcessPoolExecutor(readers) as pool:
        for log, records in pool.map(extract, todo):
            logs.append(log)
            cases.extend(records)
    return pd.DataFrame(logs), pd.DataFrame(cases)


def retries(fixtures, tasks, cases, level):
    sources = {task[0].name: task for task in tasks}
    for batch, failed in cases[cases.excluded.ne("")].groupby("batch"):
        path, job, temp, mode, _, _, vd = sources[batch]
        # A failed checkout did not test the circuit. Retry it as one batch.
        together = failed.excluded.isin(["license", "undriven_output"]).all()
        cap = len(failed) if together else (4 if level == 0 else 1)
        groups = [failed.circuit.iloc[i:i + cap] for i in range(0, len(failed), cap)]
        for n, indices in enumerate(groups):
            small = dict(job, cells=[job["cells"][i - 1] for i in indices])
            if level == 2 and job["test"] == "opamp_range":
                solver = "endpoints" if mode == "primary" else "endpoints_fine"
                small["solver"] = solver
                source, trace = companion(fixtures, small, temp, mode)
                yield path.with_name(f"{batch}-isolate{n}"), small, temp, mode, source, trace, vd
                continue
            source, trace = companion(fixtures, small, temp, mode)
            if analysis_for(job["test"]) == "tran":
                if not failed.excluded.isin(["incomplete", "license"]).all():
                    source = source.replace("nopiv itl1=300 dv=0.1", "nopiv itl1=500 dv=0.025 converge=1")
                if failed.excluded.eq("trace").any():
                    source = re.sub(r"\.tran ([\d.]+)", lambda m: f".tran {float(m[1]) / 4:g}", source)
            else:
                source = re.sub(r" (?:dv|pivot)=\S+", "", source)
                step = 0.05 if mode == "primary" else 0.025
                options = f"nopiv dv={step} converge=1" if not level else f"pivot=1 dv={step} converge=100"
                source = source.replace(".endif\n", f".endif\n.option {options}\n")
            yield path.with_name(f"{batch}-isolate{n}"), small, temp, mode, source, trace, vd


def report(fixtures, todo, args):
    logs, cases = replay(todo, args.readers)
    extra = cases
    for level in range(3):
        todo = list(retries(fixtures, todo, extra, level))
        if not todo:
            break
        print(len(todo), "companion retries", flush=True)
        if not args.verify:
            run(todo, args.jobs, 240)
        more, extra = replay(todo, args.readers)
        logs = pd.concat([logs, more], ignore_index=True)
        cases = pd.concat([cases, extra], ignore_index=True)
    write(args.out, "attempts", logs)
    write(args.out, "cases", cases)
    print(cases.excluded.value_counts())
    rows = recover(args.out)
    print(rows.notna().sum().sum(), "paired readings and derived values")


def paired(roster, logs, cases, subset=None):
    """Validate complete attempt accounting and require two trace-backed readings of each probe."""
    if (logs.batch.duplicated().any() or cases.duplicated(["batch", "circuit"]).any()
            or set(cases.batch) != set(logs.batch) or not logs["mode"].isin(MODES).all()):
        raise ValueError("ambiguous companion batches")
    full = cases.merge(logs, on="batch", validate="many_to_one")
    expected = pd.MultiIndex.from_tuples(
        [(r.design_id, t, test, mode) for r in roster.itertuples() for test in companion_tests(r.category)
         for t in ((25,) if test in NOMINAL else TEMPS) for mode in MODES] +
        [(d, t, "ramp", mode) for d in roster.loc[roster.category.eq("bandgap"), "design_id"]
         for t in TEMPERATURES for mode in MODES], names=[*POINT, "mode"])
    if subset is not None:
        requested = pd.MultiIndex.from_tuples([(*p, mode) for p in subset for mode in MODES], names=expected.names)
        if len(requested.difference(expected)):
            raise ValueError("unexpected refinement")
        expected = requested
    initial = full[~full.batch.str.contains("-isolate")].set_index([*POINT, "mode"], verify_integrity=True)
    if not expected.is_unique or not initial.index.sort_values().equals(expected.sort_values()):
        raise ValueError("missing or unexpected companion run")
    rows = full[full.excluded.isna()].merge(roster, on=[*CELL, "design_id"], how="left", validate="many_to_one")
    if (rows.sizing.isna().any() or rows.duplicated([*POINT, "mode"]).any()
            or len(rows.set_index([*POINT, "mode"]).index.difference(expected))
            or any(not rows[k].str.fullmatch("[0-9a-f]{64}", na=False).all() for k in ("deck", "log", "raw_sha256"))
            or (rows.test.eq("ldo_loop") & rows.signal.ne("lstb(db)")).any()
            or not rows.samples.ge(2).all() or not np.isclose(rows.measured, rows.estimate, rtol=.001,
                    atol=np.where(rows.signal.str.startswith("i("), 1e-11, 1e-6)).all()):
        raise ValueError("inconsistent companion evidence")
    rows["raw"] = rows.raw.map(json.loads)
    if any(r.raw[r.metric] != r.measured for r in rows.itertuples()):
        raise ValueError("incorrect trace reference")
    left, right = [rows[rows["mode"].eq(mode)].set_index(POINT) for mode in MODES]
    return left.join(right[["raw"]].rename(columns={"raw": "second"}), how="inner").reset_index()


def convert(test, raw, vd, sizes):
    """Use the source releases' conversions and masks, including failed threshold measurements."""
    if test == "opamp_range" and "s0" not in raw:
        return (raw.v_pos - raw.v_neg).to_frame("output_swing_v")
    if test.endswith("_port"):
        return raw[list(arrays.PORT)].where(raw.gt(0)).rename(columns=arrays.PORT)
    if test.endswith("_rfac"):
        result = raw[radio.AC.split()].copy()
        result.columns = radio.LINEAR
        if test == "voltageamp_rfac":
            result["bw_hz"] = raw.half_power
        else:
            result["reflection_magnitude"] = raw.ac_ref
            result["transducer_gain"] = 4 * raw.ac_mid ** 2
        return result
    return physical(test, raw, vd, sizes)


def readings(test, part, vd, pending=None):
    kind = test.split("_")[0]
    file = REPO / "circuits" / kind / "shared/tb_port.sp" if test.endswith("_port") else bench(REPO, test)
    source = file.read_text()
    fields = re.findall(r"(?m)^\.measure \w+ (\w+)", source)[1:]
    if test == "opamp_range" and part.signal.isin(["v(pos)", "v(free)"]).all():
        fields = ["v_neg", "v_pos"]
    required = set(fields) - set(optional(source))
    sizes = pd.DataFrame(part.sizing.map(json.loads).tolist())
    masked = []
    for a, b in zip(part.raw, part.second, strict=True):
        if not required <= a.keys() & b.keys() or (a.keys() | b.keys()) - {*fields, "wave_check"}:
            raise ValueError(f"unexpected probes for {test}")
        masked.append(disputed(a, b, {k: floor(k, test) for k in a.keys() | b.keys()}))

    def values(col):
        return pd.DataFrame(part[col].tolist(), columns=fields, dtype=float)

    a, b = values("raw"), values("second")
    first, second = [convert(test, frame.copy(), vd, sizes) for frame in (a, b)]
    # Keep independent outputs of the same bench even if a crossing is disputed.
    for i, names in enumerate(masked):
        for name in names.intersection(fields):
            a.at[i, name] = np.nan
    stable = convert(test, a, vd, sizes)
    for rule in limits()[kind]:
        name = rule.metric
        if name not in stable:
            continue
        left, right = first[name], second[name]
        tol = 1e-15 if rule.unit == "s" else 1e-12 if rule.unit in ("A", "V/sqrt(Hz)") else 1e-6
        ok = np.isclose(left, right, rtol=1e-3, atol=tol) & np.isfinite(left) & np.isfinite(right)
        ok &= check_metric(rule, left, vd) == check_metric(rule, right, vd)
        stable[name] = right.where(ok & stable[name].eq(left))
    if pending is not None:
        unstable = ((first.notna() | second.notna()) & stable.isna()).any(axis=1)
        pending.update(part.loc[unstable.to_numpy(), POINT].itertuples(index=False, name=None))
    if kind in ("opamp", "ota", "differential") and test == kind:
        stable["gbw_hz"] = 10 ** (stable.gain_db / 20) * stable.bw_hz
    if set(stable) - set(FINAL_TARGETS[kind]):
        raise ValueError(f"unexpected target for {test}")
    stable.index = pd.MultiIndex.from_frame(part[KEY])
    return stable


def check_startups(pairs):
    """Keep a temperature coefficient only when both independent ramp series confirm its DC branch."""
    ramp = pairs[pairs.test.eq("ramp")]
    dc = pairs[pairs.test.eq("bandgap_temp")].copy()
    valid = set(dc.design_id)
    for col in ("raw", "second"):
        traces = ramp.assign(v=ramp[col].map(lambda d: d["final"])).pivot(
            index="design_id", columns="temperature_c", values="v").reindex(columns=TEMPERATURES).dropna()
        traces.columns = RAMP_COLUMNS
        traces["ramp_min"] = traces.min(axis=1)
        traces["ramp_max"] = traces[RAMP_COLUMNS].max(axis=1)
        traces["ramp_mean"] = np.trapezoid(traces[RAMP_COLUMNS], x=TEMPERATURES, axis=1) / 165
        readings = pd.DataFrame(dc[col].tolist(), index=dc.design_id)
        compare = traces.join(readings, how="inner")
        if compare.empty:
            return set()
        valid.intersection_update(compare.index[~disputed_temperature(compare)])
    return valid


def targets(pairs, pending=None):
    if pairs.test.eq("bandgap_temp").any():
        good = check_startups(pairs)
        pairs = pairs[~pairs.test.eq("bandgap_temp") | pairs.design_id.isin(good)]
    pairs = pairs[~pairs.test.eq("ramp")]
    models = read(REPO / "data/releases/phase1/models.json")
    pieces = []
    for (test, kit), part in pairs.groupby(["test", "pdk"]):
        pieces.append(readings(test, part, models[kit]["nominal_vdd_v"], pending))
    values = pd.concat(pieces)
    if values.notna().groupby(level=KEY).sum().gt(1).any().any():
        raise ValueError("duplicate measurement sources")
    return values.groupby(level=KEY).first()


def baseline(folder, roster):
    logs = pd.read_csv(folder / "attempts.csv.gz")
    cases = pd.read_csv(folder / "cases.csv.gz", float_precision="round_trip")
    pairs = paired(roster, logs, cases)
    pending = set()
    values = targets(pairs, pending)
    # A failed DC follower sweep does not rule out measuring the independent open-loop swing.
    failed = cases.merge(logs, on="batch", validate="many_to_one")
    failed = failed[failed.test.eq("opamp_range") & failed.excluded.eq("solver_error")]
    pending.update(set(failed[POINT].itertuples(index=False, name=None)) -
                   set(pairs[POINT].itertuples(index=False, name=None)))
    return values, pending


def recover(folder):
    roster = pd.read_csv(folder / "designs.csv")
    base, pending = baseline(folder, roster)
    if not (folder / "fine-attempts.csv.gz").exists():
        return base
    logs = pd.read_csv(folder / "fine-attempts.csv.gz")
    cases = pd.read_csv(folder / "fine-cases.csv.gz", float_precision="round_trip")
    fine = targets(paired(roster, logs, cases, pending))
    return base.combine_first(fine)


# Maximum integration steps in ps. The repeated measurement halves the limit again.
STEPS = {"opamp_step": 250, "ldo_load": 250, "buck_load": 100, "bandgap_start": 250,
         "comparator_edges": 1, "delay": 1, "delay_edges": 2, "adc_tone": 20, "dac_tone": 20,
         "differential_tone": 20, "mux_tone": 20, "sampler_tone": 20, "sensor_settle": 10,
         "filter_step": 100, "converter_load": 100, "ota_pulse": 2}


def fine_tasks(fixtures, root, jobs, pending):
    for i, job in enumerate(jobs):
        test, kit = job["test"], job["pdk"]
        for temp in TEMPS:
            cells = [c for c in job["cells"] if (c["design_id"], temp, test) in pending]
            cap = 1 if kit == "ihp_sg13g2" else 12
            for start in range(0, len(cells), cap):
                for mode in MODES:
                    first = mode == "primary"
                    group = cells[start:start + cap]
                    case = dict(job, cells=group if first else group[::-1], swing="ramp" if test == "opamp_range" else None)
                    source, trace = companion(fixtures, case, temp, mode)
                    if analysis_for(test) == "tran":
                        step = STEPS[test] / (1 if first else 2)
                        source = re.sub(r" (?:delmax|runlvl)=\S+", "", source)
                        source = re.sub(r"(?m)^\.option *$", "", source)
                        source = source.replace(".endif\n", f".endif\n.option runlvl=6 delmax={step:g}p\n")
                    elif case["swing"]:
                        if not first:
                            source = source.replace(".dc Vs 0 1 0.01 ", ".dc Vs 0 1 0.005 ")
                    else:
                        step = 0.0125 if first else 0.00625
                        source = re.sub(r" (?:dv|pivot)=\S+", "", source)
                        source = source.replace(".endif\n", f".endif\n.option nopiv dv={step} absi=1e-14 reli=1e-7\n")
                    path = root / f"fine-{mode}-{i}-{temp}-{start}"
                    yield path, case, temp, mode, source, trace, fixtures.headers[kit, temp][2]


def fine_retries(fixtures, tasks, cases):
    sources = {item[0].name: item for item in tasks}
    for batch, failed in cases[cases.excluded.ne("")].groupby("batch"):
        path, job, temp, mode, source, trace, vd = sources[batch]
        if job["test"] == "opamp_range":
            single = dict(job, swing="direct", cells=[job["cells"][i - 1] for i in failed.circuit])
            source = template(fixtures, single, temp, "single", signal="v(free)")
            if mode == "check":
                source = source.replace("dv=0.1", "dv=0.025")
            trace = ("v_pos", "v(free)", "find", 1., 1.)
            yield path.with_name(batch + "-isolate"), single, temp, mode, source, trace, vd
        elif failed.excluded.eq("license").all():
            yield path.with_name(batch + "-isolate"), job, temp, mode, source, trace, vd


def tighten(fixtures, root, jobs, roster, args):
    _, pending = baseline(args.out, roster)
    todo = list(fine_tasks(fixtures, root, jobs, pending))
    print(len(pending), "disputed points", len(todo), "fine runs", flush=True)
    if not todo or args.dry_run:
        return
    if not args.verify:
        if any(t[1]["pdk"] == "ihp_sg13g2" for t in todo):
            warmup(fixtures, root, "tighten")
        run(todo, args.jobs, 420)
    logs, cases = replay(todo, args.readers)
    retry = list(fine_retries(fixtures, todo, cases))
    if retry:
        if not args.verify:
            run(retry, args.jobs, 420)
        more, extra = replay(retry, args.readers)
        logs = pd.concat([logs, more], ignore_index=True)
        cases = pd.concat([cases, extra], ignore_index=True)
    write(args.out, "fine-attempts", logs)
    write(args.out, "fine-cases", cases)
    print(cases.excluded.value_counts())
    print(recover(args.out).notna().sum().sum(), "paired readings and derived values")
