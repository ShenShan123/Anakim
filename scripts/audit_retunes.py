"""Count eligible missing measurements with verified values at the linked training settings."""

import argparse
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
import sys

import pandas as pd

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.phases import Dataset, PHASES

NUMERICAL = {"solver_disagreement", "below_dc_resolution", "dc_grid_disagreement"}


def compare(ds, kind, imports=False):
    keys = ["design_id", "condition_id"]
    audit = pd.read_csv(ds.file(kind, audit=True), low_memory=False,
                        usecols=lambda c: c in keys + ["retune_design_id"]
                        or c.endswith("_reason") or c.startswith("optimized_"))
    metrics = [c.removesuffix("_reason") for c in audit if c.endswith("_reason")]
    if not metrics:
        return pd.DataFrame()
    fields = ["topology", "pdk", "corner", "temperature_c", "vdd_v"]
    rows = ds.table(kind, keys + fields + ["split", "functionality", *metrics])
    if not rows[keys].equals(audit[keys]):
        raise ValueError(f"misaligned audit in {kind}")
    keep = rows.topology.isin(ds.imported).eq(imports)
    if not keep.any():
        return pd.DataFrame()
    rows, audit = rows[keep], audit[keep]
    metrics = [m for m in metrics if audit[m + "_reason"].notna().any()]
    if not metrics:
        return pd.DataFrame()
    # One source observation may have several blank metrics. Count each once, even if
    # the same proposed settings help another source design as well.
    train = rows.split.eq("train")
    linked = audit.retune_design_id.notna()
    if (linked & ~train).any():
        raise ValueError("retuning an evaluation design")
    ref = rows[train].set_index(["design_id", *fields], verify_integrity=True)
    index = pd.MultiIndex.from_frame(rows.loc[linked, fields].assign(design_id=audit.retune_design_id)
                                    [["design_id", *fields]])
    choices = ref.loc[index, metrics].set_axis(rows.index[linked])
    functional = rows[train].functionality.eq("functional").groupby(rows.design_id).all()
    all_good = audit.retune_design_id.isin(functional.index[functional])
    optimized_good = pd.Series(False, index=rows.index)
    if "optimized_design_id" in audit:
        if (audit.optimized_design_id.notna() & ~train).any():
            raise ValueError("optimizing an evaluation design")
        optimized_good = audit.optimized_functionality.eq("functional").groupby(rows.design_id).transform("all")
    records = []
    distinct = 0
    for metric in metrics:
        reason = audit[metric + "_reason"]
        missing = reason.notna() & ~reason.isin(NUMERICAL)
        covered = choices[metric].notna().reindex(rows.index, fill_value=False)
        pending = missing & train & ~covered
        gained = pending & audit.get("optimized_" + metric, pd.Series(index=rows.index, dtype=float)).notna()
        if gained.any():
            keys = ["optimized_design_id", "optimized_condition_id"]
            distinct += len(audit.loc[gained, keys].drop_duplicates())
        frame = rows[["topology", "pdk"]].assign(
            category=kind, metric=metric, reason=reason, physical=missing, training=missing & train,
            validation=missing & rows.split.eq("validation"), test=missing & rows.split.eq("test"),
            retuned=missing & covered, retuned_functional=missing & covered & all_good,
            optimized=gained, optimized_functional=gained & optimized_good, still_missing=pending & ~gained)
        records.append(frame[missing].groupby(["category", "topology", "pdk", "metric", "reason"]).sum())
    report = pd.concat(records).reset_index()
    report.attrs["distinct"] = distinct
    return report


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--jobs", type=int, default=4)
    parser.add_argument("--imports", action="store_true", help="Audit the imported cohorts separately")
    parser.add_argument("--csv", type=Path, help="Write counts by topology, process, metric and reason")
    args = parser.parse_args()
    with ProcessPoolExecutor(args.jobs) as pool:
        tasks = [pool.submit(compare, ds, k, args.imports) for ds in map(Dataset, PHASES) for k in ds.categories]
        parts = [task.result() for task in tasks]
        report = pd.concat(parts, ignore_index=True)
    if args.csv:
        report.to_csv(args.csv, index=False)
    print(report.groupby("category").sum(numeric_only=True).to_string())
    print(report.sum(numeric_only=True).to_dict())
    print(sum(p.attrs.get("distinct", 0) for p in parts), "distinct newly covered settings × PVT × metric values")


if __name__ == "__main__":
    main()
