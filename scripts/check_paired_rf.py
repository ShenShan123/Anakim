"""Repeat training-only PA and transmitter measurements at 1 ps and 0.5 ps step limits."""

import argparse
from concurrent.futures import ThreadPoolExecutor
import os
from pathlib import Path
import sys

import pandas as pd

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.files import read
from anakim.simulation.benchmarks import PAIRED, prepare
from anakim.simulation.performance import check_response_labels, collect, disputed, finer, floor
from anakim.simulation.qualification import write_json


def check(folder, task):
    test, group, params, rows, deck, _, point = task
    top, kit, _, temp, vd = group
    train = rows[rows.split.eq("train")]
    if temp == 25:
        index = train.index[2]
    elif top == "ai_transmitter" and kit == "asap7":
        index = train.index[15]  # One of the cold batches that was sensitive to sweep order.
    else:
        index = (train.width * train.vb).idxmax()
    block = train.loc[[index]]
    readings = []
    for label, text in (("base", deck), ("fine", finer(deck))):
        if "cshunt=10f" not in text or ("delmax=1p" if label == "base" else "delmax=0.5p") not in text:
            raise ValueError("unexpected RF fixture")
        path = folder / label
        path.mkdir(exist_ok=True)
        collect(path, test, group, params, block, text, index, False)
        batch = f"{top}-{kit}-{group[2]}-{temp}-{index}-functional-batch"
        attempt = read(path / batch / "attempt.json")
        readings.append(attempt["results"]["1"])
    base, fine = readings
    tolerances = {k: floor(k, test) for k in base.keys() | fine.keys()}
    bad = disputed(base, fine, tolerances)
    if bad:
        raise ValueError(f"timestep-dependent {group} {bad}")
    check_response_labels(test, vd, {1: base}, {1: fine})
    return [dict(topology=top, pdk=kit, temperature_c=temp, design_id=train.loc[index, "design_id"],
                 condition_id=point["condition_id"], probe=k, step_1ps=base[k], step_half_ps=fine[k],
                 abs_tolerance=tolerances[k], rel_tolerance=.001) for k in sorted(base)]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run-id", required=True)
    parser.add_argument("--jobs", type=int, default=4)
    args = parser.parse_args()
    if args.jobs < 1 or not args.run_id or Path(args.run_id).name != args.run_id or args.run_id == "..":
        parser.error("use a new run ID and positive worker count")
    work = Path(os.environ.get("ANAKIM_WORKDIR") or REPO).resolve()
    folder, tasks, pins, _ = prepare(REPO, work, args.run_id, False, space=PAIRED)
    selected = [t for t in tasks if t[0] in ("pa_functional", "transmitter_functional") and t[1][3] in (-40, 25)]
    if len(selected) != 8:
        raise ValueError("incomplete train-only RF checks")
    write_json(folder / "inputs.json", pins)
    with ThreadPoolExecutor(args.jobs) as pool:
        parts = pool.map(lambda t: check(folder, t), selected)
        pd.DataFrame([r for part in parts for r in part]).to_csv(folder / "checks.csv", index=False)


if __name__ == "__main__":
    main()
