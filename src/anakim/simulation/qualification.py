"""Reference checks for the standalone RC deck and clamped five-transistor OTA."""

import json
import math
from pathlib import Path
from typing import Callable

from .sweep import Row, render_sweep, simulate, variants


def write_json(path: Path, data: object) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(data, indent=2, allow_nan=False) + "\n")


def check_sweep(root: Path, name: str, template: str, rows: dict[int, Row], metrics: list[str],
                temp: int, engines: list[str], identities: dict[int, dict],
                agrees: Callable[[Row, Row], bool], reference: dict[int, Row]) -> list[dict]:
    """Anchor each measurement to an analytic value or an independent HSPICE run."""
    attempts = []
    for engine in engines:
        for label, subset in variants(rows).items():
            directory = root.parent / engine / root.name / f"{name}-{label}"
            deck = render_sweep(template, subset)
            attempt = simulate(directory, engine, deck, subset, metrics, temp,
                               "ac" if name == "rc" else "dc", identities)
            attempts.append(attempt)
            if attempt["status"] == "completed":
                for rid, values in attempt["results"].items():
                    if engine == "hspice" and len(subset) == 1 and name != "rc":
                        reference[rid] = values
                    if not agrees(values, reference[rid]):
                        attempt.setdefault("disagreements", []).append(rid)
            write_json(directory / "attempt.json", attempt)
            if attempt["status"] != "completed" or "disagreements" in attempt:
                return attempts
    return attempts


def check_rc(root: Path, source: str, engines: list[str]) -> list[dict]:
    rows = {}
    for line in source.split(".DATA candidates rid rval cval\n")[1].split(".ENDDATA")[0].splitlines():
        rid, resistance, capacitance = line.split()
        rows[int(rid)] = {"rval": float(resistance.replace("k", "e3")),
                          "cval": float(capacitance.replace("p", "e-12"))}
    reference = {rid: {"mag100": 1 / math.hypot(1, 2 * math.pi * 1e8 * row["rval"] * row["cval"])}
                 for rid, row in rows.items()}
    source = source.replace(".PARAM rid=0 rval=1k cval=1p", ".option measdgt=10\n.temp 25")
    return check_sweep(root, "rc", source, rows, ["mag100"], 25, engines, {},
                       lambda a, b: abs(a["mag100"] - b["mag100"]) <= 1e-6, reference)


def passed(attempts: list[dict]) -> bool:
    return bool(attempts) and all(a["status"] == "completed" and "disagreements" not in a
                                  for a in attempts)


def check_devices(root: Path, name: str, decks: dict[str, str], temp: int) -> list[dict]:
    """Compare five drain currents per polarity, including the off state."""
    keys = [f"{kind}{i}" for kind in "np" for i in range(5)]
    attempts = []
    reference = {}
    for engine, deck in decks.items():
        directory = root.parent / engine / root.name / f"{name}-mos"
        attempt = simulate(directory, engine, deck, {1: {}}, keys, temp, "dc", {})
        if attempt["status"] == "completed":
            values = attempt["results"][1]
            if engine == "hspice":
                reference = values
            for kind in "np":
                curve = [values[f"{kind}{i}"] for i in range(5)]
                if curve[-1] <= 0 or not all(a < b for a, b in zip(curve, curve[1:])):
                    attempt.setdefault("disagreements", []).append(f"non-increasing {kind} curve")
            for k in keys:
                if not math.isclose(values[k], reference[k], rel_tol=1e-3, abs_tol=1e-11):
                    attempt.setdefault("disagreements", []).append(k)
        write_json(directory / "attempt.json", attempt)
        attempts.append(attempt)
        if not passed(attempts):
            break
    return attempts
