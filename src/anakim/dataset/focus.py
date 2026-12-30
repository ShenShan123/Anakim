"""Fixed challenge queries with joint, single-axis and deployment source populations."""

from dataclasses import replace
from typing import Literal, get_args

import numpy as np
import pandas as pd

from anakim.dataset.asap7 import DEVICE_TYPES, make_cell
from anakim.dataset.endpoints import TEST_PDKS
from anakim.dataset.joint import MANIFESTS, PROCESS, SPLITS, Task, partition, unit
from anakim.dataset.performance import FINAL_TARGETS, ONCE, SLOTS, performance
from anakim.dataset.phases import PHASES, TRANSFER_HOLDOUTS, Dataset, transfer_sources
from anakim.dataset.transfer import device_table
from anakim.pdk.catalog import digest

# Fixed before fitting. The order of each model's 24 slots stays unchanged.
CRITICAL = {
    "ota": ("gm_s", "gain_db", "gbw_hz", "phase_margin_deg", "supply_power_w"),
    "opamp": ("step_gain", "gain_db", "gbw_hz", "phase_margin_deg", "supply_power_w"),
    "bandgap": ("ref_v", "tempco_ppm_c", "line_regulation", "psrr_1khz_db", "supply_power_w"),
    "ldo": ("load_regulation_v", "line_regulation", "dropout_v", "psrr_1khz_db", "supply_power_w"),
}


def critical_tasks(tasks):
    """Hide all other target outcomes, including on support, without shifting slots."""
    for task in tasks:
        c = task.cell
        if c.topology != TRANSFER_HOLDOUTS[c.kind] or c.pdk not in TEST_PDKS:
            raise ValueError("unexpected challenge cell")
        slots = [c.metrics.index(m) for m in CRITICAL[c.kind]]
        y = np.full_like(c.y, np.nan)
        y[..., slots] = c.y[..., slots]
        yield replace(task, cell=replace(c, y=y))


def critical_rows(rows):
    """Choose named metrics within each category, including repeated metric names."""
    selected = {(kind, m) for kind, names in CRITICAL.items() for m in names}
    return rows[pd.MultiIndex.from_frame(rows[["category", "metric"]]).isin(selected)].copy()


IndependentAxis = Literal["technology", "topology"]
Axis = Literal["joint", IndependentAxis, "deployment"]
INDEPENDENT = get_args(IndependentAxis)
AXES = get_args(Axis)


def split_roster(cells, graphs, holdouts, *, axis: Axis = "joint"):
    """Use observed source cells, even if a topology has no target-kit measurements."""
    if (holdouts != TRANSFER_HOLDOUTS
            or any(t not in graphs or graphs[t]["class"] != k for k, t in holdouts.items())
            or set(cells.topology) != graphs.keys() or set(cells.pdk) != PROCESS.keys()
            or cells.duplicated(["topology", "pdk"]).any()
            or not cells.topology.map({t: g["class"] for t, g in graphs.items()}).equals(cells.category)):
        raise ValueError("invalid transfer roster")
    held = set(holdouts.values())
    test = cells.pdk.isin(TEST_PDKS)
    eligible = cells.topology.isin(transfer_sources(graphs, holdouts))
    sources = cells[~test & eligible]
    targets = cells[test & cells.topology.isin(held)]
    if (set(sources.topology) != graphs.keys() - held
            or set(zip(targets.topology, targets.pdk)) != {(t, p) for t in held for p in TEST_PDKS}
            or targets.groupby("topology")[["train", *SPLITS]].nunique().ne(1).any().any()):
        raise ValueError("missing source, overlapping cluster or incomplete joint transfer targets")
    if axis in ("technology", "deployment"):
        required = {(t, p) for t in held for p in PROCESS.keys() - set(TEST_PDKS)}
        if not required.issubset(zip(cells.topology, cells.pdk)):
            raise ValueError("missing same-topology source process")
    if axis == "technology":
        sources = cells[~test]
    elif axis == "topology":
        # All categories contribute on every kit. Only the evaluation panel is restricted.
        sources = cells[eligible]
        additions = sources[sources.pdk.isin(TEST_PDKS) & sources.category.isin(holdouts)]
        if set(zip(additions.category, additions.pdk)) != {(k, p) for k in holdouts for p in TEST_PDKS}:
            raise ValueError("topology transfer requires each category on both target processes")
    elif axis == "deployment":
        sources = cells[~(test & cells.topology.isin(held))]
        if set(sources.topology) != graphs.keys() or set(sources.pdk) != PROCESS.keys():
            raise ValueError("deployment requires both axes to be familiar")
    elif axis != "joint":
        raise ValueError("unknown transfer split")
    return sources, targets


def inventory(root, *, axis: Axis = "joint"):
    if {p: digest(root / p / "manifest.json") for p in PHASES} != MANIFESTS:
        raise ValueError("unexpected release")
    datasets = [Dataset(p, root) for p in PHASES]
    graphs = {t: g for ds in datasets for t, g in ds.load("graphs").items()}
    cells = pd.concat([pd.read_csv(ds.folder / "cells.csv").assign(phase=ds.phase)
                       for ds in datasets], ignore_index=True)
    holdouts = {k: t for ds in datasets for k, t in ds.transfer_holdouts.items()}
    sources, targets = split_roster(cells, graphs, holdouts, axis=axis)
    return datasets, graphs, holdouts, sources, targets


def focused_transfer(root, method=None, *, targets_only=False, axis: Axis = "joint"):
    """Load the fixed tasks. Local controls and inference need only target graphs."""
    datasets, graphs, holdouts, train, targets = inventory(root, axis=axis)
    targets_only = targets_only or not method
    chosen = targets if targets_only else pd.concat([train, targets])
    expected = {(r.topology, r.pdk): (r.train, r.validation, r.test) for r in chosen.itertuples()}
    sources, tasks, partitions = [], [], {}
    for ds in datasets:
        models, points, curves = ds.load("models"), ds.load("conditions"), device_table(ds)
        for kind in ds.categories:
            if targets_only and kind not in holdouts:
                continue
            rows = performance(ds, kind, features=True)
            for (top, pdk), group in rows.groupby(["topology", "pdk"]):
                if (top, pdk) not in expected:
                    continue
                c = make_cell(group, kind, graphs[top], models[pdk], points, curves, method)
                expected_counts = expected.pop((top, pdk))
                if tuple(len(c.indices(s)) for s in ("train", *SPLITS)) != expected_counts:
                    raise ValueError(f"changed split sizes for {top}/{pdk}")
                source_only = expected_counts[1:] == (0, 0) and top not in holdouts.values()
                partitions[f"{top}/{pdk}"] = partition(c, training_only=source_only)
                if pdk in TEST_PDKS and top == holdouts.get(kind):
                    tasks.append(Task("focus", "all", c))
                else:
                    sources.append(c)
    if expected:
        raise ValueError("missing topology/process cell")
    schema = dict(manifests=MANIFESTS, holdouts=holdouts, test_pdks=list(TEST_PDKS),
                  categories=list(FINAL_TARGETS), slots=SLOTS, nominal_only=list(ONCE),
                  device_types=list(DEVICE_TYPES), final_only=True,
                  phases={k: ds.phase for ds in datasets for k in ds.categories},
                  mask="finite, including zero and nonfunctional",
                  targets={k: [[m, unit(m)] for m in names] for k, names in FINAL_TARGETS.items()},
                  partitions=partitions)
    if axis != "joint":
        schema["axis"] = axis
    return sources, tasks, schema
