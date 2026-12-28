"""Reconcile actual paired training episodes against the frozen topology and process splits."""

import argparse
import os
from pathlib import Path
import sys

import numpy as np
import pandas as pd

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.asap7 import FOLDS, all_asap7, paired_selection
from anakim.dataset.endpoints import TEST_PDKS
from anakim.dataset.files import read
from anakim.dataset.performance import ONCE, SLOTS
from anakim.dataset.phases import PHASES
from anakim.design.scale import size_band, transistor_count
from anakim.evaluation.paired_report import census
from anakim.training.paired import Experiment, episodes, training_cells


def audit(root, seeds):
    # Census reads the pinned cell counts independently of the model's tensor loader.
    roster, long, clusters, folds = census(root)
    sources, tasks, schema = all_asap7(root, "graph", paired=True, short_sources=True)
    graphs = {t: g for phase in PHASES for t, g in read(root / phase / "graphs.json").items()}
    eligible = roster[(roster.topology.isin(long) | roster.short_source) & ~roster.pdk.isin(TEST_PDKS)]
    sizes = eligible.set_index(["topology", "pdk"], verify_integrity=True).train.to_dict()
    rows, held_ids = [], set()
    labels = {kind: np.zeros((FOLDS, SLOTS), dtype=int) for kind in schema["categories"]}
    for fold in range(FOLDS):
        selected, held = paired_selection(sources, tasks, schema, fold)
        cells = training_cells(selected, 0)
        expected = {key: n for key, n in sizes.items() if folds[key[0]] != fold}
        if {(c.topology, c.pdk): len(c.ids) for c in cells} != expected or len(cells) != len(expected):
            raise ValueError("missing, duplicated or unexpected source")
        test_clusters = {clusters[t.cell.topology] for t in held}
        target_ids = {i for t in held for i in t.cell.ids}
        if held_ids.intersection(target_ids):
            raise ValueError("target occurs in more than one fold")
        held_ids.update(target_ids)
        for seed in seeds:
            _, counts = episodes(cells, Experiment("distance_permuted", depth=41, fold=fold, seed=seed))
            if counts["sampled_designs"] != sum(expected.values()) or counts["sampled_pvts"] != 3 * sum(expected.values()):
                raise ValueError(f"incomplete episode coverage in fold {fold}, seed {seed}")
            print(f"fold {fold}, seed {seed}", counts, flush=True)
        for c in cells:
            g = graphs[c.topology]
            if (g["cluster"] in test_clusters or g["cluster"] in schema["reserved_clusters"]
                    or c.pdk in TEST_PDKS or target_ids.intersection(c.ids) or not (c.splits == "train").all()
                    or c.topology.startswith("ampic_")):
                raise ValueError("forbidden source in paired training")
            n = transistor_count(g)
            counts = np.isfinite(c.y).sum(axis=(0, 1))
            labels[c.kind][fold] += counts
            measured = counts.sum()
            total = len(c.ids) * sum(1 if m in ONCE else 3 for m in c.metrics)
            rows.append(dict(fold=fold, phase=schema["phases"][c.kind], category=c.kind, topology=c.topology,
                             cluster=g["cluster"], pdk=c.pdk, transistors=n, scale=size_band(n),
                             short=c.topology not in long, designs=len(c.ids), pvts=3 * len(c.ids),
                             measured=measured, missing=total - measured))
    if held_ids != {i for task in tasks for i in task.cell.ids}:
        raise ValueError("incomplete paired evaluation")
    outputs = []
    for index, kind in enumerate(schema["categories"]):
        for slot, (name, unit) in enumerate(schema["targets"][kind]):
            outputs.append(dict(category_index=index, category=kind, slot=slot + 1, metric=name,
                                unit=unit, nominal_only=name in ONCE,
                                **{f"fold_{f}_measured": labels[kind][f, slot] for f in range(FOLDS)}))
    return pd.DataFrame(rows), pd.DataFrame(outputs)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", required=True, type=Path)
    parser.add_argument("--outputs", type=Path, help="map each output slot to its physical unit and source counts")
    parser.add_argument("--seeds", nargs="+", type=int, default=[20261221, 20261222])
    args = parser.parse_args()
    table, outputs = audit(Path(os.getenv("ANAKIM_WORKDIR") or REPO) / "data/releases", args.seeds)
    table.to_csv(args.out, index=False)
    if args.outputs:
        outputs.to_csv(args.outputs, index=False)
    print(table.groupby(["fold", "phase", "scale"]).agg(
        topologies=("topology", "nunique"), designs=("designs", "sum"), pvts=("pvts", "sum")))


if __name__ == "__main__":
    main()
