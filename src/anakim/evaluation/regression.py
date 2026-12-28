"""Validate run evidence and summarize masked physical regression errors."""

from functools import lru_cache
from pathlib import Path

import numpy as np
import pandas as pd

from anakim.dataset.asap7 import FOLDS
from anakim.dataset.files import read
from anakim.dataset.endpoints import TEST_PDKS
from anakim.dataset.joint import MANIFESTS, PROCESS, SPLITS, unit
from anakim.dataset.performance import FINAL_TARGETS, ONCE, TARGETS
from anakim.dataset.phases import PHASES, Dataset
from anakim.evaluation.scaling import forecast
from anakim.evaluation.transfer import TABPFN_SHA256
from anakim.pdk.catalog import digest
from anakim.training.endpoints import ANCHOR, WIDTHS
from anakim.training.joint import nested
from anakim.training.scaling import STEPS

CELL = ["report", "tier", "split", "category", "topology", "pdk"]
CONFIG = ["method", "transform", "width", "parameters", "steps", "batch", "per_tier"]
METRIC = CELL + ["metric"]


@lru_cache(maxsize=1)
def populations(root):
    """Reconstruct the query census independently of the prediction files."""
    roster, counts = {}, {}
    for phase, sha in MANIFESTS.items():
        path = root / phase
        manifest = read(path / "manifest.json")
        if digest(path / "manifest.json") != sha or digest(path / "cells.csv") != manifest["sha256"]["cells.csv"]:
            raise ValueError("changed evaluation census")
        roster.update(manifest["scale"]["topologies"])
        for c in pd.read_csv(path / "cells.csv").itertuples():
            if c.pdk not in TEST_PDKS:
                continue
            key = c.category, c.topology, c.pdk
            sizes = c.train, c.validation, c.test
            if c.pdk == "asap7":
                counts[("asap7", "all", *key)] = sizes
            if c.topology in manifest["holdouts"].values():
                counts[("original", "all", *key)] = sizes
            if roster.get(c.topology, {}).get("holdout"):
                counts[("balanced", roster[c.topology]["scale"], *key)] = (132, 4, 8)
    return roster, counts


def verify_coverage(rows, schema, settings, method, root):
    roster, counts = populations(root)
    registry = FINAL_TARGETS if schema.get("final_only") else TARGETS
    folded = "folds" in schema
    fold = settings.get("fit", {}).get("fold", -1)
    if not folded and "fit" in settings:
        conf = settings["fit"]
        if settings["sources"] != nested(roster, conf["seed"], conf["per_tier"]):
            raise ValueError("changed nested source selection")
    expected = {}
    for (report, tier, category, top, kit), (train, val, test) in counts.items():
        if (report == "asap7") != folded or fold >= 0 and schema["folds"][top] != fold:
            continue
        metrics = registry[category][:1] if method == "scalar" else registry[category]
        n = sum(1 if metric in ONCE else 3 for metric in metrics)
        for k in settings["budgets"]:
            if k > train:
                continue
            for split, q in zip(SPLITS, (val, test)):
                for draw in settings["draws"] if k else settings["draws"][:1]:
                    expected[report, tier, split, category, top, kit, k, draw, q] = n
    actual = rows.groupby([*CELL, "support", "draw", "queries"], sort=False).size()
    eligible = {category: set(names[:1] if method == "scalar" else names) for category, names in registry.items()}
    if (actual.to_dict() != expected or not rows.temperature_c.isin([-40, 25, 125]).all()
            or (rows.metric.isin(ONCE) & rows.temperature_c.ne(25)).any()
            or any(not set(g.metric) <= eligible[k] for k, g in rows.groupby("category"))):
        raise ValueError("incomplete metrics, draws or frozen query coverage")


def load_run(directory: Path):
    """Require a matching schema, weights, score digest, and complete hidden-label checks."""
    audit = read(directory / "result.json")
    schema = read(directory / "schema.json")
    if (schema["manifests"] != MANIFESTS or digest(directory / "schema.json") != audit["schema"]
            or digest(directory / "scores.csv.gz") != audit["scores"]):
        raise ValueError(f"changed inputs or scores in {directory}")
    rows = pd.read_csv(directory / "scores.csv.gz", float_precision="round_trip")
    settings = audit.get("settings", audit)
    method = settings["fit"]["method"] if "fit" in settings else audit["method"]
    verify_coverage(rows, schema, settings, method, directory.parents[3] / "data/releases")
    if (not rows.method.eq(method).all() or rows.duplicated([*METRIC, "support", "draw", "temperature_c"]).any()
            or not (rows.measured + rows.missing).eq(rows.queries).all()
            or not (rows.scored.eq(0) | rows.scored.eq(rows.measured)).all()
            or not rows.mae.isna().eq(rows.scored.eq(0)).all()
            or not np.isfinite(rows.mae.dropna()).all() or rows.mae.lt(0).any()
            or not set(rows.support) <= set(settings["budgets"]) or not set(rows.draw) <= set(settings["draws"])):
        raise ValueError(f"invalid scoring coverage in {directory}")
    if "fit" in settings:
        config = settings["fit"]
        stats = audit["stats"]
        if (digest(directory / "model.pt") != audit["checkpoint"] or (rows.measured != rows.scored).any()
                or len(rows.drop_duplicates(["report", "topology", "pdk", "support", "draw"])) != audit["checks"]):
            raise ValueError(f"incomplete neural run in {directory}")
        if config["fold"] >= 0:
            fold = config["fold"]
            expected = {t for t, f in schema["folds"].items() if f == fold}
            if (set(rows.topology) != expected or set(rows.pdk) != {"asap7"}
                    or set(settings["sources"]) != set(schema["eligible"]) - expected
                    or {schema["clusters"][t] for t in expected} &
                    {schema["clusters"][t] for t in settings["sources"]}):
                raise ValueError(f"invalid fold assignments in {directory}")
        fit = dict(config, parameters=stats["parameters"], train_designs=stats["train_designs"],
                   sampled=stats["sampled_designs"], empty_tasks=stats["empty_tasks"],
                   train_seconds=stats["train_seconds"], estimated_flops=stats.get("estimated_flops"),
                   checks=audit["checks"], evaluation_seconds=audit["evaluation_seconds"])
    else:
        if method == "tabpfn" and audit["checkpoint"] != TABPFN_SHA256:
            raise ValueError("wrong pretrained TabPFN checkpoint")
        fit = dict(method=method, transform="physical", width=0, parameters=0, steps=0, seed=0,
                   batch=0, per_tier=0, fold=-1, **audit["timings"])
    fit.update(checkpoint=audit["checkpoint"], scores=audit["scores"], schema=audit["schema"])
    return rows, fit, schema


def trials(rows):
    """First pool absolute errors over measured observations within each trial."""
    keys = [*METRIC, "support", "draw"]
    rows = rows.assign(error=rows.mae.fillna(0) * rows.scored)
    result = rows.groupby(keys, sort=False).agg(
        queries=("queries", "first"), measured=("measured", "sum"), missing=("missing", "sum"),
        scored=("scored", "sum"), error=("error", "sum"), worst_pvt=("mae", "max")).reset_index()
    result["mae"] = result.error / result.scored.replace(0, np.nan)
    return result.drop(columns="error")


def collect(root):
    frames, fits, partitions, draws = [], [], {}, {}
    for path in sorted(root.glob("*/result.json")):
        rows, fit, schema = load_run(path.parent)
        for k, block in rows.groupby("support", sort=False):
            if k:
                samples = set(block.draw)
                if draws.setdefault(k, samples) != samples:
                    raise ValueError(f"unmatched support draws at budget {k}")
        for key, values in schema["partitions"].items():
            if partitions.setdefault(key, values) != values:
                raise ValueError("mismatched design IDs or splits")
        fits.append(fit)
        frames.append(trials(rows).assign(**{k: fit[k] for k in [*CONFIG, "seed"]}))
    fits = pd.DataFrame(fits)
    if not frames or "mean" not in set(fits.method):
        raise ValueError("a support mean is required")
    for method, group in fits.groupby("method"):
        if method in ("mean", "gp", "trees", "tabpfn") and len(group) != 1:
            raise ValueError("duplicate baseline")
    for _, group in fits[fits.fold.ge(0)].groupby([*CONFIG, "seed"]):
        if sorted(group.fold) != list(range(FOLDS)):
            raise ValueError("incomplete ASAP7 folds")
    data = pd.concat(frames, ignore_index=True)
    if data.duplicated([*CONFIG, *METRIC, "support", "seed", "draw"]).any():
        raise ValueError("duplicate trials")
    if data.groupby(METRIC)[["measured", "missing", "queries"]].nunique().gt(1).any().any():
        raise ValueError("inconsistent frozen queries")
    for k in ("measured", "missing", "queries"):
        if data[k].lt(0).any():
            raise ValueError("negative count")
    return fits, data


def asap7_coverage(releases, cells):
    """Recount physical targets from the raw release, independent of model inputs and folds."""
    counts, totals = [], []
    for phase in PHASES:
        ds = Dataset(phase, releases)
        roster = pd.read_csv(ds.folder / "cells.csv")
        for category in sorted(set(roster.loc[roster.pdk.eq("asap7"), "category"])):
            names = list(ds.targets(category))
            table = ds.table(category, ["pdk", "topology", "split", "design_id", "functionality", *names])
            test = table[table.pdk.eq("asap7") & table.split.eq("test")]
            valid = test[names].notna()
            nf = test.functionality.eq("nonfunctional")
            counts.append(valid.groupby(test.topology).sum().rename_axis(columns="metric").stack())
            totals.append(dict(category=category, topologies=test.topology.nunique(),
                               designs=test.design_id.nunique(), observations=len(test),
                               nonfunctional=nf.sum(), measured=valid.to_numpy().sum(),
                               from_nonfunctional=valid.loc[nf].to_numpy().sum(),
                               measured_zeros=test[names].eq(0).to_numpy().sum()))
    actual = cells[cells.split.eq("test") & cells.support.eq(5)].groupby(["topology", "metric"]).measured.first()
    pd.testing.assert_series_equal(pd.concat(counts).sort_index(), actual.sort_index(), check_names=False)
    return pd.DataFrame(totals).sort_values("category")


def physical(data):
    """Record even the metrics with missing reference values or exact zero MAE."""
    keys = [*CONFIG, *METRIC, "support"]
    cells = data.groupby(keys, sort=False).agg(
        mae=("mae", "mean"), worst_pvt=("worst_pvt", "mean"), measured=("measured", "first"),
        missing=("missing", "first"), queries=("queries", "first"), scored=("scored", "min"),
        trials=("draw", "size")).reset_index()
    cells["unit"] = cells.metric.map(unit)
    cells["process"] = cells.pdk.map(PROCESS)
    cells["first"] = cells.metric.eq(cells.category.map({k: v[0] for k, v in TARGETS.items()}))
    # Ten designs are unavailable for 73 ASAP7 schematics. Compare the full-population
    # zero/five curves to five, and report ten only on its own eligible population.
    cells["reference"] = np.where(cells.report.eq("asap7") & cells.support.le(5), 5, 10)
    join = [*METRIC, "reference"]
    ref = cells[cells.method.eq("mean") & cells.support.eq(cells.reference)].copy()
    ref["baseline"] = ref.mae.where(ref.scored.eq(ref.measured))
    cells = cells.merge(ref[[*join, "baseline"]], how="left", on=join, validate="many_to_one")
    usable = cells.baseline.gt(0) & cells.mae.gt(0) & cells.scored.eq(cells.measured)
    # Keep each curve on a common set of topology-metric pairs across all budgets
    # that share a denominator. No test row can change validation coverage.
    common = usable.groupby([cells[k] for k in join]).transform("all")
    cells["relative_mae"] = cells.mae.where(common) / cells.baseline.where(common)
    return cells


def curves(cells):
    """Equalize metrics within a topology, then topologies and category–PDK cells."""
    data = cells.copy()
    data["log_ratio"] = np.log(data.relative_mae)
    data = pd.concat([data[data.method.ne("scalar")].assign(targets="all"),
                      data[data["first"]].assign(targets="first"),
                      data[~data["first"]].assign(targets="additional")], ignore_index=True)
    keys = [*CONFIG, "report", "split", "support", "reference", "targets"]
    by_top = [*keys, "tier", "pdk", "category", "topology"]
    tops = data.groupby(by_top, sort=False).agg(
        log_ratio=("log_ratio", "mean"), included=("log_ratio", "count"), metrics=("metric", "size"),
        queries=("queries", "first"), measured=("measured", "sum"), scored=("scored", "sum"),
        missing=("missing", "sum")).reset_index()
    if not tops[tops.targets.eq("all")].included.gt(0).all():
        raise ValueError("no comparable metric in a topology")
    totals = ["included", "metrics", "queries", "measured", "scored", "missing"]
    aggregate = {key: "sum" for key in totals}
    all_tiers = pd.concat([tops, tops[tops.tier.ne("all")].assign(tier="all")], ignore_index=True)
    categories = all_tiers.assign(topologies=1).groupby([*keys, "tier", "pdk", "category"], sort=False).agg(
        dict(aggregate, log_ratio="mean", topologies="sum")).reset_index()
    pooled = pd.concat([categories, categories[categories.report.ne("asap7")].assign(pdk="both")])
    summary = pooled.assign(cells=1).groupby([*keys, "tier", "pdk"], sort=False).agg(
        dict(aggregate, log_ratio="mean", topologies="sum", cells="sum")).reset_index()
    for table in (tops, categories, summary):
        table["relative_mae"] = np.exp(table.pop("log_ratio"))
    return tops, categories, summary


def forecasts(summary):
    """Reserve the largest validation scale. No test data participates in fitting."""
    rows = []
    validation = summary[summary.split.eq("validation") & summary.targets.eq("all") &
                         summary.tier.eq("all") & summary["transform"].eq("signed_log")]
    keys = ["report", "method", "pdk", "support", "batch"]
    for key, frame in validation.groupby(keys):
        full = frame.per_tier.eq(0 if key[0] == "asap7" else 6)
        anchor = frame.width.eq(ANCHOR)
        fixed = frame.steps.eq(STEPS)
        axes = {"data": anchor & fixed, "parameters": full & fixed, "compute": full & (~fixed | anchor)}
        for name, use in axes.items():
            subset = frame[use].sort_values("per_tier" if name == "data" else "width")
            if name == "data":
                if subset.per_tier.tolist() != [1, 2, 3, 4, 6]:
                    continue
                x = subset.per_tier.to_numpy() * 4 * 4 * 132
            else:
                if tuple(subset.width) != WIDTHS:
                    continue
                x = subset.parameters.to_numpy()
            y = subset.relative_mae.to_numpy()
            fit = forecast(x, y)
            rows.append(dict(zip(keys, key), axis=name, decreases=int((np.diff(y) < 0).sum()),
                             transitions=len(y)-1, **fit))
    return pd.DataFrame(rows)
