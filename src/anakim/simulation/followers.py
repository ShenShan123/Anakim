"""Re-solve the isolated follower, with independent Newton starts at each of the 21 original inputs."""

from concurrent.futures import ThreadPoolExecutor
from math import isclose
import re

import pandas as pd

from anakim.dataset.release import read
from anakim.pdk.catalog import digest
from anakim.simulation.benchmarks import prepare
from anakim.simulation.performance import raised_gmin, replay, verify_inputs
from anakim.simulation.qualification import write_json
from anakim.simulation.sweep import render_sweep, simulate

LIMITS = (
    "0.1",
    "0.025",
    "0.5",
    "0.0125",
    "0.05",
    "0.2",
    "0.01",
    "0.075",
    "0.02",
    "0.04",
    "0.15",
    "0.3",
    "0.125",
    "0.012",
    "0.06",
    "0.08",
    "0.09",
    "0.005",
)


def isolated(deck, index, limit):
    """Remove only the independent open-loop circuit. Measure at the first sweep point."""
    if not 0 <= index <= 20 or limit not in LIMITS:
        raise ValueError("invalid follower setting")
    ratio = index / 20
    attempt = LIMITS.index(limit)
    hint = f".nodeset v(out)='vd*{ratio}'" if attempt < 8 else ""
    controls = "" if attempt < 12 else " converge=2 absi=1e-14 reli=1e-7"
    if attempt >= 16:
        controls = " converge=1 itl6=200"
        hint = ".nodeset v(out)='vd*0.5'"
    follow = re.search(r"^Xfollow vin out out bias vdd 0 \w+$", deck, re.M)[0]
    table = deck[deck.index(".DATA candidates") : deck.index(".ENDDATA") + 8]
    return (
        deck[: deck.index("Vs s 0 0")]
        + f"""Vin vin 0 'vd*{ratio}'
{follow}
{table}
.option kcltest=1 itl1=300 itl2=100 absvdc=1e-10 relvdc=1e-9 dv={limit}{controls}
{hint}
.dc Vin 'vd*{ratio}' 'vd*{ratio}' 0.000001
.measure dc row_id param='rid'
.measure dc sample find v(out) at='vd*{ratio}'
.end
"""
    )


def targets(work, tasks):
    events = pd.read_csv(work / "data/releases/phase1/attempts.csv", low_memory=False)
    swings = events[
        events.batch_id.str.endswith(("-range-swing-batch", "-range-ramp-batch")) & events.status.eq("completed")
    ]
    by_id = {t[-1]["condition_id"]: t for t in tasks if t[0] == "opamp_range"}
    for e in swings.itertuples():
        _, group, params, rows, deck, _, point = by_id[e.condition_id]
        label = e.batch_id.rsplit("-", 2)[0]
        offset = int(label.rsplit("-", 2)[-2])
        if label != "-".join(map(str, (*group[:4], offset, "range"))) or e.rows != 1:
            raise ValueError("invalid swing identity")
        row = rows.iloc[[offset]]
        ids = {1: row[["design_id", "condition_id"]].to_dict("records")[0]}
        batch = {1: row[params].to_dict("records")[0]}
        for index in range(21):
            yield label, deck, index, point, batch, ids


def confirmed(samples):
    if len(samples) < 2:
        return False
    return all(isclose(samples[0], v, rel_tol=1e-3, abs_tol=1e-6) for v in samples[1:])


def points(repo, work, run, jobs, *, replay_only=False, resume=False):
    folder, tasks, pins, _ = prepare(repo, work, run, False, replay=replay_only or resume)
    if replay_only or resume:
        if pins != read(folder / "run.json"):
            raise ValueError("changed follower inputs")
    else:
        write_json(folder / "run.json", pins)

    def solve(task):
        label, deck, index, point, batch, ids = task
        samples, log = [], []
        for k, limit in enumerate(LIMITS):
            path = folder / f"{label}-s{index}-{k}"
            body = render_sweep(isolated(deck, index, limit), batch)
            temp = point["temperature_c"]
            saved = path / "attempt.json"
            if not replay_only and not saved.exists():
                attempt = simulate(path, "hspice", body, batch, ["sample"], temp, "dc", ids, timeout=120)
                write_json(saved, attempt)
            else:
                attempt = read(saved)
            value = None
            raw = path / "result.lis"
            if attempt["status"] == "completed":
                raw = path / "result.ms0"
                measured = replay(path, body, batch, ["sample"], temp, "dc", ids, attempt=attempt)
                if not raised_gmin(path):
                    value = measured[1]["sample"]
                    samples.append(value)
            else:
                verify_inputs(path, body, batch, "dc", ids, attempt)
            listing = (path / "result.lis").read_text(errors="replace")
            if value is not None:
                reason = ""
            elif "Unable to checkout" in listing:
                reason = "license"
            elif attempt["status"] == "completed":
                reason = "raised_gmindc"
            else:
                reason = attempt["status"]
            log.append(
                dict(
                    **ids[1],
                    run_id=run,
                    batch_id=path.name,
                    row_id=1,
                    sample=index,
                    limit=limit,
                    value_v=value,
                    status="completed" if value is not None else "rejected",
                    reason=reason,
                    version=attempt.get("version") or re.search(r"HSPICE -- (\S+ \S+) ", listing)[1],
                    elapsed_s=attempt["elapsed_s"],
                    deck_sha256=digest(path / "deck.sp"),
                    rows_sha256=digest(path / "rows.csv"),
                    listing_sha256=digest(path / "result.lis"),
                    raw_sha256=digest(raw),
                )
            )
            if confirmed(samples):
                break
        if not confirmed(samples):
            print("Unconfirmed", label, index, samples, flush=True)
        return log

    with ThreadPoolExecutor(jobs) as pool:
        results = pool.map(solve, targets(work, tasks))
        return pd.DataFrame([row for history in results for row in history])
