"""Verify the final-performance sweep, export scores and draw scaling curves."""

import argparse
import os
from pathlib import Path
import sys

import matplotlib
matplotlib.use("Agg")
from matplotlib import pyplot as plt
from matplotlib.axes import Axes
from matplotlib.figure import Figure
from matplotlib.lines import Line2D
from matplotlib.ticker import MaxNLocator
import numpy as np
import pandas as pd

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.endpoints import ENDPOINTS, TEST_PDKS
from anakim.evaluation.endpoints import axes, forecasts, load, summarize
from anakim.training.scaling import SEEDS

INK, MUTED = "#132e40", "#546b78"
PDKS = {"asap7": ("ASAP7", "#007a79"), "freepdk3": ("FreePDK3", "#bd4a22")}
TITLES = {
    "ota": ("OTA · transconductance", "µS", 1e6),
    "opamp": ("Op-amp · step gain", "V/V", 1),
    "bandgap": ("Bandgap · reference", "mV", 1e3),
    "ldo": ("LDO · load regulation", "mV", 1e3),
    "buck": ("Buck · ripple", "mV", 1e3),
    "sensor": ("Sensor · step gain", "V/V", 1),
    "differential": ("Differential · step gain", "V/V", 1),
    "filter": ("Filter · passband gain", "V/V", 1),
    "adc": ("ADC · max code error", "LSB", 1),
    "dac": ("DAC · max output error", "LSB", 1),
    "converter": ("Converter · voltage ratio", "V/V", 1),
    "sampler": ("Sampler · hold error", "mV", 1e3),
    "mux": ("Mux · max output error", "mV", 1e3),
    "comparator": ("Comparator · margin", "mV", 1e3),
    "delay": ("Delay · rise deficit", "ns", 1e9),
}


def format_panel(ax: Axes, axis: str, maximum: int) -> None:
    ax.set_xscale("log")
    ticks = [25920, 51840, 103680, 207360, maximum] if axis == "data" else [402913, 702305, 1552993, 2739553, 6120289, 10844513]
    labels = [f"{x/1000:.0f}k" for x in ticks] if axis == "data" else ["0.40", "0.70", "1.55", "2.74", "6.12", "10.84"]
    ax.set_xticks(ticks, labels)
    ax.minorticks_off()
    ax.grid(axis="y", color="#dce5e9", lw=.8)
    ax.set_axisbelow(True)
    ax.spines[["top", "left", "right"]].set_visible(False)
    ax.spines["bottom"].set_color("#b8c8ce")
    ax.tick_params(length=0, pad=5, labelsize=9, colors=MUTED)
    ax.yaxis.set_major_locator(MaxNLocator(nbins=5, min_n_ticks=3))
    ax.margins(x=.06, y=.14)


def overview(curves: pd.DataFrame, fits: pd.DataFrame) -> Figure:
    data = axes(curves[curves.support == 10])
    fig, panels = plt.subplots(2, 3, figsize=(14.4, 8.9), sharey=False)
    for ax in panels[0, 1:]:
        ax.sharey(panels[0, 0])
    panels[1, 1].sharey(panels[1, 0])
    fig.subplots_adjust(left=.062, bottom=.115, right=.975, top=.777, hspace=.65, wspace=.15)
    fig.text(.036, .943, "Final performance on unseen circuits and technologies", fontsize=22, weight="bold")
    fig.text(.037, .902, "10 support designs per cell   /   15 categories   /   2 training seeds   /   3 support draws", color=MUTED, fontsize=12)
    for i, method in enumerate(("family", "topology")):
        subtitle = ("Family holdout   ·   384,000 designs at full scale" if not i else
                    "Topology holdout   ·   667,584 designs at full scale")
        fig.text(.037, .822 - i * .412, subtitle, weight="bold", fontsize=13)
        for j, axis in enumerate(("data", "parameters", "compute")):
            ax = panels[i, j]
            subset = data[(data.method == method) & (data.axis == axis)].sort_values("scale")
            for pdk, (name, color) in PDKS.items():
                test = subset[(subset.split == "test") & (subset.pdk == pdk)]
                ax.plot(test.scale, test.relative_mae, "o-", ms=5, lw=2, color=color, label=name + " test")
            val = subset[(subset.split == "validation") & (subset.pdk == "both")]
            fit = fits[(fits.axis == axis) & (fits.pdk == "both") & (fits.method == method) & (fits.support == 10)].iloc[0]
            xx = np.geomspace(fit.x_min, fit.held_out, 100)
            ax.plot(val.scale, val.relative_mae, "s", ms=4, mfc="white", color=INK, label="Validation · both PDKs")
            ax.plot(xx, fit.amplitude * (xx / fit.x_min) ** -fit.alpha, "--", lw=1.6, color=INK, label="Validation power law")
            if not i:
                ax.axhline(1., lw=1., color="#879ba5", ls=":", zorder=0)
            title = ["Data · 1.55M parameters", "Model · 4,800 updates", "Model · ≈297 TFLOP"][j]
            ax.set_title(title, loc="left", fontsize=11, pad=9)
            ax.set_title(f"α = {fit.alpha:+.3f}", loc="right", fontsize=10, color=MUTED, pad=9)
            ax.set_xlabel("Training designs" if not j else "Parameters (millions)", labelpad=6)
            if not j:
                ax.set_ylabel("Relative MAE", labelpad=8)
            format_panel(ax, axis, int(subset.scale.max()))
    fig.legend(*panels[0, 0].get_legend_handles_labels(), loc="upper right", bbox_to_anchor=(.982, .883),
               ncol=4, frameon=False, fontsize=10, columnspacing=1.5)
    fig.text(.037, .025, "Lower is better.  1 = ten-example support mean.  Each cell has equal weight.  The largest scale is excluded from the power-law fit.", color=MUTED, fontsize=10)
    return fig


def categories(cells: pd.DataFrame, axis: str) -> Figure:
    data = axes(cells[(cells.support == 10) & (cells.split == "test")])
    data = data[data.axis == axis].sort_values("scale")
    fig, panels = plt.subplots(5, 3, figsize=(14.4, 14))
    fig.subplots_adjust(left=.062, bottom=.066, right=.975, top=.883, hspace=.58, wspace=.27)
    variable = "training designs" if axis == "data" else "model size"
    fig.text(.036, .956, f"Test MAE by category and {variable}", fontsize=22, weight="bold")
    fig.text(.037, .925, "10 support designs per cell   /   4,800 updates   /   mean over two seeds and three support draws", color=MUTED, fontsize=11)
    for ax, kind in zip(panels.flat, ENDPOINTS):
        title, unit, factor = TITLES[kind]
        ax.set_title(title, loc="left", fontsize=11, weight="bold", pad=9)
        ax.set_title(unit, loc="right", color=MUTED, fontsize=10, pad=9)
        for pdk in TEST_PDKS:
            for method, style in (("topology", "o-"), ("family", "s--")):
                group = data[(data.circuit == kind) & (data.pdk == pdk) & (data.method == method)]
                ax.plot(group.scale, factor * group.mae, style, color=PDKS[pdk][1], ms=4, lw=1.6,
                        mfc="white" if method == "family" else PDKS[pdk][1])
        format_panel(ax, axis, int(data.scale.max()))
        if axis == "data":
            ax.set_xticks([25920, 51840, 103680, 207360, 384000, 667584],
                          ["26k", "52k", "104k", "207k", "384k", "668k"])
    lines = [Line2D([], [], color=c, lw=2, label=name) for name, c in PDKS.values()]
    lines += [Line2D([], [], color=INK, marker="o", label="Topology holdout"),
              Line2D([], [], color=INK, marker="s", mfc="white", ls="--", label="Family holdout")]
    fig.legend(handles=lines, loc="upper right", ncol=4, bbox_to_anchor=(.982, .977), frameon=False)
    note = ("Training designs at 1.55M parameters." if axis == "data" else
            "Parameters in millions. Family holdout uses 384,000 designs per fit and topology holdout uses 667,584.")
    fig.text(.037, .018, f"{note}  Lower is better. Each panel has its own vertical scale.", fontsize=10, color=MUTED)
    return fig


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run-id", required=True)
    args = parser.parse_args()
    root = Path(os.environ.get("ANAKIM_WORKDIR") or REPO).expanduser() / "runs/experiments" / args.run_id
    runs, scores = load(root)
    cells, curves = summarize(scores)
    for seed in SEEDS:
        # Keep one common support-mean reference, with all three support draws.
        _, trial = summarize(scores[scores.seed.isin([0, seed])])
        curves = curves.merge(trial.rename(columns={"relative_mae": f"seed_{seed}"}),
                              how="left", validate="one_to_one")
        if curves[f"seed_{seed}"].isna().any():
            raise ValueError(f"unpaired endpoint comparisons for seed {seed}")
    if (not curves.cells.eq(np.where(curves.pdk == "both", 30, 15)).all()
            or not curves.queries.eq(np.where(curves.pdk == "both", 2, 1)
                                     * np.where(curves.split == "test", 4704, 2352)).all()):
        raise ValueError("incomplete scoring grid")
    fits = forecasts(curves)
    for name, data in (("fits", runs), ("cells", cells), ("curves", curves), ("forecasts", fits)):
        data.to_csv(root / f"endpoint-{name}.csv", index=False, float_format="%.10g")
    plt.rcParams.update({"text.color": INK, "axes.labelcolor": MUTED, "svg.fonttype": "none",
                         "svg.hashsalt": "anakim-endpoints", "font.family": "DejaVu Sans"})
    for name, fig in (("scaling", overview(curves, fits)), ("data", categories(cells, "data")),
                      ("parameters", categories(cells, "parameters"))):
        fig.savefig(root / f"endpoint-{name}.svg", metadata={"Date": None})
        fig.savefig(root / f"endpoint-{name}.png", dpi=145)
        plt.close(fig)
    print(f"Verified {len(runs)} fits, {runs.checks.sum()} label checks and {len(fits)} forecasts.")


if __name__ == "__main__":
    main()
