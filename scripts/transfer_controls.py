"""Score matched local regressors on the four holdouts or historical validation roster."""

import argparse
from collections import Counter
from dataclasses import replace
import os
from pathlib import Path
import sys
import time

import numpy as np
import pandas as pd

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.asap7 import all_asap7
from anakim.dataset.focus import CRITICAL, focused_transfer
from anakim.dataset.joint import SPLITS, fingerprint, unit
from anakim.dataset.transfer import BUDGETS
from anakim.evaluation.paired import errors
from anakim.evaluation.performance import fixed_topology, support_mean
from anakim.evaluation.support import ordered_cell
from anakim.evaluation.transfer import TABPFN_SHA256, tabpfn
from anakim.pdk.catalog import digest
from anakim.simulation.qualification import write_json


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--device", default="cpu")
    parser.add_argument("--focus", action="store_true", help="all supported budgets on the four fixed holdouts")
    parser.add_argument("--critical", action="store_true", help="fit only the five critical metrics per holdout")
    parser.add_argument("--tabpfn-checkpoint", type=Path, required=True)
    args = parser.parse_args()
    args.out.mkdir(parents=True)
    root = Path(os.getenv("ANAKIM_WORKDIR") or REPO)
    if args.critical:
        args.focus = True
    if args.focus:
        _, tasks, schema = focused_transfer(root / "data/releases")
        splits, budgets, methods = SPLITS, BUDGETS[1:], ("mean", "gp", "trees", "tabpfn")
        topologies = 4
    else:
        _, tasks, schema = all_asap7(root / "data/releases", paired=True)
        splits, budgets, methods = ("validation",), (20, 100), ("mean", "gp", "tabpfn")
        topologies = 84
    triples = sum(len(CRITICAL[t.cell.kind] if args.critical else t.cell.metrics)
                  for t in tasks if len(t.cell.indices("train")) >= max(budgets))
    estimator = tabpfn(args.tabpfn_checkpoint, args.device)
    timings, records = Counter(), []
    start = time.monotonic()
    for task in tasks:
        if len(task.cell.indices("train")) < 100:
            continue
        c = ordered_cell(task.cell, "herding", 100, include_test=args.focus)
        if args.critical:
            names = CRITICAL[c.kind]
            c = replace(c, y=c.y[..., [c.metrics.index(m) for m in names]], target_names=names)
        for split in splits:
            ids = c.indices(split)
            truth = c.y[:, ids]
            queries = fingerprint(c.ids[ids])
            for k in budgets:
                prefix = fingerprint(c.ids[:k])
                for method in methods:
                    if method == "mean":
                        pred = support_mean(c, k, None, split)
                    else:
                        pred = fixed_topology(c, k, None, method, estimator, split,
                                              timings if method == "tabpfn" else None)
                    stats = errors(truth, pred)
                    for i, name in enumerate(c.metrics):
                        records.append(dict(category=c.kind, topology=c.topology, pdk=c.pdk, metric=name,
                                            unit=unit(name), method=method, support=k, split=split,
                                            prefix=prefix, queries=queries,
                                            measured=np.isfinite(truth[..., i]).sum(),
                                            **{column: values[i] for column, values in stats.items()}))
        print(c.topology, c.pdk, round(time.monotonic() - start, 1), flush=True)
    table = pd.DataFrame(records)
    if table.topology.nunique() != topologies or len(table) != triples * len(budgets) * len(methods) * len(splits):
        raise ValueError("incomplete local controls")
    path = args.out / "controls.csv.gz"
    table.to_csv(path, index=False, compression={"method": "gzip", "mtime": 0})
    write_json(args.out / "controls.json", dict(manifests=schema["manifests"], tabpfn=TABPFN_SHA256,
               scores=digest(path), timings=timings, device=args.device, seconds=time.monotonic() - start,
               critical=CRITICAL if args.critical else None))


if __name__ == "__main__":
    main()
