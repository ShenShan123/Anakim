"""Check a nominal primary measurement against printed samples for each new training cell."""

import argparse
from concurrent.futures import ThreadPoolExecutor
import os
from pathlib import Path
import re
import sys

import numpy as np
import pandas as pd

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.files import read
from anakim.pdk.catalog import digest
from anakim.simulation.git_circuits import primary
from anakim.simulation import balance55, benchmarks, functional, icsprout55, quality, references, reliability
from anakim.simulation.performance import RAW, analysis_for, optional, raised_gmin, replay, staged_deck
from anakim.simulation.qualification import write_json
from anakim.simulation.sweep import render_sweep, simulate


def number(token):
    suffix = {"p": 1e-12, "n": 1e-9, "u": 1e-6, "m": 1e-3}
    return float(token[:-1]) * suffix[token[-1]] if token[-1] in suffix else float(token)


def measured_trace(deck, analysis):
    if analysis == "dc":
        name, signal, at = re.search(r"(?im)^\.measure dc (\w+) find (\S+) at=(\S+)", deck).groups()
        return name, signal, "find", number(at), number(at)
    matches = re.findall(r"(?im)^\.measure tran (\w+) (avg|rms) (\S+) from=(\S+) to=(\S+)", deck)
    name, mode, signal, start, end = min(matches, key=lambda m: m[2] not in ("v(out)", "v(op,om)", "v(outlo)"))
    return name, signal, mode, number(start), number(end)


def trace_window(listing, start, end):
    """Read SI print columns, then interpolate the two exact measurement endpoints."""
    values = re.findall(r"(?m)^[ \t]*([-+\d.]+[eE][-+]\d+)[ \t]+([-+\d.]+[eE][-+]\d+)[ \t]*$", listing)
    if len(values) < 2:
        raise ValueError("missing print trace")
    x, y = np.array(values, dtype=float).T
    if (not np.isfinite(x).all() or not np.isfinite(y).all() or not (np.diff(x) > 0).all()
            or x[0] > start + 1e-16 or x[-1] < end - 1e-16):
        raise ValueError("incomplete or unordered print trace")
    t = np.r_[start, x[(x > start) & (x < end)], end]
    return t, np.interp(t, x, y), len(x)


def sample_trace(listing, mode, start, end):
    t, window, count = trace_window(listing, start, end)
    if mode == "find":
        return window[0], count
    power = 2 if mode == "rms" else 1
    return (np.trapezoid(window**power, t) / (end - start))**(1 / power), count


def additional_checks(kind, listing, raw):
    """Reconstruct both sides of the load step, the conversion tones and late tank swing."""
    windows = {"opamp": [("after_v", 500, 600)], "sampler": [("high_v", 38, 39)],
               "mux": [("high_v", 11, 12), ("low_v", 21, 22)]}
    for name, start, end in windows.get(kind, []):
        yield name, "avg", raw[name], sample_trace(listing, "avg", start * 1e-9, end * 1e-9)[0]
    if kind in ("ldo", "passbank", "currentport", "currentstage", "slicer",
                "samplebank", "lcstage", "clockbank", "biasref"):
        name, start, end = ("after_v", 1.8e-6, 2e-6) if kind == "ldo" else ("v_post", 450e-9, 500e-9)
        yield name, "avg", raw[name], sample_trace(listing, "avg", start, end)[0]
    if kind in ("receiver", "pa", "rfstage"):
        t, v, _ = trace_window(listing, 40e-9, 60e-9)
        tones = (300e6, 400e6) if kind == "receiver" else (1e9, 1.1e9)
        for n, (letter, freq) in enumerate(zip("ab", tones), 1):
            amplitude = 2 * np.hypot(raw[f"q_{letter}s"], raw[f"q_{letter}c"])
            estimate = 2 * abs(np.trapezoid(v * np.exp(-2j * np.pi * freq * t), t)) / (t[-1] - t[0])
            yield f"tone{n}_v", "fourier", amplitude, estimate
    if kind == "tuning":
        _, v, _ = trace_window(listing, 450e-9, 500e-9)
        yield "ripple_v", "span", raw["v_max"] - raw["v_min"], np.ptp(v)


def inspect(task, folder, pilot, verify, *, detailed=False):
    test, group, params, batch, deck, _, point = task
    analysis = analysis_for(test)
    kind, top = point["circuit_class"], group[0]
    name, signal, mode, start, end = measured_trace(deck, analysis)
    row = batch[batch.split.eq("train")].iloc[:1]
    inputs = {1: row[params].to_dict("records")[0]}
    ids = {1: row[["design_id", "condition_id"]].to_dict("records")[0]}
    normal = render_sweep(deck, inputs)
    source = re.sub(r"(?im)^\.end\s*$", f".option numdgt=10 ingold=2\n.print {analysis} {signal}\n.end\n", normal)
    fields = re.findall(rf"(?m)^\.measure {analysis} (\w+)", source)[1:]
    directory = folder / (f"{top}-{group[1]}" if detailed else top)
    if not verify and not directory.exists():
        result = simulate(directory, "hspice", source, inputs, fields, 25, analysis, ids, optional(source))
        write_json(directory / "attempt.json", result)
    actual = replay(directory, source, inputs, fields, 25, analysis, ids, optional(source))[1]
    tag = "dc" if kind == "ota" else "functional" if analysis == "tran" else None
    label = "-".join(map(str, (*group[:4], 0))) + (f"-{tag}" if tag else "") + "-single-1"
    candidates = [pilot.parent / run / label for run in [*read(pilot / "run.json")["reuse"], pilot.name]]
    source = next(p for p in candidates if (p / "attempt.json").exists() and
                  (p / "deck.sp").read_text() == staged_deck(normal, p))
    reference = replay(source, normal, inputs, fields, 25, analysis, ids, optional(normal))[1]
    # INGOLD=2 prints a fixed number of significant digits in the raw table too.
    if (raised_gmin(directory) or actual.keys() != reference.keys()
            or any(not np.isclose(v, reference[k], rtol=1e-8, atol=0.) for k, v in actual.items())):
        raise ValueError(f"changed primary measurements or solver conductance for {top}")
    listing = directory / "result.lis"
    trace = listing.read_text(errors="replace")
    estimate, n = sample_trace(trace, mode, start, end)
    if not np.isclose(estimate, actual[name], rtol=1e-3, atol=1e-11 if signal.startswith("i(") else 1e-6):
        raise ValueError(f"printed trace disagrees with {top}/{name}")
    result = dict(category=kind, topology=top, **ids[1], pilot_batch=label, signal=signal, mode=mode,
                metric=name, samples=n, measured=actual[name], reconstructed=estimate,
                absolute_error=abs(estimate-actual[name]), listing_sha256=digest(listing),
                raw_sha256=digest(directory / RAW[analysis]))
    if not detailed:
        return [result]
    result.update(pdk=group[1], pilot_run=source.parent.name)
    readings = [result]
    for field, method, measured, calculated in additional_checks(kind, trace, actual):
        if not np.isclose(calculated, measured, rtol=1e-3, atol=1e-6):
            raise ValueError(f"printed trace disagrees with {top}/{field}: {calculated} vs {measured}")
        readings.append(dict(result, metric=field, mode=method, measured=measured,
                             reconstructed=calculated, absolute_error=abs(calculated-measured)))
    return readings


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run-id", required=True)
    parser.add_argument("--pilot", required=True)
    parser.add_argument("--jobs", type=int, default=4)
    study = parser.add_mutually_exclusive_group()
    for option, space in (("--references", references.SPACE), ("--quality", quality.SPACE),
                          ("--functional", functional.SPACE), ("--reliability", reliability.SPACE),
                          ("--strict-switches", benchmarks.STRICT_SWITCHES), ("--balance55", balance55.SPACE)):
        study.add_argument(option, dest="space", action="store_const", const=space)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--verify", action="store_true")
    mode.add_argument("--resume", action="store_true", help="Verify completed cells and run missing waveforms")
    args = parser.parse_args()
    if not all(re.fullmatch(r"[\w-]+", name) for name in (args.run_id, args.pilot)) or args.jobs < 1:
        parser.error("use plain run IDs and positive jobs")
    work = Path(os.getenv("ANAKIM_WORKDIR") or REPO)
    pilot = work / "runs/hspice" / args.pilot
    detailed = args.space is not None
    if detailed:
        folder, tasks, pins, _ = benchmarks.prepare(REPO, work, args.run_id, True, replay=args.verify or args.resume,
                                                    space=args.space)
    else:
        _, tasks, pins, _ = icsprout55.prepare(REPO, work, args.pilot, True, replay=True)
        folder = pilot.parent / args.run_id
        if not args.verify:
            folder.mkdir(exist_ok=True)
    record = read(pilot / "run.json")
    if not record["complete"] or any(record[k] != v for k, v in pins.items()):
        raise ValueError("incomplete or changed pilot")
    selected = [t for t in tasks if t[0] == primary(t[-1]["circuit_class"])]
    if len(selected) != len(pins["candidates"]):
        raise ValueError("missing primary benches")
    with ThreadPoolExecutor(args.jobs) as pool:
        rows = list(pool.map(lambda t: inspect(t, folder, pilot, args.verify, detailed=detailed), selected))
    report = pd.DataFrame(r for group in rows for r in group)
    if args.verify:
        pd.testing.assert_frame_equal(pd.read_csv(folder / "waveforms.csv", float_precision="round_trip"), report)
    else:
        report.to_csv(folder / "waveforms.csv", index=False)
    print(report[["category", "metric", "measured", "reconstructed", "absolute_error"]].to_string(index=False))


if __name__ == "__main__":
    main()
