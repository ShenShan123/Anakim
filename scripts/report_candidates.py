"""Join the independent engineering evidence without changing release scores or partitions."""

import argparse
import json
from pathlib import Path
import sys

import numpy as np
import pandas as pd

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.endpoints import TEST_PDKS
from anakim.dataset.joint import MANIFESTS
from anakim.pdk.catalog import digest
from anakim.simulation.qualification import write_json
from anakim.simulation.screen import MODES, selection

CELL = ["category", "topology", "pdk"]
SIZING = [*CELL, "sizing"]
KITS = {"gf180mcu": "GF180", "sky130": "SKY130", "ihp_sg13g2": "IHP", "icsprout55": "ICsprout55",
        "freepdk45": "FreePDK45", "asap7": "ASAP7", "freepdk3": "FreePDK3"}


def rechecks(folder, mode):
    waves = pd.read_csv(folder / f"{mode}-waves.csv.gz")
    if (waves.duplicated([*CELL, "temperature_c"]).any() or not waves.temperature_c.isin([-40, 25, 125]).all()
            or not waves.groupby(SIZING).size().eq(3).all() or waves[["working", "agrees"]].isna().any().any()):
        raise ValueError(f"incomplete single-run evidence for {mode}")
    result = waves.groupby(SIZING, as_index=False)[["working", "original_working", "agrees"]].all()
    records = selection(folder, mode)
    if mode != "baseline":
        for col in ("working", "original_working"):
            records[col] = records[col].eq(3) & records.stable.eq(3)
        records["full_pass"] = False
        records["design_id"] = ""
    check = result.merge(records, on=SIZING, validate="one_to_one", how="outer", indicator=True,
                         suffixes=("_single", ""))
    if not check._merge.eq("both").all():
        raise ValueError(f"unmatched waveforms for {mode}")
    check["accepted"] = check.agrees & check.working & check.working_single
    check["original"] = check.accepted & check.original_working & check.original_working_single
    check["strict"] = check.original & check.full_pass
    return check[[*SIZING, "design_id", "working", "working_single", "agrees",
                  "accepted", "original", "strict"]].assign(source=mode)


def confirmed(folder):
    choices = pd.read_csv(folder / "choices.csv.gz")
    if not choices.split.eq("train").all() or choices.duplicated(CELL).any():
        raise ValueError("invalid source selection")
    # The 462 measured test-kit cells all have separate waveform checks, including failures.
    other = choices[~choices.pdk.isin(TEST_PDKS) & choices.working].copy()
    other = other.assign(source="release", strict=other.full_pass, original=other.original_working)
    checks = pd.concat([rechecks(folder, mode) for mode in ("baseline", *MODES)], ignore_index=True)
    first = checks[checks.source.isin(["baseline", "gaps"])]
    prior = choices[choices.pdk.isin(TEST_PDKS)]
    if (len(first) != len(prior) or first.duplicated(CELL).any() or not first.merge(
            prior, on=CELL, how="outer", indicator=True)._merge.eq("both").all()):
        raise ValueError("missing target-kit verification")
    good = pd.concat([other, checks[checks.accepted]], ignore_index=True)
    best = good.sort_values(["strict", "original", "source"], ascending=[False, False, True]).drop_duplicates(CELL)
    return best[[*SIZING, "source", "strict", "original", "design_id"]], checks


def unresolved(folder, best):
    """One record for each original target-kit cell without a confirmed operating point."""
    base = pd.read_csv(folder / "baseline.csv").set_index(CELL)
    failed = base.loc[~base.index.isin(best.set_index(CELL).index)].copy()
    records = pd.concat([pd.read_csv(folder / f"{mode}.csv.gz") for mode in MODES])
    records["sizing"] = records.sizing.map(lambda x: json.dumps(json.loads(x), sort_keys=True))
    summary = records.assign(complete=records.stable.eq(3)).groupby(CELL).agg(
        distinct_sizings=("sizing", "nunique"), trials=("sizing", "size"),
        stable_trials=("complete", "sum"), best_passing_points=("working", "max"))
    fields = ["screened", "points", "missed_limits"]
    result = failed[fields].add_prefix("baseline_").join(summary)
    if result.trials.isna().any():
        raise ValueError("untested target-kit gap")
    return result.reset_index()


def combine(pairs, best, trials):
    """Leave diagnostic misses and one-way searches out of the confirmed candidate list."""
    if pairs.duplicated(CELL).any() or best.duplicated(CELL).any():
        raise ValueError("repeated process cell")
    required = pairs[~pairs.measured | pairs.train_working.eq(0)]
    if (trials.duplicated(SIZING).any() or (trials.working > trials.checked).any()
            or (trials.limits_passed > trials.limits_tested).any() or (trials.limits_tested > trials.checked).any()
            or not trials.checked.between(0, 3).all() or not required[CELL].merge(
                trials[CELL].drop_duplicates(), how="outer", indicator=True)._merge.eq("both").all()):
        raise ValueError("broad screen population mismatch")
    counts = trials.assign(completed=trials.checked.eq(3), passed=trials.working.eq(3)).groupby(CELL).agg(
        tried=("row", "size"), completed=("completed", "sum"), passed=("passed", "sum"))
    passing = trials[trials.working.eq(3)].sort_values(
        ["limits_passed", "original_working", "row"], ascending=[False, False, True]).drop_duplicates(CELL)
    passing["screen_limits"] = np.select(
        [passing.limits_passed.eq(3), passing.limits_tested.eq(3)], ["passed", "missed"], "not_assessed")
    result = pairs[CELL + ["measured", "train_working"]].join(counts, on=CELL)
    result = result.merge(best, how="left", on=CELL, validate="one_to_one")
    result = result.merge(passing[[*CELL, "sizing", "screen_limits"]].rename(columns={"sizing": "screen_sizing"}),
                          how="left", on=CELL, validate="one_to_one")
    result["status"] = np.select(
        [result.strict.eq(True), result.source.notna(), result.screen_sizing.notna(),
         result.tried.isna(), result.completed.lt(result.tried)],
        ["strict", "basic", "screen_only", "recheck_failed", "incomplete"], "no_pass")
    if result.sizing.notna().sum() != len(best):
        raise ValueError("unknown confirmed cells")
    for name in ("tried", "completed", "passed", "train_working"):
        result[name] = result[name].astype("Int64")
    return result.sort_values(CELL)


def by_category(status):
    """Count a topology in the last column only if a sizing worked on each of the seven kits."""
    positive = status.status.isin(["strict", "basic", "screen_only"])
    matrix = status.assign(operating=positive).pivot(index=["category", "topology"],
                                                     columns="pdk", values="operating")
    if set(matrix) != set(KITS) or matrix.isna().any().any():
        raise ValueError("incomplete seven-process status grid")
    matrix = matrix[list(KITS)].assign(all_seven=matrix.all(axis=1))
    counts = matrix.groupby(level="category").sum()
    counts.insert(0, "topologies", matrix.groupby(level="category").size())
    return counts.sort_index()


def chart(counts):
    """The color represents the share within a row. The text gives counts."""
    height = 160 + 30 * len(counts)
    result = [f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1110 {height}" role="img">',
              '<title>Topologies with an operating sizing at all three conditions</title>',
              '<rect width="100%" height="100%" fill="white"/>',
              '<g font-family="DejaVu Sans, sans-serif" fill="#133544" font-size="14">',
              '<text x="18" y="31" font-size="22" font-weight="bold">Three-point operation by process</text>',
              '<text x="18" y="56">Counts include preliminary sweeps. Darker cells indicate a larger share of the category.</text>',
              '<text x="18" y="88">Category</text>']
    for i, title in enumerate(["Total", *KITS.values(), "All seven"]):
        result.append(f'<text text-anchor="middle" x="{184+108*i}" y="88">{title}</text>')
    palette = ["#f2f4f5", "#d6ede9", "#a4d9d1", "#63b9ac", "#227d76", "#105755"]
    for row, (name, series) in enumerate([*counts.iterrows(), ("Total", counts.sum())]):
        y = 111 + 30 * row
        result.append(f'<text x="18" y="{y}">{name}</text>')
        for col, value in enumerate(series):
            x = 184 + 108*col
            amount = int(value)
            fraction = amount / series.topologies
            shade = int(np.ceil(fraction * 5)) if col else 0
            ink = "white" if shade >= 4 else "#133544"
            result.append(f'<rect x="{x-52}" y="{y-19}" width="104" height="27" rx="3" fill="{palette[shade]}"/>')
            result.append(f'<text text-anchor="middle" x="{x}" y="{y}" fill="{ink}">{amount:,}</text>')
    return "\n".join([*result, "</g></svg>", ""])


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--confirmed-only", action="store_true")
    args = parser.parse_args()
    folder = args.out
    best, checks = confirmed(folder)
    checks.to_csv(folder / "checks.csv", index=False)
    unresolved(folder, best).to_csv(folder / "unconfirmed.csv", index=False)
    best.sort_values(CELL).to_csv(folder / "candidates.csv.gz", index=False, compression=dict(method="gzip", mtime=0))
    print(best.groupby("pdk").agg(accepted=("sizing", "size"), strict=("strict", "sum"), original=("original", "sum")))
    if args.confirmed_only:
        return
    pairs = pd.read_csv(folder / "coverage.csv.gz")
    status = combine(pairs, best, pd.read_csv(folder / "trials.csv.gz"))
    status.to_csv(folder / "status.csv.gz", index=False, compression=dict(method="gzip", mtime=0))
    totals = pd.crosstab(status.pdk, status.status)
    totals.to_csv(folder / "summary.csv")
    counts = by_category(status)
    counts.to_csv(folder / "categories.csv")
    (folder / "operation.svg").write_text(chart(counts))
    print(totals)
    print("seven-kit coverage", counts.all_seven.sum())
    write_json(folder / "audit.json", dict(manifests=MANIFESTS,
               limits=digest(REPO / "configs/performance_limits.csv"),
               queries=digest(REPO / "docs/performance/challenge/queries.json"),
               sha256={p.name: digest(p) for p in sorted(folder.iterdir()) if p.suffix in {".csv", ".gz", ".svg"}}))


if __name__ == "__main__":
    main()
