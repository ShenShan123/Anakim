"""Verify the accuracy experiments and export thresholds on eligible and constant rosters."""

import argparse
import os
from pathlib import Path
import shutil
import sys

import pandas as pd

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.files import read
from anakim.evaluation.accuracy import cluster_intervals, curves, figure, results, support_summary
from anakim.evaluation.paired_report import census, collect
from anakim.pdk.catalog import digest


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--runs", nargs="+", type=Path, required=True, help="fixed, rotating and duration directories")
    parser.add_argument("--support", type=Path, help="validation control directory")
    parser.add_argument("--herding", type=Path, help="selected support evaluation directory")
    parser.add_argument("--out", type=Path, required=True)
    args = parser.parse_args()
    root = Path(os.getenv("ANAKIM_WORKDIR") or REPO)
    studies = [collect(folder, root / "data/releases") for folder in args.runs]
    fits, scores = (pd.concat(parts, ignore_index=True) for parts in zip(*studies))
    if (fits.groupby(["fold", "seed", "cap", "steps", "batch"]).episodes.nunique().ne(1).any()
            or not fits.sampled_designs.eq(fits.designs).all() or not fits.sampled_pvts.eq(3 * fits.designs).all()
            or (fits.empty_tasks != 0).any()):
        raise ValueError("mismatched episodes, incomplete source coverage or empty tasks")
    table = results(scores)
    if (set(scores.draw) != {17, 29, 43}
            or not scores.loc[scores.support.eq(0), "draw"].eq(17).all()
            or not table.draws.eq(table.support.ne(0).astype(int) * 2 + 1).all()):
        raise ValueError("expected draws 17, 29 and 43, once at zero support")
    _, _, clusters, _ = census(root / "data/releases")
    summary = curves(table)
    intervals = cluster_intervals(table, clusters)
    args.out.mkdir(exist_ok=True, parents=True)
    for name, data in (("fits", fits), ("curves", summary), ("categories", curves(table, categories=True)),
                       ("intervals", intervals)):
        data.to_csv(args.out / f"accuracy-{name}.csv", index=False, float_format="%.10g")
    table.sort_values(["population", "split", "topology", "pdk", "metric", "support", "parameters", "steps"]).to_csv(
        args.out / "accuracy-metrics.csv.gz", index=False, float_format="%.12g",
        compression={"method": "gzip", "mtime": 0})
    print(f"{len(fits)} fits, {fits.checks.sum():,} checks, {len(table):,} metric rows after averaging draws")
    if args.support:
        info = read(args.support / "support.json")
        path = args.support / "validation.csv.gz"
        if (digest(path) != info["scores"] or not ((fits.contract == info["contract"])
                                                  & (fits.checkpoint == info["checkpoint"])).any()):
            raise ValueError("support experiment does not match the paired fits")
        controls = pd.read_csv(path)
        support_summary(controls).to_csv(args.out / "accuracy-support.csv", index=False, float_format="%.10g")
        shutil.copyfile(path, args.out / "accuracy-support-metrics.csv.gz")
        shutil.copyfile(args.support / "support.json", args.out / "accuracy-support.json")
        print(f'{info["checks"]} additional graph checks on fixed validation queries')
    herding = None
    if args.herding:
        checks = read(args.herding / "checks.json")
        selected = fits[(fits.depth == 41) & (fits.steps == 9600)]
        random = table[(table.depth == 41) & (table.steps == 9600)]
        expected = random[["population", "topology", "pdk", "support"]].drop_duplicates().shape[0]
        if (len(checks) != 4 or {v["checkpoint"] for v in checks.values()} != set(selected.checkpoint)
                or sum(v["checks"] for v in checks.values()) != expected):
            raise ValueError("expected the selected fixed fit and its three rotating counterparts")
        metrics = pd.read_csv(args.herding / "accuracy-herding-metrics.csv.gz")
        keys = ["population", "fold", "split", "category", "topology", "pdk", "metric", "support"]
        counts = ["unit", "queries", "scored", "missing", "mape_n", "common100"]
        pd.testing.assert_frame_equal(random.set_index(keys)[counts].sort_index(),
                                      metrics.set_index(keys)[counts].sort_index())
        herding = curves(metrics)
        herding.to_csv(args.out / "accuracy-herding.csv", index=False, float_format="%.10g")
        shutil.copyfile(args.herding / "accuracy-herding-metrics.csv.gz", args.out / "accuracy-herding-metrics.csv.gz")
        shutil.copyfile(args.herding / "checks.json", args.out / "accuracy-herding-checks.json")
        print(f"{expected:,} additional graph checks with the same query counts and masks")
    figure(summary, herding).savefig(args.out / "accuracy.svg", metadata={"Date": None})


if __name__ == "__main__":
    main()
