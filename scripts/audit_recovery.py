"""Count original source gaps, recovered offsets and additional transient labels by process."""

import argparse
from pathlib import Path
import sys

import pandas as pd

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.performance import FINAL_TARGETS, NEW_TARGETS, ONCE
from anakim.dataset.phases import Dataset, PHASES, transfer_sources


def count(ds):
    allowed = transfer_sources(ds.load("graphs"), ds.transfer_holdouts)
    coverage = pd.read_csv(ds.folder / "coverage.csv")
    for kind in ds.categories:
        missing = coverage[coverage.category.eq(kind) & coverage.missing.gt(0)]
        metrics = sorted(set(missing.metric).intersection(FINAL_TARGETS[kind]))
        extra = NEW_TARGETS.get(kind, ())
        if not metrics and not extra:
            continue
        audit = [f"{m}_reason" for m in metrics]
        if kind == "ota":
            audit.append("range_offset_v_outcome")
        rows = ds.table(kind, ["topology", "pdk", "split", "temperature_c", *metrics, *extra, *audit])
        source = rows[rows.topology.isin(allowed) & ~rows.pdk.isin(ds.manifest["test_pdks"]) & rows.split.eq("train")]
        for pdk, data in source.groupby("pdk"):
            cell = dict(phase=ds.phase, category=kind, pdk=pdk)
            for metric in metrics:
                blank = data[metric].isna()
                if metric in ONCE:
                    blank &= data.temperature_c.eq(25)
                reasons = data[f"{metric}_reason"]
                if not reasons.notna().equals(blank):
                    raise ValueError(f"unexplained source mask for {kind} {metric}")
                if kind == "ota" and metric == "offset_v":
                    reasons = reasons.mask(data.range_offset_v_outcome.eq("below_dc_resolution"), "below_dc_resolution")
                for reason, group in data.groupby(reasons):
                    remaining = group[metric].isna().sum()
                    yield dict(cell, metric=metric, reason=reason, original_missing=len(group),
                               recovered=len(group)-remaining, missing=remaining, added=0)
            for metric in extra:
                if data[metric].isna().any():
                    raise ValueError(f"incomplete transient targets for {kind} {metric}")
                yield dict(cell, metric=metric, reason="new_target", original_missing=0,
                           recovered=0, missing=0, added=len(data))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, required=True)
    args = parser.parse_args()
    report = pd.DataFrame(row for ds in map(Dataset, PHASES) for row in count(ds))
    report.to_csv(args.out, index=False)
    print(report.groupby("category").sum(numeric_only=True).to_string())
    print(report.sum(numeric_only=True).to_dict())


if __name__ == "__main__":
    main()
