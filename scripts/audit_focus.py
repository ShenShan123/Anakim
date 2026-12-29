"""Reproduce the four challenge choices and recount the expanded pretraining population."""

import argparse
import os
from pathlib import Path
import sys

import pandas as pd

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.asap7 import all_asap7
from anakim.dataset.files import read
from anakim.dataset.focus import AXES, inventory
from anakim.dataset.joint import fingerprint
from anakim.dataset.transfer import BUDGETS
from anakim.evaluation.focus import coverage, rank_variants
from anakim.evaluation.support import herd
from anakim.simulation.qualification import write_json


def historical_ids(root, prior, held):
    """Authenticate the historical support order before comparing the eight retained cells."""
    _, tasks, schema = all_asap7(root, paired=True)
    prefixes, queries = {}, {}
    for task in herd(tasks, max(BUDGETS)):
        cell = task.cell
        key = f"{cell.topology}/{cell.pdk}"
        prefixes[key] = fingerprint(cell.ids[cell.indices("train")])
        if cell.topology in held.values():
            queries[key] = dict(partitions=schema["partitions"][key],
                                support={str(k): fingerprint(cell.ids[:k]) for k in BUDGETS})
    if fingerprint(sorted(prefixes.items())) != read(prior / "blend.json")["support"]:
        raise ValueError("changed historical support IDs")
    return queries


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--critical", action="store_true", help="count only the five selected metrics on targets")
    parser.add_argument("--axis", choices=AXES, default="joint")
    args = parser.parse_args()
    prior = REPO / "docs/performance/systems"
    root = Path(os.getenv("ANAKIM_WORKDIR") or REPO) / "data/releases"
    datasets, graphs, held, sources, targets = inventory(root, axis=args.axis)
    ranking = rank_variants(pd.read_csv(prior / "blend-metrics.csv.gz"))
    if ranking[ranking["rank"].eq(1)].set_index("category").topology.to_dict() != held:
        raise ValueError("fixed targets disagree with prior validation")
    previous = pd.read_csv(prior / "sources.csv")
    roster, counts, outputs = coverage(datasets, graphs, sources, targets, previous, critical=args.critical)
    args.out.mkdir(parents=True, exist_ok=True)
    roster.to_csv(args.out / "sources.csv.gz", index=False, compression={"method": "gzip", "mtime": 0})
    for name, table in (("difficulty", ranking), ("coverage", counts), ("outputs", outputs)):
        table.to_csv(args.out / f"{name}.csv", index=False, float_format="%.12g")
    write_json(args.out / "queries.json", historical_ids(root, prior, held))
    print(held)
    print(counts.groupby("split").sum(numeric_only=True).to_string())
    print("New topologies", roster[roster.new_topology].topology.nunique())
    print("New categories", sorted(set(roster[roster.new_category].category)))
    print("Final targets with source measurements", outputs.train_measured.gt(0).sum())


if __name__ == "__main__":
    main()
