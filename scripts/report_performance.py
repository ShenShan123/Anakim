"""Create physical errors and dimensionless curves from independently verified fits."""

import argparse
import os
from pathlib import Path
import sys

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.files import read
from anakim.evaluation.regression import asap7_coverage, collect, curves, forecasts, physical
from anakim.training.endpoints import ANCHOR
from anakim.training.scaling import STEPS


def comparison(frame, index):
    """One line per category or topology, with distinct populations at five and ten."""
    data = frame[(frame.split == "test") & (frame.targets == "all") & frame.width.isin([0, ANCHOR])]
    data = data[data["transform"].isin(["physical", "signed_log"])].copy()
    data["column"] = data.method + "_" + data.support.astype(str)
    result = data.pivot(index=index, columns="column", values="relative_mae")
    counts = ["queries", "measured", "missing", "metrics", "included"]
    if "topology" not in index:
        counts.insert(0, "topologies")
    for k in (5, 10):
        census = data[data.column.eq(f"graph_{k}")].set_index(index)[counts]
        result = census.add_suffix(f"_{k}").join(result, how="right")
    return result.reset_index()


def export(root, output, fits, cells, tops, categories, summary, laws):
    from anakim.evaluation.figures import asap7, scaling
    output.mkdir(exist_ok=True, parents=True)
    extension = set(summary.report) == {"asap7"}
    name = "asap7" if extension else "joint"
    if not {"mean", "gp", "trees", "tabpfn", "graph", "tokens", "scratch"} <= set(fits.method):
        raise ValueError("incomplete comparison")
    tables = {"fits": fits, "forecasts": laws}
    # Keep every aggregate test curve, with the per-tier and first-slot breakdowns at the anchor.
    anchor = (summary.width == 0) | ((summary.width == ANCHOR) & (summary.steps == STEPS) &
                                     summary.per_tier.eq(0 if extension else 6))
    tables["curves"] = summary[anchor | (summary.tier.eq("all") & summary.targets.eq("all"))]
    if extension:
        from anakim.evaluation.explorer import explorer
        schema = read(root / "mean" / "schema.json")
        table = comparison(tops, ["category", "topology"])
        table.insert(2, "cluster", table.topology.map(schema["clusters"]))
        table.insert(3, "fold", table.topology.map(schema["folds"]))
        tables["topologies"] = table
        tables["categories"] = comparison(categories, ["category"])
        tables["coverage"] = asap7_coverage(root.parents[2] / "data/releases", cells)
        fig = asap7(summary, categories)
        template = (REPO / "scripts/asap7.html").read_text()
        (output / "asap7.html").write_text(explorer(template, cells, tops, categories, summary))
    else:
        fig = scaling(summary)
    for label, table in tables.items():
        table.to_csv(output / f"{name}-{label}.csv", index=False, float_format="%.9g")
    cells[cells.split.eq("test")].to_csv(output / f"{name}-metrics.csv.gz", index=False, float_format="%.10g",
                                         compression={"method": "gzip", "mtime": 0})
    fig.savefig(output / f"{name}.svg", metadata={"Date": None})
    fig.savefig(root / "preview.png", dpi=110)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run-id", required=True)
    parser.add_argument("--export", type=Path, help="also write the portable tables and SVG figure here")
    args = parser.parse_args()
    if not args.run_id or args.run_id == ".." or Path(args.run_id).name != args.run_id:
        parser.error("invalid run ID")
    root = Path(os.getenv("ANAKIM_WORKDIR") or REPO) / "runs/experiments" / args.run_id
    fits, data = collect(root)
    cells = physical(data)
    tops, categories, summary = curves(cells)
    laws = forecasts(summary)
    for name, frame in [("fits", fits), ("metrics", cells), ("topologies", tops),
                        ("categories", categories), ("curves", summary), ("forecasts", laws)]:
        frame.to_csv(root / f"{name}.csv", index=False, float_format="%.10g")
    if args.export:
        export(root, args.export, fits, cells, tops, categories, summary, laws)
    print(summary[summary.tier.eq("all") & summary.targets.eq("all") & summary.split.eq("test")
                  & summary.pdk.isin(["both", "asap7"]) & summary.support.isin([0, 5, 10])
                  & summary.width.isin([0, 192]) & summary.per_tier.isin([0, 6])].to_string(index=False))


if __name__ == "__main__":
    main()
