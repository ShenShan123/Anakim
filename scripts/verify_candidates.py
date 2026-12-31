"""Verify engineering choices with an independent single run and a printed waveform at every PVT."""

import argparse
from concurrent.futures import ThreadPoolExecutor, as_completed
import json
from pathlib import Path
import re
import sys

import numpy as np
import pandas as pd

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.ota import key
from anakim.dataset.specifications import limits, check_metric
from anakim.simulation.benchmarks import solver_deck
from anakim.simulation.screen import Fixtures, MODES, TEMPS, evaluate, measure, selection
from anakim.simulation.qualification import write_json
from check_extension_waves import measured_trace, sample_trace


def single(fixtures, folder, choice, temp, verify):
    top, kit, kind = choice.topology, choice.pdk, choice.category
    deck, params, analysis = fixtures.deck(top, kit)
    values = json.loads(choice.sizing)
    if set(values) != set(params):
        raise ValueError(f"unexpected sizing fields {top}")
    prefix, corner, vd = fixtures.headers[kit, temp]
    name, signal, mode, start, end = measured_trace(deck, analysis)
    deck = re.sub(r"(?im)^\.end\s*$", f".option numdgt=10 ingold=2\n.print {analysis} {signal}\n.end\n", deck)
    path = folder / f"{top}-{kit}-{temp}"
    if kind == "rdac" and kit == "asap7" and temp == -40 and top in {
            "sys_rdac_matrix_40", "sys_rdac_matrix_72", "sys_rdac_matrix_128", "bank_rdac_matrix_120"}:
        deck = solver_deck("rdac_dc", deck, "limited")
        path = path.with_name(path.name + "-limited")
    if kind == "tuning":
        deck = deck.replace(".tran 1n", ".tran 20p").replace("runlvl=5 delmax=1n", "runlvl=6 delmax=20p")
        path = path.with_name(path.name + "-fine")
    raw, _, proof = measure(path, prefix + deck, {1: values}, temp, analysis, top, kit, verify=verify)
    listing = (folder / proof["batch"] / "result.lis").read_text(errors="replace")
    estimate, n = sample_trace(listing, mode, start, end)
    measured = raw[1][name]
    agrees = np.isclose(estimate, measured, rtol=1e-3, atol=1e-11 if signal.startswith("i(") else 1e-6)
    result = evaluate(kind, pd.DataFrame([raw[1]]), vd)
    applicable = [r for r in limits()[kind] if temp == 25 or r.pvt == "all"]
    misses = [r.metric for r in applicable if r.metric not in result or
              not check_metric(r, result[r.metric], vd).all()]
    return dict(category=kind, topology=top, pdk=kit, temperature_c=temp, corner=corner,
                sizing=choice.sizing, vdd_v=vd, working=bool(result.working.iloc[0]),
                original_working=bool(result.original_working.iloc[0]), missing_or_failed=" ".join(misses),
                measurements=json.dumps(raw[1], sort_keys=True, allow_nan=False),
                metric=name, signal=signal, samples=n, measured=measured, reconstructed=estimate,
                agrees=agrees, **proof)


def run(args):
    fixtures = Fixtures(REPO, sky_run=args.run_id if args.mode == "filter" else None)
    folder = REPO / "runs/hspice" / args.run_id
    folder.mkdir(parents=True, exist_ok=True)
    selected = selection(args.audit, args.mode)
    tasks = [(c, temp) for c in selected.itertuples() for temp in TEMPS]
    pin = folder / "selection.json"
    settings = selected[["topology", "pdk", "sizing"]].to_dict("records")
    if pin.exists() or args.verify:
        if json.loads(pin.read_text()) != settings:
            raise ValueError("changed screening selection")
    else:
        write_json(pin, settings)
    print(len(selected), "cells", key(settings), flush=True)
    if args.dry_run:
        for choice in selected.itertuples():
            deck, params, analysis = fixtures.deck(choice.topology, choice.pdk)
            measured_trace(deck, analysis)
            if set(json.loads(choice.sizing)) != set(params):
                raise ValueError(choice.topology)
        return
    records = []
    with ThreadPoolExecutor(args.jobs) as pool:
        futures = {pool.submit(single, fixtures, folder, c, t, args.verify): (c.topology, c.pdk, t)
                   for c, t in tasks}
        for i, future in enumerate(as_completed(futures), 1):
            try:
                records.append(future.result())
            except (ValueError, OSError) as exc:
                print(futures[future], exc, flush=True)
            if i % 60 == 0:
                print(i, "of", len(tasks), "checked", flush=True)
    if len(records) != len(tasks):
        raise ValueError(f"incomplete waveform audit: {len(records)} of {len(tasks)}")
    waves = pd.DataFrame(records).sort_values(["topology", "pdk", "temperature_c"])
    args.out.mkdir(parents=True, exist_ok=True)
    waves.to_csv(args.out / f"{args.mode}-waves.csv.gz", compression=dict(method="gzip", mtime=0), index=False)
    print(waves.groupby("pdk")[["working", "original_working", "agrees"]].sum())


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run-id", required=True)
    parser.add_argument("--audit", type=Path, required=True)
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--mode", choices=["baseline", *MODES], required=True)
    parser.add_argument("--jobs", type=int, default=8)
    parser.add_argument("--dry-run", action="store_true")
    parser.add_argument("--verify", action="store_true")
    args = parser.parse_args()
    if not args.run_id.isidentifier() or args.jobs < 1:
        parser.error("expected a plain identifier and a positive job count")
    run(args)
