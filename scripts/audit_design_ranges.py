"""Check the released sizing grids and count unusual inputs in each pretraining split."""

import argparse
import os
from pathlib import Path
import sys

import numpy as np
import pandas as pd

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.endpoints import COORDINATES, WIDTHS, coordinates
from anakim.dataset.files import read
from anakim.dataset.focus import AXES, inventory, split_roster
from anakim.dataset.performance import FINAL_TARGETS, ONCE
from anakim.dataset.ranges import far_designs
from anakim.dataset.trainability import check_curves
from anakim.design.systems import configuration
from anakim.simulation.quality import WIDTHS as FINE
from anakim.simulation.reliability import WIDTHS as INFILL

SPACES = REPO / "configs/spaces"
KEY = ["category", "topology", "pdk"]


def check_grid(designs, kind, pdk, sizes, transient, collection, systems):
    """Return flags for off-grid designs, decade-wide sizing and expanded bandgap weights."""
    space = read(SPACES / "ota_5t" / f"{pdk}.json")
    if sorted(sizes) != space["pilot_sizes"] and not (pdk == "icsprout55" and tuple(sorted(sizes)) in (INFILL, FINE)):
        raise ValueError(f"characterization and sampling grids disagree for {pdk}")
    classes = {**transient["classes"], **systems["classes"]}
    grid = dict(classes.get(kind, {}).get("grid", {}))
    if "rk" in designs and "rk" not in grid:
        grid["rk"] = read(SPACES / "scale.json")["rk_kohm"]
    expanded = np.zeros(len(designs), dtype=bool)
    if kind == "bandgap":
        expanded = designs.kptat.isin(collection["additional_kptat"]).to_numpy()
        grid["kptat"] = grid["kptat"] + collection["additional_kptat"]
    valid = np.ones(len(designs), dtype=bool)
    effective = []
    for name in designs:
        values = designs[name]
        if name in WIDTHS:
            valid &= values.isin(sizes).to_numpy()
            # Use the same row multiplicities as coordinates(), excluding fixed schematic constants.
            effective.append((values * designs.get("m" + name, 1)).to_numpy(dtype=float))
        elif name in ("minp", "mmir", "mtail"):
            allowed = values.isin(collection["ota_max_size_multipliers"]) & designs[name[1:]].eq(max(sizes))
            valid &= (values.eq(1) | allowed).to_numpy()
        elif name == "vb":
            if pdk == "icsprout55":
                bounds = space["broad_bias_range"] if kind == "ota" else read(SPACES / "icsprout55.json")["bias_vdd"]
            else:
                bounds = space["bias_range"] if kind == "ota" else transient["bias_vdd"][pdk]
            valid &= values.between(*bounds).to_numpy()
        else:
            valid &= values.isin(grid[name]).to_numpy()
    wide = np.max(effective, axis=0) >= 10 * np.min(effective, axis=0)
    return ~valid, wide, expanded


def count_designs(rows, kind, variables, model, sizes, configs):
    """Process one category and PDK. Form input masks before inspecting measurements."""
    rows = rows.sort_values(["design_id", "temperature_c"])
    nominal = rows.iloc[1::3].reset_index(drop=True)
    fields = ["design_id", "topology", "pdk", *variables]
    if (not nominal.design_id.is_unique or not rows[fields].drop_duplicates(ignore_index=True).equals(nominal[fields])
            or not np.array_equal(rows.temperature_c, np.tile([-40, 25, 125], len(nominal)))):
        raise ValueError(f"missing or changed PVT siblings for {kind}")
    pdk = nominal.pdk.iloc[0]
    off_grid, wide, expanded = check_grid(nominal[list(variables)], kind, pdk, sizes, *configs)
    x = coordinates(nominal, model, nominal.iloc[0], kind, multi=True)
    far = np.zeros(len(nominal), dtype=bool)
    for index in nominal.groupby("topology").indices.values():
        far[index] = far_designs(x[index, :COORDINATES])

    metrics = FINAL_TARGETS[kind]
    eligible = sum(1 if name in ONCE else 3 for name in metrics)
    measured = rows[list(metrics)].notna().sum(axis=1).to_numpy().reshape(-1, 3)
    failed = rows.functionality.eq("nonfunctional").to_numpy().reshape(-1, 3)
    values, failures = measured.sum(1), failed.sum(1)
    counts = nominal[["topology", "pdk"]].assign(
        category=kind, designs=1, pvts=3, off_grid=off_grid, width_ratio_ge10=wide,
        measured=values, missing=eligible - values, nonfunctional=failures,
        from_nonfunctional=(measured * failed).sum(1), far_designs=far, far_nonfunctional=failures * far,
        far_measured=values * far, far_missing=(eligible - values) * far,
        expanded_kptat=expanded, expanded_nonfunctional=failures * expanded)
    return counts.groupby(KEY).sum().reset_index()


def audit(root):
    datasets, graphs, held, sources, targets = inventory(root, axis="deployment")
    roster = pd.concat([sources, targets], ignore_index=True)
    configs = (read(SPACES / "transient.json"), read(SPACES / "collection.json"), configuration(REPO, True, True))
    cells = []
    for ds in datasets:
        curves = pd.read_csv(ds.folder / "device_curves.csv")
        models = ds.load("models")
        check_curves(curves, models, ds.load("conditions"))
        sizes = curves.groupby("pdk")["size"].unique()
        for kind in ds.categories:
            data = ds.table(kind)
            pairs = sources.loc[sources.category.eq(kind), ["topology", "pdk"]]
            train = data[data.split.eq("train")].merge(pairs, on=["topology", "pdk"], validate="many_to_one")
            for pdk, rows in train.groupby("pdk"):
                cells.append(count_designs(rows, kind, ds.variables(kind), models[pdk], sizes[pdk], configs))
    counts = pd.concat(cells, ignore_index=True)
    if not counts.set_index(KEY).designs.sort_index().equals(sources.set_index(KEY).train.sort_index()):
        raise ValueError("unexpected pretraining design counts")
    results = []
    for axis in AXES:
        selected, _ = split_roster(roster, graphs, held, axis=axis)
        merged = selected[KEY].merge(counts, on=KEY, validate="one_to_one")
        if len(merged) != len(selected):
            raise ValueError(f"incomplete {axis} coverage")
        results.append(merged.groupby(["category", "pdk"]).sum(numeric_only=True).reset_index().assign(axis=axis))
    return pd.concat(results, ignore_index=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, required=True, help="Destination CSV file")
    args = parser.parse_args()
    summary = audit(Path(os.getenv("ANAKIM_WORKDIR") or REPO) / "data/releases")
    args.out.parent.mkdir(exist_ok=True, parents=True)
    summary.to_csv(args.out, index=False)
    print(summary.groupby("axis").sum(numeric_only=True).to_string())
