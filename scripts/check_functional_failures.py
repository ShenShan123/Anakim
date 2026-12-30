"""Recheck every failed hot-corner training observation in the repair campaign as a finer singleton."""

import argparse
from concurrent.futures import ThreadPoolExecutor
import os
from pathlib import Path
import re
import sys

import pandas as pd

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.extension import appended_rows
from anakim.dataset.phases import Dataset
from anakim.design.transient import measure_names
from anakim.pdk.catalog import digest
from anakim.performance.benchmarks import response
from anakim.simulation.benchmarks import prepare
from anakim.simulation.functional import SPACE
from anakim.simulation.performance import clean, finer, optional, raised_gmin, replay
from anakim.simulation.qualification import write_json
from anakim.simulation.sweep import render_sweep, simulate

SIGNALS = {"tuning": ["ripple_v"], "receiver": ["tone1_v", "tone2_v"],
           "transmitter": ["output_rms_lo_v", "output_rms_hi_v"]}


def recheck(folder, task, failed, verify):
    _, (top, _, corner, temp, vd), params, batch, deck, _, point = task
    kind = point["circuit_class"]
    results = []
    for row in failed.itertuples():
        idx, = batch.index[batch.design_id.eq(row.design_id) & batch.condition_id.eq(row.condition_id)]
        rid = int(idx) + 1
        values = {rid: batch.loc[[idx], params].to_dict("records")[0]}
        ids = {rid: dict(design_id=row.design_id, condition_id=row.condition_id)}
        trial = render_sweep(finer(deck), values)
        path = folder / f"{top}-{corner}-{rid}"
        args = (trial, values, measure_names(trial), temp, "tran", ids, optional(trial))
        if not verify:
            write_json(path / "attempt.json", simulate(path, "hspice", *args))
        actual = replay(path, *args)
        if set(values) != clean(path, values) or raised_gmin(path):
            raise ValueError(f"solver changed the operating point in {path}")
        refined = response(kind, pd.DataFrame([actual[rid]]), vd).iloc[0]
        for metric in SIGNALS[kind]:
            results.append(dict(topology=top, run_id=folder.name, batch_id=path.name, row_id=rid, **ids[rid],
                                metric=metric, original=getattr(row, metric), refined=refined[metric],
                                functional=refined.functionality, listing_sha256=digest(path / "result.lis"),
                                raw_sha256=digest(path / "result.mt0")))
    return results


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run-id", required=True)
    parser.add_argument("--jobs", type=int, default=3)
    parser.add_argument("--verify", action="store_true")
    args = parser.parse_args()
    if args.jobs < 1 or not re.fullmatch(r"[\w-]+", args.run_id):
        parser.error("use a plain run ID and positive job count")
    work = Path(os.getenv("ANAKIM_WORKDIR") or REPO).resolve()
    ds = Dataset("phase5", work / "data/releases")
    parent = ds.manifest["extension"]["functional_parent"]["tables"]
    folder, tasks, _, _ = prepare(REPO, work, args.run_id, False, replay=args.verify, space=SPACE)
    cases = []
    for kind in SIGNALS:
        rows = appended_rows(ds.file(kind), parent,
                             until=ds.manifest["extension"].get("reliability_parent", {}).get("tables"))
        failed = rows[rows.functionality.eq("nonfunctional")]
        if failed.empty or not (failed.corner.eq("SS") & failed.split.eq("train")).all():
            raise ValueError(f"unexpected failure population for {kind}")
        task, = [t for t in tasks if t[1][2] == "SS" and t[0] == kind + "_functional"]
        cases.append((task, failed))
    with ThreadPoolExecutor(args.jobs) as pool:
        tables = pool.map(lambda case: recheck(folder, *case, args.verify), cases)
        report = pd.DataFrame(r for table in tables for r in table)
    path = folder / "summary.csv"
    if not args.verify:
        report.to_csv(path, index=False)
    pd.testing.assert_frame_equal(report, pd.read_csv(path, float_precision="round_trip"), check_exact=True)
    print(report[["topology", "metric", "original", "refined", "functional"]].to_string(index=False))


if __name__ == "__main__":
    main()
