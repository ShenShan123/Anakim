"""Check feedback and pass-gate direction on the first three nominal LDO training designs."""

import argparse
from concurrent.futures import ThreadPoolExecutor
import os
from pathlib import Path
import re
import sys

import pandas as pd

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.simulation.analog_extension import SPACE
from anakim.simulation.benchmarks import prepare
from anakim.simulation.performance import agrees, raised_gmin, replay
from anakim.simulation.qualification import write_json
from anakim.simulation.sweep import render_sweep, simulate, variants


def reference_steps(deck):
    """Hold the rail at nominal, preserve the post-step load, then sweep the reference."""
    head = deck.split("Vscale s 0 1\n")[0]
    load = deck.split("Vref ref 0 '0.56*vd'\n")[1].split(".option kcltest")[0]
    source = head + "Vsup vdd 0 'vd'\nVscale s 0 0.56\nEref ref 0 s 0 'vd'\n" + load
    source += (".option kcltest=1 itl1=150 itl2=100 converge=100 absvdc=1e-10 relvdc=1e-9\n"
               ".dc Vscale 0.55 0.57 0.01 SWEEP DATA=candidates\n.measure dc row_id param='rid'\n")
    fields = []
    for pct in (55, 56, 57):
        for name, node in (("out", "out"), ("gate", "xdut.n14"), ("fb", "xdut.fb"), ("ib", "xdut.ib")):
            fields.append(name + str(pct))
            source += f".measure dc {name}{pct} find v({node}) at=0.{pct}\n"
    return source + ".end\n", fields


def inspect(folder, task, verify):
    _, (top, kit, _, temp, vd), params, rows, deck, _, _ = task
    chosen = rows[rows.split.eq("train")].head(3)
    inputs = dict(enumerate(chosen[params].to_dict("records"), 1))
    ids = dict(enumerate(chosen[["design_id", "condition_id"]].to_dict("records"), 1))
    source, fields = reference_steps(deck)
    singles = {}
    for tag, batch in variants(inputs).items():
        path = folder / f"{top}-{kit}-{tag}"
        rendered = render_sweep(source, batch)
        if not verify:
            attempt = simulate(path, "hspice", rendered, batch, fields, temp, "dc", ids)
            write_json(path / "attempt.json", attempt)
        results = replay(path, rendered, batch, fields, temp, "dc", ids, ())
        if raised_gmin(path):
            raise ValueError(f"raised DC conductance at {path}")
        if len(batch) == 1:
            singles.update(results)
        elif any(not agrees(singles[i], results[i]) for i in batch):
            raise ValueError(f"order dependence at {path}")
    return [dict(topology=top, pdk=kit, vdd_v=vd, **ids[i], **inputs[i], **x) for i, x in singles.items()]


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run-id", required=True)
    parser.add_argument("--jobs", type=int, default=4)
    parser.add_argument("--verify", action="store_true")
    args = parser.parse_args()
    if not re.fullmatch(r"[\w-]+", args.run_id) or args.jobs < 1:
        parser.error("use a plain run ID and positive job count")
    work = Path(os.getenv("ANAKIM_WORKDIR") or REPO).resolve()
    folder, tasks, _, _ = prepare(REPO, work, args.run_id, True, replay=args.verify, space=SPACE)
    cases = [t for t in tasks if t[0] == "ldo_dc"]
    with ThreadPoolExecutor(args.jobs) as pool:
        rows = pool.map(lambda t: inspect(folder, t, args.verify), cases)
        pd.DataFrame([row for group in rows for row in group]).to_csv(sys.stdout, index=False)


if __name__ == "__main__":
    main()
