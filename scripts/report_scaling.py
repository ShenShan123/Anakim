"""Audit a complete pretraining sweep and fit scaling curves on validation metrics."""

import argparse
from dataclasses import asdict
import os
from pathlib import Path
import sys

import numpy as np
import pandas as pd

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.release import read
from anakim.dataset.transfer import RELEASES
from anakim.evaluation.scaling import curves, forecast, power
from anakim.pdk.catalog import digest
from anakim.training.scaling import BATCH, LAYERS, PAIRS, QUERIES, SEEDS, flops_per_step, schedule
from anakim.training.transfer import Fold


def load_results(root: Path, diversity: bool = False) -> tuple[pd.DataFrame, pd.DataFrame]:
    runs, metrics = [], []
    for real, predictive in PAIRS:
        fold = Fold("", real, variants=True, paired_pdk=predictive)
        folder = root / fold.name
        manifest = read(folder / "manifest.json")
        if (manifest["releases"] != RELEASES or manifest["fold"] != asdict(fold)
                or manifest["schedule"] != [asdict(s) for s in schedule(diversity)]
                or not manifest["relative"] or not manifest["lut"]
                or (manifest["layers"], manifest["batch"], manifest["queries"]) != (LAYERS, BATCH, QUERIES)):
            raise ValueError(f"inconsistent sweep in {folder}")
        expected = None
        source = {top for top, _, method in manifest["partition"] if method == "known"}
        for seed in SEEDS:
            previous = set()
            for n, scale in enumerate(schedule(diversity), start=1):
                path = folder / str(seed) / scale.name
                stats = read(path / "training.json")
                selected = set(stats["topologies"]) if diversity else source
                cells_expected = 20 * n if diversity else 80
                if not previous <= selected <= source or len(selected) * 4 != cells_expected:
                    raise ValueError(f"non-nested or excluded source topology in {path}")
                previous = selected
                if (stats["sha256"] != digest(path / "model.pt") or stats["scores_sha256"] != digest(path / "validation.csv")
                        or stats["scale"] != asdict(scale) or stats["seed"] != seed
                        or stats["source_cells"] != cells_expected or stats["history"][-1]["step"] != scale.steps
                        or stats["train_designs"] != (cells_expected * scale.limit if scale.limit else 298640)
                        or stats["estimated_flops"] != scale.steps * flops_per_step(scale.width)):
                    raise ValueError(f"invalid experiment {path}")
                rows = pd.read_csv(path / "validation.csv", float_precision="round_trip")
                keys = rows[["method", "topology", "pdk", "metric", "support", "device_condition_id", "queries"]]
                if expected is None:
                    expected = keys
                if (not expected.equals(keys) or len(rows) != (3240 if diversity else 6120) or keys.duplicated().any()
                        or not np.isfinite(rows.mae).all()):
                    raise ValueError(f"validation coverage changed in {path}")
                run = dict(pair=real + "+" + predictive, seed=seed, topologies=len(selected), **asdict(scale),
                           designs=stats["train_designs"], sampled=stats["sampled_designs"],
                           parameters=stats["parameters"], flops=stats["estimated_flops"])
                runs.append(dict(run, seconds=stats["train_seconds"], validation_seconds=stats["validation_seconds"],
                                 checkpoint=stats["sha256"]))
                # Equal cell weights and a worst-PVT error computed separately per cell.
                labels = ["method", "pool", "metric", "support"]
                cells = rows.groupby([*labels, "topology", "pdk"]).agg(
                    mae=("mae", "mean"), worst=("mae", "max"), designs=("queries", "first"))
                summary = cells.groupby(labels).agg(mae=("mae", "mean"), worst=("worst", "mean"),
                                                    queries=("designs", "sum"), cells=("mae", "size"))
                counts = rows[rows.metric == "idd_a"].groupby(labels)[["tp", "fp", "fn"]].sum()
                summary["f1"] = 2 * counts.tp / (2 * counts.tp + counts.fp + counts.fn)
                metrics.append(summary.reset_index().assign(**run))
    return pd.DataFrame(runs), pd.concat(metrics, ignore_index=True)


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run-id", required=True)
    parser.add_argument("--diversity", help="Run ID for the fixed-count diversity control")
    args = parser.parse_args()
    root = Path(os.environ.get("ANAKIM_WORKDIR") or REPO).expanduser() / "runs/experiments" / args.run_id
    runs, results = load_results(root)
    data = curves(results)
    if args.diversity:
        extra, varying = load_results(root.parent / args.diversity, diversity=True)
        runs = pd.concat([runs, extra])
        results = pd.concat([results, varying])
        comparison = results[(results.designs == 46080) & results.method.isin(["variants", "variants_technology"])]
        data = pd.concat([data, comparison.assign(axis="topologies", scale=comparison.topologies)])
    runs.to_csv(root / "fits.csv", index=False)
    results.to_csv(root / "validation.csv", index=False)
    labels = ["axis", "method", "pool", "metric", "support"]
    summary = data.groupby([*labels, "scale"]).agg(
        mae=("mae", "mean"), sd=("mae", "std"), mean_worst_pvt_mae=("worst", "mean"), mean_f1=("f1", "mean"),
        parameters=("parameters", "first"), designs=("designs", "first"), min_sampled=("sampled", "min"),
        steps=("steps", "first"), estimated_flops=("flops", "first"), fits=("mae", "size")).reset_index()
    if not (summary.fits == len(PAIRS) * len(SEEDS)).all():
        raise ValueError("incomplete paired trials")
    summary.to_csv(root / "curves.csv", index=False, float_format="%.10g")
    forecasts = []
    for key, group in data[(data.metric == "idd_a") & (data.axis != "topologies")].groupby(labels):
        panel = group.pivot(index="scale", columns=["pair", "seed"], values="mae").sort_index()
        x = panel.index.to_numpy()
        y = panel.mean(axis=1).to_numpy()
        trial_exponents = [power(x[:-1], col.to_numpy()[:-1])[1] for _, col in panel.items()]
        forecasts.append(dict(zip(labels, key), **forecast(x, y), min_alpha=min(trial_exponents),
                              max_alpha=max(trial_exponents), decreasing_trials=sum(a > 0 for a in trial_exponents)))
    pd.DataFrame(forecasts).to_csv(root / "forecasts.csv", index=False, float_format="%.10g")
    print(f"Verified {len(runs)} fits, {len(summary)} validation means and {len(forecasts)} forecasts.")


if __name__ == "__main__":
    main()
