"""Compare a one-capacitor retune and extra observation time on matched SKY130 training pairs."""

import argparse
from concurrent.futures import ThreadPoolExecutor
import os
from pathlib import Path
import re
import sys

import pandas as pd

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.phases import Dataset
from anakim.dataset.release import read
from anakim.pdk.catalog import inventory
from anakim.simulation.performance import (agrees, clean, finer, floor, groups, header, optional,
                                           raised_gmin, replay, template)
from anakim.simulation.qualification import write_json
from anakim.simulation.range_check import cards_for
from anakim.simulation.sweep import render_sweep, simulate


def timing(samples, field, latest, measured):
    """Only compare delays with the original record inside the specified stimulus window."""
    readings = [{field: s[field]} if field in s else {} for s in samples]
    for item in readings:
        value = item.get(field, float("nan"))
        if pd.notna(measured) != (-1e-10 <= value <= latest):
            return "unstable"
    if not all(agrees(readings[0], s, {field: floor(field)}) for s in readings[1:]):
        return "unstable"
    if not readings[0]:
        return "absent"
    if pd.notna(measured):
        return "in_window"
    return "late" if readings[0][field] > latest else "early"


def check(folder, key, params, pairs, deck):
    top, pdk, corner, temp, _ = key
    # The last reset release remains at 80.1 ns. No following edge can trigger the measurement.
    deck = deck.replace(".tran 0.05n 130n", ".tran 0.05n 580.1n").replace(
        ".end\n", ".measure tran peak max v(op,om) from=80n to=580.1n\n.end\n")
    fields = re.findall(r"^\.measure tran (\w+)", deck, re.M)[1:]
    ids = dict(enumerate(pairs[["design_id", "condition_id"]].to_dict("records"), 1))
    rows = dict(enumerate(pairs[params].to_dict("records"), 1))
    results = {i: [] for i in rows}
    for setting, base in (("base", deck), ("fine", finer(deck))):
        for mode, batch in (("batch", rows), ("reverse", dict(reversed(rows.items()))), ("single", {1: rows[1]})):
            path = folder / f"{top}-{corner}-{temp}-{setting}-{mode}"
            source = render_sweep(base, batch)
            if not path.exists():
                attempt = simulate(path, "hspice", source, batch, fields, temp, "tran", ids, optional(source))
                write_json(path / "attempt.json", attempt)
            raw = replay(path, source, batch, fields, temp, "tran", ids, optional(source))
            if clean(path, batch) != set(batch) or raised_gmin(path):
                raise ValueError(f"unexpected solver change in {path}")
            for i, values in raw.items():
                results[i].append(values)
    for i, samples in results.items():
        row = pairs.iloc[i-1]
        yield dict(run_id=folder.name, topology=top, pdk=pdk, corner=corner, temperature_c=temp,
                   design_id=row.design_id, width=row.width, rtk=row.rtk, rlk=row.rlk, cff=row.cff,
                   large=timing(samples, "large_s", 39.9e-9, row.delay_s),
                   small=timing(samples, "small_s", 49.9e-9, row.delay_small_s))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run-id", required=True)
    parser.add_argument("--jobs", type=int, default=4)
    args = parser.parse_args()
    if not args.run_id or Path(args.run_id).name != args.run_id or args.run_id == ".." or args.jobs < 1:
        parser.error("use a plain run ID and a positive job count")
    work = Path(os.getenv("ANAKIM_WORKDIR") or REPO).resolve()
    folder = work / "runs/hspice" / args.run_id
    ds = Dataset("phase5", work / "data/releases")
    models, roots = inventory(REPO, read(REPO / "configs/pilot.json"), spice_only=True)
    times = ds.table("comparator", ["delay_s", "delay_small_s"])
    with ThreadPoolExecutor(args.jobs) as pool:
        jobs = []
        for key, params, rows in groups(ds, REPO, "comparator_edges", ["sky130"]):
            top, kit, corner, temp, vd = key
            if top not in ("p_latch", "equalized_latch"):
                continue
            train = rows[rows.split.eq("train") & rows.cff.isin([2, 256])]
            controls = ["width", "rtk", "rlk"]
            matched = train[train.groupby(controls).cff.transform("size").eq(2)]
            pairs = matched.sort_values(controls + ["cff"], ascending=[False, True, False, True]).iloc[:48]
            if len(pairs) != 48 or not pairs.groupby(controls).cff.nunique().eq(2).all():
                raise ValueError(f"unmatched pairs in {top}")
            path = work / "data/sources" / args.run_id / f"{kit}-{corner}-{temp}"
            lines = cards_for(kit, corner, models, roots, path, path.exists())
            deck = template(REPO, "comparator_edges", key, models[kit], header(kit, corner, temp, vd, lines))
            jobs.append(pool.submit(list, check(folder, key, params, pairs.join(times), deck)))
        report = pd.DataFrame([r for task in jobs for r in task.result()])
    report.to_csv(folder / "latch-window.csv", index=False)
    print(report.groupby(["topology", "corner", "cff", "small"]).size().to_string())


if __name__ == "__main__":
    main()
