"""Replay missing-cell sweeps, select candidates and verify independent waveforms."""

from concurrent.futures import ProcessPoolExecutor, ThreadPoolExecutor, as_completed
import json
import math
from pathlib import Path
import re

import numpy as np
import pandas as pd

from tune_ports import (CELL, REPO, TEMPS, Fixtures, digest, launch, measured_trace, options,
                        planned_jobs, read, template, warmup, write_json)
from check_extension_waves import sample_trace
from anakim.dataset.performance import FINAL_TARGETS
from anakim.dataset.specifications import performance_status
from anakim.simulation.performance import NOMINAL, analysis_for, disputed, floor, optional, slew_endpoints
from anakim.simulation.screen import evaluate
from anakim.simulation.sweep import measurements

POINT = [*CELL, "row", "temperature_c"]
FLAGS = ["working", "original_working", "full_pass"]


def parse_table(text, section, rows, metrics, temp, absent, index):
    """Match each simulated row, topology index and measurement to the listing and the input deck."""
    raw = measurements(text, rows, metrics, temp, absent)
    pieces = re.split(r"(?m)^ +row_id= *(\S+)", section)[1:]
    if list(raw) != list(rows) or [float(mark) for mark in pieces[::2]] != list(rows):
        raise ValueError("wrong result order")
    for (rid, values), body in zip(raw.items(), pieces[1::2], strict=True):
        printed = dict(re.findall(r"(?m)^ +(\w+)= *(\S+)", body))
        if any(k not in printed or not math.isclose(float(printed[k]), v, rel_tol=1e-8, abs_tol=1e-28) for k, v in values.items()):
            raise ValueError(f"listing and table disagree in row {rid}")
        if values.pop("cell_id") != index:
            raise ValueError("wrong active circuit")
        if len(rows) == 1:
            for k, v in rows[rid].items():
                if not math.isclose(values.pop("used_" + k), v, rel_tol=1e-8):
                    raise ValueError(f"wrong {k} in independent run")
    return raw


def exclusion(section):
    for phrase, reason in (("**error**", "solver_error"), ("job aborted", "aborted"),
                           ("it did converge to a gmindc", "conductance"),
                           ("rebuilding matrix", "matrix"), ("autoconvergence is invoked", "restart")):
        if phrase in section:
            return reason
    if "job ended" not in section or "job concluded" not in section:
        return "incomplete"
    return ""


def inspect(task):
    path, job, temp, mode, source, trace, vd = task
    info = read(path / "attempt.json")
    log = path / "result.lis"
    if ((path / "deck.sp").read_text() != source or digest(path / "deck.sp") != info["deck"]
            or (digest(log) if log.exists() else "") != info["log"]):
        raise ValueError(f"changed attempt {path}")
    kind, kit = job["category"], job["pdk"]
    analysis = "ac" if trace is None else "dc" if trace[2] == "find" else "tran"
    test = job.get("test")
    if test:
        analysis = analysis_for(test)
    suffix = {"ac": "ma", "dc": "ms", "tran": "mt"}[analysis]
    fields = re.findall(rf"(?im)^\.measure {analysis} (\w+)", source)
    absent = optional(source)
    listing = log.read_text(errors="replace") if log.exists() else ""
    header, *sections = listing.split("****** circuit name directory")
    if len(sections) > len(job["cells"]) or info["status"] == "completed" and len(sections) != len(job["cells"]):
        raise ValueError(f"unexpected circuit count at {path}")
    proofs, points, waves = [], [], []
    for i, cell in enumerate(job["cells"]):
        top = cell["top"]
        section = sections[i] if i < len(sections) else ""
        reason = exclusion(section)
        if not sections and "Unable to checkout" in header:
            reason = "license"
        file = path / f"result.{suffix}{i}"
        proofs.append((path.name, i + 1, top, digest(file) if file.exists() else "", reason))
        if reason:
            continue
        active = re.search(r"\n\s*1\s+x\S+\.\s+(\S+)", section)
        if not active or active[1] != top.lower() or "**error**" in header:
            raise ValueError(f"wrong DUT for {top} at {path}")
        rows = dict(enumerate(cell["sizes"], 1))
        if mode == "reverse":
            rows = dict(reversed(rows.items()))
        try:
            fixed = None if test in NOMINAL else temp
            raw = parse_table(file.read_text(), section, rows, fields[1:], fixed, absent, i + 1)
            if test == "opamp_step":
                raw = slew_endpoints(section, raw, path)
        except (ValueError, KeyError) as e:
            raise ValueError(f"{path.name}/{top}: {e}") from e
        for rid, values in raw.items():
            row = cell.get("row", rid)
            points.append((kind, top, kit, row, temp, vd, values))
            if mode == "single" or (test and trace):
                name, signal, method, start, end = trace
                estimate, n = sample_trace(section, method, start, end)
                waves.append((kind, top, kit, row, temp, name, signal, values[name], estimate, n))
    return dict(batch=path.name, category=kind, pdk=kit, temperature_c=temp, mode=mode,
                warnings=listing.lower().count("warning"), **info), proofs, points, waves


def flags(kind, raw, vd, temp):
    """Count every absent final metric. A primary bench can qualify only if it supplies the full set."""
    frame = evaluate(kind, raw, vd)
    result = frame[FLAGS[:2]].copy()
    metrics = frame.reindex(columns=FINAL_TARGETS[kind]).assign(temperature_c=temp, vdd_v=vd)
    missing, misses = performance_status(kind, metrics)
    result["missing"] = missing
    result["outside"] = misses
    result["full_pass"] = result.original_working & (missing == 0) & (misses == 0)
    return result


def score(points):
    data = pd.DataFrame(points, columns=[*POINT, "vdd_v", "raw"])
    if data.duplicated(POINT).any():
        raise ValueError("repeated simulation point")
    if data.empty:
        return data.set_index(POINT).assign(working=False, original_working=False, full_pass=False)
    frames = []
    for (kind, vd), part in data.groupby(["category", "vdd_v"]):
        raw = pd.DataFrame(part.raw.tolist(), index=part.index)
        frames.append(flags(kind, raw, vd, part.temperature_c))
    return data.join(pd.concat(frames)).set_index(POINT, verify_integrity=True).sort_index()


def jobs_for(fixtures, folder, jobs, mode):
    for i, job in enumerate(jobs):
        deck, fields, analysis = fixtures.deck(job["cells"][0]["top"], job["pdk"])
        trace = measured_trace(deck, analysis)
        for temp in TEMPS:
            path = folder / f"{mode}-{i}-{temp}"
            yield (path, job, temp, mode, template(fixtures, job, temp, mode), trace,
                   fixtures.headers[job["pdk"], temp][2])


def replay(tasks, workers):
    logs, cases, points, waves = [], [], [], []
    with ProcessPoolExecutor(workers) as pool:
        for log, proof, rows, checks in pool.map(inspect, tasks):
            logs.append(log)
            cases.extend(proof)
            points.extend(rows)
            waves.extend(checks)
    records = pd.DataFrame(cases, columns=["batch", "circuit", "topology", "raw_sha256", "excluded"])
    traces = pd.DataFrame(waves, columns=[*POINT, "metric", "signal", "measured", "estimate", "samples"])
    return pd.DataFrame(logs), records, points, traces


def retry_tasks(fixtures, folder, jobs, mode, records):
    """Rerun only the missing simulations. Keep completed independent .ALTER sections intact."""
    for batch, part in records[records.excluded.ne("")].groupby("batch"):
        _, index, temp = batch.split("-", 2)
        job = jobs[int(index)]
        cells = [job["cells"][i - 1] for i in part.circuit]
        deck, _, analysis = fixtures.deck(cells[0]["top"], job["pdk"])
        cap = 3 if job["category"] in ("tuning", "opamp") else 16
        if part.excluded.eq("license").all():
            cap = len(cells)
        for start in range(0, len(cells), cap):
            small = dict(job, cells=cells[start:start + cap])
            source = template(fixtures, small, int(temp), mode)
            if not part.excluded.eq("license").all():
                source = source.replace("itl5=50000", "itl5=300000").replace(
                    "nopiv itl1=300 dv=0.1", "nopiv itl1=500 dv=0.025 converge=1")
            yield (folder / f"{batch}-retry{start}", small, int(temp), mode, source,
                   measured_trace(deck, analysis), fixtures.headers[job["pdk"], int(temp)][2])


def isolate_remaining(fixtures, tasks, cases):
    jobs = {t[0].name: t for t in tasks}
    for batch, part in cases[cases.excluded.ne("")].groupby("batch"):
        path, job, temp, mode, deck, trace, vd = jobs[batch]
        if part.excluded.eq("license").all():
            yield path.with_name(batch + "-replay"), job, temp, mode, deck, trace, vd
            continue
        cells = [job["cells"][i - 1] for i in part.circuit]
        for start in range(0, len(cells), 4):
            small = dict(job, cells=cells[start:start + 4], gear=True)
            source = template(fixtures, small, temp, mode)
            yield path.with_name(f"{batch}-isolated{start}"), small, temp, mode, source, trace, vd


def run(tasks, workers, timeout):
    with ThreadPoolExecutor(workers) as pool:
        pending = {pool.submit(launch, path, source, timeout): path.name
                   for path, _, _, _, source, _, _ in tasks}
        for n, result in enumerate(as_completed(pending), 1):
            info = result.result()
            if info["status"] != "completed" or n % 100 == 0:
                print(n, len(pending), pending[result], info["status"], flush=True)


def stage(fixtures, folder, jobs, mode, args):
    tasks = list(jobs_for(fixtures, folder, jobs, mode))
    print(mode, len(tasks), "jobs", sum(len(j["cells"]) for j in jobs), "cells", flush=True)
    if not tasks:
        return score([]), pd.DataFrame(), pd.DataFrame(), replay([], 1)[3]
    if mode != "forward":
        pin = folder / (mode + ".json")
        if args.verify or pin.exists():
            if read(pin) != jobs:
                raise ValueError(f"changed {mode} selection")
        else:
            write_json(pin, jobs)
        if not args.verify:
            run(tasks, args.jobs, 480 if any(j.get("disputed") for j in jobs) else 220)
    logs, bindings, points, waves = replay(tasks, args.readers)
    retry = list(retry_tasks(fixtures, folder, jobs, mode, bindings))
    for level in range(2 if args.search else 1):
        if not retry:
            break
        print(mode, len(retry), "retries", flush=True)
        if not args.verify:
            run(retry, min(args.jobs, 36) if level else args.jobs, 240)
        more, cases, rows, traces = replay(retry, args.readers)
        logs = pd.concat([logs, more], ignore_index=True)
        bindings = pd.concat([bindings, cases], ignore_index=True)
        points.extend(rows)
        if not traces.empty:
            waves = pd.concat([waves, traces], ignore_index=True)
        if args.search and not level:
            retry = list(isolate_remaining(fixtures, retry, cases))
    data = score(points)
    print(mode, len(data), "usable points", flush=True)
    return data, logs, bindings, waves


def consistent(first, second):
    """Compare all probes and require both simulations to pass the exact same tests."""
    a, b = first.align(second, join="inner", axis=0)
    if not a.vdd_v.equals(b.vdd_v):
        raise ValueError("inconsistent PVT")

    def equal(kind, left, right):
        return not disputed(left, right, {k: floor(k, kind + "_functional") for k in left.keys() | right.keys()})
    ok = np.fromiter((equal(kind, l, r) for kind, l, r in zip(a.index.get_level_values("category"), a.raw, b.raw)),
                     dtype=bool, count=len(a))
    result = a[FLAGS].copy()
    for col in FLAGS:
        result[col] &= b[col] & ok
    result["agrees"] = ok
    return result


def candidates(data, jobs=()):
    """Rank a single sizing per cell over the complete PVT triplet."""
    if not data.index.is_unique or not data.index.get_level_values("temperature_c").isin(TEMPS).all():
        raise ValueError("unexpected/repeated operating point")
    totals = data.groupby(level=POINT[:-1])[FLAGS].sum()
    eligible = totals[totals.working.eq(len(TEMPS))].reset_index()
    full_only = {(j["category"], c["top"], j["pdk"]) for j in jobs
                 for c in j["cells"] if c.get("goal") == "full"}
    if full_only:
        eligible = eligible[eligible.full_pass.eq(len(TEMPS)) | ~eligible.set_index(CELL).index.isin(full_only)]
    ranked = eligible.sort_values(["full_pass", "original_working", "row"], ascending=[False, False, True])
    return ranked.drop_duplicates(CELL).set_index(CELL).row.to_dict()


def subset(jobs, picks, *, single):
    result = []
    for job in jobs:
        cells = []
        for cell in job["cells"]:
            rid = picks.get((job["category"], cell["top"], job["pdk"]))
            if rid:
                cells.append(dict(top=cell["top"], row=rid, sizes=[cell["sizes"][rid - 1]]) if single else cell)
        if cells:
            result.append(dict(job, cells=cells))
    if sum(len(j["cells"]) for j in result) != len(picks):
        raise ValueError("unmatched selection")
    return result


def write(folder, name, data):
    folder.mkdir(exist_ok=True, parents=True)
    data.to_csv(folder / f"{name}.csv.gz", index=False, compression=dict(method="gzip", mtime=0, compresslevel=6))


def trials(jobs, forward, paired):
    records = [(j["category"], c["top"], j["pdk"], rid, json.dumps(sizes, sort_keys=True))
               for j in jobs for c in j["cells"] for rid, sizes in enumerate(c["sizes"], 1)]
    draw = pd.DataFrame(records, columns=[*POINT[:-1], "sizing"]).set_index(POINT[:-1], verify_integrity=True)
    for group, prefix, cols in [(forward.assign(checked=True), "", ["checked", *FLAGS]),
                                (paired, "paired_", ["agrees", *FLAGS])]:
        counts = group.groupby(level=POINT[:-1])[cols].sum().add_prefix(prefix)
        if len(counts.index.difference(draw.index)):
            raise ValueError("unexpected sizing")
        draw = draw.join(counts)
        draw[counts.columns] = draw[counts.columns].fillna(0).astype(int)
    return draw.reset_index()


def checks(waves, forward, reverse, single):
    paired = consistent(forward, reverse)
    result = waves.set_index(POINT, verify_integrity=True).sort_index()
    if waves.empty:
        return waves.assign(trace_agrees=False, forward="", reverse="", single="", vdd_v=np.nan,
                            stable=False, working=False, original_working=False, full_pass=False)
    if not result.index.equals(single.index) or len(result.index.difference(paired.index)):
        raise ValueError("unmatched standalone waveforms")
    result["trace_agrees"] = np.isclose(result.measured, result.estimate, rtol=1e-3,
                                        atol=np.where(result.signal.str.startswith("i("), 1e-11, 1e-6))
    for name, table in (("forward", forward), ("reverse", reverse), ("single", single)):
        result[name] = table.loc[result.index, "raw"].map(lambda r: json.dumps(r, sort_keys=True, allow_nan=False))
    result["vdd_v"] = single.vdd_v
    combined = [paired.loc[result.index], consistent(forward, single), consistent(reverse, single)]
    result["stable"] = np.logical_and.reduce([part.agrees for part in combined])
    for col in FLAGS:
        result[col] = result.trace_agrees & np.logical_and.reduce([part[col] for part in combined])
    return result.reset_index()


def main(args):
    folder = REPO / "runs/hspice" / args.run_id
    fixtures = Fixtures(REPO, sky_run=args.run_id)
    jobs = read(folder / "draw.json")
    if planned_jobs(fixtures, args) != jobs:
        raise ValueError("changed sweep plan")
    if not args.verify and any(j["pdk"] == "ihp_sg13g2" for j in jobs):
        warmup(fixtures, folder, "verify")
    forward, logs, cases, _ = stage(fixtures, folder, jobs, "forward", args)
    reverse_jobs = subset(jobs, candidates(forward, jobs), single=False)
    reverse, rlogs, rcases, _ = stage(fixtures, folder, reverse_jobs, "reverse", args)
    paired = consistent(forward, reverse)
    single_jobs = subset(jobs, candidates(paired, jobs), single=True)
    single, slogs, scases, waves = stage(fixtures, folder, single_jobs, "single", args)
    tested = checks(waves, forward, reverse, single)
    write(args.out, "attempts", pd.concat([logs, rlogs, slogs]))
    write(args.out, "cases", pd.concat([cases, rcases, scases]))
    write(args.out, "trials", trials(jobs, forward, paired))
    write(args.out, "waves", tested)
    print(tested.groupby(CELL)[FLAGS].sum().eq(3).groupby("pdk").sum())


if __name__ == "__main__":
    parser = options(__doc__)
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--readers", type=int, default=6)
    parser.add_argument("--verify", action="store_true")
    args = parser.parse_args()
    if not args.run_id.isidentifier() or min(args.jobs, args.readers) < 1:
        parser.error("expected a plain identifier and positive job counts")
    main(args)
