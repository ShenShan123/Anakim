"""Exhaust the additional bandgap sizing grid at the cold supply bottleneck."""

import argparse
from concurrent.futures import ThreadPoolExecutor
from itertools import product
from pathlib import Path
import sys

import numpy as np
import pandas as pd

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.endpoints import TEST_PDKS
from anakim.dataset.files import read
from anakim.dataset.specifications import check_metric, limits
from anakim.design.transient import render_dut
from anakim.performance.metrics import lowest_supply, samples
from anakim.simulation.references import SPACE
from anakim.simulation.screen import Fixtures, measure
from check_extension_waves import trace_window


def grid(space, kit):
    sizes = read(REPO / "configs/spaces/ota_5t" / f"{kit}.json")["pilot_sizes"]
    return [dict(biasw=a, branch=b, rbk=r, kptat=k)
            for a, b, r, k in product(sizes, sizes, space["rbk"], space["kptat"]) if .5 <= b / a <= 2]


def check(fixtures, folder, top, kit, space, verify):
    prefix, corner, vd = fixtures.headers[kit, -40]
    base = REPO / "circuits/bandgap"
    dut = render_dut((base / top / "dut.sp").read_text(), fixtures.graphs[top], fixtures.models[kit])
    source = prefix + dut + (base / "shared/tb_supply.sp").read_text().replace("$top", top)
    cases = grid(space, kit)
    name = f"{top}-{kit}"
    proof, measurements = [], []
    for order in ("forward", "reverse"):
        rows = dict(enumerate(cases, 1))
        if order == "reverse":
            rows = dict(reversed(rows.items()))
        raw, _, evidence = measure(folder / f"{name}-{order}", source, rows, -40, "dc", top, kit, verify=verify)
        proof.append(evidence)
        measurements.append(samples(pd.DataFrame.from_dict(raw, orient="index").sort_index()))
    if not np.allclose(*measurements, rtol=1e-3, atol=1e-6):
        raise ValueError(f"order dependent voltage on {name}")
    rule, = [r for r in limits()["bandgap"] if r.metric == "min_supply_v"]
    supply, back = [lowest_supply(m, vd, .05) for m in measurements]
    passed = check_metric(rule, supply, vd)
    if not np.isfinite(supply).all() or not np.array_equal(passed, check_metric(rule, back, vd)):
        raise ValueError(f"inconsistent supply thresholds for {name}")
    best = int(supply.argmin())
    printed = source.replace(".end\n", ".option numdgt=10 ingold=2\n.print dc v(out)\n.end\n")
    raw, _, evidence = measure(folder / f"{name}-best", printed, {1: cases[best]}, -40, "dc", top, kit, verify=verify)
    proof.append(evidence)
    single = samples(pd.DataFrame([raw[1]]))[0]
    listing = (folder / evidence["batch"] / "result.lis").read_text(errors="replace")
    x, y, _ = trace_window(listing, 0, 1)
    if (not np.allclose(single, measurements[0][best], atol=1e-6, rtol=1e-3)
            or not np.allclose(single, np.interp(np.linspace(0, 1, 21), x, y), atol=1e-6, rtol=1e-3)):
        raise ValueError(f"cold sweep disagrees at {name}")
    summary = dict(topology=top, pdk=kit, corner=corner, temperature_c=-40, vdd_v=vd,
                   designs=len(cases), passes=int(passed.sum()), **cases[best], best_supply_v=supply[best],
                   fraction=supply[best]/vd, limit_v=rule.maximum*vd, max_order_error_v=np.max(abs(supply-back)))
    print(name, summary["passes"], summary["fraction"], flush=True)
    return summary, proof


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run-id", required=True)
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--jobs", type=int, default=4)
    parser.add_argument("--verify", action="store_true")
    args = parser.parse_args()
    if not args.run_id.isidentifier() or args.jobs < 1:
        parser.error("expected a plain identifier and a positive job count")
    space, fixtures = read(REPO / SPACE), Fixtures(REPO)
    folder = REPO / "runs/hspice" / args.run_id
    with ThreadPoolExecutor(args.jobs) as pool:
        tasks = [pool.submit(check, fixtures, folder, t, p, space, args.verify)
                 for t in space["circuits"] for p in TEST_PDKS]
        rows, logs = zip(*(task.result() for task in tasks))
    args.out.mkdir(parents=True, exist_ok=True)
    pd.DataFrame(rows).to_csv(args.out / "cold.csv", index=False)
    pd.DataFrame([r for log in logs for r in log]).to_csv(args.out / "cold-runs.csv", index=False)


if __name__ == "__main__":
    main()
