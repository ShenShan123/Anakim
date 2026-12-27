"""Check matched herding experiments, report per-seed thresholds and retain physical scores."""

import argparse
import os
from pathlib import Path
import sys

import pandas as pd

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.asap7 import ADDED_CATEGORIES, FOLDS
from anakim.dataset.files import read
from anakim.dataset.joint import MANIFESTS
from anakim.evaluation.accuracy import passes, summarize
from anakim.evaluation.paired_report import QUERY, census, coverage, verify
from anakim.evaluation.transfer import TABPFN_SHA256
from anakim.pdk.catalog import digest

# Development and local controls finished loading before the additional target rows were published.
# These pins authenticate run records only. Always read the two current releases.
DEVELOPMENT = {
    "phase1": "5356955bf3faad1638f66f65c6dcfa2f8a4f1b56c5e95c849976f3ae979d8ca5",
    "phase5": "837451b498133fb7d977ad99c8531aa6a945985fb195444cb88f81a943bd8b5e",
}
EXPERIMENT = ["stage", "method", "mode", "seed"]
KEYS = [*EXPERIMENT, "support", "split"]


def study(folders, registry):
    cells, names, clusters, folds = registry
    records, scores, matched, prefixes, partitions = [], [], {}, {}, {}
    for folder in folders:
        for path in sorted(folder.glob("*/result.json")):
            base, info = path.parent, read(path)
            for name, field in (("contract.json", "contract"), ("resume.pt", "checkpoint"), ("scores.csv.gz", "scores")):
                if digest(base / name) != info[field]:
                    raise ValueError(f"changed {name} in {base}")
            contract = read(base / "contract.json")
            schema, settings = contract["schema"], contract["settings"]
            dev = settings.get("validation_only", False)
            if schema["manifests"] != MANIFESTS and not (dev and schema["manifests"] == DEVELOPMENT):
                raise ValueError("unrecognized data or test results on a development snapshot")
            active = registry
            if not schema["paired_holdouts"]:
                old = set(cells.loc[~cells.category.isin(ADDED_CATEGORIES), "topology"])
                active = cells, names, clusters, {t: f for t, f in folds.items() if t in old}
            if (schema["folds"] != active[-1] or "support_prefixes" not in settings or info["empty_tasks"]
                    or info["parameters"] != 24415224 or settings["sampled_pvts"] != 3 * settings["sampled_designs"]):
                raise ValueError(f"incomplete or incompatible fit in {base}")
            data = pd.read_csv(base / "scores.csv.gz", float_precision="round_trip")
            job = verify(data, info, settings, active)
            if job.fold < 0 or job.steps != 9600 or job.cap or job.batch != 24 or job.peak_lr != .0002:
                raise ValueError("expected full rotating fits at the control budget")
            for key, value in [(("episodes", job.fold, job.seed), settings["episodes"]),
                               (("sources", job.fold), settings["sources"])]:
                if matched.setdefault(key, value) != value:
                    raise ValueError(f"changed {key}")
            for cell, splits in schema["partitions"].items():
                if partitions.setdefault(cell, splits) != splits:
                    raise ValueError(f"changed split IDs in {cell}")
            for cell, orders in settings["support_prefixes"].items():
                for k, value in orders.items():
                    if prefixes.setdefault((cell, int(k)), value) != value:
                        raise ValueError(f"changed support IDs in {cell}")
            config = dict(stage="development" if dev else "evaluation", method=job.method,
                          mode=job.mode, seed=job.seed, fold=job.fold)
            scores.append(data.assign(**config))
            records.append(dict(**config, **{k: info[k] for k in ("parameters", "train_seconds", "evaluation_seconds",
                                "checks", "empty_tasks", "checkpoint", "contract", "scores")},
                                **{k: settings[k] for k in ("episodes", "sampled_designs", "sampled_pvts")},
                                final_loss=info["history"][-1]["loss"]))
    fits = pd.DataFrame(records)
    for _, group in fits.groupby(EXPERIMENT):
        if sorted(group.fold) != list(range(FOLDS)):
            raise ValueError("incomplete rotating study")
    table = pd.concat(scores, ignore_index=True)
    if (table.duplicated([*EXPERIMENT, *QUERY, "support"]).any()
            or table.groupby(QUERY)[["queries", "missing", "scored", "mape_n"]].nunique().gt(1).any().any()):
        raise ValueError("mismatched query coverage")
    return fits, table, partitions, prefixes


def curves(table):
    ample = set(table.loc[table.support.eq(100), "topology"])
    extra = table.category.isin(ADDED_CATEGORIES)
    if len(ample) != 84:
        raise ValueError("incomplete 100-design roster")
    frames = []
    for roster, mask in (("eligible", table.support.ge(0)), ("original", ~extra), ("added", extra),
                         ("common100", table.topology.isin(ample))):
        sample = table[mask].assign(draws=1, passed_draws=passes(table[mask]).astype(int))
        if sample.empty:
            continue
        for group in (["pdk", "category"], ["pdk"], ["category"], []):
            part = summarize(sample, [*KEYS, *group])
            if "pdk" not in group:
                part["pdk"] = "both"
                joint = sample.assign(ok=passes(sample)).groupby([*KEYS, "category", "topology", "metric"]).ok
                if not joint.size().eq(2).all():
                    raise ValueError("incomplete kit pairs")
                paired = joint.all().groupby([*KEYS, *group]).sum()
                part = part.join(paired.rename("passed_both_kits"), on=[*KEYS, *group])
            if "category" not in group:
                part["category"] = "all"
            frames.append(part.assign(roster=roster))
    return pd.concat(frames, ignore_index=True)


def controls(folder, table, partitions, prefixes):
    meta = read(folder / "controls.json")
    path = folder / "controls.csv.gz"
    if (digest(path) != meta["scores"] or meta["tabpfn"] != TABPFN_SHA256
            or meta["manifests"] not in (MANIFESTS, DEVELOPMENT)):
        raise ValueError("changed local comparison")
    local = pd.read_csv(path)
    for row in local.itertuples():
        cell = f"{row.topology}/{row.pdk}"
        if row.prefix != prefixes[cell, row.support] or row.queries != partitions[cell]["validation"]:
            raise ValueError(f"unmatched local designs for {cell}")
    graph = table[table.topology.isin(table.loc[table.support.eq(100), "topology"]) &
                  table.support.isin([20, 100]) & table.split.eq("validation")].copy()
    graph["measured"] = graph.scored
    combined = pd.concat([local.assign(stage="local", mode="physical", seed=0), graph], ignore_index=True)
    ids = [*QUERY, "support"]
    group = combined.groupby(ids)
    if (combined.duplicated([*EXPERIMENT, *ids]).any() or group.measured.nunique().ne(1).any()
            or group.size().ne(len(combined[EXPERIMENT].drop_duplicates())).any()):
        raise ValueError("different physical measurements")
    common = (combined.scored.eq(combined.measured) & combined.measured.gt(0)).groupby(
        [combined[k] for k in ids]).transform("all")
    matched = combined[common].copy()
    matched["passed"] = passes(matched)
    summary = matched.groupby(KEYS).agg(common=("metric", "size"), passed=("passed", "sum"),
                                       median_mape=("mape", "median"), median_r2=("r2", "median"))
    return combined.groupby(KEYS).agg(measured=("measured", "sum"), scored=("scored", "sum")).join(summary).reset_index()


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--runs", nargs="+", type=Path, required=True)
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--controls", type=Path)
    args = parser.parse_args()
    root = Path(os.getenv("ANAKIM_WORKDIR") or REPO)
    fits, scores, partitions, prefixes = study(args.runs, census(root / "data/releases"))
    summary = curves(scores)
    args.out.mkdir(parents=True, exist_ok=True)
    final = scores[scores.stage.eq("evaluation")]
    if not final.empty:
        audit = coverage(root / "data/releases", final.assign(population="rotating"))
        audit.to_csv(args.out / "transfer-coverage.csv", index=False)
    if args.controls:
        comparison = controls(args.controls, scores, partitions, prefixes)
        comparison.to_csv(args.out / "transfer-controls.csv", index=False, float_format="%.10g")
    fits.to_csv(args.out / "transfer-fits.csv", index=False, float_format="%.10g")
    summary.to_csv(args.out / "transfer-curves.csv", index=False, float_format="%.10g")
    scores.to_csv(args.out / "transfer-metrics.csv.gz", index=False, float_format="%.12g",
                  compression={"method": "gzip", "mtime": 0})
    keep = summary.query("roster == 'common100' and pdk == 'both' and category == 'all' and support >= 20")
    print(keep[[*KEYS, "passed", "joint_n", "median_mape", "median_r2"]].to_string(index=False))


if __name__ == "__main__":
    main()
