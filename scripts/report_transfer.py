"""Verify matched support and query IDs before summarizing the Phase 1 comparisons."""

import argparse
import os
from pathlib import Path
import sys

import numpy as np
import pandas as pd

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.release import read
from anakim.dataset.transfer import BUDGETS, METRIC, RELEASES


def matched(folder: Path, reference: dict, seed: int | None = None) -> pd.DataFrame:
    info = read(folder / "manifest.json")
    budgets = BUDGETS[1:] if folder.name in ("trees", "gp", "mean", "tabpfn") else BUDGETS
    expected = 60 if folder.name in ("variants", "variants_technology") else 180
    if folder.name == "all":
        budgets = (0,)
    if (info["releases"] != RELEASES or info["method"] != folder.name or tuple(info["budgets"]) != budgets
            or info.get("support_seed") != seed
            or (0 in budgets and info["hidden_label_checks"] != expected * len(budgets))):
        raise ValueError(f"inconsistent benchmark configuration for {folder}")
    scores = pd.read_csv(folder / "scores.csv", float_precision="round_trip")
    if (scores.duplicated(["topology", "pdk", "support", "metric", "device_condition_id"]).any()
            or set(scores.method) != {folder.name} or not np.isfinite(scores.mae).all()):
        raise ValueError("invalid or duplicated score")
    count = 0
    for (top, pdk), cell in scores.groupby(["topology", "pdk"]):
        name = f"{top}-{pdk}"
        with np.load(folder / f"{name}.npz") as data:
            ids = tuple(tuple(data[key]) for key in ("support", "query", "conditions"))
            support, query, conditions = ids
            outputs = 1 if folder.name == "tabpfn" else 3
            known = reference.setdefault(name, ids)
            if (known[1:] != ids[1:] or (max(budgets) and known[0] != support) or set(support) & set(query)
                    or len(set(support)) != max(budgets) or len(support) != max(budgets) or len(set(query)) != len(query)
                    or tuple(data["budgets"]) != budgets or set(cell.support) != set(budgets)
                    or len(cell) != 3 * outputs * len(budgets) or set(cell.queries) != {len(query)}
                    or set(cell.device_condition_id) != set(conditions)
                    or set(cell.metric) != set(("idd_a", "supply_power_w", METRIC[cell.circuit.iloc[0]])[:outputs])):
                raise ValueError(f"unmatched designs or incomplete scores for {name}")
            count += len(query)
    if count != (30720 if expected == 60 else 59760) or len(reference) != 180:
        raise ValueError("missing Phase 1 test cells")
    return scores


def summarize(rows: pd.DataFrame, group: list[str]) -> pd.DataFrame:
    # Equal weight per topology–process cell despite differing holdout sizes.
    methods = ["run", "method"] if "run" in rows else ["method"]
    cell = rows.groupby([*methods, "pool", "circuit", "topology", "pdk", "metric", "support"])
    per_cell = cell.agg(mae=("mae", "mean"), worst=("mae", "max"), queries=("queries", "first"))
    keys = [*methods, *group, "metric", "support"]
    result = per_cell.groupby(keys).agg(cells=("mae", "size"), designs=("queries", "sum"),
                                       mae=("mae", "mean"), median_cell_mae=("mae", "median"),
                                       mean_worst_pvt_mae=("worst", "mean"))
    # Count functionality once per observation, alongside the primary metric only.
    counts = rows[rows.metric == "idd_a"].dropna(subset=["tp"]).groupby(keys)[["tp", "fp", "fn"]].sum()
    result["f1"] = 2 * counts.tp / (2 * counts.tp + counts.fp + counts.fn)
    return result.reset_index()


def familiar(run: Path, others: list[str], baselines: str | None, full: list[str], seed: int | None) -> None:
    """Compare identical queries across models, restricting local methods to each target population."""
    reference = {}
    scores = "scores" if seed is None else f"scores-{seed}"
    frames = []
    for name in [run.name, *others]:
        for method in ("technology", "variants", "variants_technology"):
            df = matched(run.parent / name / scores / method, reference, seed)
            frames.append(df.assign(run=name))
    if baselines:
        for method in ("trees", "gp", "tabpfn"):
            df = matched(run.parent / baselines / scores / method, reference, seed)
            for targets in frames[:3]:
                selected = df[df.topology.isin(targets.topology)]
                frames.append(selected.assign(run=method, method=targets.method.iloc[0]))
    for name in full:
        frames.append(matched(run.parent / name / scores / "all", reference, seed).assign(run=name))
    rows = pd.concat(frames)
    for name, group in (("comparison", ["pool"]), ("process", ["pool", "pdk"]), ("class", ["pool", "circuit"])):
        summarize(rows, group).to_csv(run / scores / f"{name}.csv", index=False, float_format="%.10g")
    print("Verified", len(reference), "matched cells for", scores)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run-id", required=True)
    parser.add_argument("--graph-run")
    parser.add_argument("--no-lut-run")
    parser.add_argument("--variants", action="store_true")
    parser.add_argument("--compare", nargs="+", help="Compare within-class pretraining runs by experiment ID")
    parser.add_argument("--baselines", help="Experiment with tabular baselines for the same support draw")
    parser.add_argument("--full", nargs="+", default=[], help="All-source zero-shot experiments")
    parser.add_argument("--support-seed", type=int)
    args = parser.parse_args()
    root = Path(os.environ.get("ANAKIM_WORKDIR") or REPO).expanduser() / "runs/experiments"
    run = root / args.run_id
    if args.compare:
        familiar(run, args.compare, args.baselines, args.full, args.support_seed)
        return
    folders = {m: run / "scores" / m for m in ("technology", "topology", "joint", "mean", "gp", "trees", "tabpfn")}
    if args.graph_run:
        folders["joint_graph"] = root / args.graph_run / "scores/joint"
    if args.no_lut_run:
        folders["joint_no_lut"] = root / args.no_lut_run / "scores/joint"
    reference = {}
    frames = []
    for method, folder in folders.items():
        scores = matched(folder, reference)
        frames.append(scores.assign(method=method))
    rows = pd.concat(frames)
    if args.variants:
        diagnostic = matched(run / "scores/variants", reference)
        subset = rows[rows.topology.isin(diagnostic.topology)]
        summary = summarize(pd.concat([diagnostic, subset]), ["pool"])
        summary.to_csv(run / "variants.csv", index=False, float_format="%.10g")
    for name, group in (("transfer", ["pool"]), ("process", ["pool", "pdk"]),
                        ("class", ["pool", "circuit"])):
        summary = summarize(rows, group)
        summary.to_csv(run / f"{name}.csv", index=False, float_format="%.10g")
    print("Verified", len(reference), "matched cells across", len(folders), "methods.")


if __name__ == "__main__":
    main()
