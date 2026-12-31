"""Run or replay independent functional sweeps on the registered process grids."""

import argparse
from concurrent.futures import ThreadPoolExecutor, as_completed
import json
from pathlib import Path
import random
import sys

import pandas as pd

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.ota import key
from anakim.performance import radio
from anakim.simulation.performance import disputed, floor
from anakim.simulation.qualification import write_json
from anakim.simulation.screen import Fixtures, MODES, TEMPS, check_sizes, draw, evaluate, grids, measure


def pilot_cells(pairs):
    """One best-performing SKY130 training schematic per category, ties broken by name."""
    observed = pairs[pairs.measured]
    only = observed[~observed.topology.duplicated(keep=False)]
    sky = only[only.pdk.eq("sky130")]
    return sky.sort_values(["train_working", "train_full_pass", "topology"],
                           ascending=[False, False, True]).drop_duplicates("category")


def refine(folder, fixtures, seed):
    """Explore legal neighbors of two-point passes, including failures on independent replay."""
    ids = ["category", "topology", "pdk"]
    replay = pd.read_csv(folder / "baseline-waves.csv.gz")
    gaps = pd.read_csv(folder / "gaps.csv.gz")
    bases = replay.groupby([*ids, "sizing"], as_index=False).working.sum()
    trials = pd.concat([bases, gaps[[*ids, "sizing", "working"]]])
    for (kind, top, kit), group in trials.groupby(ids):
        if group.working.max() != 2:
            continue
        _, params, _ = fixtures.deck(top, kit)
        levels, bias = grids(REPO, kind, kit, params)
        rng = random.Random(key([top, kit, seed]))
        parents = [json.loads(row) for row in group[group.working.eq(2)].sizing]
        seen = {tuple(json.loads(row)[p] for p in params) for row in group.sizing}
        sizes = []
        count = {"transmitter": 12, "filter": 48, "tuning": 48}.get(kind, 96)
        for _ in range(10000):
            candidate = rng.choice(parents).copy()
            for p in rng.sample(params, rng.choice([1, 2, 3])):
                if p == "vb":
                    candidate[p] = round(min(bias[1], max(bias[0], candidate[p] + rng.uniform(-.05, .05))), 6)
                else:
                    candidate[p] = rng.choice(levels[p])
            point = tuple(candidate[p] for p in params)
            if point not in seen:
                seen.add(point)
                sizes.append(candidate)
            if len(sizes) == count:
                break
        yield dict(category=kind, topology=top, pdk=kit, sizes=sizes)


def order_checks(folder, fixtures):
    """Use disputed readings only to propose fresh runs under fixed matrix ordering."""
    from collections import defaultdict
    from anakim.dataset.files import read

    proposed = defaultdict(dict)
    for mode in ("gaps", "ports", "refine", "stability"):
        data = pd.read_csv(folder / f"{mode}.csv.gz")
        paths = pd.read_csv(folder / f"{mode}-runs.csv")
        for (kind, top, kit), group in data.groupby(["category", "topology", "pdk"]):
            if group.stable.eq(3).any():
                continue
            logs = paths[paths.topology.eq(top) & paths.pdk.eq(kit)]
            if len(logs) != 6:
                raise ValueError("incomplete screen for order check")
            responses = []
            for record in logs.itertuples():
                path = REPO / "runs/hspice" / f"devices_{mode}" / record.batch
                raw = read(path / "attempt.json")["results"]
                values = pd.DataFrame.from_dict(raw, orient="index")
                responses.append(evaluate(kind, values, fixtures.headers[kit, record.temperature_c][2]).working)
            valid = pd.concat(responses, axis=1).sum(axis=1).eq(6)
            for sizing in group[group.row.astype(str).isin(valid[valid].index)].sizing:
                proposed[kind, top, kit][sizing] = json.loads(sizing)
    for (kind, top, kit), settings in proposed.items():
        if len(settings) == 1:
            extra = draw(REPO, kind, top, kit, fixtures.deck(top, kit)[1], 2, 20261230)
            settings.update({json.dumps(row, sort_keys=True): row for row in extra})
        yield dict(category=kind, topology=top, pdk=kit, sizes=list(settings.values()))


def plans(folder, fixtures, mode, seed):
    if mode == "filter":
        # The broad search identified a 50 uS, 4 pF, 0.79 setting on ASAP7.
        # Check nearby transconductances and damping on every kit.
        for kit in sorted(fixtures.models):
            grid, _ = grids(REPO, "filter", kit, ["width", "gmu", "damp", "cpf"])
            sizes = [dict(width=max(grid["width"]), gmu=g, damp=d, cpf=4)
                     for g in (40, 50, 63) for d in (.7, .79, .89, 1)]
            yield dict(category="filter", topology="git_hd_filter", pdk=kit, sizes=sizes)
        return
    if mode == "isolate":
        # Include negative controls when no setting survived matrix-order checks.
        keys = ["category", "topology", "pdk"]
        tested = set(pd.read_csv(folder / "order.csv.gz").set_index(keys).index)
        for source in ("ports", "gaps"):
            previous = pd.read_csv(folder / f"{source}.csv.gz")
            for cell, rows in previous.groupby(keys):
                if cell not in tested and rows.stable.max() < 3:
                    kind, top, kit = cell
                    examples = rows.sort_values(["working", "row"], ascending=[False, True]).head(12)
                    yield dict(category=kind, topology=top, pdk=kit, sizes=list(map(json.loads, examples.sizing)))
        return
    if mode == "order":
        yield from order_checks(folder, fixtures)
        return
    if mode == "refine":
        yield from refine(folder, fixtures, seed)
        return
    if mode == "stability":
        # Ringing at nominal temperature invalidated the original ASAP7 choice.
        top, kit = "lb_twostagea_a71_5", "asap7"
        levels, bias = grids(REPO, "opamp", kit, fixtures.deck(top, kit)[1])
        rng = random.Random(seed)
        sizes = []
        for _ in range(160):
            v = {p: rng.choice(grid) for p, grid in levels.items()}
            v.update(sink=rng.choice(levels["sink"][4:]), ccpf=rng.choice(levels["ccpf"][:4]),
                     vb=round(rng.uniform(*bias), 6))
            sizes.append(v)
        yield dict(category="opamp", topology=top, pdk=kit, sizes=sizes)
        # Check the oscillator again at the same resolution as its independent trace.
        prior = pd.read_csv(folder / "gaps-waves.csv.gz")
        for row in prior[prior.category.eq("tuning") & prior.temperature_c.eq(25)].itertuples():
            v = json.loads(row.sizing)
            widths = grids(REPO, row.category, row.pdk, ["width"])[0]["width"]
            sizes = [dict(v, width=w) for w in widths]
            yield dict(category=row.category, topology=row.topology, pdk=row.pdk, sizes=sizes)
        return
    pairs = pd.read_csv(folder / "coverage.csv.gz")
    if mode == "ports":
        selected = pilot_cells(pairs)
        kits = sorted(set(pairs.pdk) - {"sky130"})
        targets = [(r.category, r.topology, kit) for r in selected.itertuples() for kit in kits]
    else:
        base = pd.read_csv(folder / "baseline.csv")
        targets = list(base.loc[~base.working, ["category", "topology", "pdk"]].itertuples(index=False, name=None))
    for kind, top, kit in targets:
        _, params, _ = fixtures.deck(top, kit)
        count = 12 if mode == "ports" else 192 if kind in ("opamp", "ldo") else 64
        if kind in radio.METRICS:
            count = 6 if mode == "ports" else 12
        if kind == "filter":
            count = 24
        sizes = draw(REPO, kind, top, kit, params, count, seed)
        yield dict(category=kind, topology=top, pdk=kit, sizes=sizes)


def sweep(fixtures, folder, plan, temp, tag, verify, mode):
    top, kit = plan["topology"], plan["pdk"]
    deck, _, analysis = fixtures.deck(top, kit)
    if mode == "stability" and plan["category"] == "tuning":
        deck = deck.replace(".tran 1n", ".tran 20p").replace("runlvl=5 delmax=1n", "runlvl=6 delmax=20p")
    if mode in ("order", "isolate"):
        deck = deck.replace(".ENDDATA\n", ".ENDDATA\n.option nopiv\n")
    prefix, corner, vd = fixtures.headers[kit, temp]
    rows = dict(enumerate(plan["sizes"], 1))
    if tag == "reverse":
        rows = dict(reversed(rows.items()))
    path = folder / f"{top}-{kit}-{temp}-{tag}"
    raw, clean, evidence = measure(path, prefix + deck, rows, temp, analysis, top, kit, verify=verify)
    return raw, clean, dict(evidence, temperature_c=temp, corner=corner, vdd_v=vd, topology=top, pdk=kit, order=tag)


def compare(kind, first, second):
    a, left, info = first
    b, right, _ = second
    if set(a) != set(b):
        raise ValueError("inconsistent sweep population")
    vd = info["vdd_v"]
    statuses = [evaluate(kind, pd.DataFrame.from_dict(raw, orient="index"), vd) for raw in (a, b)]
    result = []
    for i in sorted(a):
        changed = disputed(a[i], b[i], {n: floor(n, kind + "_functional") for n in a[i].keys() | b[i].keys()})
        ok = i in left & right and not changed
        rec = dict(row=i, stable=ok, disputed=" ".join(sorted(changed)))
        for flag in ("working", "original_working"):
            rec[flag] = ok and all(state.loc[i, flag] for state in statuses)
        result.append(rec)
    return pd.DataFrame(result)


def run(args):
    fixtures = Fixtures(REPO, sky_run=args.run_id if args.mode == "filter" else None)
    folder = REPO / "runs/hspice" / args.run_id
    folder.mkdir(parents=True, exist_ok=True)
    tasks = list(plans(args.audit, fixtures, args.mode, args.seed))
    for task in tasks:
        _, fields, _ = fixtures.deck(task["topology"], task["pdk"])
        check_sizes(REPO, task["category"], task["pdk"], fields, task["sizes"])
    pin = folder / "draw.json"
    if pin.exists() or args.verify:
        if json.loads(pin.read_text()) != tasks:
            raise ValueError("changed sizing draw")
    else:
        write_json(pin, tasks)
    print(len(tasks), "cells", sum(len(t["sizes"]) for t in tasks), "settings", key(tasks), flush=True)
    if args.dry_run:
        return
    results, failed = {}, []
    with ThreadPoolExecutor(args.jobs) as pool:
        futures = {pool.submit(sweep, fixtures, folder, plan, temp, order, args.verify, args.mode): (i, temp, order)
                   for i, plan in enumerate(tasks) for temp in TEMPS for order in ("batch", "reverse")}
        for n, future in enumerate(as_completed(futures), 1):
            try:
                results[futures[future]] = future.result()
            except (OSError, ValueError) as error:
                print(futures[future], error, flush=True)
                failed.append(futures[future])
            if n % 30 == 0:
                print(n, "of", len(futures), "completed,", len(failed), "failed", flush=True)
    if failed:
        raise ValueError(f"{len(failed)} sweeps need inspection")
    scans, logs = [], []
    for i, plan in enumerate(tasks):
        checks = []
        for temp in TEMPS:
            pair = [results[i, temp, name] for name in ("batch", "reverse")]
            logs.extend(r[2] for r in pair)
            checks.append(compare(plan["category"], *pair).assign(temperature_c=temp))
        table = pd.concat(checks).groupby("row")[["stable", "working", "original_working"]].sum().astype(int)
        table["sizing"] = [json.dumps(v, sort_keys=True) for v in plan["sizes"]]
        scans.append(table.assign(**{k: plan[k] for k in ("category", "topology", "pdk")}))
    args.out.mkdir(parents=True, exist_ok=True)
    scan = pd.concat(scans).reset_index()
    scan.to_csv(args.out / f"{args.mode}.csv.gz", index=False, compression=dict(method="gzip", mtime=0))
    pd.DataFrame(logs).to_csv(args.out / f"{args.mode}-runs.csv", index=False)
    print(scan.groupby(["pdk", "topology"]).working.max().eq(3).groupby("pdk").sum())


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run-id", required=True)
    parser.add_argument("--audit", type=Path, required=True)
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--mode", choices=MODES, required=True)
    parser.add_argument("--seed", type=int, default=20261230)
    parser.add_argument("--jobs", type=int, default=8)
    parser.add_argument("--verify", action="store_true")
    parser.add_argument("--dry-run", action="store_true")
    args = parser.parse_args()
    if not args.run_id.isidentifier() or args.jobs < 1:
        parser.error("expected a plain identifier and a positive job count")
    run(args)
