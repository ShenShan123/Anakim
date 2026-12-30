"""Joint MAPE and R² targets for the paired predictive holdouts."""

import numpy as np
import pandas as pd

from anakim.evaluation.paired_report import CONFIG, KEYS, QUERY, physical

MAX_MAPE = 10.
MAX_UNEXPLAINED = .1
MIN_R2 = 1 - MAX_UNEXPLAINED


def passes(data):
    return data.mape.le(MAX_MAPE) & data.r2.ge(MIN_R2)


def results(scores):
    """Average scores within each triple, never predictions or unrelated units."""
    keys = [*CONFIG, *QUERY, "support"]
    if scores.duplicated([*keys, "draw"]).any():
        raise ValueError("duplicate support draw")
    counts = passes(scores).groupby([scores[k] for k in keys]).sum().rename("passed_draws")
    table = physical(scores).join(counts, on=keys, validate="one_to_one")
    # Match by the full metric identity, separately in each holdout and split.
    identity = ["population", *QUERY]
    common = table.loc[table.support.eq(100), identity].drop_duplicates()
    table["common100"] = pd.MultiIndex.from_frame(table[identity]).isin(pd.MultiIndex.from_frame(common))
    return table


def summarize(data, keys):
    """Count separate and simultaneous successes. Retain every undefined triple."""
    defined = data.mape.notna() & data.r2.notna()
    passed = passes(data)
    by = data.assign(defined=defined, passed=passed, every=data.passed_draws.eq(data.draws),
                     mape_only=defined & data.mape.le(MAX_MAPE) & ~passed,
                     r2_only=defined & data.r2.ge(MIN_R2) & ~passed,
                     ape=data.mape * data.mape_n).groupby(keys)
    out = by.agg(topologies=("topology", "nunique"), triples=("metric", "size"),
                 measured=("scored", "sum"), missing=("missing", "sum"), mape_n=("mape_n", "sum"),
                 total_ape=("ape", "sum"), mape_defined=("mape", "count"), median_mape=("mape", "median"),
                 r2_defined=("r2", "count"), median_r2=("r2", "median"), joint_n=("defined", "sum"),
                 passed=("passed", "sum"), mape_only=("mape_only", "sum"), r2_only=("r2_only", "sum"),
                 passed_all_draws=("every", "sum"))
    out["pooled_mape"] = out.pop("total_ape") / out.mape_n.replace(0, np.nan)
    out["pass_pct"] = 100 * out.passed / out.joint_n.replace(0, np.nan)
    cells = data.drop_duplicates([*keys, "pdk", "topology"]).groupby(keys)
    out["query_designs"] = cells.queries.sum()
    out["support_designs"] = cells.support.sum()
    return out.reset_index()


def curves(table, *, categories=False):
    frames = []
    for cohort, sample in (("eligible", table), ("common100", table[table.common100])):
        for kits in ([], ["pdk"]):
            keys = [*KEYS, *kits] + (["category"] if categories else [])
            part = summarize(sample, keys)
            if not kits:
                part["pdk"] = "both"
            frames.append(part.assign(cohort=cohort))
    return pd.concat(frames, ignore_index=True)


def cluster_intervals(table, clusters):
    """Sensitivity of the paired pass-rate change to the mix of schematic clusters."""
    data = table[table.common100 & table.steps.eq(9600) & table.depth.isin([12, 41])]
    data = data[data.mape.notna() & data.r2.notna()].copy()
    data["passed"] = passes(data)
    rows = []
    for labels, part in data.groupby(["population", "split", "support"]):
        matched = part.pivot(index=["topology", "pdk", "metric"], columns="depth", values="passed")
        if matched.isna().any().any() or not {12, 41} <= set(matched):
            raise ValueError("unmatched graph comparisons")
        diff = matched[41].astype(int) - matched[12].astype(int)
        grouped = diff.groupby([clusters[t] for t in matched.index.get_level_values("topology")]).agg(["size", "sum"])
        indices = np.random.default_rng(17).integers(len(grouped), size=(5000, len(grouped)))
        change = 100 * grouped["sum"].to_numpy()[indices].sum(1) / grouped["size"].to_numpy()[indices].sum(1)
        low, high = np.percentile(change, [2.5, 97.5])
        rows.append(dict(population=labels[0], split=labels[1], support=labels[2], clusters=len(grouped),
                         joint_n=len(diff), change_pp=100 * diff.mean(), low_pp=low, high_pp=high))
    return pd.DataFrame(rows)


def support_summary(data):
    """Use one intersection of fully predicted targets per budget across all policies."""
    keys = ["topology", "pdk", "metric", "support"]
    if (data.duplicated([*keys, "method", "rule"]).any()
            or data.groupby([*keys, "rule"]).prefix.nunique().ne(1).any()
            or data.groupby(keys).measured.nunique().ne(1).any()
            or data.groupby(keys).size().ne(len(data[["method", "rule"]].drop_duplicates())).any()):
        raise ValueError("inconsistent support comparison")
    complete = data.scored.eq(data.measured) & data.measured.gt(0)
    common = complete.groupby([data[k] for k in keys]).transform("all")
    group = ["rule", "method", "support"]
    comparison = data[common].copy()
    comparison["passed"] = passes(comparison)
    summary = comparison.groupby(group).agg(common=("metric", "size"), median_mape=("mape", "median"),
                                             median_r2=("r2", "median"), passed=("passed", "sum"))
    full = data.groupby(group).agg(triples=("metric", "size"), measured=("measured", "sum"),
                                   scored=("scored", "sum"))
    return full.join(summary).reset_index()


def figure(summary, herding=None):
    """Show the same population throughout each test curve."""
    from anakim.evaluation.figures import Line2D, MUTED, plt, style

    keep = "depth == 41 and steps == 9600 and cohort == 'common100' and split == 'test' and support > 0"
    selections = [(summary.query(keep), "--", "Random, three draws")]
    if herding is not None:
        selections.append((herding.query(keep), "-", "Kernel herding"))
    fig, axes = plt.subplots(2, 3, figsize=(13, 7.6))
    fig.subplots_adjust(left=.072, right=.974, bottom=.125, top=.748, wspace=.24, hspace=.58)
    fig.text(.04, .92, "Accuracy as the support budget grows", fontsize=20, weight="bold")
    fig.text(.04, .867, "24.42M graph model    /    9,600 updates    /    Frozen test queries"
             "    /    Only topologies with 100 available support designs", fontsize=11, color=MUTED)
    colors = {"asap7": ("ASAP7", "#007971"), "freepdk3": ("FreePDK3", "#6755ad")}
    handles = [Line2D([], [], marker="o", lw=2.4, color=c, label=name) for name, c in colors.values()]
    handles.extend(Line2D([], [], color=MUTED, ls=ls, label=name) for _, ls, name in selections)
    handles.append(Line2D([], [], color="#ae4d23", ls=":", label="Median target"))
    fig.legend(handles=handles, ncol=5, loc="center left", bbox_to_anchor=(.033, .815), frameon=False)
    metrics = [("median_mape", "Median MAPE (%)", 10), ("median_r2", "Median R²", .9),
               ("pass_pct", "Passing both (%)", None)]
    limits = {"median_mape": (0, 50), "median_r2": (.45, 1.02), "pass_pct": (0, 65)}
    for row, (population, label) in enumerate([("fixed", "Fixed (21)"), ("rotating", "Rotating (84)")]):
        for ax, (metric, title, target) in zip(axes[row], metrics):
            ax.set_title(f"{label}    /    {title}", loc="left", fontsize=12, weight="bold", pad=10)
            for selected, ls, _ in selections:
                for kit, (_, color) in colors.items():
                    line = selected[(selected.pdk == kit) & (selected.population == population)].sort_values("support")
                    ax.plot(line.support, line[metric], marker="o", color=color, ls=ls, mfc=color if ls == "-" else "white",
                            lw=2.2 if ls == "-" else 1.5, ms=5)
            if target is not None:
                ax.axhline(target, color="#ae4d23", ls=":", lw=1.8)
            ax.set_ylim(*limits[metric])
            ax.set_xscale("log")
            ax.set_xticks([5, 10, 20, 50, 100], ["5", "10", "20", "50", "100"])
            style(ax)
    fig.text(.5, .036, "Support designs per topology and process   ·   Three PVT observations per design",
             ha="center", color=MUTED, fontsize=11)
    return fig
