"""Complete array and RF amplifier measurements on the missing-cell sizing draw."""

import argparse
import json
import re
from pathlib import Path

import pandas as pd

from report_tuning import POINT, REPO, TEMPS, Fixtures, read, template, warmup, replay, run, write
from anakim.performance import arrays, radio
from anakim.simulation.performance import disputed, floor


def tasks(fixtures, folder, jobs):
    for i, job in enumerate(jobs):
        kind = job["category"]
        if kind not in (*arrays.SPAN, *radio.AMPLIFIERS):
            continue
        test = kind + ("_port" if kind in arrays.SPAN else "_rfac")
        for temp in TEMPS:
            for mode in ("forward", "reverse"):
                path = folder / f"ac-{mode}-{i}-{temp}"
                source = template(fixtures, dict(job, test=test), temp, mode)
                yield (path, job, temp, mode, source, None, fixtures.headers[job["pdk"], temp][2])


def isolated(fixtures, todo, cases):
    plans = {t[0].name: t for t in todo}
    for item in cases[cases.excluded.ne("")].itertuples():
        path, job, temp, mode, _, trace, vd = plans[item.batch]
        cell = job["cells"][item.circuit - 1]
        small = dict(job, cells=[cell])
        test = job["category"] + ("_port" if job["category"] in arrays.SPAN else "_rfac")
        source = template(fixtures, dict(small, test=test), temp, mode)
        source = re.sub(r" pivot=1\b", "", source)
        source = source.replace(".end\n", ".option nopiv dv=0.025 converge=1\n.end\n")
        yield path.with_name(path.name + f"-isolated{item.circuit}"), small, temp, mode, source, trace, vd


def main(args):
    root = REPO / "runs/hspice" / args.run_id
    folder = root / "ac"
    fixtures = Fixtures(REPO, sky_run=args.run_id)
    jobs = read(root / "draw.json")
    todo = list(tasks(fixtures, folder, jobs))
    print(len(todo), "AC runs", flush=True)
    if args.dry_run:
        return
    if not args.verify:
        folder.mkdir(exist_ok=True)
        warmup(fixtures, folder, "compile")
        run(todo, args.jobs, 120)
    orders = []
    for mode in ("forward", "reverse"):
        logs, cases, readings, _ = replay([task for task in todo if task[3] == mode], 4)
        retries = list(isolated(fixtures, todo, cases))
        if retries:
            if not args.verify:
                run(retries, args.jobs, 120)
            added, proof, rows, _ = replay(retries, 4)
            logs = pd.concat([logs, added])
            cases = pd.concat([cases, proof])
            readings.extend(rows)
        write(args.out, "ac-" + mode + "-runs", logs)
        write(args.out, "ac-" + mode + "-cases", cases)
        values = pd.DataFrame(readings, columns=[*POINT, "vdd_v", mode])
        orders.append(values.set_index(POINT, verify_integrity=True))
    data = orders[0].join(orders[1].drop(columns="vdd_v"), how="inner")
    for col in ("forward", "reverse"):
        data[col] = data[col].map(lambda d: json.dumps(d, sort_keys=True, allow_nan=False))
    sizes = {(c["top"], j["pdk"], i): json.dumps(v, sort_keys=True) for j in jobs
             if j["category"] in (*arrays.SPAN, *radio.AMPLIFIERS) for c in j["cells"]
             for i, v in enumerate(c["sizes"], 1)}
    data["sizing"] = [sizes[t, p, i] for _, t, p, i, _ in data.index]
    write(args.out, "ac", data.reset_index())
    print(len(data), "paired AC points")


def matched_ac(data):
    """Discard a point if any small-signal result changed with ordering."""
    records = []
    for row in data.itertuples():
        left, right = json.loads(row.forward), json.loads(row.reverse)
        test = row.category + ("_port" if row.category in arrays.SPAN else "_rfac")
        if not disputed(left, right, {k: floor(k, test) for k in left.keys() | right.keys()}):
            records.append(dict(zip(POINT, (getattr(row, k) for k in POINT)), ac=left, ac_reverse=right,
                                sizing=row.sizing, vdd_v=row.vdd_v))
    return pd.DataFrame(records)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run-id", required=True)
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--jobs", type=int, default=8)
    parser.add_argument("--dry-run", action="store_true")
    parser.add_argument("--verify", action="store_true")
    args = parser.parse_args()
    if not args.run_id.isidentifier() or args.jobs < 1:
        parser.error("expected a plain identifier and a positive job count")
    main(args)
