"""Remeasure an isolated, disputed Phase 5 training row at two finer timesteps."""

from pathlib import Path
import re

from anakim.dataset.ota import rows_for
from anakim.dataset.release import read
from anakim.design.transient import measure_names, tran_condition
from anakim.performance.interfaces import agrees, metrics
from anakim.simulation.pilot import measure
from anakim.simulation.qualification import write_json
from anakim.simulation.sweep import render_sweep, simulate

FACTORS = (64, 128)


def finer(bench: str, point: dict, factor: int) -> tuple[str, dict]:
    step, = re.findall(r"delmax=([\d.]+)n", bench)
    updated = bench.replace(f"delmax={step}n", f"delmax={float(step)/factor:.12g}n")
    device = dict(point, condition_id=point["device_condition_id"])
    return updated, tran_condition(device, point, updated)


def disputed(attempts: list[dict], designs: list[dict], kind: str, vd: float) -> tuple[int, int]:
    forward, reverse, single = attempts[:3]
    if any(a["status"] != "completed" for a in attempts):
        raise ValueError("incomplete original sweep")
    bad = [i for i in range(1, len(designs)+1)
           if any(str(i) in check["results"] and not agrees(kind, vd, forward["results"][str(i)],
                                                            check["results"][str(i)])
                  for check in (reverse, single))]
    if len(bad) != 1 or designs[bad[0]-1]["split"] != "train":
        raise ValueError(f"expected one disputed training row, got {bad}")
    other = next(i for i, d in enumerate(designs, 1) if i not in bad and d["split"] == "train")
    return bad[0], other


def refine(folder: Path, label: str, template: str, bench: str, designs: list[dict],
           point: dict, kind: str) -> dict:
    control = next(i for i, d in enumerate(designs, 1) if d["split"] == "train")
    attempts = [read(folder / f"{label}-{role}" / "attempt.json")
                for role in ("batch", "reverse", f"single-{control}")]
    vd, cid = point["vdd_v"], point["condition_id"]
    rid, other = disputed(attempts, designs, kind, vd)
    if rid == control:
        # The first training row cannot independently validate the rest of this sweep.
        path = folder / f"{label}-single-{other}"
        params = {other: rows_for(designs)[other]}
        ids = {other: dict(condition_id=cid, design_id=designs[other-1]["design_id"])}
        if not (path / "attempt.json").exists():
            result = simulate(path, "hspice", render_sweep(template, params), params, measure_names(bench),
                              point["temperature_c"], "tran", ids)
            write_json(path / "attempt.json", result)
        extra = read(path / "attempt.json")
        if extra["status"] != "completed" or not agrees(kind, vd, attempts[0]["results"][str(other)],
                                                        extra["results"][str(other)]):
            raise ValueError(f"unstable alternate control at {label}")
        attempts.append(extra)
    pair = [designs[rid-1], designs[other-1]]
    refinements = []
    for factor in FACTORS:
        updated, pt = finer(bench, point, factor)
        name = f"{label}-fine{factor}"
        path = folder / f"{name}-batch" / "replay.json"
        if not path.exists():
            payload = measure(folder, name, template.removesuffix(bench) + updated, pair, pt, kind)
            write_json(path, payload)
        refinements.append(read(path))
    a, b = [entry["attempts"][0]["results"]["1"] for entry in refinements]
    if not agrees(kind, vd, a, b):
        raise ValueError(f"timestep disagreement in {label}: {a}, {b}")
    observations = []
    for i, d in enumerate(designs, 1):
        if i == rid:
            observations.append(refinements[-1]["observations"][0])
        else:
            raw = attempts[0]["results"][str(i)]
            observations.append(dict(condition_id=cid, design_id=d["design_id"], row_id=i, status="completed",
                                     artifact=attempts[0]["artifact"], **metrics(kind, raw, vd)))
    return dict(attempts=attempts, observations=observations, refinements=refinements, superseded=rid)
