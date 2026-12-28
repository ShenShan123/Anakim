"""Compare the two frozen training seeds with and without averaging across metric orders."""

import argparse
import os
from pathlib import Path
import sys
import time

import numpy as np
import pandas as pd
import torch

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.asap7 import FOLDS
from anakim.dataset.joint import SPLITS
from anakim.dataset.performance import SLOTS
from anakim.dataset.transfer import BUDGETS
from anakim.evaluation.accuracy import passes, summarize
from anakim.evaluation.joint import batches, checked
from anakim.evaluation.paired import EnsembleGrid, scores
from anakim.evaluation.performance import support_mean
from anakim.evaluation.support import herd
from anakim.simulation.qualification import write_json
from validate_support import fit_dataset, restore


def choose(table):
    """Maximize validation passes at 20 and 100 on the common roster. Prefer fewer views on ties."""
    val = table[table.split.eq("validation")]
    ample = set(val.loc[val.support.eq(100), "topology"])
    sample = val[val.topology.isin(ample) & val.support.isin([20, 100])]
    return float(passes(sample).groupby(sample.weight).sum().idxmax())


def restore_fold(folders, dataset, device, fold, fits):
    models = {}
    for folder in folders:
        if f"-f{fold}-" not in folder.name:
            continue
        job, info, model, norm, held = restore(folder, dataset, device)
        if (job.method != "distance_permuted" or job.mode != "asinh_mid" or job.depth != 41
                or job.steps != 9600 or job.fold != fold or job.seed in models):
            raise ValueError("expected unique selected fits in each fold")
        models[job.seed] = model
        fits[job.name] = info["checkpoint"]
    if set(models) != {20261221, 20261222}:
        raise ValueError("expected both seeds")
    return models, norm, held


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--fits", type=Path, nargs="+", required=True)
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--device", default="cpu")
    args = parser.parse_args()
    device = args.device
    root = Path(os.getenv("ANAKIM_WORKDIR") or REPO)
    dataset = fit_dataset(root, args.fits[0])
    rng = np.random.default_rng(17)
    perms = [rng.permutation(SLOTS) for _ in range(8)]
    orders = [(torch.as_tensor(p, device=device), torch.as_tensor(p.argsort(), device=device)) for p in perms]
    fits, rows = {}, []
    for fold in range(FOLDS):
        models, norm, held = restore_fold(args.fits, dataset, device, fold, fits)
        ordered = list(herd(held, max(BUDGETS)))
        start = time.monotonic()
        for _, ks, maximum, val, group in batches(ordered, BUDGETS, [None]):
            grid = EnsembleGrid([c for _, c in group], device, norm, orders)
            for k in ks:
                output = checked(grid, list(models.values()), maximum, k)
                for w, predictions in zip(grid.weights, np.split(output, len(grid.weights), axis=-1)):
                    for (_, c), pred in zip(group, predictions):
                        for split, values in zip(SPLITS, np.split(pred, [val], axis=1)):
                            ref = support_mean(c, 5 if k <= 5 else 10, None, split)
                            rows.extend(dict(r, weight=w, fold=fold) for r in
                                        scores(c, values * c.unit, split, k, "herding", ref))
        print(f"fold {fold} took {time.monotonic() - start:.1f} seconds", flush=True)
    table = pd.DataFrame(rows)
    keys = ["split", "topology", "pdk", "metric", "support"]
    if (table.duplicated([*keys, "weight"]).any() or table.groupby(keys).size().ne(len(grid.weights)).any()
            or table.topology.nunique() != 220 or table.category.nunique() != 42):
        raise ValueError("incomplete or duplicated ensemble scores")
    chosen = choose(table)
    table = table[table.split.eq("validation") | table.weight.eq(chosen)].copy()
    table["draws"], table["passed_draws"] = 1, passes(table).astype(int)
    ample = table.topology.isin(set(table.loc[table.support.eq(100), "topology"]))
    frames = []
    for cohort, data in (("eligible", table), ("common100", table[ample])):
        for pdks in ([], ["pdk"]):
            part = summarize(data, ["weight", "split", "support", *pdks])
            if not pdks:
                part["pdk"] = "both"
            frames.append(part.assign(roster=cohort))
    args.out.mkdir(exist_ok=True, parents=True)
    pd.concat(frames, ignore_index=True).to_csv(args.out / "ensemble-curves.csv", index=False, float_format="%.10g")
    table[table.weight.eq(chosen)].to_csv(args.out / "ensemble-metrics.csv.gz", index=False, float_format="%.12g",
                                          compression={"method": "gzip", "mtime": 0})
    write_json(args.out / "ensemble.json", dict(weight=chosen, permutations=[p.tolist() for p in perms],
                                                checkpoints=fits, manifests=dataset[2]["manifests"]))
    print("selected validation weight", chosen)


if __name__ == "__main__":
    main()
