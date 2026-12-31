"""Screen every unmeasured or nonworking training cell over the seven calibrated processes."""

import argparse
from collections import defaultdict
from concurrent.futures import ThreadPoolExecutor, as_completed
from pathlib import Path
import re
import sys

import pandas as pd

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.files import read
from anakim.dataset.ota import key
from anakim.performance import benchmarks
from anakim.simulation.qualification import write_json
from anakim.simulation.screen import Fixtures, SolveError, TEMPS, check_sizes, draw, grids, measure
from check_extension_waves import measured_trace


def capacity(kind):
    # Only flat templates with the same controls can share a transient solve.
    if kind in benchmarks.RESPONSE:
        return 96
    if kind in ("opamp", "ldo"):
        return 16
    if kind in ("rfstage", "voltageamp", "mixer"):
        return 12
    return 1


def combine(fixtures, names, kit):
    """Isolate sources and loads in private subcircuits. Only sizing parameters and ground are shared."""
    deck, params, analysis = fixtures.deck(names[0], kit)
    if len(names) == 1:
        return deck, params, analysis
    bodies, probes = [], []
    for i, top in enumerate(names):
        source, fields, mode = fixtures.deck(top, kit)
        if mode != "tran" or fields != params or source.count(".subckt ") != 1:
            raise ValueError(f"incompatible bench {top}")
        end = ".ends " + top + "\n"
        dut, fixture = source.split(end)
        circuit, controls = fixture.split(".DATA candidates")
        if controls != deck.split(".DATA candidates")[1]:
            raise ValueError(f"changed transient controls {top}")
        bodies.append(f"{dut}{end}.subckt bench{i} dummy\n{circuit}.ends bench{i}\nXf{i} 0 bench{i}\n")
        for name, expr in re.findall(r"(?m)^\.measure tran (\w+) (.+)$", controls):
            if name == "row_id":
                continue
            # Tone references are defined after .ENDDATA and are common to the fixtures.
            expr = re.sub(r"\b([vi])\((?!ref\w+\))", rf"\1(xf{i}.", expr)
            probes.append(f".measure tran a{i}_{name} {expr}")
    prefix = controls.split(".measure tran row_id")[0]
    return ("".join(bodies) + ".DATA candidates" + prefix + ".measure tran row_id param='rid'\n"
            + "\n".join(probes) + "\n.end\n", params, analysis)


def search_rows(kind, kit, names, params):
    if kind in benchmarks.RESPONSE:
        grid, bias = grids(REPO, kind, kit, params)
        sizes = grid["width"]
        lo, hi = bias
        return [dict(width=sizes[w], mir=sizes[m], vb=round(lo + t * (hi - lo), 6))
                for w, m, t in [(7, 7, 1), (7, 0, 0), (0, 7, 1), (3, 4, .5), (0, 0, .25), (6, 2, .75)]]
    n = 12 if kind in ("opamp", "ldo") else 4 if kind in benchmarks.METRICS else 8
    return draw(REPO, kind, names, kit, params, n, 20261230)


def plan(fixtures, pairs):
    gaps = pairs[~pairs.measured | pairs.train_working.eq(0)]
    groups = defaultdict(list)
    for row in gaps.itertuples():
        source = fixtures.deck(row.topology, row.pdk)[0]
        suffix = source.split(".DATA candidates")[1]
        groups[row.category, row.pdk, suffix].append(row.topology)
    jobs = []
    for (kind, kit, _), names in sorted(groups.items()):
        width = capacity(kind)
        for start in range(0, len(names), width):
            tops = sorted(names)[start:start + width]
            deck, params, analysis = combine(fixtures, tops, kit)
            measured_trace(deck, analysis)
            sizes = search_rows(kind, kit, tops, params)
            check_sizes(REPO, kind, kit, params, sizes)
            jobs.append(dict(category=kind, pdk=kit, names=tops, sizes=sizes))
    if sum(len(j["names"]) for j in jobs) != len(gaps):
        raise ValueError("lost a target cell")
    return jobs


def solve(fixtures, folder, job, temp, verify, *, suffix="", controls=""):
    kit, names = job["pdk"], job["names"]
    deck, _, analysis = combine(fixtures, names, kit)
    prefix, corner, vd = fixtures.headers[kit, temp]
    name, signal, mode, start, end = measured_trace(deck, analysis)
    deck = re.sub(r"(?im)^\.end\s*$", f".option numdgt=10 ingold=2\n.print {analysis} {signal}\n.end\n", deck)
    rows = dict(enumerate(job["sizes"], 1))
    if controls:
        deck = deck.replace(".ENDDATA\n", f".ENDDATA\n.option {controls}\n")
    path = folder / f"{names[0]}-{kit}-{temp}{suffix}"
    if len(names) > 1 and job["category"] in ("mixer", "voltageamp", "rfstage"):
        if path.is_dir() and re.search(r"v\(xf\d+\.ref\w+\)", (path / "deck.sp").read_text()):
            path = path.with_name(path.name + "-tones")
    if path.is_dir() and not (path / "attempt.json").exists():
        path = path.with_name(path.name + "-resume")
    raw, clean, proof = measure(path, prefix + deck, rows, temp, analysis, key(names), kit, verify=verify,
                                timeout=240 if controls else None)
    return raw, clean, dict(proof, temperature_c=temp, corner=corner, vdd_v=vd, pdk=kit,
                            metric=name, mode=mode, signal=signal, start=start, end=end)


def warmup(fixtures, folder, tag):
    """Compile the IHP library on a small standalone circuit before starting parallel jobs."""
    job = dict(category="gainstage", names=["gap_at_0009"], pdk="ihp_sg13g2",
               sizes=search_rows("gainstage", "ihp_sg13g2", [], ["width", "mir", "vb"])[:2])
    index = 0
    while (folder / f"gap_at_0009-ihp_sg13g2-25-{tag}{index}").exists():
        index += 1
    solve(fixtures, folder, job, 25, False, suffix=f"-{tag}{index}")


def run(args):
    fixtures = Fixtures(REPO, sky_run=args.run_id)
    folder = REPO / "runs/hspice" / args.run_id
    folder.mkdir(parents=True, exist_ok=True)
    jobs = plan(fixtures, pd.read_csv(args.audit / "coverage.csv.gz"))
    pin = folder / "draw.json"
    if pin.exists() or args.verify:
        if read(pin) != jobs:
            raise ValueError("changed sweep plan")
    else:
        write_json(pin, jobs)
    print(len(jobs), "batches per PVT", sum(len(j["names"]) for j in jobs), "cells",
          sum(len(j["names"]) * len(j["sizes"]) for j in jobs), "trials", key(jobs), flush=True)
    if args.dry_run:
        return
    # The first IHP run compiles the Verilog-A library under a process-wide lock.
    # Use a small standalone circuit so hard convergence cases cannot block the queue.
    if not args.verify:
        warmup(fixtures, folder, "compile")
    indices = [i for i, job in enumerate(jobs) if args.pool == "all"
               or (len(job["names"]) <= 12) == (args.pool == "small")]
    indices.sort(key=lambda i: (-len(jobs[i]["names"]), jobs[i]["names"][0]))
    failures = []
    with ThreadPoolExecutor(args.jobs) as pool:
        futures = {pool.submit(solve, fixtures, folder, jobs[i], t, args.verify): (i, t)
                   for i in indices for t in TEMPS}
        for n, future in enumerate(as_completed(futures), 1):
            try:
                future.result()
            except SolveError as exc:
                print(futures[future], exc, flush=True)
                failures.append(futures[future])
            if n % 60 == 0:
                print(n, "of", len(futures), "processed,", len(failures), "failed", flush=True)
    if failures:
        print(len(failures), "batches require isolation by report_ports.py")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run-id", required=True)
    parser.add_argument("--audit", type=Path, required=True)
    parser.add_argument("--jobs", type=int, default=8)
    parser.add_argument("--pool", choices=("all", "small", "large"), default="all")
    parser.add_argument("--dry-run", action="store_true")
    parser.add_argument("--verify", action="store_true")
    args = parser.parse_args()
    if not args.run_id.isidentifier() or args.jobs < 1:
        parser.error("expected a plain identifier and a positive job count")
    run(args)
