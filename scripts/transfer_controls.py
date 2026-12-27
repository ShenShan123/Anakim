"""Score matched local regressors on the 100-eligible validation roster with herded support."""

import argparse
from collections import Counter
import os
from pathlib import Path
import sys
import time

import numpy as np
import pandas as pd

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.asap7 import all_asap7
from anakim.dataset.joint import fingerprint, unit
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
    parser.add_argument("--tabpfn-checkpoint", type=Path, required=True)
    args = parser.parse_args()
    args.out.mkdir(parents=True)
    root = Path(os.getenv("ANAKIM_WORKDIR") or REPO)
    _, tasks, schema = all_asap7(root / "data/releases", paired=True)
    estimator = tabpfn(args.tabpfn_checkpoint, args.device)
    timings, records = Counter(), []
    start = time.monotonic()
    for task in tasks:
        if len(task.cell.indices("train")) < 100:
            continue
        c = ordered_cell(task.cell, "herding", 100)
        truth = c.y[:, 100:]
        for k in (20, 100):
            for method in ("mean", "gp", "tabpfn"):
                if method == "mean":
                    pred = support_mean(c, k, None, "validation")
                else:
                    pred = fixed_topology(c, k, None, method, estimator, "validation",
                                          timings if method == "tabpfn" else None)
                stats = errors(truth, pred)
                for i, name in enumerate(c.metrics):
                    records.append(dict(category=c.kind, topology=c.topology, pdk=c.pdk, metric=name,
                                        unit=unit(name), method=method, support=k, split="validation",
                                        prefix=fingerprint(c.ids[:k]), queries=fingerprint(c.ids[100:]),
                                        measured=np.isfinite(truth[..., i]).sum(),
                                        **{column: values[i] for column, values in stats.items()}))
        print(c.topology, c.pdk, round(time.monotonic() - start, 1), flush=True)
    table = pd.DataFrame(records)
    if table.topology.nunique() != 84 or len(table) != 2244 * 2 * 3:
        raise ValueError("incomplete local controls")
    path = args.out / "controls.csv.gz"
    table.to_csv(path, index=False, compression={"method": "gzip", "mtime": 0})
    write_json(args.out / "controls.json", dict(manifests=schema["manifests"], tabpfn=TABPFN_SHA256,
               scores=digest(path), timings=timings, device=args.device, seconds=time.monotonic() - start))


if __name__ == "__main__":
    main()
