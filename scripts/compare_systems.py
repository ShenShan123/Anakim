"""Compare supported predictions to the prior two-seed ensemble on identical final outputs."""

import argparse
import os
from pathlib import Path
import sys

import numpy as np
import pandas as pd

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.files import read
from anakim.dataset.joint import MANIFESTS
from anakim.design.scale import size_band, transistor_count
from anakim.evaluation.accuracy import passes
from anakim.pdk.catalog import digest

KEYS = ["split", "support", "category", "topology", "pdk", "metric", "fold"]
COVERAGE = ["unit", "queries", "missing", "scored", "mape_n"]


def matched(table):
    # The prior transmitter's visible prefix included tank probes. Exclude
    # the entire transmitter, including its output readings, in paired deltas.
    data = table[table.category.ne("transmitter")]
    return data.set_index(KEYS, verify_integrity=True).sort_index()


def compare(reference, predictions, clusters):
    """Resample topology clusters, preserving all metrics, processes and methods together."""
    valid = reference.mape.notna() & reference.r2.notna()
    if not valid.equals(predictions.mape.notna() & predictions.r2.notna()):
        raise ValueError("different populations for the joint threshold")
    old, new = passes(reference), passes(predictions)
    delta = (new.astype(int) - old.astype(int))[valid]
    by = delta.groupby(clusters[valid]).agg(["size", "sum"])
    boot = np.random.default_rng(17).integers(len(by), size=(5000, len(by)))
    rates = by["sum"].to_numpy()[boot].sum(1) / by["size"].to_numpy()[boot].sum(1)
    lo, hi = np.percentile(100 * rates, [2.5, 97.5])
    cells = predictions.index.to_frame(index=False)
    return dict(topologies=cells.topology.nunique(), clusters=len(by), joint_n=valid.sum(),
                median_mape=predictions.mape.median(), median_r2=predictions.r2.median(),
                passed=new.sum(), passed_both_kits=new.groupby(level=["topology", "metric"]).all().sum(),
                change_pp=100 * delta.mean(), low_pp=lo, high_pp=hi,
                improved_mae=predictions.mae.lt(reference.mae).sum(), defined_mae=predictions.mae.count(),
                improved_first=(predictions.mae.lt(reference.mae) & predictions["first"]).sum(),
                defined_first=(predictions.mae.notna() & predictions["first"]).sum())


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--prior", type=Path, default=REPO / "docs/performance/systems/prior")
    parser.add_argument("--systems", type=Path, required=True, help="metric-order ensemble report")
    parser.add_argument("--blend", type=Path, required=True, help="support_blend.py report")
    parser.add_argument("--out", type=Path, required=True)
    args = parser.parse_args()
    releases = Path(os.getenv("ANAKIM_WORKDIR") or REPO) / "data/releases"
    meta = [read(folder / "ensemble.json") for folder in (args.prior, args.systems)]
    blend = read(args.blend / "blend.json")
    if (any(m["manifests"] != MANIFESTS for m in [*meta, blend])
            or meta[1]["checkpoints"] != blend["checkpoints"]
            or any(meta[0][k] != meta[1][k] for k in ("weight", "permutations"))):
        raise ValueError("unmatched ensemble reports")
    info = {}
    for phase, pin in MANIFESTS.items():
        path = releases / phase
        if (digest(path / "manifest.json") != pin
                or digest(path / "graphs.json") != read(path / "manifest.json")["sha256"]["graphs.json"]):
            raise ValueError("unrecognized graphs")
        for top, graph in read(path / "graphs.json").items():
            info[top] = dict(phase=phase, cluster=graph["cluster"], scale=size_band(transistor_count(graph)))
    previous, current = [matched(pd.read_csv(path / "ensemble-metrics.csv.gz"))
                         for path in (args.prior, args.systems)]
    reports = {"prior": previous, "extended": current}
    for name, data in pd.read_csv(args.blend / "blend-metrics.csv.gz").groupby("method"):
        reports[name] = matched(data)
    for report in reports.values():
        pd.testing.assert_frame_equal(previous[COVERAGE], report[COVERAGE])
    kinds = previous.index.to_frame(index=False).join(pd.DataFrame.from_dict(info, orient="index"), on="topology")
    kinds.index = previous.index
    phase5 = kinds.phase.eq("phase5")
    scopes = {"matched": kinds.phase.notna(), "phase5": phase5,
              "phase5_large": phase5 & kinds.scale.eq("large"),
              "phase5_extra_large": phase5 & kinds.scale.eq("extra_large"),
              **{name: kinds.category.eq(name) for name in ("ota", "opamp", "ldo")}}
    rows = []
    for (split, k), block in previous.groupby(level=["split", "support"]):
        for scope, mask in scopes.items():
            ref = block.loc[mask]
            if ref.empty:
                continue
            clusters = kinds.cluster.loc[ref.index]
            for method, data in reports.items():
                result = compare(ref, data.loc[ref.index], clusters)
                rows.append(dict(split=split, support=k, scope=scope, method=method, **result))
    pd.DataFrame(rows).to_csv(args.out, index=False, float_format="%.10g")


if __name__ == "__main__":
    main()
