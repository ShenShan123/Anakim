"""Tune missing release cells with isolated HSPICE circuits and reversible sizing sweeps."""

import argparse
from collections import defaultdict
from concurrent.futures import ThreadPoolExecutor, as_completed
import json
from pathlib import Path
import random
import re
import subprocess
import time

import pandas as pd

from port_topologies import REPO, Fixtures, TEMPS, key, warmup
from check_extension_waves import measured_trace
from anakim.dataset.files import read
from anakim.pdk.catalog import digest
from anakim.performance import benchmarks, radio
from anakim.simulation.benchmarks import solver_deck
from anakim.simulation.performance import finer, ramp_limits, swing_only
from anakim.simulation.qualification import write_json
from anakim.simulation.optimization import bind_lengths
from anakim.simulation.screen import check_sizes, grids
from anakim.simulation.sweep import invoke, render_sweep

AUDIT = REPO / "docs/dataset/ports"
CELL = ["category", "topology", "pdk"]


def refine(kind, top, kit, fields, previous):
    """Retest the strongest broad setting, then explore nearby and distant legal settings."""
    parent = json.loads(previous[0].sizing)
    seen = {tuple(json.loads(r.sizing)[k] for k in fields) for r in previous}
    grid, bias = grids(REPO, kind, kit, fields)
    rng = random.Random(key([top, kit, 20261231]))
    sizes = [parent]
    count = 3 if previous[0].limits_passed == 3 else 10
    if kind in ("opamp", "ldo"):
        count = 16
    elif kind in radio.METRICS or kind == "tuning":
        count = 4
    elif kind in ("samplebank", "lcstage", "clockbank") and previous[0].working < 2:
        count = 5
    elif kind not in benchmarks.RESPONSE:
        count = 12
    variable = [k for k in fields if k == "vb" or len(grid[k]) > 1]
    for attempt in range(1000):
        if len(sizes) == count:
            break
        values = parent.copy()
        near = attempt % 2 == 0
        for k in rng.sample(variable, 1 if near else len(variable)):
            if k == "vb":
                lo, hi = bias
                if near:
                    lo, hi = max(lo, parent[k] - .06), min(hi, parent[k] + .06)
                values[k] = round(rng.uniform(lo, hi), 6)
            else:
                choices = grid[k]
                if near:
                    idx = choices.index(parent[k])
                    choices = choices[max(idx - 2, 0):idx + 3]
                values[k] = rng.choice(choices)
        token = tuple(values[k] for k in fields)
        if token not in seen:
            sizes.append(values)
            seen.add(token)
    check_sizes(REPO, kind, kit, fields, sizes)
    if len(sizes) < 2:
        raise ValueError(f"no new sizing for {top} on {kit}")
    return sizes


def focus_rows(kind, top, kit, fields, previous, first):
    """Explore width ratios and the entire allowed bias interval without repeating the earlier draws."""
    grid, bias = grids(REPO, kind, kit, fields)
    sizes = grid["width"]
    rng = random.Random(key([top, kit, "ratios"]))
    pairs = [(a, b) for a in sizes for b in sizes]
    rng.shuffle(pairs)
    # Preserve a spread of drive ratios even when only part of the grid can be simulated.
    pairs.sort(key=lambda ab: ab[0] / ab[1])
    seen = {tuple(v[k] for k in fields) for v in [*first, *(json.loads(r.sizing) for r in previous)]}
    rows = []
    n = 24
    steps = list(range(n))
    rng.shuffle(steps)
    for i, level in enumerate(steps):
        w, m = pairs[int((i + rng.random()) * len(pairs) / n)]
        fraction = (level + rng.random()) / n
        vb = round(bias[0] + fraction * (bias[1] - bias[0]), 6)
        row = dict(width=w, mir=m, vb=vb)
        if tuple(row[k] for k in fields) not in seen:
            rows.append(row)
    check_sizes(REPO, kind, kit, fields, rows)
    return rows


def finalists(fixtures, audit):
    """Retest only registered, device-qualified alternatives for previously unsuccessful cells."""
    prior = pd.read_csv(audit / "status.csv.gz").set_index(CELL)
    for kind, circuits in read(REPO / "configs/spaces/finalists.json").items():
        for top, kits in circuits.items():
            for kit, sizes in kits.items():
                if pd.isna(prior.loc[(kind, top, kit), "sizing"]):
                    deck = bind_lengths(fixtures.deck(top, kit)[0], kind, top, kit)
                    fields = deck.split(".DATA candidates rid ")[1].splitlines()[0].split()
                    if any(set(row) != set(fields) for row in sizes):
                        raise ValueError(f"unbound finalist sizing for {top}")
                    yield dict(category=kind, pdk=kit, cells=[dict(top=top, sizes=sizes)], finalist=True)


def plan(fixtures, audit, *, existing=False, focus=False, finalist=False, unresolved=False, fine=False):
    if finalist:
        return list(finalists(fixtures, audit))
    pairs = pd.read_csv(audit / "coverage.csv.gz")
    missing = pairs[~pairs.measured][CELL]
    if fine:
        missing = pd.read_csv(audit / "fine.csv")
    elif unresolved:
        missing = pd.read_csv(audit / "unresolved.csv")
    elif existing or focus:
        prior = pd.read_csv(audit / "status.csv.gz")
        hits = prior.status.isin(["strict", "basic", "screen_only"])
        close = hits.groupby(prior.topology).transform("sum").ge(5)
        if existing:
            missing = prior[prior.measured & prior.sizing.isna() & (hits | close) & prior.tried.notna()][CELL]
        else:
            full = prior.status.eq("strict") | prior.screen_limits.eq("passed")
            short = full.groupby(prior.topology).transform("sum").between(1, 2)
            eligible = prior.category.isin(set(benchmarks.RESPONSE) - {"tuning"}) & ~prior.measured
            missing = prior[eligible & close & (~hits | (~full & short))][CELL]
    trials = missing.merge(pd.read_csv(audit / "trials.csv.gz"), validate="one_to_many")
    previous = defaultdict(list)
    for r in trials.sort_values(["working", "limits_passed", "original_working", "checked", "row"],
                                ascending=[False, False, False, False, True]).itertuples():
        previous[r.category, r.topology, r.pdk].append(r)
    groups = defaultdict(list)
    for kind, top, kit in missing.sort_values(CELL).itertuples(index=False, name=None):
        deck, fields, analysis = fixtures.deck(top, kit)
        measured_trace(deck, analysis)
        sizes = refine(kind, top, kit, fields, previous[kind, top, kit])
        if unresolved:
            # Isolate difficult designs under Gear integration with a short independent draw.
            sizes = sizes[:2]
        if focus:
            sizes = focus_rows(kind, top, kit, fields, previous[kind, top, kit], sizes)
        suffix = deck.split(".DATA candidates")[1]
        # Hierarchical schematics may share subcircuit names.
        unique = top if deck.count(".subckt ") != 1 else ""
        groups[kind, kit, suffix, unique].append(dict(top=top, sizes=sizes))
    jobs = []
    for (kind, kit, _, _), cells in groups.items():
        cap = 96 if kind in benchmarks.RESPONSE and not focus else 24
        if kind == "tuning" or kind in radio.METRICS:
            cap = 12
        for start in range(0, len(cells), cap):
            jobs.append(dict(category=kind, pdk=kit, cells=cells[start:start + cap]))
            if unresolved:
                jobs[-1]["gear"] = True
            if fine:
                jobs[-1]["fine"] = True
    return jobs


def template(fixtures, job, temp, mode, *, signal=None):
    """One active DUT and its own stimulus per .ALTER. Only the model cards and controls are common."""
    kind, kit = job["category"], job["pdk"]
    header = fixtures.headers[kit, temp][0]
    definitions, branches, changes = [], [], []
    for i, cell in enumerate(job["cells"], 1):
        top = cell["top"]
        deck, fields, analysis = fixtures.deck(top, kit, job.get("test"))
        if job.get("swing"):
            deck = ramp_limits(deck) if job["swing"] == "ramp" else swing_only(deck)
        elif job.get("solver"):
            deck = solver_deck(job["test"], deck, job["solver"])
        if job.get("finalist"):
            deck = bind_lengths(deck, kind, top, kit)
            fields = deck.split(".DATA candidates rid ")[1].splitlines()[0].split()
        end = f".ends {top}\n"
        body, remainder = deck.split(end)
        definitions.append(body + end)
        circuit, controls = remainder.split(".DATA candidates")
        if i == 1:
            shared = controls
        elif shared != controls:
            raise ValueError(f"different controls for {top}")
        branches.append((".if" if i == 1 else ".elseif") + f" (cellno == {i})\n" + circuit)
        rows = dict(enumerate(cell["sizes"], 1))
        if mode == "reverse":
            rows = dict(reversed(rows.items()))
        data = render_sweep(".DATA candidates rid " + " ".join(fields) + "\n.ENDDATA\n", rows)
        if i == 1:
            table = data
        else:
            changes.append(f".alter dut_{i}\n.param cellno={i}\n{data}")
    controls = shared.split(".ENDDATA\n")[1]
    if kind == "tuning":
        controls = re.sub(r"runlvl=\d delmax=\S+", "runlvl=6 delmax=20p", controls).replace(".tran 1n", ".tran 20p")
    options = ".option nomod numdgt=10 ingold=2\n"
    if analysis == "tran" and "pivot=" not in controls:
        options += ".option nopiv itl1=300 dv=0.1\n"
    if kind in benchmarks.RESPONSE and kind != "tuning":
        options += ".option itl5=50000\n"
    if job.get("fine"):
        if kind not in ("gainstage", "ldo", "opamp"):
            raise ValueError("this finer step is only for the 500 ns to 2 us step benches")
        controls = re.sub(r"runlvl=\d delmax=\S+", "runlvl=6 delmax=0.1n", controls)
        controls = re.sub(r"\.tran \S+ ", ".tran 0.1n ", controls)
    if job.get("pair"):
        options = options.replace("itl5=50000", "itl5=1000000").replace("itl1=300 dv=0.1", "itl1=500 dv=0.025 converge=1")
        if kind == "tuning":
            controls = finer(controls).replace(".tran 20p", ".tran 2p")
        else:
            controls = re.sub(r"runlvl=\d delmax=\S+", "runlvl=6 delmax=0.1n", controls)
            step = "2p" if kind == "currentport" else "0.1n"
            controls = re.sub(r"\.tran \S+ ", f".tran {step} ", controls)
    if job.get("disputed"):
        if kind == "transmitter":
            controls = controls.replace("delmax=3p pivot=1", "delmax=1p nopiv").replace(".tran 5p ", ".tran 1p ")
        else:
            controls = re.sub(r"runlvl=\d delmax=\S+", "runlvl=6 delmax=0.1n", controls)
            controls = re.sub(r"\.tran \S+ ", ".tran 0.1n ", controls)
    if job.get("trace"):
        controls = finer(controls)
        if kind == "tuning":
            controls = controls.replace(".tran 20p", ".tran 2p")
    if job.get("gear"):
        options = options.replace("itl5=50000", "itl5=150000")
        if "method=gear" not in controls:
            options += ".option method=gear\n"
    probes = f".measure {analysis} cell_id param='cellno'\n"
    if mode == "single":
        controls = controls.replace(" SWEEP DATA=candidates", "")
        for field in fields:
            probes += f".measure {analysis} used_{field} param='{field}'\n"
        if signal != "":
            probes += f".print {analysis} {signal or measured_trace(deck, analysis)[1]}\n"
    controls = re.sub(r"(?im)^\.end\s*$", "", controls).rstrip() + "\n"
    return (header + ".param cellno=1\n" + "".join(definitions + branches) + ".endif\n" + table
            + controls + options + probes + "".join(changes) + ".end\n")


def launch(path, source, timeout):
    """Never overwrite a prior attempt. Pin the complete netlist, including ordered .DATA rows."""
    pin = path / "attempt.json"
    deck = path / "deck.sp"
    if pin.exists():
        info = read(pin)
        if deck.read_text() != source or info["deck"] != digest(deck):
            raise ValueError(f"changed deck at {path}")
        return info
    path.mkdir()
    deck.write_text(source)
    start = time.monotonic()
    status = "completed"
    try:
        invoke(["hspice", "-i", "deck.sp", "-o", "result"], path, source, timeout)
    except subprocess.TimeoutExpired:
        status = "timeout"
    except subprocess.CalledProcessError:
        status = "failed"
    log = path / "result.lis"
    info = dict(status=status, seconds=round(time.monotonic() - start, 3), deck=digest(deck),
                log=digest(log) if log.exists() else "")
    write_json(pin, info)
    return info


def collect(args):
    fixtures = Fixtures(REPO, sky_run=args.run_id)
    folder = REPO / "runs/hspice" / args.run_id
    folder.mkdir(parents=True, exist_ok=True)
    pin = folder / "draw.json"
    jobs = planned_jobs(fixtures, args)
    if pin.exists():
        if read(pin) != jobs:
            raise ValueError("changed tuning plan")
    else:
        write_json(pin, jobs)
    print(len(jobs), "batches", sum(len(j["cells"]) for j in jobs), "cells",
          sum(len(c["sizes"]) for j in jobs for c in j["cells"]), "settings", flush=True)
    if args.dry_run:
        for job in jobs:
            template(fixtures, job, 25, "forward")
        return
    if any(j["pdk"] == "ihp_sg13g2" for j in jobs):
        warmup(fixtures, folder, "compile")
    todo = [(i, j, t) for i, j in enumerate(jobs) for t in TEMPS]
    random.Random(20261231).shuffle(todo)
    with ThreadPoolExecutor(args.jobs) as pool:
        tasks = {}
        for i, job, temp in todo:
            tag = f"forward-{i}-{temp}"
            source = template(fixtures, job, temp, "forward")
            timeout = 480 if job.get("disputed") else 150
            tasks[pool.submit(launch, folder / tag, source, timeout)] = tag
        for n, task in enumerate(as_completed(tasks), 1):
            info = task.result()
            if info["status"] != "completed" or n % 50 == 0:
                print(n, len(tasks), tasks[task], info["status"], info["seconds"], flush=True)


def options(description):
    parser = argparse.ArgumentParser(description=description)
    parser.add_argument("--run-id", required=True)
    parser.add_argument("--audit", type=Path, default=AUDIT)
    parser.add_argument("--jobs", type=int, default=8)
    population = parser.add_mutually_exclusive_group()
    population.add_argument("--search", type=Path, help="frozen sizing roster from search_ports.py")
    population.add_argument("--fine", action="store_true", help="repeat disputed steps at 100 ps")
    population.add_argument("--unresolved", action="store_true", help="recheck incomplete primary sweeps")
    population.add_argument("--finalists", action="store_true", help="registered alternate channel lengths")
    population.add_argument("--focus", action="store_true", help="additional ratios for topologies close to qualification")
    population.add_argument("--existing", action="store_true", help="revisit measured gaps near seven-kit coverage")
    return parser


def planned_jobs(fixtures, args):
    if args.search:
        from search_ports import search_jobs
        return search_jobs(fixtures, args.search, args.audit)
    return plan(fixtures, args.audit, existing=args.existing, focus=args.focus,
                finalist=args.finalists, unresolved=args.unresolved, fine=args.fine)


if __name__ == "__main__":
    parser = options(__doc__)
    parser.add_argument("--dry-run", action="store_true")
    args = parser.parse_args()
    if not args.run_id.isidentifier() or args.jobs < 1:
        parser.error("expected a plain identifier and a positive job count")
    collect(args)
