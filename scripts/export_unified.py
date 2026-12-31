"""Materialize split-free category tables and separate transfer ID files for local use."""

import argparse
from concurrent.futures import ProcessPoolExecutor
import gzip
import json
from pathlib import Path
import sys
from tempfile import TemporaryDirectory

import pandas as pd

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset import Dataset
from anakim.dataset.unified import split_ids
from anakim.pdk.catalog import digest

AXES = ("technology", "topology")


def parquet(path, table):
    """Verify a lossless round trip, including nulls and the original column order."""
    table.to_parquet(path, compression="zstd", index=False)
    pd.testing.assert_frame_equal(pd.read_parquet(path), table.reset_index(drop=True), check_exact=True)


def export_category(ds, out, kind, panel, graphs):
    rows = ds.table(kind)
    if "split" in rows or rows.duplicated(["design_id", "temperature_c"]).any():
        raise ValueError(f"partition column or duplicate observation in {kind}")
    designs = rows[["design_id", "topology", "pdk"]].drop_duplicates()
    if not designs.design_id.is_unique or len(designs) != ds.manifest["categories"][kind]:
        raise ValueError(f"inconsistent design IDs for {kind}")
    parquet(out / "observations" / f"{kind}.parquet", rows)
    selected = panel[panel.category.eq(kind)].drop(columns="category")
    return {axis: split_ids(designs, axis, selected, graphs, ds.manifest["test_pdks"])[
        ["design_id", "split_id", "support_rank"]].assign(category=kind) for axis in AXES}


def export(ds, out, jobs):
    (out / "observations").mkdir()
    (out / "splits").mkdir()
    graphs = ds.load("graphs")
    clusters = {t: {"cluster": g["cluster"]} for t, g in graphs.items()}
    panel = pd.read_csv(ds.folder / "test_ids.csv.gz", dtype={"support_rank": "Int64"})
    with ProcessPoolExecutor(jobs) as pool:
        futures = [pool.submit(export_category, ds, out, k, panel, clusters) for k in ds.categories]
        groups = [f.result() for f in futures]
    for axis in AXES:
        index = pd.concat([g[axis] for g in groups], ignore_index=True)
        if len(index) != ds.designs or not index.design_id.is_unique:
            raise ValueError(f"incomplete {axis} IDs")
        parquet(out / "splits" / f"{axis}.parquet", index)
    parquet(out / "cells.parquet", ds.cells)
    parquet(out / "topologies.parquet", ds.topologies)
    parquet(out / "device_curves.parquet", ds.device_curves())
    for name, values in (("graphs", graphs), ("models", ds.load("models")), ("conditions", ds.load("conditions"))):
        path = out / f"{name}.json.gz"
        with gzip.GzipFile(path, "wb", mtime=0) as stream:
            stream.write(json.dumps(values, allow_nan=False, separators=(",", ":")).encode())
        with gzip.open(path, "rt") as stream:
            if json.load(stream) != values:
                raise ValueError(f"inconsistent {name} export")
    manifest = dict(ds.manifest, catalog=digest(ds.folder / "manifest.json"),
                    sha256={str(p.relative_to(out)): digest(p) for p in sorted(out.rglob("*")) if p.is_file()})
    (out / "manifest.json").write_text(json.dumps(manifest, indent=2) + "\n")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, default=REPO / "data/unified")
    parser.add_argument("--jobs", type=int, default=4)
    args = parser.parse_args()
    if args.jobs < 1 or args.out.exists():
        parser.error("choose a fresh destination and positive worker count")
    args.out.parent.mkdir(parents=True, exist_ok=True)
    catalog = Dataset(root=REPO / "data/releases")
    with TemporaryDirectory(dir=args.out.parent) as tmp:
        staged = Path(tmp) / "unified"
        staged.mkdir()
        export(catalog, staged, args.jobs)
        staged.rename(args.out)
    print(args.out, catalog.designs, "designs", catalog.observation_count, "observations")
