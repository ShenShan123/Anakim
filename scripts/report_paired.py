"""Reconstruct the paired holdout comparisons and export auditable curves."""

import argparse
import os
from pathlib import Path
import sys

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.evaluation.paired_report import (CONFIG, KEYS, collect, coverage, curves, endpoint_changes, figure,
                                              forecasts, physical, summarize, training_counts, verify_comparison)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run-id", required=True)
    parser.add_argument("--export", type=Path, help="require the complete sweep and export portable results")
    args = parser.parse_args()
    if not args.run_id or args.run_id == ".." or Path(args.run_id).name != args.run_id:
        parser.error("invalid run ID")
    root = Path(os.getenv("ANAKIM_WORKDIR") or REPO)
    directory = root / "runs/experiments" / args.run_id
    fits, rows = collect(directory, root / "data/releases")
    if args.export:
        verify_comparison(fits)
    metrics = physical(rows)
    del rows
    summary = curves(metrics).merge(training_counts(fits), on=CONFIG, validate="many_to_one")
    categories = summarize(metrics, [*KEYS, "pdk", "category"])
    tables = dict(fits=fits, curves=summary, categories=categories, forecasts=forecasts(summary),
                  changes=endpoint_changes(categories))
    for name, table in tables.items():
        table.to_csv(directory / f"{name}.csv", index=False)
    print(f"{len(fits)} fits, {fits.checks.sum():,} checks, {fits.empty_tasks.sum():,} empty tasks", flush=True)
    if not args.export:
        return
    args.export.mkdir(exist_ok=True, parents=True)
    tables["coverage"] = coverage(root / "data/releases", metrics)
    for name, table in tables.items():
        table.to_csv(args.export / f"paired-{name}.csv", index=False, float_format="%.10g")
    keep = [*CONFIG[:7], "fold", "pdk", "category", "topology", "metric", "unit", "first", "support", "queries",
            "scored", "missing", "mae", "worst_pvt", "mape_n", "mape", "r2", "reference", "ref_scored",
            "ref_mae", "ref_mape_n", "ref_mape", "ref_r2", "relative_mae"]
    # Place matched estimates next to each other for inspection and compression.
    order = ["population", "pdk", "category", "topology", "metric", "support",
             "seed", "mode", "cap", "depth", "method"]
    metrics.loc[metrics.split == "test", keep].sort_values(order).to_csv(
        args.export / "paired-metrics.csv.gz", index=False, float_format="%.10g",
        compression={"method": "gzip", "mtime": 0, "compresslevel": 6})
    for k in (5, 10):
        plot = figure(summary, k)
        plot.savefig(args.export / f"paired-{k}.svg", metadata={"Date": None})
        plot.savefig(directory / f"preview-{k}.png", dpi=105)


if __name__ == "__main__":
    main()
