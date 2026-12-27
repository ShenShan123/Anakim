"""Measured multi-output test curves for the two joint generalization experiments."""

import matplotlib
matplotlib.use("Agg")
from matplotlib import pyplot as plt
from matplotlib.lines import Line2D
from matplotlib.ticker import MaxNLocator
import numpy as np

from anakim.training.endpoints import ANCHOR, WIDTHS
from anakim.training.scaling import STEPS

INK, MUTED = "#112f45", "#516879"
MODELS = {"graph": ("Graph + Transformer", "#007971"), "tokens": ("Token Transformer", "#c65228"),
          "scratch": ("TabPFN from scratch", "#6755ad")}
matplotlib.rcParams.update({"svg.fonttype": "none", "svg.hashsalt": "anakim", "text.color": INK,
                            "axes.labelcolor": MUTED, "axes.titlecolor": INK, "font.family": "DejaVu Sans"})


def style(ax):
    ax.spines[["left", "right", "top"]].set_visible(False)
    ax.spines["bottom"].set_color("#b7c7d0")
    ax.tick_params(axis="both", length=0, colors=MUTED, labelsize=9, pad=6)
    ax.grid(axis="y", linewidth=.8, color="#dde6ec")
    ax.set_axisbelow(True)
    ax.minorticks_off()
    ax.yaxis.set_major_locator(MaxNLocator(5))
    ax.margins(x=.06, y=.12)


def scaling(summary):
    data = summary[(summary.tier == "all") & (summary.targets == "all") & (summary.support == 10)
                   & (summary["transform"] == "signed_log") & (summary.pdk == "both")]
    fig, panels = plt.subplots(2, 3, figsize=(14, 8.6))
    fig.subplots_adjust(top=.764, bottom=.105, left=.065, right=.97, hspace=.55, wspace=.21)
    fig.text(.035, .934, "Does a larger model transfer better?", fontsize=22, weight="bold")
    fig.text(.036, .89, "MAE relative to the ten-design mean   ·   Lower is better   ·   ASAP7 and FreePDK3",
             fontsize=12, color=MUTED)
    handles = [Line2D([], [], color=c, label=name, lw=2.5) for name, c in MODELS.values()]
    handles += [Line2D([], [], color=INK, marker="o", label="Test"),
                Line2D([], [], color=INK, marker="o", mfc="white", ls="--", label="Validation")]
    fig.legend(handles=handles, loc="center left", bbox_to_anchor=(.028, .842), ncol=5, frameon=False)
    for i, (report, title) in enumerate([("balanced", "Balanced"), ("original", "Original")]):
        subset = data[data.report == report]
        full, fixed, anchor = subset.per_tier.eq(6), subset.steps.eq(STEPS), subset.width.eq(ANCHOR)
        for j, (caption, keep) in enumerate([("4,800 updates", full & fixed),
                                             ("Matched compute", full & (~fixed | anchor)),
                                             ("Width 192", fixed & anchor)]):
            ax = panels[i, j]
            ax.set_title(f"{title}   /   {caption}", loc="left", pad=10, fontsize=12, weight="bold")
            ax.axhline(1., color="#8596a6", ls=":", lw=1)
            for method, (_, color) in MODELS.items():
                for split in ["validation", "test"]:
                    line = subset[keep & subset.method.eq(method) & subset.split.eq(split)]
                    line = line.sort_values("per_tier" if j == 2 else "width")
                    x = line.per_tier * 4 * 4 * 132 if j == 2 else line.parameters / 1e6
                    test = split == "test"
                    ax.plot(x, line.relative_mae, color=color, ls="-" if test else "--", lw=2 if test else 1.2,
                            marker="o", ms=4, mfc=color if test else "white", alpha=1 if test else .77)
            ax.set_xscale("log")
            if j == 2:
                ax.set_xlabel("Source designs")
                ticks = [2112, 4224, 6336, 8448, 12672]
                ax.set_xticks(ticks, [f"{t:,}" for t in ticks])
            else:
                ax.set_xlabel("Parameters (millions)")
                ax.set_xticks([.5, 1, 2, 4, 8, 16], [".5", "1", "2", "4", "8", "16"])
            style(ax)
    return fig


def asap7(summary, categories):
    fig, (a, b) = plt.subplots(1, 2, figsize=(13, 6.5), gridspec_kw={"width_ratios": [1, 1.12]})
    fig.subplots_adjust(top=.75, bottom=.13, left=.067, right=.97, wspace=.34)
    fig.text(.035, .907, "Transfer to 202 unseen topologies on ASAP7", fontsize=21, weight="bold")
    fig.text(.036, .845, "Five support designs per topology   ·   MAE relative to their mean   ·   Lower is better",
             color=MUTED, fontsize=12)
    subset = summary[(summary.support == 5) & (summary.targets == "all")]
    a.set_title("Model size at 4,800 updates", loc="left", fontsize=13, weight="bold", pad=12)
    for method, (name, color) in MODELS.items():
        for split in ("test", "validation"):
            line = subset[(subset.method == method) & (subset.split == split)].sort_values("width")
            test = split == "test"
            a.plot(line.width, line.relative_mae, color=color, ls="-" if test else "--", lw=2 if test else 1.2,
                   marker="o", ms=5, mfc=color if test else "white", label=name if test else None)
    a.set_xscale("log")
    a.set_xticks(WIDTHS, WIDTHS)
    a.set_xlabel("Transformer width", labelpad=10)
    style(a)
    a.legend(frameon=False, loc="lower left", title="Solid test   /   Dashed validation", alignment="left")
    a.set_ylim(bottom=0)
    subset = categories[(categories.split == "test") & (categories.targets == "all")
                        & (categories.support == 5) & (categories.width.isin([0, ANCHOR]))]
    values = subset.pivot(index="category", columns="method", values="relative_mae").sort_values("scratch")
    b.set_title("Test error by category at width 192", loc="left", pad=12, fontsize=13, weight="bold")
    y = np.arange(len(values))
    b.set_yticks(y, values.index)
    b.set_ylim(len(y)-.5, -.5)
    b.set_xscale("log")
    ticks = [.1, .2, .5, 1, 2, 5, 10]
    b.set_xticks(ticks, [str(t) for t in ticks])
    b.axvline(1, ls=":", color=MUTED)
    b.scatter(values.tabpfn, y, s=28, color="#c65228", marker="x", label="Pretrained TabPFN")
    b.scatter(values.graph, y, s=28, color="#007971", label="Graph")
    b.scatter(values.scratch, y, s=28, color="#6755ad", marker="D", label="Scratch")
    limits = values[["graph", "scratch", "tabpfn"]]
    b.set_xlim(limits.min().min()*.83, max(1, limits.max().max())*1.16)
    style(b)
    b.set_yticks(y, values.index)
    b.legend(loc="upper center", bbox_to_anchor=(.5, -.075), ncol=3, frameon=False)
    return fig
