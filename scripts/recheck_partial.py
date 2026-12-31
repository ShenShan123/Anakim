"""Rerun the original bench at every masked, applicable source observation. Keep sealed masks intact."""

import argparse
from collections import Counter, defaultdict
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
import random
import re

import numpy as np
import pandas as pd

from tune_ports import REPO, Fixtures, template, warmup
from report_tuning import inspect, run, write
from report_companions import convert
from anakim.dataset.joint import fingerprint
from anakim.dataset.performance import ONCE
from anakim.dataset.phases import Dataset, PHASES
from anakim.simulation.performance import NOMINAL, analysis_for

# Each missing output has one registered bench. Derived quantities share their parent run.
TARGETS = {
    "ota": "bw_hz gbw_hz unity_hz",
    "ota_open": "gain_margin_db phase_margin_deg",
    "ota_static": "offset_v p1db_v slew_rise_vps slew_fall_vps",
    "opamp": "bw_hz gbw_hz unity_hz",
    "opamp_open": "gain_margin_db phase_margin_deg",
    "opamp_step": "overshoot_pct settling_time_s slew_rise_vps slew_fall_vps",
    "ldo_loop": "phase_margin_deg gain_margin_db loop_unity_hz",
    "ldo_load": "startup_time_s recovery_time_s",
    "ldo_supply": "dropout_v",
    "bandgap_temp": "tempco_ppm_c",
    "bandgap_supply": "min_supply_v",
    "bandgap_start": "startup_time_s",
    "bandgap": "psrr_1khz_db psrr_1mhz_db",
    "voltageamp_rfac": "bw_hz",
    "adc_ramp": "dnl_lsb inl_lsb gain_error_lsb offset_lsb",
    "adc_tone": "max_rate_hz",
    "comparator_edges": "delay_s delay_small_s reset_time_s",
    "delay": "tphl_s tplh_s",
    "differential_range": "p1db_v",
    "differential_tone": "settling_time_s thd_db",
    "sensor_line": "nonlinearity_pct",
    "sensor_settle": "settling_time_s",
    "sampler_tone": "acquisition_time_s",
}


def population(ds, kind):
    tests = {t: names.split() for t, names in TARGETS.items() if t.split("_")[0] == kind}
    metrics = [m for values in tests.values() for m in values]
    rows = ds.table(kind, ["topology", "pdk", "temperature_c", "vdd_v", "design_id", "condition_id",
                           *ds.variables(kind), *metrics])
    missing = rows[metrics].isna()
    for name in set(metrics).intersection(ONCE):
        missing[name] &= rows.temperature_c.eq(25)
    expected = pd.read_csv(ds.folder / "outcomes.csv")
    counts = expected[expected.category.eq(kind)].groupby("metric").missing.sum()
    if counts.to_dict() != missing.sum().to_dict():
        raise ValueError(f"incomplete original mask mapping for {kind}")
    return tests, rows, missing


def groups(fixtures, ds, kind):
    tests, rows, missing = population(ds, kind)
    for test, metrics in tests.items():
        pool = rows[missing[metrics].any(axis=1)]
        for (top, kit, temp), part in pool.groupby(["topology", "pdk", "temperature_c"]):
            deck, fields, _ = fixtures.deck(top, kit, test)
            if (set(fields) != set(ds.variables(kind)) or test in NOMINAL and temp != 25
                    or not part.vdd_v.eq(fixtures.headers[kit, temp][2]).all()):
                raise ValueError(f"fixture mismatch for {test}/{top}")
            suffix = deck.split(".DATA candidates")[1]
            cap = 1024 if kit == "ihp_sg13g2" or test in ("opamp_open", "ota_static", "ldo_loop") else 2048
            for start in range(0, len(part), cap):
                frame = part.iloc[start:start + cap]
                yield (test, kit, temp, suffix, len(frame) == 1), dict(
                    top=top, sizes=frame[fields].to_dict("records"), ids=frame.design_id.tolist(),
                    conditions=frame.condition_id.tolist(), mask=missing.loc[frame.index, metrics].to_numpy())


def plan(fixtures):
    for phase in PHASES:
        ds = Dataset(phase, REPO / "data/releases")
        for kind in pd.read_csv(ds.folder / "outcomes.csv").category.unique():
            buckets = defaultdict(list)
            for group, cell in groups(fixtures, ds, kind):
                buckets[group].append(cell)
            for (test, kit, temp, _, single), cells in buckets.items():
                batch = []
                for cell in cells:
                    if (len(batch) >= 36 or any(c["top"] == cell["top"] for c in batch)
                            or sum(len(c["sizes"]) for c in batch) + len(cell["sizes"]) > 2048):
                        yield dict(category=kind, test=test, pdk=kit, cells=batch, temp=temp)
                        batch = []
                    batch.append(cell)
                if batch:
                    yield dict(category=kind, test=test, pdk=kit, cells=batch, temp=temp)


def task(fixtures, path, job):
    t, kit = job["temp"], job["pdk"]
    mode = "single" if len(job["cells"][0]["sizes"]) == 1 else "forward"
    source = template(fixtures, job, t, mode, signal="")
    if "-retry" in path.name and analysis_for(job["test"]) != "tran":
        # Limit the Newton step on weakly biased devices while keeping strict node balance.
        source = re.sub(r" (?:dv|pivot)=\S+", "", source)
        controls = "nopiv dv=0.1 converge=1" if path.name.count("-retry") == 1 else "pivot=1 dv=0.025 converge=100"
        source = source.replace(".endif\n", f".endif\n.option {controls}\n")
        source = source.replace("itl1=5000", "itl1=300 itl2=100")
    return path, job, t, "archive", source, None, fixtures.headers[kit, t][2]


def initial_tasks(fixtures, folder, jobs):
    """Keep archived failures reproducible and isolate shared child names before a fresh checkout."""
    for i, job in enumerate(jobs):
        path = folder / f"source-{i}"
        cells = job["cells"]
        if len(cells) > 1 and not (path / "attempt.json").exists():
            child = [name for c in cells for name in re.findall(
                r"(?im)^\.subckt (\S+)", fixtures.deck(c["top"], job["pdk"], job["test"])[0].lower())]
            if len(set(child)) < len(child):
                for j, cell in enumerate(cells):
                    yield task(fixtures, folder / f"source-{i}-dut{j}", dict(job, cells=[cell]))
                continue
        yield task(fixtures, path, job)


def check(task):
    path, job, _, _, source, _, vd = task
    log, proofs, points, _ = inspect(task)
    test = job["test"]
    log["test"] = test
    by_top = defaultdict(list)
    for _, top, _, _, _, _, raw in points:
        by_top[top].append(raw)
    fields = re.findall(r"(?im)^\.measure \w+ (\w+)", source)[1:]
    fields = fields[:fields.index("cell_id")]
    records = []
    for cell, (_, index, top, sha, reason) in zip(job["cells"], proofs, strict=True):
        mask = cell["mask"]
        result = dict(batch=path.name, circuit=index, topology=top, rows=len(mask),
                      designs=fingerprint(cell["ids"]), conditions=fingerprint(cell["conditions"]),
                      raw_sha256=sha, excluded=reason, missing=int(mask.sum()))
        if not reason:
            raw = pd.DataFrame(by_top[top], columns=fields, dtype=float)
            if len(raw) != len(mask):
                raise ValueError(f"missing source PVT at {path}")
            values = convert(test, raw, vd, pd.DataFrame(cell["sizes"]))
            if test in ("ota", "opamp"):
                values["gbw_hz"] = 10 ** (values.gain_db / 20) * values.bw_hz
            finite = np.isfinite(values[TARGETS[test].split()].to_numpy())
            result["finite_on_repeat"] = int((finite & mask).sum())
        records.append(result)
    return log, records


def split(cell, limit):
    for start in range(0, len(cell["ids"]), limit):
        yield {k: v if k == "top" else v[start:start + limit] for k, v in cell.items()}


def retries(fixtures, item, log, cases, level):
    path, job = item[:2]
    if all(c["excluded"] == "license" for c in cases):
        yield task(fixtures, path.with_name(path.name + "-retry"), job)
        return
    for cell, case in zip(job["cells"], cases, strict=True):
        if not case["excluded"]:
            continue
        if level == 2:
            # Give each remaining row its own launch, even after an earlier row timed out.
            for i, part in enumerate(split(cell, 1)):
                single = dict(job, cells=[part], gear=analysis_for(job["test"]) == "tran")
                new = path.with_name(f"{path.name}-retry{case['circuit']}-single{i}")
                yield task(fixtures, new, single)
            continue
        # Isolate hierarchical DUTs with common subcircuit names. Divide long or difficult sweeps.
        size = 512 if not level else 128
        if log["status"] == "timeout":
            size = 192 if not level else 48
            if job["test"] in ("opamp_step", "ldo_load", "ota_open") and job["pdk"] == "ihp_sg13g2":
                size = 48 if not level else 12
            elif job["test"] == "opamp_step":
                size = 112 if not level else 32
        elif len(cases) > 1 and not level and log["status"] == "failed":
            size = len(cell["ids"])
        for i, part in enumerate(split(cell, size)):
            new = path.with_name(f"{path.name}-retry{case['circuit']}-{i}")
            yield task(fixtures, new, dict(job, cells=[part]))


def coverage(jobs, complete):
    """Report designs and measurements separately when several benches cover the same geometry."""
    wanted = defaultdict(Counter)
    for job in jobs:
        for cell in job["cells"]:
            wanted[job["category"]].update(dict(zip(cell["ids"], cell["mask"].sum(axis=1), strict=True)))
    for kind, count in wanted.items():
        if any(complete[d] > n for d, n in count.items()):
            raise ValueError("duplicated source observations")
        yield dict(category=kind, designs=len(count), checked=sum(complete[d] > 0 for d in count),
                   checked_all=sum(complete[d] == n for d, n in count.items()), missing=sum(count.values()),
                   checked_values=sum(complete[d] for d in count), ids=fingerprint(sorted(count)))


def collect(args):
    f = Fixtures(REPO, sky_run=args.run_id)
    folder = REPO / "runs/hspice" / args.run_id
    folder.mkdir(exist_ok=True)
    jobs = list(plan(f))
    todo = list(initial_tasks(f, folder, jobs))
    random.Random(20261231).shuffle(todo)
    print(len(todo), "batches", sum(len(c["ids"]) for j in jobs for c in j["cells"]), "bench points",
          len({d for j in jobs for c in j["cells"] for d in c["ids"]}), "designs", flush=True)
    if args.dry_run:
        return
    if not args.verify:
        warmup(f, folder, "compile")
    logs, records = [], []
    complete = Counter()
    timeouts = (400, 600, 600, 240) if args.isolate else (400, 600, 600)
    for level, timeout in enumerate(timeouts):
        if not todo:
            break
        if not args.verify:
            run(todo, args.jobs, timeout)
        retry = []
        with ProcessPoolExecutor(args.readers) as pool:
            for item, (log, cases) in zip(todo, pool.map(check, todo), strict=True):
                logs.append(log)
                records.extend(cases)
                for case, cell in zip(cases, item[1]["cells"], strict=True):
                    if not case["excluded"]:
                        complete.update(dict(zip(cell["ids"], cell["mask"].sum(axis=1), strict=True)))
                if level + 1 < len(timeouts):
                    retry.extend(retries(f, item, log, cases, level))
        todo = retry
        print(len(todo), "retries", flush=True)
    logs, cases = pd.DataFrame(logs), pd.DataFrame(records)
    write(args.out, "attempts", logs)
    write(args.out, "cases", cases)
    write(args.out, "coverage", pd.DataFrame(coverage(jobs, complete)))
    print(cases[cases.excluded.eq("")][["rows", "missing", "finite_on_repeat"]].sum())


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run-id", required=True)
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--jobs", type=int, default=8)
    parser.add_argument("--readers", type=int, default=8)
    parser.add_argument("--dry-run", action="store_true")
    parser.add_argument("--verify", action="store_true")
    parser.add_argument("--isolate", action="store_true", help="run unresolved rows individually with Gear integration")
    args = parser.parse_args()
    if not args.run_id.isidentifier() or min(args.jobs, args.readers) < 1:
        parser.error("use a plain identifier and positive jobs")
    collect(args)
