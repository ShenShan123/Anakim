"""Verify paired fits against the frozen releases and compare like-for-like curves."""

from dataclasses import asdict

import numpy as np
import pandas as pd

from anakim.dataset.asap7 import FOLDS, SHORT_QUERIES, SHORT_SUPPORT, assign
from anakim.dataset.endpoints import TEST_PDKS
from anakim.dataset.files import original_cells, read
from anakim.dataset.joint import MANIFESTS, SPLITS, unit
from anakim.dataset.performance import FINAL_TARGETS, ONCE, TARGETS
from anakim.dataset.phases import Dataset
from anakim.evaluation.scaling import power
from anakim.evaluation.transfer import TABPFN_SHA256
from anakim.pdk.catalog import digest
from anakim.training.paired import CAPS, METHODS, WIDTHS, Experiment

CONFIG = ["population", "method", "mode", "depth", "parameters", "cap", "seed", "steps", "batch", "peak_lr"]
QUERY = ["split", "category", "topology", "pdk", "metric"]
KEYS = [*CONFIG, "support", "split"]
MEASURES = ["mae", "worst_pvt", "mape", "r2"]


def require_measurements(rows: pd.DataFrame) -> None:
    """Reconcile physical scores with the number of applicable query observations."""
    counts = rows[["queries", "scored", "missing", "mape_n"]]
    points = np.where(rows.metric.isin(ONCE), 1, 3)
    if (counts.isna().any().any() or counts.lt(0).any().any() or counts.mod(1).ne(0).any().any()
            or not rows.queries.gt(0).all()
            or not rows.metric.map(unit).equals(rows.unit)
            or not (rows.scored + rows.missing).eq(rows.queries * points).all()
            or not rows.mae.isna().eq(rows.scored.eq(0)).all()
            or not rows.worst_pvt.isna().eq(rows.scored.eq(0)).all()
            or not rows.mape.isna().eq(rows.mape_n.eq(0)).all()
            or not rows.mape_n.between(0, rows.scored).all()
            or (rows.r2.notna() & rows.scored.lt(2)).any()
            or rows[["mae", "worst_pvt", "mape"]].lt(0).any().any() or rows.r2.gt(1).any()
            or np.isinf(rows[MEASURES]).any().any()):
        raise ValueError("invalid query coverage, units or physical errors")


def census(releases):
    cells, graphs, reserved = [], {}, set()
    for phase, pin in MANIFESTS.items():
        folder = releases / phase
        manifest = read(folder / "manifest.json")
        if digest(folder / "manifest.json") != pin or any(
                digest(folder / name) != manifest["sha256"][name] for name in ("cells.csv", "graphs.json")):
            raise ValueError("unrecognized release or census")
        cells.append(original_cells(Dataset(phase, releases)).assign(phase=phase))
        graphs.update(read(folder / "graphs.json"))
        reserved.update(manifest["holdouts"].values())
        reserved.update(manifest.get("paired_holdouts", {}).values())
        reserved.update(t for t, s in manifest["scale"]["topologies"].items() if s["holdout"])
    cells = pd.concat(cells, ignore_index=True)
    targets = cells[cells.pdk.isin(TEST_PDKS)]
    banned = {graphs[t]["cluster"] for t in reserved}
    clusters = {t: graphs[t]["cluster"] for t in targets.topology}
    names = {c.topology for c in targets.itertuples() if c.train >= 132 and clusters[c.topology] not in banned}
    folds = assign(graphs, clusters, names)
    cells["short_source"] = (cells.topology.isin(folds) & ~cells.topology.map(clusters).isin(banned)
                             & cells.train.between(SHORT_SUPPORT + SHORT_QUERIES, 131))
    return cells, names, clusters, folds


def verify(rows, info, settings, registry):
    cells, names, clusters, folds = registry
    job = Experiment(**settings["job"])
    selected = {t for t in names if folds[t] != job.fold}
    if "short_updates" in settings:
        short = cells[cells.short_source & ~cells.pdk.isin(TEST_PDKS) & cells.topology.map(folds).ne(job.fold)]
        if (job.fold < 0 or settings["short_support"] != SHORT_SUPPORT
                or settings["short_queries"] != SHORT_QUERIES
                or settings["short_designs"] > short.train.sum()
                or settings["short_pvts"] > 3 * short.train.sum()):
            raise ValueError("invalid short training episodes")
        selected.update(short.topology)
    used = {clusters[t] for t in selected}
    held = {t for t in folds if (clusters[t] not in used if job.fold == -1 else folds[t] == job.fold)}
    train = cells[cells.topology.isin(selected) & ~cells.pdk.isin(TEST_PDKS)].copy()
    train["count"] = train.train.clip(upper=job.cap or None)
    expected = {f"{r.topology}/{r.pdk}": r.count for r in train.itertuples()}
    if ({k: v[0] for k, v in settings["sources"].items()} != expected
            or train.groupby("phase")["count"].sum().to_dict() != settings["phases"]
            or used.intersection(clusters[t] for t in held)
            or (settings["initialization"] != (TABPFN_SHA256 if job.method == "tabpfn_init" else None))
            or info["history"][-1]["step"] != job.steps or info["width"] != job.width):
        raise ValueError("invalid training budget, initialization or holdout")
    requested = {}
    registry = FINAL_TARGETS if settings.get("final_only") else TARGETS
    splits = SPLITS[:1] if settings.get("validation_only") else SPLITS
    draws = ["herding"] if "support_prefixes" in settings else settings["draws"]
    for r in cells[cells.topology.isin(held) & cells.pdk.isin(TEST_PDKS)].itertuples():
        for k in settings["budgets"]:
            if r.train < k:
                continue
            for draw in draws if k else draws[:1]:
                for split in splits:
                    requested[r.topology, r.pdk, r.category, split, k, draw, getattr(r, split)] = len(registry[r.category])
    observed = rows.groupby(["topology", "pdk", "category", "split", "support", "draw", "queries"]).size()
    if (observed.to_dict() != requested or info["checks"] * len(splits) != len(requested)
            or rows.duplicated([*QUERY, "support", "draw"]).any()
            or any(set(v.metric) != set(registry[k]) for k, v in rows.groupby("category"))):
        raise ValueError("invalid query coverage")
    require_measurements(rows)
    return job


def collect(directory, releases):
    registry = census(releases)
    fits, scores, shared = [], [], {}
    for path in sorted(directory.glob("*/result.json")):
        base, info = path.parent, read(path)
        for name, key in [("contract.json", "contract"), ("resume.pt", "checkpoint"), ("scores.csv.gz", "scores")]:
            if digest(base / name) != info[key]:
                raise ValueError(f"changed {name} in {base}")
        contract = read(base / "contract.json")
        settings, schema = contract["settings"], contract["schema"]
        if schema["manifests"] != MANIFESTS or schema != shared.setdefault("schema", schema):
            raise ValueError("changed manifests, metric order or split IDs")
        data = pd.read_csv(base / "scores.csv.gz", float_precision="round_trip")
        job = verify(data, info, settings, registry)
        for key, value in [("evaluation", (settings["budgets"], settings["draws"])),
                           (("inputs", job.fold), settings["calibration"]),
                           (("designs", job.fold, job.cap), settings["sources"]),
                           (("episodes", job.fold, job.cap, job.seed), settings["episodes"]),
                           ("training", (job.steps, job.batch, job.peak_lr))]:
            if shared.setdefault(key, value) != value:
                raise ValueError(f"unmatched {key} in {base}")
        population = "fixed" if job.fold == -1 else "rotating"
        config = dict(**asdict(job), population=population, parameters=info["parameters"])
        data = data.assign(**config)
        scores.append(data)
        fits.append(dict(**config, **settings["phases"], designs=sum(settings["phases"].values()),
                         final_loss=info["history"][-1]["loss"], initial_loss=info["history"][0]["loss"],
                         **{k: settings[k] for k in ("episodes", "sampled_designs", "sampled_pvts", "initialization")},
                         **{k: info[k] for k in ("width", "train_seconds", "evaluation_seconds", "checks", "empty_tasks",
                                                 "contract", "checkpoint", "scores")}))
    fits = pd.DataFrame(fits)
    if fits.empty:
        raise ValueError("no completed fits")
    for _, group in fits.groupby(CONFIG):
        if group.population.iloc[0] == "rotating" and sorted(group.fold) != list(range(FOLDS)):
            raise ValueError("incomplete rotating folds")
    for _, group in fits.groupby("depth"):
        if group.parameters.max() / group.parameters.min() > 1.03:
            raise ValueError("trainable parameter budgets differ by over 3%")
    data = pd.concat(scores, ignore_index=True)
    if (data.duplicated([*CONFIG, *QUERY, "support", "draw"]).any()
            or data.groupby(QUERY)[["scored", "mape_n", "missing", "queries"]].nunique().gt(1).any().any()):
        raise ValueError("duplicate trials or inconsistent hidden targets")
    return fits, data


def physical(data):
    """Average over draws within each seed, preserving coverage and all original units."""
    keys = [*KEYS, "fold", "category", "topology", "pdk", "metric", "unit", "first"]
    values = [*MEASURES, *("ref_" + k for k in MEASURES)]
    counts = ["queries", "scored", "mape_n", "missing", "ref_scored", "ref_mape_n"]
    table = data.groupby(keys, sort=False).agg({**dict.fromkeys(values, "mean"),
                                              **dict.fromkeys(counts, "min"), "draw": "size"}).reset_index()
    table.rename(columns={"draw": "draws"}, inplace=True)
    table["reference"] = np.where(table.support <= 5, 5, 10)
    valid = table.mae.gt(0) & table.ref_mae.gt(0) & table.scored.eq(table.ref_scored)
    # Validation and test denominators are independent. Match across all models,
    # scales, seeds and budgets on each population with the same reference.
    common = valid.groupby([table[k] for k in ["population", *QUERY, "reference"]]).transform("all")
    table["relative_mae"] = table.mae.where(common) / table.ref_mae.where(common)
    return table


def coverage(releases, table):
    """Independently recount measured entries and exact zeros from the raw tables."""
    test = table[(table.population == "rotating") & (table.split == "test") & (table.support == 5)]
    keys = ["pdk", "topology", "metric"]
    actual = test.groupby(keys)[["scored", "mape_n"]].first().sort_index()
    counts, summary = [], []
    for phase in MANIFESTS:
        dataset = Dataset(phase, releases)
        for kind in sorted(set(test.category).intersection(dataset.categories)):
            metrics = set(test.loc[test.category.eq(kind), "metric"])
            names = list(FINAL_TARGETS[kind] if metrics == set(FINAL_TARGETS[kind]) else dataset.targets(kind))
            fields = ["pdk", "topology", "split", "design_id", "functionality", *names]
            raw = dataset.table(kind, fields)
            for pdk in TEST_PDKS:
                block = raw[raw.pdk.eq(pdk) & raw.split.eq("test")]
                valid = block[names].notna()
                nonzero = valid & block[names].ne(0)
                nf = block.functionality.eq("nonfunctional")
                for column, mask in [("scored", valid), ("mape_n", nonzero)]:
                    series = mask.groupby(block.topology).sum().rename_axis(columns="metric").stack()
                    counts.append(series.rename(column).reset_index().assign(pdk=pdk))
                summary.append(dict(phase=phase, category=kind, pdk=pdk, topologies=block.topology.nunique(),
                                    designs=block.design_id.nunique(), observations=len(block),
                                    nonfunctional=nf.sum(), measured=valid.to_numpy().sum(),
                                    from_nonfunctional=valid.loc[nf].to_numpy().sum(),
                                    zeros=(valid & ~nonzero).to_numpy().sum()))
    expected = pd.concat(counts).groupby(keys)[["scored", "mape_n"]].sum().astype(int)
    pd.testing.assert_frame_equal(actual, expected)
    return pd.DataFrame(summary)


def summarize(data, keys):
    """Equal-weight log MAE ratio by metric, topology, then category and process.

    Percentage and R² summaries are medians of the per-topology, per-PDK,
    per-metric scores. Also retain raw count-weighted MAPE for diagnosis.
    """
    finer = [k for k in ("pdk", "category", "topology") if k not in keys]
    groups = [*keys, *finer]
    ratios = np.log(data.relative_mae).groupby([data[k] for k in groups], sort=False).mean()
    for _ in finer:
        groups.pop()
        ratios = ratios.groupby(level=groups, sort=False).mean()
    by = data.assign(ape=data.mape * data.mape_n).groupby(keys, sort=False)
    stats = by.agg(metrics=("metric", "size"), compared=("relative_mae", "count"),
                   measured=("scored", "sum"), missing=("missing", "sum"),
                   mape_n=("mape_n", "sum"), total_ape=("ape", "sum"), median_mape=("mape", "median"),
                   r2_n=("r2", "count"), median_r2=("r2", "median"), reference=("reference", "first"))
    stats["pooled_mape"] = stats.pop("total_ape") / stats.mape_n.replace(0, np.nan)
    stats["relative_mae"] = np.exp(ratios)
    designs = data.drop_duplicates([*KEYS, "pdk", "category", "topology"]).groupby(keys).queries.sum()
    stats["test_or_validation_designs"] = designs
    return stats.reset_index()


def curves(table):
    pdk = summarize(table, [*KEYS, "pdk"])
    pooled = summarize(table, KEYS).assign(pdk="both")
    return pd.concat([pdk, pooled], ignore_index=True)


def forecasts(summary):
    """Use validation alone and withhold the largest scale from the power fit."""
    chosen = summary[(summary.split == "validation") & (summary.population == "fixed")
                     & (summary["mode"] == "asinh")]
    rows = []
    keys = ["method", "seed", "support", "pdk"]
    for group, frame in chosen.groupby(keys):
        for axis, part, column in [("designs", frame[frame.depth == 2], "designs"),
                                   ("parameters", frame[frame.cap == 0], "parameters")]:
            part = part.sort_values(column)
            if len(part) < 5:
                continue
            x = part[column].to_numpy()
            y = part.relative_mae.to_numpy()
            if not (np.diff(x) > 0).all() or not np.isfinite(y).all() or min(y) <= 0:
                raise ValueError("invalid validation curve")
            amplitude, alpha = power(x[:-1], y[:-1])
            log_values = np.log(y[:-1])
            residual = log_values - np.log(amplitude) + alpha * np.log(x[:-1] / x[0])
            total = ((log_values - log_values.mean())**2).sum()
            predicted = amplitude * (x[-1] / x[0])**(-alpha)
            rows.append(dict(zip(keys, group), axis=axis, points=len(x), minimum=x[0], held_out=x[-1],
                             decreases=int((np.diff(y) < 0).sum()), alpha=alpha,
                             log_fit_r2=1 - residual @ residual / total if total else np.nan,
                             predicted=predicted, previous=y[-2], observed=y[-1],
                             power_ape=abs(predicted/y[-1]-1), previous_ape=abs(y[-2]/y[-1]-1)))
    return pd.DataFrame(rows)


def training_counts(fits):
    """A rotating score combines three independent fits with overlapping sources."""
    ranges = fits.groupby(CONFIG).designs.agg(["min", "max"]).reset_index()
    ranges["designs"] = ranges["min"].where(ranges["min"] == ranges["max"]).astype("Int64")
    return ranges.rename(columns={"min": "min_designs", "max": "max_designs"})


def endpoint_changes(categories):
    """Resample whole categories, keeping the two PDKs and both endpoints together."""
    rows = []
    selected = categories[(categories.population == "fixed") & (categories["mode"] == "asinh")]
    keys = ["method", "seed", "split", "support"]
    for group, frame in selected.groupby(keys):
        for axis, select, column, start, end in [
                ("designs", frame.depth == 2, "cap", 132, 0),
                ("parameters", frame.cap == 0, "depth", 2, 12)]:
            pairs = frame[select].pivot(index=["category", "pdk"], columns=column, values="relative_mae")
            if start not in pairs or end not in pairs:
                continue
            delta = np.log(pairs[end] / pairs[start]).groupby(level="category").mean().dropna().to_numpy()
            draws = np.random.default_rng(17).choice(delta, size=(5000, len(delta)), replace=True)
            low, high = np.quantile(np.expm1(draws.mean(1)) * 100, [.025, .975])
            rows.append(dict(zip(keys, group), axis=axis, categories=len(delta), improved=int((delta < 0).sum()),
                             change_pct=np.expm1(delta.mean()) * 100, low_pct=low, high_pct=high))
    return pd.DataFrame(rows)


def verify_comparison(fits):
    """Require the published grid, including all four methods on every shared point."""
    if not fits.sampled_designs.eq(fits.designs).all() or not fits.sampled_pvts.eq(3 * fits.designs).all():
        raise ValueError("incomplete source exposure")
    for method in METHODS:
        frame = fits[fits.method == method]
        fixed = frame[frame.fold == -1]
        sweep = fixed[fixed["mode"] == "asinh"]
        primary = sweep[sweep.seed == sweep.seed.min()]
        depths = set(WIDTHS) if method == "graph" else {2, 4, 12}
        modes = {"signed_log", "robust", "asinh", "adaptive"}
        if method == "graph":
            modes.update(("design", "pdk"))
        repeated = [set(sweep[(sweep.cap == cap) & (sweep.depth == depth)].seed)
                    for cap, depth in [(132, 2), (0, 2), (0, 4)]]
        rotating = frame[(frame.fold >= 0) & (frame["mode"] == "asinh") & (frame.cap == 0) & (frame.depth == 2)]
        if (set(primary[primary.depth == 2].cap) != set(CAPS)
                or not depths <= set(primary[primary.cap == 0].depth)
                or set(rotating.fold) != set(range(FOLDS))
                or len(set.intersection(*repeated)) < 2
                or not modes <= set(fixed[(fixed.cap == 528) & (fixed.depth == 2)]["mode"])):
            raise ValueError(f"incomplete {method} comparison")
    shared = fits[fits.depth.isin([2, 4, 12]) & ~fits["mode"].isin(["design", "pdk"])]
    keys = ["mode", "depth", "cap", "seed", "fold"]
    if not shared.groupby(keys).method.nunique().eq(len(METHODS)).all():
        raise ValueError("unmatched methods, seeds or scales")


def figure(summary, support):
    from anakim.evaluation.figures import MODELS, MUTED, Line2D, plt, style

    models = {**MODELS, "tabpfn_init": ("TabPFN v2 initialization", "#23629b")}
    frame = summary[(summary.population == "fixed") & (summary["mode"] == "asinh") & (summary.pdk == "both")
                    & (summary.split == "test") & (summary.support == support) & (summary.seed == summary.seed.min())]
    fig, panels = plt.subplots(2, 3, figsize=(14, 8.4))
    fig.subplots_adjust(top=.756, bottom=.102, left=.067, right=.975, hspace=.46, wspace=.22)
    fig.text(.035, .93, "Scaling circuit pretraining on FreePDK3 and ASAP7", fontsize=21, weight="bold")
    fig.text(.036, .882, f"Joint holdout    /    {support} support designs per topology and process    /    "
             "Frozen test predictions    /    One training seed", fontsize=12, color=MUTED)
    handles = [Line2D([], [], color=c, marker="o", label=name, lw=2.3) for name, c in models.values()]
    fig.legend(handles=handles, loc="center left", bbox_to_anchor=(.027, .828), ncol=4, frameon=False)
    metrics = [("relative_mae", "MAE ratio  ↓"), ("median_mape", "Median MAPE (%)  ↓"),
               ("median_r2", "Median R²  ↑")]
    for col, (key, title) in enumerate(metrics):
        for row, (subset, field, label) in enumerate([
                (frame[frame.depth == 2], "designs", "Training designs at ~1.25M parameters"),
                (frame[frame.cap == 0], "parameters", "Parameters at 677,088 designs")]):
            ax = panels[row, col]
            if row == 0:
                ax.set_title(title, fontsize=14, loc="left", pad=12, weight="bold")
            for method, (_, color) in models.items():
                line = subset[subset.method == method].sort_values(field)
                ax.plot(line[field].astype(float), line[key], marker="o", lw=2, ms=5, color=color)
            ax.set_xscale("log")
            if row:
                ax.set_xticks([1.25e6, 2.43e6, 4.75e6, 7.15e6], ["1.25M", "2.43M", "4.75M", "7.15M"])
            else:
                ticks = sorted(subset.designs.dropna().unique())
                ax.set_xticks(ticks, [f"{t/1e3:.0f}k" for t in ticks])
            ax.set_xlabel(label, labelpad=9)
            style(ax)
    return fig
