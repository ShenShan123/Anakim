"""Select a frozen graph ensemble and a support-only kernel blend on validation."""

import argparse
import itertools
import os
from pathlib import Path
import sys
import time

import numpy as np
import pandas as pd

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.asap7 import FOLDS
from anakim.dataset.joint import fingerprint
from anakim.dataset.transfer import BUDGETS
from anakim.evaluation.accuracy import passes, summarize
from anakim.evaluation.joint import batches, checked
from anakim.evaluation.paired import BlendGrid, scores
from anakim.evaluation.performance import support_mean
from anakim.evaluation.support import herd
from anakim.simulation.qualification import write_json
from ensemble_performance import restore_fold
from validate_support import fit_dataset

WEIGHTS = list(itertools.product((0., .25, .5, .75), (0., .25, .5)))
KEYS = ["support", "masked", "local"]


def evaluate(folds, device, weights, split):
    """Never batch test queries during selection. Check all hidden PVT siblings."""
    validation = split == "validation"
    rows, checks = [], 0
    for fold, (models, norm, ordered) in enumerate(folds):
        for _, ks, maximum, val, group in batches(ordered, BUDGETS, [None], validation_only=validation):
            grid = BlendGrid([c for _, c in group], device, norm, weights)
            for k in ks:
                output = checked(grid, models, maximum, k)
                checks += len(group)
                if not validation:
                    output = output[:, :, val:]
                for (_, c), pred in zip(group, output):
                    ref = support_mean(c, 5 if k <= 5 else 10, None, split)
                    for (a, b), part in zip(weights[k], np.split(pred, len(weights[k]), axis=-1)):
                        rows.extend(dict(r, masked=a, local=b, fold=fold) for r in
                                    scores(c, part * c.unit, split, k, "herding", ref))
    table = pd.DataFrame(rows)
    ids = ["topology", "pdk", "metric"]
    counts = table.groupby([*ids, "support"]).size()
    expected = counts.index.get_level_values("support").map({k: len(v) for k, v in weights.items()})
    if (table.duplicated([*KEYS, *ids]).any() or table.topology.nunique() != 220
            or table.category.nunique() != 42 or counts.ne(expected.to_numpy()).any()):
        raise ValueError("incomplete or duplicated forecasts")
    table["draws"], table["passed_draws"] = 1, passes(table).astype(int)
    return table, checks


def choose(validation):
    """Fit one policy per budget across both kits. Break ties toward less intervention."""
    if not validation.split.eq("validation").all():
        raise ValueError("select only on validation")
    ranked = summarize(validation, KEYS).sort_values(["support", "passed", "local", "masked"],
                                                    ascending=[True, False, True, True])
    policies = []
    for method, allowed in (("direct", ranked.masked.eq(0) & ranked.local.eq(0)),
                            ("graph", ranked.local.eq(0)), ("hybrid", ranked.support.ge(0))):
        policies.append(ranked[allowed].drop_duplicates("support")[KEYS].assign(method=method))
    return pd.concat(policies, ignore_index=True), ranked


def curves(table):
    frames = []
    ample = table.topology.isin(set(table.loc[table.support.eq(100), "topology"]))
    for roster, data in (("eligible", table), ("common100", table[ample])):
        for pdks in ([], ["pdk"]):
            keys = ["method", "split", *KEYS, *pdks]
            part = summarize(data, keys)
            if not pdks:
                part["pdk"] = "both"
                groups = data.groupby([*keys, "topology", "metric"]).passed_draws
                if not groups.size().eq(2).all():
                    raise ValueError("missing paired process")
                pairs = groups.all().groupby(keys).sum()
                part = part.join(pairs.rename("passed_both_kits"), on=keys)
            frames.append(part.assign(roster=roster))
    return pd.concat(frames, ignore_index=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--fits", type=Path, nargs="+", required=True)
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--device", default="cpu")
    args = parser.parse_args()
    root = Path(os.getenv("ANAKIM_WORKDIR") or REPO)
    dataset = fit_dataset(root, args.fits[0])
    schema = dataset[2]
    if not schema.get("final_only") or not schema.get("short_sources"):
        raise ValueError("expected final targets and short source episodes")
    fits, folds, prefixes = {}, [], {}
    for fold in range(FOLDS):
        models, norm, held = restore_fold(args.fits, dataset, args.device, fold, fits)
        ordered = list(herd(held, max(BUDGETS)))
        for task in ordered:
            c = task.cell
            prefixes[f"{c.topology}/{c.pdk}"] = fingerprint(c.ids[c.indices("train")])
        folds.append((list(models.values()), norm, ordered))
    args.out.mkdir(parents=True, exist_ok=True)
    start = time.monotonic()
    grid = {k: WEIGHTS if k else [(0., 0.)] for k in BUDGETS}
    validation, val_checks = evaluate(folds, args.device, grid, "validation")
    policy, ranked = choose(validation)
    print(policy.to_string(index=False), flush=True)
    ranked.to_csv(args.out / "blend-validation.csv", index=False, float_format="%.10g")
    policy.to_csv(args.out / "blend-policy.csv", index=False)
    selected = {k: list(zip(g.masked, g.local)) for k, g in
                policy.drop_duplicates(KEYS).groupby("support")}
    split = time.monotonic()
    test, test_checks = evaluate(folds, args.device, selected, "test")
    table = pd.concat([validation, test], ignore_index=True).merge(policy, on=KEYS, how="inner")
    summary = curves(table)
    summary.to_csv(args.out / "blend-curves.csv", index=False, float_format="%.10g")
    table.to_csv(args.out / "blend-metrics.csv.gz", index=False, float_format="%.12g",
                 compression={"method": "gzip", "mtime": 0})
    write_json(args.out / "blend.json", dict(checkpoints=fits, manifests=schema["manifests"],
               support=fingerprint(sorted(prefixes.items())), validation_checks=val_checks, test_checks=test_checks,
               validation_seconds=split - start, test_seconds=time.monotonic() - split, device=args.device))
    print(summary.query("roster == 'common100' and pdk == 'both' and split == 'test'")[
        ["method", *KEYS, "passed", "median_mape", "median_r2"]].to_string(index=False))


if __name__ == "__main__":
    main()
