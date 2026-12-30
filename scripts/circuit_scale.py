"""Report the transistor counts of the complete collections or the balanced roster as CSV."""

import argparse
import csv
from pathlib import Path
from statistics import median
import sys

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.phases import PHASES, Dataset
from anakim.dataset.files import original_models
from anakim.dataset.quality import connectivity
from anakim.design.scale import check_modules, size_band, tier, transistor_count


def topologies(ds):
    """Sum the frozen partitions once per cell, retaining each kit's contribution."""
    graphs = ds.load("graphs")
    pdks = ds.load("models")
    splits = ("train", "validation", "test")
    counts = {top: dict.fromkeys((*splits, *pdks), 0) for top in graphs}
    with (ds.folder / "cells.csv").open() as stream:
        for cell in csv.DictReader(stream):
            row = counts[cell["topology"]]
            for split in splits:
                n = int(cell[split])
                row[split] += n
                row[cell["pdk"]] += n
    for category, names in ds.manifest["topologies"].items():
        for top in sorted(names):
            graph = graphs[top]
            count = transistor_count(graph)
            totals = counts[top]
            yield dict(phase=ds.phase, category=category, topology=top, cluster=graph["cluster"],
                       transistors=count, scale=size_band(count), designs=sum(totals[s] for s in splits), **totals)


def populations(ds):
    """Count measured designs from topology/PDK cells. PVT siblings count once."""
    pdks = len(original_models(ds.manifest, ds.load("models")))
    output = {}
    for entry in topologies(ds):
        top, scale = entry["topology"], entry["scale"]
        row = output.setdefault(scale, dict(phase=ds.phase, scale=scale, topologies=0, designs=0,
                                           selected_topologies=0, selected_designs=0))
        row["topologies"] += 1
        row["designs"] += entry["designs"]
        if top in ds.candidate_roster:
            row["selected_topologies"] += 1
            row["selected_designs"] += pdks * sum(ds.candidate_roster[top]["per_split"].values())
    return [output[s] for s in ("small", "medium", "large", "extra_large", "unassigned_20") if s in output]


def inventory(ds, selected, candidates=False):
    graphs = ds.load("graphs")
    if candidates:
        for top, spec in ds.candidate_roster.items():
            if spec["transistors"] != transistor_count(graphs[top]):
                raise ValueError(f"incorrect candidate transistor count for {top}")
            yield dict(phase=ds.phase, topology=top, **{k: v for k, v in spec.items() if k != "per_split"},
                       **spec["per_split"])
        return
    for name, spec in ds.roster.items():
        graph = graphs[name]
        count = transistor_count(graph)
        if (count != spec["transistors"] or spec["scale"] != tier(count)
                or spec["category"] != graph["class"] or spec["cluster"] != graph["cluster"]):
            raise ValueError(f"incorrect scale metadata for {name}")
        if selected:
            yield dict(phase=ds.phase, topology=name, **spec,
                       elements=len(graph["instances"]), nets=len(connectivity(graph)))
    if selected:
        return
    for kind, names in ds.manifest["topologies"].items():
        counts = [transistor_count(graphs[t]) for t in names]
        for name, count in zip(names, counts):
            if count >= 1000:
                check_modules(graphs[name])
        held = [t for t in names if ds.roster.get(t, {}).get("holdout")]
        yield dict(phase=ds.phase, category=kind, topologies=len(names), minimum=min(counts),
                   median=median(counts), maximum=max(counts),
                   **{size: sum(n != 20 and tier(n) == size for n in counts)
                      for size in ("simple", "medium", "large", "very_large", "extra_large")},
                   unassigned_20=counts.count(20), balanced=sum(t in ds.roster for t in names), balanced_test=len(held),
                   original_test=ds.manifest["holdouts"].get(kind, ""))


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    selection = parser.add_mutually_exclusive_group()
    selection.add_argument("--roster", action="store_true", help="list the historical benchmark")
    selection.add_argument("--candidates", action="store_true", help="list the four-size measured candidate population")
    selection.add_argument("--topologies", action="store_true", help="list each topology with its size and design counts")
    selection.add_argument("--populations", action="store_true", help="count all and selected designs by size")
    args = parser.parse_args()
    records = []
    for ds in map(Dataset, PHASES):
        if args.topologies:
            records.extend(topologies(ds))
        elif args.populations:
            records.extend(populations(ds))
        else:
            records.extend(inventory(ds, args.roster, args.candidates))
    writer = csv.DictWriter(sys.stdout, fieldnames=list(records[0]), lineterminator="\n")
    writer.writeheader()
    writer.writerows(records)


if __name__ == "__main__":
    main()
