"""Run companion benches for incomplete port designs with independent numerical checks."""

import argparse
from collections import defaultdict
import json
from pathlib import Path
import re

import pandas as pd

from tune_ports import CELL, REPO, TEMPS, Fixtures, bind_lengths, read, template, warmup, write_json
from report_tuning import run
from anakim.dataset.performance import FINAL_TARGETS, ONCE
from anakim.performance import arrays
from anakim.simulation.benchmarks import tests
from anakim.simulation.analog_extension import TEMPERATURES
from anakim.simulation.git_circuits import primary
from anakim.simulation.performance import NOMINAL, finer


def partial(folder):
    """Count only eligible blanks. Carry sizing directly from the selected port design."""
    manifest = read(folder / "manifest.json")
    cells = pd.read_csv(folder / "cells.csv.gz").set_index("candidate_id")
    for file in sorted((folder / "ports").glob("*.csv.gz")):
        kind = file.name.split(".")[0]
        rows = pd.read_csv(file, float_precision="round_trip")
        missing = rows[list(FINAL_TARGETS[kind])].isna()
        for field in set(ONCE).intersection(missing):
            missing[field] &= rows.temperature_c.eq(25)
        for design, frame in rows[missing.groupby(rows.design_id).transform("any").any(axis=1)].groupby("design_id"):
            fields = ["topology", "pdk", *manifest["variables"][kind]]
            values, = frame[fields].drop_duplicates().to_dict("records")
            cell = cells.loc[design]
            if (len(frame) != 3 or set(frame.temperature_c) != set(TEMPS) or kind != cell.category
                    or values != dict(topology=cell.topology, pdk=cell.pdk, **json.loads(cell.sizing))):
                raise ValueError(f"inconsistent partial design {design}")
            yield dict(category=kind, design_id=design, topology=cell.topology, pdk=cell.pdk,
                       sizing=cell.sizing, finalist=cell.source == "finalists", missing=int(missing.loc[frame.index].sum().sum()))


def companion_tests(kind):
    if kind in arrays.SPAN:
        return [kind + "_port"]
    return [t for t in tests(kind) if t != primary(kind)]


def batches(fixtures, roster):
    groups = defaultdict(list)
    for row in roster.sort_values(CELL).itertuples():
        kind, top, kit = row.category, row.topology, row.pdk
        for test in companion_tests(kind):
            deck, fields, _ = fixtures.deck(top, kit, test)
            if row.finalist:
                deck = bind_lengths(deck, kind, top, kit)
                fields = deck.split(".DATA candidates rid ")[1].splitlines()[0].split()
            params = json.loads(row.sizing)
            unique = top if deck.count(".subckt ") != 1 else ""
            groups[kind, kit, test, row.finalist, deck.split(".DATA candidates")[1], unique].append(
                dict(top=top, design_id=row.design_id, sizes=[{k: params[k] for k in fields}]))
    for (kind, kit, test, finalist, _, _), cells in groups.items():
        cap = 12 if test in ("opamp_step", "ldo_load") else 48
        for start in range(0, len(cells), cap):
            yield dict(category=kind, pdk=kit, test=test, finalist=finalist, cells=cells[start:start + cap])


# A probe in the output response for tests that only measure crossings or internal signals.
EXTRA = {"adc_ramp": ("v(out)", "1m"), "comparator_edges": ("v(op,om)", "45n"),
         "delay": ("v(out)", "11n"), "delay_edges": ("v(out)", "350n"),
         "ldo_loop": ("vm(out)", "1"), "bandgap_noise": ("vm(out)", "1k"),
         "ldo_noise": ("vm(out)", "1k"), "differential_noise": ("vm(op,om)", "1k")}


def probe(test, deck):
    """Select a directly reconstructible reading on each independent trace."""
    if test in EXTRA:
        signal, at = EXTRA[test]
        return "wave_check", signal, "find", at, at
    if test == "bandgap_temp":
        return "ref_mean", "v(out)", "avg", "-40", "125"
    if test in ("opamp_range", "ldo_supply", "bandgap_supply", "sensor_line", "differential_range"):
        hit = re.search(r"(?m)^\.measure dc s20 find (\S+) at=(\S+)", deck)
        return "s20", hit[1], "find", hit[2], hit[2]
    avg = re.search(r"(?m)^\.measure tran (\w+) avg (\S+) from=(\S+) to=(\S+)", deck)
    if avg:
        return avg[1], avg[2], "avg", avg[3], avg[4]
    hit = re.search(r"(?m)^\.measure \w+ (\w+) find (\S+) at=(\S+)", deck)
    return hit[1], hit[2], "find", hit[3], hit[3]


def companion(fixtures, job, temp, mode, *, output_probe=False):
    test = job["test"]
    deck, _, analysis = fixtures.deck(job["cells"][0]["top"], job["pdk"], test)
    trace = ("v_pos", "v(pos)", "find", "1", "1") if job.get("swing") else probe(test, deck)
    if job.get("ramp"):
        source = template(fixtures, job, 25, "single", signal=trace[1])
        if source.count(".temp 25\n") != 1:
            raise ValueError("missing nominal temperature setting")
        source = source.replace(".temp 25\n", f".temp {temp}\n")
    else:
        source = template(fixtures, job, temp, "single", signal=trace[1])
    if test in EXTRA:
        source = source.replace(f".print {analysis}", f".measure {analysis} wave_check find {trace[1]} at={trace[3]}\n.print {analysis}")
    if test == "ldo_loop" and not output_probe:
        source = source.replace(".print ac vm(out)", ".print ac lstb(db)")
        trace = ("loop_db", "lstb(db)", "find", "1", "1")
    if test in ("opamp_step", "ldo_load"):
        source = source.replace("runlvl=5", "runlvl=6 delmax=1n")
        source = re.sub(r"\.tran \S+ ", ".tran 1n ", source)
    if mode == "check":
        if analysis == "tran":
            source = finer(source)
            source = re.sub(r"\.tran ([\d.]+)", lambda m: f".tran {float(m[1]) / 2:g}", source)
        else:
            source = source.replace(".endif\n", ".endif\n.option dv=0.025\n").replace(" dv=0.1\n", " dv=0.025\n")

    def scale(value):
        for unit, multiplier in (("meg", 1e6), ("k", 1e3), ("m", 1e-3), ("u", 1e-6), ("n", 1e-9), ("p", 1e-12)):
            if value.endswith(unit):
                return float(value.removesuffix(unit)) * multiplier
        return float(value)
    return source, (*trace[:3], scale(trace[3]), scale(trace[4]))


def tasks(fixtures, root, jobs):
    for i, job in enumerate(jobs):
        temps = (25,) if job["test"] in NOMINAL else TEMPS
        if job["test"] == "bandgap_start":
            temps = (*temps, *TEMPERATURES)
        for n, temp in enumerate(temps):
            for mode in ("primary", "check"):
                case = job if mode == "primary" else dict(job, cells=job["cells"][::-1])
                ramp = n >= len(TEMPS)
                if ramp:
                    case = dict(case, ramp=True)
                tag = "ramp-" if ramp else ""
                path = root / f"{tag}{mode}-{i}-{temp}"
                # Replay the rejected output probes from the first collection. New runs trace loop gain.
                old = path / "deck.sp"
                legacy = job["test"] == "ldo_loop" and old.exists() and ".print ac vm(out)" in old.read_text()
                source, trace = companion(fixtures, case, temp, mode, output_probe=legacy)
                vd = fixtures.headers[job["pdk"], 25 if ramp else temp][2]
                yield path, case, temp, mode, source, trace, vd


def main(args):
    if args.catalog:
        roster = pd.DataFrame(partial(args.catalog))
        for path in args.exclude:
            if not roster.empty:
                roster = roster[~roster.design_id.isin(pd.read_csv(path).design_id)]
        if roster.empty:
            print("No further partial designs.")
            return
        args.out.mkdir(exist_ok=True, parents=True)
        roster.to_csv(args.out / "designs.csv", index=False)
    else:
        roster = pd.read_csv(args.out / "designs.csv")
    fixtures = Fixtures(REPO, sky_run=args.run_id)
    root = REPO / "runs/hspice" / args.run_id
    root.mkdir(exist_ok=True)
    jobs = list(batches(fixtures, roster))
    pin = root / "draw.json"
    if pin.exists() or args.verify:
        if read(pin) != jobs:
            raise ValueError("changed design or bench roster")
    else:
        write_json(pin, jobs)
    if args.tighten:
        from report_companions import tighten
        return tighten(fixtures, root, jobs, roster, args)
    todo = list(tasks(fixtures, root, jobs))
    print(len(roster), "partial designs", roster.missing.sum(), "blanks", len(todo), "runs", flush=True)
    if args.dry_run:
        return
    if not args.verify:
        if any(j["pdk"] == "ihp_sg13g2" for j in jobs):
            warmup(fixtures, root, "compile")
        run(todo, args.jobs, 210)
    from report_companions import report
    report(fixtures, todo, args)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run-id", required=True)
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--catalog", type=Path, help="freeze designs from an unsupplemented unified catalog")
    parser.add_argument("--exclude", type=Path, nargs="+", default=[], help="already tested designs.csv")
    parser.add_argument("--jobs", type=int, default=8)
    parser.add_argument("--readers", type=int, default=6)
    parser.add_argument("--tighten", action="store_true", help="resolve disagreements on finer grids")
    parser.add_argument("--dry-run", action="store_true")
    parser.add_argument("--verify", action="store_true")
    args = parser.parse_args()
    if not args.run_id.isidentifier() or min(args.jobs, args.readers) < 1 or args.verify and args.catalog:
        parser.error("use plain run IDs, positive jobs and the frozen roster for replay")
    main(args)
