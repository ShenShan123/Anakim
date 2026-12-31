"""Freeze a follow-up sizing budget from a unified catalog, before collecting any measurements."""

import argparse
from collections import defaultdict
import json
from pathlib import Path
import random
import re
import sys

import pandas as pd

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.ota import key
from anakim.dataset.unified import CELL
from anakim.performance import benchmarks, radio
from anakim.simulation.screen import check_sizes, grids


def roster(cells):
    groups = cells.groupby(["category", "topology"])
    working = groups.working.transform("sum")
    full = groups.full_pass.transform("sum")
    improve = (cells.category.isin(benchmarks.RESPONSE) & ~cells.full_pass
               & full.lt(3) & working.ge(5))
    selected = cells[~cells.working | improve].copy()
    selected["kits"] = working
    selected["passes"] = full
    selected["goal"] = selected.working.map({True: "full", False: "working"})

    def budget(row):
        if row.category in radio.METRICS or row.category == "tuning":
            return 5 if row.kits >= 5 or row.best_points >= 2 else 2
        if row.category in ("opamp", "ldo"):
            return 48 if row.kits >= 5 else 20
        if row.category not in benchmarks.RESPONSE:
            return 32
        if row.kits >= 5:
            return 40 if row.goal == "working" or row.passes else 16
        if row.best_points >= 2 or row.kits >= 3:
            return 16
        return 6 if row.kits or row.best_points >= 1 else 3

    selected["count"] = [budget(r) for r in selected.itertuples()]
    return selected[[*CELL, "goal", "status", "kits", "passes", "count", "sizing"]].sort_values(CELL)


def search_rows(kind, top, kit, fields, n, parent):
    """Spread ratios over the whole legal grid and perturb the best earlier settings locally."""
    rng = random.Random(key([top, kit, "followup"]))
    grid, bias = grids(REPO, kind, kit, fields)
    rows = []
    seen = set()

    def add(row):
        token = tuple(row[k] for k in fields)
        if token not in seen and len(rows) < n:
            seen.add(token)
            rows.append(row)

    if parent:
        seen.add(tuple(parent[k] for k in fields))
    levels = list(range(n))
    rng.shuffle(levels)
    if set(grid) == {"width", "mir"}:
        pairs = [(w, m) for w in grid["width"] for m in grid["mir"]]
        rng.shuffle(pairs)
        pairs.sort(key=lambda pair: pair[0] / pair[1])
        ratios = [pairs[int((i + rng.random()) * len(pairs) / n)] for i in range(n)]
        rng.shuffle(ratios)
    else:
        ratios = []
    for i in range(100 * n):
        if len(rows) == n:
            break
        if parent and i % 3 == 1:
            row = parent.copy()
            if "vb" in fields:
                row["vb"] = round(max(bias[0], min(bias[1], row["vb"] + rng.uniform(-.04, .04))), 6)
            if "vb" not in fields or i % 2:
                p = rng.choice(list(grid))
                j = grid[p].index(parent[p])
                row[p] = rng.choice(grid[p][max(0, j - 2):j + 3])
        else:
            row = {k: rng.choice(v) for k, v in grid.items()}
            if ratios:
                row["width"], row["mir"] = ratios[i % n]
            if "vb" in fields:
                fraction = (levels[i % n] + rng.random()) / n
                row["vb"] = round(bias[0] + fraction * (bias[1] - bias[0]), 6)
        add(row)
    check_sizes(REPO, kind, kit, fields, rows)
    if len(rows) < 2:
        raise ValueError(f"no distinct sweep for {top}/{kit}")
    return rows


def local_rows(kit, prior, bias_used):
    """Check nearby biases at the strongest ratios, or cover the remaining pairs on a bias-free DUT."""
    grid, (lo, hi) = grids(REPO, prior.category.iat[0], kit, ["width", "mir", "vb"])
    seen = [json.loads(s) for s in prior.sizing]
    widths = grid["width"]
    if not bias_used:
        used = {(r["width"], r["mir"]) for r in seen}
        return [dict(width=w, mir=m, vb=round((lo + hi) / 2, 6)) for w in widths for m in widths
                if (w, m) not in used]
    candidates = []
    for parent in seen[:2]:
        for delta in (.002, -.002, .008, -.008, .02, -.02, .05, -.05):
            candidates.append(dict(parent, vb=round(max(lo, min(hi, parent["vb"] + delta)), 6)))
        for k in ("width", "mir"):
            i = widths.index(parent[k])
            for width in widths[max(0, i-2):i+3]:
                candidates.append({**parent, k: width})
    rows = []
    for row in candidates:
        if row not in seen and row not in rows:
            rows.append(row)
    return rows


def refine_search(fixtures, cells, evidence):
    """Use the preceding campaign to target one or two corner misses near qualification."""
    proposed = roster(cells)
    close = (proposed.kits.ge(5) & proposed.category.isin(set(benchmarks.RESPONSE) - {"tuning"})
             & (proposed.goal.eq("working") | proposed.passes.between(1, 2)))
    trials = pd.read_csv(evidence / "trials.csv.gz")
    previous = proposed.loc[close, CELL].merge(trials, on=CELL, validate="one_to_many")
    focus = proposed.set_index(CELL)
    draws = []
    for (kind, top, kit), group in previous.groupby(CELL):
        goal = focus.loc[(kind, top, kit), "goal"]
        metric = "working" if goal == "working" else "full_pass"
        if group[metric].max() < 2:
            continue
        best = group.sort_values([metric, "checked", "row"], ascending=[False, False, True])
        deck, fields, _ = fixtures.deck(top, kit)
        used = bool(re.search(r"\bvb\b", deck.split(".DATA candidates")[0]))
        values = local_rows(kit, best, used)
        if len(values) >= 2:
            check_sizes(REPO, kind, kit, fields, values)
            draws.append(dict(category=kind, topology=top, pdk=kit, goal=goal, count=len(values),
                              status="revisit", bias_used=used, sizes=json.dumps(values, sort_keys=True)))
    # Recheck selected settings that failed the standalone trace or order agreement.
    waves = pd.read_csv(evidence / "waves.csv.gz")
    disputed = waves[~waves.working][CELL].drop_duplicates()
    for (kind, top, kit), group in disputed.merge(trials, on=CELL).groupby(CELL):
        if (kind, top, kit) not in focus.index:
            continue
        ranked = group.sort_values(["paired_working", "working", "row"], ascending=[False, False, True])
        choices = [json.loads(s) for s in ranked.sizing.iloc[:max(2, int(ranked.paired_working.eq(3).sum()))]]
        draws.append(dict(category=kind, topology=top, pdk=kit, goal=focus.loc[(kind, top, kit), "goal"],
                          count=len(choices), status="trace", sizes=json.dumps(choices, sort_keys=True)))
    return pd.DataFrame(draws).drop_duplicates(CELL, keep="last").sort_values(CELL)


def search_jobs(fixtures, path, audit):
    roster = pd.read_csv(path)
    previous = pd.concat([pd.read_csv(audit / name / "trials.csv.gz") for name in
                          ("missing", "revisit", "ratios", "isolation", "fine")], ignore_index=True)
    previous = previous.sort_values(["working", "full_pass", "original_working", "checked", "row"],
                                    ascending=[False] * 4 + [True]).drop_duplicates(CELL)
    seeds = previous.set_index(CELL).sizing.to_dict()
    groups = defaultdict(list)
    for r in roster.itertuples():
        kind, top, kit = r.category, r.topology, r.pdk
        deck, fields, _ = fixtures.deck(top, kit)
        if "sizes" in roster:
            rows = json.loads(r.sizes)
            check_sizes(REPO, kind, kit, fields, rows)
        else:
            seed = r.sizing if pd.notna(r.sizing) else seeds.get((kind, top, kit))
            parent = {k: v for k, v in json.loads(seed).items() if k in fields} if seed else {}
            rows = search_rows(kind, top, kit, fields, r.count, parent)
        if len(rows) != r.count or len(rows) < 2:
            raise ValueError(f"wrong trial count for {top}/{kit}")
        unique = top if deck.count(".subckt ") != 1 or r.status == "pair" else ""
        gear = r.status == "incomplete"
        control = r.status if r.status in ("trace", "disputed", "pair") else ""
        groups[kind, kit, deck.split(".DATA candidates")[1], unique, gear, control].append(
            dict(top=top, sizes=rows, goal=r.goal))
    jobs = []
    for (kind, kit, _, _, gear, status), cells in groups.items():
        cap = 640
        if kind in ("opamp", "ldo"):
            cap = 220
        if kind in radio.METRICS or kind == "tuning":
            cap = 20
        if kit == "ihp_sg13g2" or kind == "passbank":
            cap //= 2
        size = 0
        for cell in cells:
            if not size or size + len(cell["sizes"]) > cap or len(job["cells"]) >= 88:
                job = dict(category=kind, pdk=kit, cells=[], gear=gear)
                if status:
                    job["fine" if kind == "ldo" else status] = True
                jobs.append(job)
                size = 0
            job["cells"].append(cell)
            size += len(cell["sizes"])
    return jobs


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--cells", type=Path, required=True)
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--refine", type=Path, help="first follow-up evidence directory")
    args = parser.parse_args()
    cells = pd.read_csv(args.cells)
    if args.refine:
        from anakim.simulation.screen import Fixtures
        search = refine_search(Fixtures(REPO), cells, args.refine)
    else:
        search = roster(cells)
    print(search.groupby("goal")["count"].agg(["size", "sum"]))
    search.to_csv(args.out, index=False, compression=dict(method="gzip", mtime=0))
