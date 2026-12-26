"""Report the transistor counts of the complete collections or the balanced roster as CSV."""

import argparse
import csv
from pathlib import Path
from statistics import median
import sys

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.phases import PHASES, Dataset
from anakim.dataset.quality import connectivity
from anakim.design.scale import check_modules, tier, transistor_count


def inventory(ds, selected):
    graphs = ds.load("graphs")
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
    parser.add_argument("--roster", action="store_true", help="list each selected topology")
    args = parser.parse_args()
    records = [row for phase in PHASES for row in inventory(Dataset(phase), args.roster)]
    writer = csv.DictWriter(sys.stdout, fieldnames=list(records[0]), lineterminator="\n")
    writer.writeheader()
    writer.writerows(records)


if __name__ == "__main__":
    main()
