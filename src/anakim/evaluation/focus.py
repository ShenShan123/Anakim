"""Comparable zero- and few-shot scores on one target variant per circuit class."""

import numpy as np
import pandas as pd

from anakim.dataset.endpoints import TEST_PDKS
from anakim.dataset.focus import CRITICAL
from anakim.dataset.joint import SPLITS, unit
from anakim.dataset.performance import FINAL_TARGETS, NEW_TARGETS, ONCE
from anakim.dataset.phases import TRANSFER_HOLDOUTS
from anakim.dataset.transfer import BUDGETS
from anakim.evaluation.accuracy import MAX_MAPE, MAX_UNEXPLAINED, passes, summarize
from anakim.evaluation.paired_report import QUERY, require_measurements
from anakim.evaluation.scaling import forecast


def require_panel(rows: pd.DataFrame, *, validation_only: bool = False) -> None:
    """One method must predict every frozen comparison at every requested budget."""
    splits = ("validation",) if validation_only else SPLITS
    budgets = (max(BUDGETS),) if validation_only else BUDGETS
    expected = {(split, kind, TRANSFER_HOLDOUTS[kind], kit, metric, k)
                for kind, outputs in CRITICAL.items() for metric in outputs
                for kit in TEST_PDKS for split in splits for k in budgets}
    first = {kind: metrics[0] for kind, metrics in CRITICAL.items()}
    if (len(rows) != len(expected) or ("method" in rows and rows.method.nunique(dropna=False) != 1)
            or set(rows[[*QUERY, "support"]].itertuples(index=False, name=None)) != expected
            or not rows.draw.eq("herding").all()
            or not rows["first"].eq(rows.metric.eq(rows.category.map(first))).all()):
        raise ValueError("expected the complete fixed transfer panel")
    require_measurements(rows)
    counts = ["queries", "scored", "missing", "mape_n"]
    if (rows.groupby(QUERY)[counts].nunique().gt(1).any().any()
            or rows.groupby(QUERY[:-1]).queries.nunique().gt(1).any()):
        raise ValueError("query population changed across budgets or metrics")


def goal_ratio(rows):
    """Both thresholds hold exactly when the larger error ratio is at most one."""
    return np.maximum(rows.mape / MAX_MAPE, (1 - rows.r2) / MAX_UNEXPLAINED)


def rank_variants(previous):
    """Rank full-budget candidates using only the historical frozen graph's validation scores."""
    rows = previous[previous.split.eq("validation") & previous.method.eq("graph")
                    & previous.category.isin(TRANSFER_HOLDOUTS)].copy()
    keys = ["category", "topology"]
    eligible = rows[rows.support.eq(max(BUDGETS))].topology.unique()
    rows = rows[rows.topology.isin(eligible)]
    if rows.duplicated([*keys, "pdk", "support", "metric"]).any():
        raise ValueError("duplicate validation scores")
    # The larger violation determines whether both accuracy goals are met.
    # A ratio <= 1 passes. Medians keep isolated tiny denominators from
    # determining the choice. Give each kit and each budget equal weight.
    rows["ratio"] = goal_ratio(rows)
    cells = rows.groupby([*keys, "pdk", "support"])
    for (kind, _, pdk, k), part in cells:
        historical = set(FINAL_TARGETS[kind]).difference(NEW_TARGETS.get(kind, ()))
        if pdk not in TEST_PDKS or k not in BUDGETS or set(part.metric) != historical:
            raise ValueError("invalid validation roster")
    scores = cells.ratio.median()
    if (not np.isfinite(scores).all() or scores.le(0).any()
            or scores.groupby(level=keys).size().ne(len(TEST_PDKS) * len(BUDGETS)).any()):
        raise ValueError("incomplete validation coverage")
    values = rows.groupby(keys).ratio.agg(defined="count", comparisons="size")
    values["difficulty"] = np.log(scores).groupby(level=keys).mean().apply(np.exp)
    values = values.reset_index().sort_values(["category", "difficulty", "topology"], ascending=[True, False, True])
    values["rank"] = values.groupby("category").cumcount() + 1
    return values.reset_index(drop=True)


def coverage(datasets, graphs, sources, targets, previous, *, critical=False):
    """Independently recount source and held-out values, including zeros and failed functionality."""
    prior = previous.drop_duplicates(["topology", "pdk"])
    index = pd.MultiIndex.from_frame(prior[["topology", "pdk"]])
    roster = sources[["phase", "category", "topology", "pdk", "train"]].copy()
    roster["cluster"] = roster.topology.map({t: g["cluster"] for t, g in graphs.items()})
    roster["new_topology"] = ~roster.topology.isin(prior.topology)
    roster["new_category"] = ~roster.category.isin(prior.category)
    roster["new_cell"] = ~pd.MultiIndex.from_frame(roster[["topology", "pdk"]]).isin(index)
    if not set(index) <= set(zip(roster.topology, roster.pdk)) | set(
            (t, p) for t in targets.topology for p in prior.pdk):
        raise ValueError("unexpected loss of historical sources")
    counts, labels = [], []
    for ds in datasets:
        for kind in ds.categories:
            data = ds.table(kind, ["topology", "pdk", "design_id", "split", "functionality", *FINAL_TARGETS[kind]])
            for split, selected in (("train", sources), ("validation", targets), ("test", targets)):
                expected = selected[selected.category.eq(kind)]
                if expected.empty:
                    continue
                metrics = list(CRITICAL[kind] if critical and split != "train" else FINAL_TARGETS[kind])
                # Deployment holds out particular pairs even though both margins are familiar.
                keys = ["topology", "pdk"]
                part = data[data.split.eq(split)].merge(expected[keys], on=keys, validate="many_to_one")
                sizes = part.groupby(["topology", "pdk"]).design_id.nunique()
                if not sizes.equals(expected.set_index(["topology", "pdk"])[split].sort_index()):
                    raise ValueError("mismatched design counts")
                if split == "train":
                    labels.extend(dict(category_index=list(FINAL_TARGETS).index(kind), category=kind,
                                       slot=i, metric=m, unit=unit(m), nominal_only=m in ONCE,
                                       train_measured=int(part[m].count())) for i, m in enumerate(metrics, 1))
                for pdk, table in part.groupby("pdk"):
                    n = table.design_id.nunique()
                    valid = table[metrics].notna()
                    eligible = n * sum(1 if m in ONCE else 3 for m in metrics)
                    failed = table.functionality.eq("nonfunctional")
                    measured = valid.to_numpy().sum()
                    if len(table) != 3 * n:
                        raise ValueError("incomplete PVT siblings")
                    counts.append(dict(phase=ds.phase, category=kind, pdk=pdk, split=split,
                                       topologies=table.topology.nunique(), designs=n, pvts=len(table),
                                       measured=measured, missing=eligible - measured,
                                       zeros=table[metrics].eq(0).to_numpy().sum(), nonfunctional=failed.sum(),
                                       from_nonfunctional=valid.loc[failed].to_numpy().sum()))
    return roster, pd.DataFrame(counts), pd.DataFrame(labels)


def summary(rows, groups):
    """Count joint passes on each kit and simultaneously on both kits."""
    table = rows.copy()
    table["draws"] = 1
    table["passed_draws"] = passes(table).astype(int)
    combined = summarize(table, groups)
    both = table.groupby([*groups, "topology", "metric"]).passed_draws.sum().eq(len(TEST_PDKS))
    combined = combined.join(both.groupby(level=groups).sum().rename("passed_both_kits"), on=groups)
    return pd.concat([combined.assign(pdk="both"), summarize(table, [*groups, "pdk"])], ignore_index=True)


def scaling_curves(scores, fits):
    """Use matched validation MAE ratios and hold back the largest point on each axis."""
    data = scores[scores.split.eq("validation")].copy()
    common = data.mae.gt(0) & data.ref_mae.gt(0) & data.scored.eq(data.ref_scored)
    keys = ["topology", "metric", "pdk", "support"]
    common = common.groupby([data[c] for c in keys]).transform("all")
    data["log_ratio"] = np.log(data.mae.where(common) / data.ref_mae.where(common))
    results = summary(data, ["fit", "support"])
    cells = data.groupby(["fit", "support", "pdk", "category"]).log_ratio.agg(log_ratio="mean", compared="count")
    stats = dict(log_ratio="mean", compared="sum")
    ratio = cells.groupby(level=[0, 1, 2]).agg(stats).reset_index()
    pooled = cells.groupby(level=[0, 1]).agg(stats).reset_index().assign(pdk="both")
    results = results.merge(pd.concat([ratio, pooled]), on=["fit", "support", "pdk"], validate="one_to_one")
    results["relative_mae"] = np.exp(results.pop("log_ratio"))
    results = results.merge(fits[["fit", "designs", "parameters"]], on="fit", validate="many_to_one")
    return results


def scaling_forecasts(curves):
    rows = []
    for (k, pdk), group in curves.groupby(["support", "pdk"]):
        for axis, fixed in (("designs", "parameters"), ("parameters", "designs")):
            for value, series in group.groupby(fixed):
                if len(series) < 5:
                    continue
                points = series.sort_values(axis)
                x = points[axis].to_numpy()
                measures = {"relative_mae": points.relative_mae, "median_mape": points.median_mape,
                            "one_minus_median_r2": 1 - points.median_r2}
                for metric, series in measures.items():
                    y = series.to_numpy()
                    rows.append(dict(axis=axis, fixed=value, support=k, pdk=pdk, metric=metric, points=len(x),
                                     decreases=int((np.diff(y) < 0).sum()), **forecast(x, y)))
    return pd.DataFrame(rows)


def validation_order(scores):
    """Minimize the same two-goal error used for choosing hard circuits, on validation only."""
    sample = scores[scores.split.eq("validation")].copy()
    sample["ratio"] = goal_ratio(sample)
    groups = sample.groupby(["fit", "category", "pdk", "support"]).ratio.median()
    if (not groups.gt(0).all() or not np.isfinite(groups).all() or
            not groups.groupby(level=0).size().eq(len(TRANSFER_HOLDOUTS) * len(TEST_PDKS) * len(BUDGETS)).all()):
        raise ValueError("incomplete model selection")
    return np.log(groups).groupby(level=0).mean().apply(np.exp).rename("difficulty").sort_values()


def local_comparison(local, predictions, partitions, prefixes):
    """Compare identical support IDs and query IDs on common, fully scored triples."""
    for row in local.itertuples():
        key = f"{row.topology}/{row.pdk}"
        if row.prefix != prefixes[key][str(row.support)] or row.queries != partitions[key][row.split]:
            raise ValueError("mismatched local support or queries")
    supported = predictions[predictions.support.gt(0)]
    joint = pd.concat([local, supported.assign(measured=supported.scored)], ignore_index=True)
    keys = ["split", "support", "category", "topology", "pdk", "metric"]
    by = joint.groupby(keys)
    if (joint.duplicated(["method", *keys]).any() or by.measured.nunique().ne(1).any()
            or by.size().ne(joint.method.nunique()).any()):
        raise ValueError("inconsistent local comparison")
    full = joint.measured.eq(joint.scored) & joint.measured.gt(0)
    common = full.groupby([joint[k] for k in keys]).transform("all")
    group = ["split", "method", "support"]
    matched = joint[common].copy()
    matched["passed"] = passes(matched)
    quality = matched.groupby(group).agg(common=("metric", "size"), median_mape=("mape", "median"),
                                          median_r2=("r2", "median"), passed=("passed", "sum"))
    return joint.groupby(group).agg(measured=("measured", "sum"), scored=("scored", "sum")).join(quality).reset_index()


def scaling_figure(curves, fits, forecasts):
    """Measured validation error and out-of-sample forecasts, on the same axes for both sweeps."""
    from anakim.evaluation.figures import INK, MUTED, Line2D, plt, style

    data = curves[curves.support.eq(100) & curves.pdk.eq("both")].merge(fits[["fit", "seed"]], on="fit")
    laws = forecasts[forecasts.support.eq(100) & forecasts.pdk.eq("both") & forecasts.metric.eq("relative_mae")]
    colors = ("#007971", "#974476")
    fig, panels = plt.subplots(1, 2, figsize=(12, 4.6), sharey=True)
    fig.subplots_adjust(left=.076, right=.97, bottom=.20, top=.67, wspace=.12)
    fig.text(.035, .90, "Transfer error at 100 examples per circuit and process", fontsize=18, weight="bold")
    fig.text(.036, .83, "Validation MAE relative to the ten-example mean  ·  Both kits  ·  Lower is better",
             fontsize=11, color=MUTED)
    for ax, axis, other, title in ((panels[0], "parameters", "designs", "Model size  ·  905,104 designs"),
                                   (panels[1], "designs", "parameters", "Training data  ·  7.09M parameters")):
        ax.set_xscale("log")
        style(ax)
        ax.set_title(title, loc="left", pad=13, fontsize=12, weight="bold")
        for color, row in zip(colors, laws[laws.axis.eq(axis)].sort_values("seed").itertuples()):
            series = data[(data.seed == row.seed) & data[other].eq(row.fixed)].sort_values(axis)
            x = series[axis].to_numpy()
            ax.plot(x, series.relative_mae, "o-", c=color, lw=2, markersize=6, mfc="white", mew=1.8)
            ax.plot(x[-1], row.predicted, marker="x", ms=9, mew=2, c=color)
            ax.set_xticks(x, [f"{v / 1e6:.2f}M" if axis == "parameters" else f"{v / 1e3:.0f}k" for v in x])
    handles = [Line2D([], [], c=color, marker="o", mfc="white", label=f"Seed {seed}")
               for color, seed in zip(colors, sorted(laws.seed.unique()))]
    handles.append(Line2D([], [], color=INK, ls="", marker="x", label="Power-law forecast from smaller scales"))
    fig.legend(handles=handles, ncol=3, frameon=False, loc="lower center", bbox_to_anchor=(.5, .008), fontsize=9)
    return fig
