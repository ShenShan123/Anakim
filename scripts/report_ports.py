"""Replay the broad screen and isolate cases with convergence or matrix-order changes."""

import argparse
from concurrent.futures import ThreadPoolExecutor, as_completed
import json
from pathlib import Path
import re

import numpy as np
import pandas as pd

from port_topologies import REPO, Fixtures, TEMPS, plan, solve, warmup
from check_extension_waves import sample_trace
from anakim.dataset.files import read
from anakim.dataset.performance import FINAL_TARGETS
from anakim.dataset.specifications import performance_status
from anakim.pdk.catalog import digest
from anakim.simulation.performance import raised_gmin
from anakim.simulation.screen import SolveError, evaluate


def trace_checks(log, proof, raw):
    """Reconstruct one printed signal for the first circuit on every sizing in the batch."""
    parts = re.split(r"data name = candidates\s*, index =\s*(\d+)", log)[1:]
    if list(map(int, parts[::2])) != list(range(1, len(raw)+1)):
        raise ValueError(f"missing printed rows for {proof['batch']}")
    checks = []
    for (i, values), text in zip(raw.items(), parts[1::2], strict=True):
        mark = re.search(r"(?m)^\s*row_id=\s*(\S+)", text)
        if not mark or float(mark[1]) != i:
            raise ValueError(f"wrong trace ID for {proof['batch']}")
        expected = values[proof["metric"]]
        estimate, count = sample_trace(text, proof["mode"], proof["start"], proof["end"])
        small = 1e-11 if proof["signal"].startswith("i(") else 1e-6
        checks.append(dict(row=i, measured=expected, estimate=estimate, samples=count,
                           agrees=np.isclose(estimate, expected, rtol=1e-3, atol=small)))
    return checks


def unpack(names, raw):
    records = []
    for i, values in raw.items():
        parts = [dict(topology=t, row=i) for t in names]
        for name, value in values.items():
            if len(names) == 1:
                parts[0][name] = value
            else:
                prefix, metric = name.split("_", 1)
                parts[int(prefix[1:])][metric] = value
        records.extend(parts)
    return pd.DataFrame(records)


def inspect(fixtures, folder, job, temp, verify, depth=0):
    names, kind, kit = job["names"], job["category"], job["pdk"]
    tag = f"-split{depth}" if depth else ""
    controls = ["", "itl1=300 dv=0.1 converge=1 pivot=1", "itl1=500 dv=0.025 converge=100 pivot=1",
                "itl1=300 dv=0.1 nopiv"][depth]
    try:
        raw, clean, proof = solve(fixtures, folder, job, temp, verify or depth == 0, suffix=tag, controls=controls)
        if len(clean) != len(raw):
            raise SolveError("changed matrix ordering")
        listing = (folder / proof["batch"] / "result.lis").read_text(errors="replace")
        if "autoconvergence is invoked" in listing:
            raise SolveError("transient restarted")
    except SolveError as exc:
        if depth == 3:
            print(names[0], kit, temp, "unresolved", exc, flush=True)
            return [], [], []
        chunk = len(names) if depth == 2 else max(1, (len(names) + 1) // 2)
        groups = [inspect(fixtures, folder, dict(job, names=names[n:n+chunk]), temp, verify, depth+1)
                  for n in range(0, len(names), chunk)]
        return tuple([r for group in groups for r in group[i]] for i in range(3))
    traces = trace_checks(listing, proof, raw)
    table = unpack(names, raw)
    flags = evaluate(kind, table, proof["vdd_v"])
    result = table[["topology", "row"]].assign(pdk=kit, temperature_c=temp, batch=proof["batch"],
                                                working=flags.working, original_working=flags.original_working)
    result["limits_tested"] = set(FINAL_TARGETS[kind]) <= set(flags)
    result["limits_passed"] = False
    if result.limits_tested.all():
        missing, outside = performance_status(kind, flags.assign(temperature_c=temp))
        result["limits_passed"] = flags.original_working & (missing == 0) & (outside == 0)
    disputed = [w["row"] for w in traces if not w["agrees"]]
    result["checked"] = ~(result.topology.eq(names[0]) & result.row.isin(disputed))
    return [result], [dict(proof, category=kind, first=names[0], circuits=len(names))], [
        dict(batch=proof["batch"], **w) for w in traces]


def trials(jobs, readings):
    """A pass must use one fixed sizing across all three PVTs. Unknowns never pass."""
    keys = ["pdk", "topology", "row"]
    if readings.duplicated([*keys, "temperature_c"]).any() or not readings.temperature_c.isin(TEMPS).all():
        raise ValueError("unexpected or repeated PVT")
    readings = readings[readings.checked]
    fields = ["checked", "working", "original_working", "limits_tested", "limits_passed"]
    flags = readings.groupby(keys)[fields].sum().astype(int)
    for temp in TEMPS:
        part = readings[readings.temperature_c.eq(temp)]
        flags[f"working_{temp}C"] = part.set_index(keys).working.astype(int).reindex(flags.index, fill_value=-1)
    rows = []
    for job in jobs:
        for i, sizes in enumerate(job["sizes"], 1):
            values = json.dumps(sizes, sort_keys=True)
            rows.extend((job["pdk"], t, i, values, job["category"]) for t in job["names"])
    population = pd.DataFrame(rows, columns=[*keys, "sizing", "category"]).set_index(keys, verify_integrity=True)
    if len(flags.index.difference(population.index)):
        raise ValueError("extra trial")
    fill = {c: -1 if c.endswith("C") else 0 for c in flags}
    return population.join(flags).fillna(fill).astype({c: int for c in flags}).reset_index()


def rejected(folder, selected):
    """Preserve evidence for excluded attempts without exposing local decks or vendor logs."""
    for deck in sorted(folder.glob("*/deck.sp")):
        path = deck.parent
        if path.name in selected or re.search(r"-(?:compile|midcompile|report|verify)\d*$", path.name):
            continue
        record = path / "attempt.json"
        info = read(record) if record.is_file() else {}
        listing = path / "result.lis"
        reason = info.get("status", "interrupted")
        if re.search(r"v\(xf\d+\.ref\w+\)", deck.read_text()):
            reason = "invalid_tone_reference"
        elif reason == "completed":
            if raised_gmin(path):
                reason = "raised_conductance"
            elif b"autoconvergence is invoked" in listing.read_bytes():
                reason = "transient_restarted"
            elif b"rebuilding matrix" in listing.read_bytes():
                reason = "matrix_rebuild"
            else:
                reason = "superseded"
        yield dict(batch=path.name, reason=reason, seconds=info.get("elapsed_s"), deck=digest(deck),
                   log=digest(listing) if listing.is_file() else "")


def run(args):
    folder = REPO / "runs/hspice" / args.run_id
    fixtures = Fixtures(REPO, sky_run=args.run_id)
    jobs = read(folder / "draw.json")
    if plan(fixtures, pd.read_csv(args.audit / "coverage.csv.gz")) != jobs:
        raise ValueError("changed sweep plan")
    if not args.verify:
        warmup(fixtures, folder, "report")
    results, batches, traces = [], [], []
    with ThreadPoolExecutor(args.jobs) as pool:
        futures = []
        for job in jobs:
            for t in TEMPS:
                if args.partial:
                    path = folder / f"{job['names'][0]}-{job['pdk']}-{t}"
                    if not any((folder / (path.name + suffix) / "attempt.json").exists()
                               for suffix in ("", "-tones", "-resume")):
                        continue
                futures.append(pool.submit(inspect, fixtures, folder, job, t, args.verify))
        for n, future in enumerate(as_completed(futures), 1):
            tables, logs, waves = future.result()
            results.extend(tables)
            batches.extend(logs)
            traces.extend(waves)
            if n % 100 == 0:
                print(n, "of", len(futures), flush=True)
    if args.partial:
        print("Partial replay only", len(batches))
        return
    args.out.mkdir(parents=True, exist_ok=True)
    data = pd.concat(results, ignore_index=True)
    summary = trials(jobs, data)
    names = ["topology", "pdk", "temperature_c"]
    links = data[[*names, "batch"]].drop_duplicates().sort_values(names)
    if links.duplicated(names).any():
        raise ValueError("multiple attempts selected for one circuit and point")
    for label, frame in (("trials", summary), ("bindings", links), ("runs", pd.DataFrame(batches).sort_values("batch")),
                         ("traces", pd.DataFrame(traces).sort_values(["batch", "row"]))):
        frame.to_csv(args.out / f"{label}.csv.gz", compression=dict(method="gzip", mtime=0), index=False)
    pd.DataFrame(rejected(folder, set(links.batch))).to_csv(args.out / "rejected.csv", index=False)
    print("incomplete", summary.checked.ne(3).sum())
    print(summary.groupby(["pdk", "topology"]).working.max().eq(3).groupby("pdk").sum())


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run-id", required=True)
    parser.add_argument("--audit", type=Path, required=True)
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--jobs", type=int, default=6)
    parser.add_argument("--verify", action="store_true", help="check existing sweeps and isolated retries only")
    parser.add_argument("--partial", action="store_true", help="start retries while collecting, without publishing")
    args = parser.parse_args()
    if not args.run_id.isidentifier() or args.jobs < 1:
        parser.error("expected a plain identifier and a positive job count")
    run(args)
