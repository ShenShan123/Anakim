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


def compare(ds, kind):
    keys = ["design_id", "condition_id"]
    audit = pd.read_csv(ds.file(kind, audit=True), low_memory=False,
                        usecols=lambda c: c in keys + ["retune_design_id"] or c.endswith("_reason"))
    metrics = [c.removesuffix("_reason") for c in audit if c.endswith("_reason")]
    if not metrics:
        return pd.DataFrame()
    fields = ["topology", "pdk", "corner", "temperature_c", "vdd_v"]
    rows = ds.table(kind, keys + fields + ["split", "functionality", *metrics])
    if not rows[keys].equals(audit[keys]):
        raise ValueError(f"misaligned audit in {kind}")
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
    records = []
    for metric in metrics:
        reason = audit[metric + "_reason"]
        missing = reason.notna() & ~reason.isin(NUMERICAL)
        covered = choices[metric].notna().reindex(rows.index, fill_value=False)
        frame = rows[["topology", "pdk"]].assign(
            category=kind, metric=metric, reason=reason, physical=missing, training=missing & train,
            validation=missing & rows.split.eq("validation"), test=missing & rows.split.eq("test"),
            retuned=missing & covered, retuned_functional=missing & covered & all_good,
            still_missing=missing & train & ~covered)
        records.append(frame[missing].groupby(["category", "topology", "pdk", "metric", "reason"]).sum())
    return pd.concat(records).reset_index()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--jobs", type=int, default=4)
    parser.add_argument("--csv", type=Path, help="Write counts by topology, process, metric and reason")
    args = parser.parse_args()
    with ProcessPoolExecutor(args.jobs) as pool:
        tasks = [pool.submit(compare, ds, k) for ds in map(Dataset, PHASES) for k in ds.categories]
        report = pd.concat([task.result() for task in tasks], ignore_index=True)
    if args.csv:
        report.to_csv(args.csv, index=False)
    print(report.groupby("category").sum(numeric_only=True).to_string())
    print(report.sum(numeric_only=True).to_dict())


if __name__ == "__main__":
    main()
