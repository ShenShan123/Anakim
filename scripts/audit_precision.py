"""Recheck precision on the fixed training supports only. Never export replacement labels."""

import argparse
from concurrent.futures import ThreadPoolExecutor, as_completed
from io import StringIO
import os
from pathlib import Path
import re
import sys

import numpy as np
import pandas as pd

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.endpoints import COORDINATES, TEST_PDKS, coordinates
from anakim.dataset.files import read
from anakim.dataset.joint import MANIFESTS, fingerprint
from anakim.dataset.ota import key
from anakim.dataset.phases import Dataset, IDENTITY, TRANSFER_HOLDOUTS
from anakim.dataset.updates import supplement
from anakim.design.expansion import circuit
from anakim.design.transient import measure_names, render_dut
from anakim.evaluation.precision import precision_summary, waveform_figure
from anakim.evaluation.support import select
from anakim.pdk.catalog import digest, inventory, model_lines, verify_simulation_pins
from anakim.performance.transient import agrees, metrics
from anakim.simulation.performance import RAW, balanced, clean, finer, header, raised_gmin, replay
from anakim.simulation.qualification import write_json
from anakim.simulation.sweep import render_sweep, simulate

TRANSIENT = {"bandgap": "ref_v", "opamp": "step_gain"}
KEYS = ["design_id", "condition_id"]


def support_groups(root):
    """Match the published prefix from training inputs before loading diagnostic readings."""
    if digest(root / "phase1/manifest.json") != MANIFESTS["phase1"]:
        raise ValueError("unexpected release")
    ds = Dataset("phase1", root)
    models, roots = inventory(REPO, read(REPO / "configs/pilot.json"), spice_only=True)
    verify_simulation_pins({name: model["sha256"] for name, model in models.items()}, ds.load("models"))
    points = ds.load("conditions")
    attempts = pd.read_csv(ds.folder / "attempts.csv", usecols=["topology", "analysis", "engine", "version", "bench"])
    prefixes = read(REPO / "docs/performance/challenge/queries.json")
    config = read(REPO / "configs/spaces/transient.json")
    for kind, target in TRANSIENT.items():
        top = TRANSFER_HOLDOUTS[kind]
        base = config["classes"][kind]["topology"]
        files = [f"circuits/{kind}/{top}/dut.sp", f"circuits/{kind}/{base}/tb_tran.sp"]
        if kind == "bandgap":
            files.append("circuits/bandgap/shared/tb_ac.sp")
        if any(digest(REPO / f) != ds.manifest["benches"][f] for f in files):
            raise ValueError("changed source deck")
        graph, dut, bench = circuit(REPO, kind, top, config)
        params = config["classes"][kind]["parameters"]
        outputs = [target, "psrr_1khz_db"] if kind == "bandgap" else [target]
        data = ds.table(kind, [*IDENTITY, *params, *outputs])
        source = data.topology.eq(top) & data.split.eq("train") & data.pdk.isin(TEST_PDKS)
        train = data.loc[source, [*IDENTITY, *params]]
        history = attempts[attempts.topology.eq(top) & attempts.engine.eq("hspice")]
        transient_version = history.loc[history.bench.isna() & history.analysis.eq("tran"), "version"].unique().item()
        for kit in TEST_PDKS:
            rows = train[train.pdk.eq(kit)]
            nominal = rows[rows.temperature_c.eq(25)].sort_values("design_id")
            x = coordinates(nominal, models[kit], points[nominal.condition_id.iloc[0]], kind, multi=True)
            ids = nominal.design_id.iloc[select(x[:, :COORDINATES], 100, "herding")].tolist()
            if fingerprint(ids) != prefixes[f"{top}/{kit}"]["support"]["100"]:
                raise ValueError("changed support")
            chosen = rows[rows.design_id.isin(ids)]
            if len(chosen) != 300 or chosen.duplicated(["design_id", "temperature_c"]).any():
                raise ValueError("missing or repeated support")
            chosen = chosen.join(data.loc[chosen.index, outputs])
            for (corner, temp, vd), part in chosen.groupby(["corner", "temperature_c", "vdd_v"]):
                point = points[part.condition_id.unique().item()]
                if (point["testbench_rev"] != key(bench) or point["revision"] != models[kit]["revision"]
                        or [point[k] for k in ("pdk", "corner", "temperature_c", "vdd_v")] != [kit, corner, temp, vd]):
                    raise ValueError("different bench, model revision or condition")
                cards = model_lines(kit, models[kit], roots[kit], corner, None)
                start = header(kit, corner, temp, vd, cards) + render_dut(dut, graph, models[kit])
                table = part.set_index("design_id").loc[ids].reset_index()
                table.index += 1
                yield top, kit, temp, params, table, "tran", target, start + bench, measure_names(bench), transient_version
                if kind == "bandgap":
                    ac = (REPO / files[-1]).read_text().replace("$top", top)
                    version = history.loc[history.bench.eq(kind) & history.analysis.eq("ac"), "version"].unique().item()
                    yield top, kit, temp, params, table, "ac", "psrr_1khz_db", start + ac, ["rail1k", "rail1m"], version


def settings(deck, analysis):
    if analysis == "ac":
        tight = balanced(deck)
        return dict(base=deck, tight=tight, fine=tight.replace("dv=0.1", "dv=0.05"))
    limited = deck.replace(".tran ", ".option delmax=1n\n.tran ")
    tight = deck.replace(".tran ", ".option runlvl=5 delmax=1n\n.tran ")
    fine = finer(tight)
    return dict(base=deck, limited=limited, tight=tight, fine=fine, half=finer(fine))


def waveform(path, output_node):
    """Read the unscaled two-voltage printout and require every expected sample."""
    listing = (path / "result.lis").read_text(errors="replace")
    marker = rf"(?m)^ +out +{re.escape(output_node)} *$"
    data = re.split(marker, listing)
    if len(data) != 2:
        raise ValueError(f"missing or repeated trace in {path}")
    values = np.loadtxt(StringIO(data[1].split("\ny\n")[0]))
    count, step = (201, 5e-9) if output_node == "xbg.sum" else (301, 2e-9)
    if (values.shape != (count, 3) or not np.isfinite(values).all()
            or not np.allclose(values[:, 0], step * np.arange(count), atol=1e-16, rtol=0)):
        raise ValueError(f"invalid trace in {path}")
    return pd.DataFrame(values, columns=["time_s", "output_v", "drive_v"]).assign(drive=output_node)


def recheck(folder, group, verify):
    top, kit, temp, params, table, analysis, metric, template, fields, version = group
    tag = f"{top}-{kit}-{temp}-{analysis}"
    kind = "bandgap" if top == TRANSFER_HOLDOUTS["bandgap"] else "opamp"
    vd = table.vdd_v.unique().item()
    evidence, waves = [], []
    output = table[KEYS + ["topology", "pdk", "temperature_c", "corner", "vdd_v"]].assign(metric=metric)
    output["release"] = table[metric]
    output["archive_version"] = version
    for level, source in settings(template, analysis).items():
        probes = {}
        orders = {"batch": table, "reverse": table.iloc[::-1], "single": table.iloc[:1]}
        # Two illustrative supports chosen after the initial diagnostic sweeps.
        if kit == "asap7" and temp == -40 and analysis == "tran":
            example = 86 if kind == "bandgap" else 40
            orders["trace"] = table.loc[[example]]
        for order, part in orders.items():
            path = folder / "repeats" / f"{tag}-{level}-{order}"
            inputs = part[params].to_dict("index")
            ids = part[KEYS].to_dict("index")
            template_for_run = source
            if order == "trace":
                path = folder / "waveforms" / f"{top}-{example}-{level}"
                node = "xbg.sum" if kind == "bandgap" else "vin"
                probe = f".option numdgt=10 ingold=2\n.print tran v(out) v({node})\n.end\n"
                template_for_run = source.replace(".end\n", probe)
            deck = render_sweep(template_for_run, inputs)
            if not verify and not (path / "attempt.json").exists():
                attempt = simulate(path, "hspice", deck, inputs, fields, temp, analysis, ids)
                write_json(path / "attempt.json", attempt)
            attempt = read(path / "attempt.json")
            values = replay(path, deck, inputs, fields, temp, analysis, ids, (), attempt=attempt)
            if raised_gmin(path) or set(inputs) != clean(path, inputs):
                raise ValueError(f"solver changed the matrix in {path}")
            if order == "trace":
                if values[example] != probes["batch"][example]:
                    raise ValueError(f"waveform run disagrees with the sweep in {path}")
                waves.append(waveform(path, node).assign(batch_id=path.name, topology=top, level=level,
                                                         row_id=example, **ids[example]))
            else:
                probes[order] = values
            evidence.append(dict(run_id=path.parent.name, batch_id=path.name, version=attempt["version"],
                                 analysis=analysis, rows=len(values), warnings=len(attempt["warnings"]),
                                 elapsed_s=attempt["elapsed_s"], deck=digest(path / "deck.sp"),
                                 raw=digest(path / RAW[analysis]), listing=digest(path / "result.lis"),
                                 row_map=digest(path / "rows.csv")))
        for order, values in probes.items():
            if analysis == "ac":
                readings = supplement(kind, pd.DataFrame.from_dict(values, orient="index"), vd)[metric]
            else:
                readings = pd.Series({i: metrics(kind, x, vd)[metric] for i, x in values.items()})
            output[f"{level}_{order}"] = readings
            if order != "batch":
                for i, raw in values.items():
                    ref = probes["batch"][i]
                    if analysis == "ac":
                        equal = all(np.isclose(ref[k], raw[k], atol=1e-6, rtol=1e-3) for k in fields)
                    else:
                        equal = agrees(kind, vd, ref, raw)
                    if not equal:
                        raise ValueError(f"inconsistent {tag}-{level}-{order} row {i}")
    return output.rename_axis("row_id").reset_index(), evidence, waves


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", required=True, type=Path)
    parser.add_argument("--jobs", type=int, default=4)
    parser.add_argument("--verify", action="store_true", help="reparse already simulated sweeps")
    parser.add_argument("--plot", action="store_true", help="render the logged diagnostic support waveforms")
    args = parser.parse_args()
    root = Path(os.getenv("ANAKIM_WORKDIR") or REPO) / "data/releases"
    traces, register, waves = [], [], []
    with ThreadPoolExecutor(args.jobs) as pool:
        pending = {pool.submit(recheck, args.out, group, args.verify): group[:3] + (group[5],)
                   for group in support_groups(root)}
        for job in as_completed(pending):
            print(pending[job], job.exception() or "verified", flush=True)
        for job in pending:
            trace, rows, prints = job.result()
            traces.append(trace)
            register.extend(rows)
            waves.extend(prints)
    checks = pd.DataFrame(register)
    if checks.version.nunique() != 1:
        raise ValueError("multiple replay simulator versions")
    readings = pd.concat(traces, ignore_index=True)
    summary = precision_summary(readings)
    checks.to_csv(args.out / "checks.csv", index=False)
    readings.to_csv(args.out / "readings.csv", index=False)
    pd.concat(waves, ignore_index=True).to_csv(args.out / "waveforms.csv.gz", index=False,
                                               compression={"method": "gzip", "mtime": 0})
    summary.to_csv(args.out / "precision.csv", index=False)
    if args.plot:
        chart = args.out / "waveforms.svg"
        waveform_figure(pd.concat(waves, ignore_index=True)).savefig(chart, metadata={"Date": None})
        chart.write_text("\n".join(line.rstrip() for line in chart.read_text().splitlines()) + "\n")


if __name__ == "__main__":
    main()
