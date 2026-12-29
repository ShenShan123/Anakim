"""Reproduce the IHP current_sum operating point example on one frozen training design."""

import argparse
from io import StringIO
import json
import os
from pathlib import Path
import re
import sys

import numpy as np
import pandas as pd

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.simulation.analog_extension import SPACE, TEMPERATURES
from anakim.simulation.benchmarks import prepare, solver_deck
from anakim.simulation.performance import optional, raised_gmin
from anakim.simulation.sweep import invoke, measurements, render_sweep

DESIGN = "3464b134bfc47e9cea1b7b6f9c8489e24a88ce0ea2203e38aaff8e661d05cf17"


def inspect(task, folder, variant, verify):
    test, group, params, rows, deck, _, point = task
    case = rows[rows.design_id.eq(DESIGN) & rows.split.eq("train")]
    if len(case) != 1:
        raise ValueError("missing frozen example")
    rid = int(case.index[0]) + 1
    settings = {rid: case[params].to_dict("records")[0]}
    dc = test == "bandgap_temp"
    if dc:
        deck = solver_deck(test, deck, "startup" if variant == "start" else "adaptive")
    rendered = render_sweep(deck, settings)
    if not dc:
        temps = " ".join(map(str, TEMPERATURES))
        rendered = rendered.replace(".temp 25\n", f".temp {temps}\n").replace("param='rid'", "param='temper'")
        if variant == "fine":
            rendered = rendered.replace(".option runlvl=5", ".option runlvl=6 delmax=1n")
    mode = "dc" if dc else "tran"
    probes = f".option numdgt=10 ingold=2\n.print {mode} v(out) v(xdut.e1) v(xdut.e8)\n.end\n"
    rendered = rendered.replace(".end\n", probes)
    path = folder / variant
    identity = dict(design_id=DESIGN, condition_id=point["condition_id"])
    if not verify:
        path.mkdir(parents=True)
        (path / "deck.sp").write_text(rendered)
        (path / "design.json").write_text(json.dumps(identity, indent=2))
        invoke(["hspice", "-i", "deck.sp", "-o", "result"], path, rendered, 600)
    log = (path / "result.lis").read_text(errors="replace")
    if (rendered != (path / "deck.sp").read_text() or json.loads((path / "design.json").read_text()) != identity
            or "job concluded" not in log or "**error**" in log or raised_gmin(path)):
        raise ValueError(f"invalid sweep at {path}")
    sections = re.split(r"(?m)^ +out +xdut\.e1 +xdut\.e8 *$", log)[1:]
    traces = [np.loadtxt(StringIO(x.split("\ny\n")[0])) for x in sections]
    if dc:
        trace, = traces
        np.testing.assert_array_equal(trace[:, 0], TEMPERATURES)
        out = trace[:, 1]
        fields = ["ref_max", "ref_min", "ref_mean"]
        raw = measurements((path / "result.ms0").read_text(), settings, fields, None)[rid]
        np.testing.assert_allclose([raw[f] for f in fields],
                                   [out.max(), out.min(), np.trapezoid(out, trace[:, 0]) / 165], rtol=1e-8)
        return out
    result = []
    for i, (temp, trace) in enumerate(zip(TEMPERATURES, traces, strict=True)):
        np.testing.assert_allclose(trace[:, 0], np.arange(2001) * 5e-9, rtol=0, atol=1e-16)
        raw = measurements((path / f"result.mt{i}").read_text(), {temp: {}},
                           ["final", "below", "above"], temp, optional(rendered))
        value = raw[temp]["final"]
        np.testing.assert_allclose(np.trapezoid(trace[1800:, 1], dx=5e-9) / 1e-6, value, rtol=1e-3, atol=1e-6)
        result.append(value)
    return np.array(result)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--pilot", required=True)
    parser.add_argument("--run-id", required=True)
    parser.add_argument("--verify", action="store_true")
    args = parser.parse_args()
    if not all(re.fullmatch(r"[\w-]+", x) for x in (args.pilot, args.run_id)):
        parser.error("use plain run IDs")
    root = Path(os.getenv("ANAKIM_WORKDIR") or REPO).resolve()
    _, tasks, _, _ = prepare(REPO, root, args.pilot, True, replay=True, space=SPACE)
    cases = {t[0]: t for t in tasks if t[1][:2] == ("current_sum", "ihp_sg13g2")}
    values = {}
    for variant in ("adaptive", "start", "startup", "fine"):
        task = cases["bandgap_temp" if variant in ("adaptive", "start") else "bandgap_start"]
        values[variant] = inspect(task, root / "runs/hspice" / args.run_id, variant, args.verify)
    np.testing.assert_allclose(values["start"], values["fine"], rtol=1e-3, atol=1e-6)
    pd.DataFrame(dict(temperature_c=TEMPERATURES, dc_v=values["adaptive"], initialized_dc_v=values["start"],
                      ramp_v=values["startup"], fine_ramp_v=values["fine"])).to_csv(sys.stdout, index=False)


if __name__ == "__main__":
    main()
