"""ASAP7 and paired FreePDK3 evaluation with independent topology exclusions."""

from pathlib import Path

import numpy as np
import pandas as pd

from anakim.dataset.encoding import convert
from anakim.dataset.endpoints import ALL_PORTS, TEST_PDKS, PerformanceCell, coordinates
from anakim.dataset.files import original_cells
from anakim.dataset.joint import MANIFESTS, PILOT_PROCESSES, SPLITS, Task, partition, unit
from anakim.dataset.performance import FINAL_TARGETS, ONCE, SLOTS, TARGETS, performance
from anakim.dataset.phases import PHASES, Dataset
from anakim.dataset.transfer import TYPES, connectivity, device_inputs, device_table
from anakim.pdk.catalog import digest
from anakim.performance import radio
from anakim.performance.benchmarks import RESPONSE

FOLDS = 3
ADDED_CATEGORIES = frozenset((*RESPONSE, *radio.METRICS))
DEVICE_TYPES = (*TYPES, "D", "K")
SHORT_SUPPORT, SHORT_QUERIES = 5, 3


def assign(graphs, targets, eligible):
    """Stratify by category, rotating whole clusters. Assign without reading outcomes."""
    clusters = {}
    # Append the additional families so none of the 202 historical assignments moves.
    def order(t):
        kind = graphs[t]["class"]
        return kind in ADDED_CATEGORIES, t not in eligible, kind, graphs[t]["cluster"], t

    for t in sorted(targets, key=order):
        clusters.setdefault(graphs[t]["cluster"], len(clusters) % FOLDS)
    return {t: clusters[graphs[t]["cluster"]] for t in sorted(targets)}


def selection(sources, tasks, schema, fold):
    assignments = schema["folds"]
    selected = sorted({c.topology for c in sources if assignments[c.topology] != fold})
    held = [t for t in tasks if assignments[t.cell.topology] == fold]
    clusters = schema["clusters"]
    if (not selected or not held or any(c.pdk in TEST_PDKS for c in sources)
            or {clusters[t] for t in selected} & {clusters[t.cell.topology] for t in held}
            or any(t.cell.pdk != "asap7" for t in held)):
        raise ValueError("invalid joint ASAP7 holdout")
    return selected, held


def make_cell(rows, kind, graph, model, points, curves, method, *, registry=FINAL_TARGETS):
    rows = rows.sort_values(["temperature_c", "design_id"])
    top, pdk = rows.topology.iloc[0], rows.pdk.iloc[0]
    n = len(rows) // 3
    ids, splits = rows.design_id.to_numpy()[:n].copy(), rows.split.to_numpy()[:n].copy()
    if (not np.array_equal(rows.design_id, np.tile(ids, 3)) or len(set(ids)) != n
            or not np.array_equal(rows.split, np.tile(splits, 3))
            or not np.array_equal(rows.temperature_c, np.repeat([-40, 25, 125], n))):
        raise ValueError(f"unaligned PVT siblings in {top}/{pdk}")
    inputs, devices, conditions = [], [], []
    for temp, part in rows.groupby("temperature_c"):
        pts = [points[cid] for cid in part.condition_id.unique()]
        pt = pts[0]
        if (any(p["device_condition_id"] != pt["device_condition_id"] or p["pdk"] != pdk
                or p["revision"] != model["revision"] or p["temperature_c"] != temp for p in pts)
                or not part.vdd_v.eq(pt["vdd_v"]).all() or not part.corner.eq(pt["corner"]).all()):
            raise ValueError(f"inconsistent condition in {top}/{pdk}")
        conditions.append({k: pt[k] for k in ("corner", "temperature_c", "vdd_v", "device_condition_id")})
        inputs.append(coordinates(part, model, pt, kind, multi=True))
        if method:
            devices.append(device_inputs(part, graph, model, curves.loc[pt["device_condition_id"]]))
    names = registry[kind]
    y = np.full((3, n, SLOTS), np.nan)
    y[..., :len(names)] = rows[list(names)].to_numpy().reshape(3, n, -1)
    if (np.isinf(y).any() or len({p["vdd_v"] for p in conditions}) != 1
            or any(np.isfinite(y[[0, 2], :, j]).any() for j, name in enumerate(names) if name in ONCE)):
        raise ValueError("inconsistent targets")
    static = ()
    if method in ("graph", "scalar"):
        types, pins, ports = connectivity(graph, ALL_PORTS)
        # Keep both diodes and magnetic coupling in their own channels, including in short batches.
        static = (np.pad(types, ((0, 0), (0, len(DEVICE_TYPES) - types.shape[1]))), pins, ports)
    cell = PerformanceCell(kind, top, pdk, model["pool"], ids, splits, conditions, static, np.stack(inputs),
                           np.stack(devices) if method else None, y, pdk in TEST_PDKS, target_names=names)
    return convert(cell, graph, method) if method else cell


def all_asap7(root: Path, method=None, *, paired=False, short_sources=None, historical=False):
    """Inputs from two pinned releases. Local baselines require only the target cells."""
    if short_sources is None:
        short_sources = paired and bool(method) and not historical
    if short_sources and not (paired and method and not historical):
        raise ValueError("short source cells require the current paired training representation")
    registry = TARGETS if historical else FINAL_TARGETS
    if {p: digest(root / p / "manifest.json") for p in PHASES} != MANIFESTS:
        raise ValueError("unexpected release")
    datasets = [Dataset(p, root) for p in PHASES]
    graphs = {t: g for ds in datasets for t, g in ds.load("graphs").items()}
    # This older rotating study fixed both its roster and its support population.
    roster = pd.concat([original_cells(ds) for ds in datasets])
    targets = roster[roster.pdk.eq("asap7")]
    pdks = TEST_PDKS if paired else ("asap7",)
    if paired:
        sizes = roster.set_index(["pdk", "category", "topology"])[["train", *SPLITS]].sort_index()
        if not sizes.loc["asap7"].equals(sizes.loc["freepdk3"]):
            raise ValueError("different target rosters or partition sizes")
    additions = {k: t for ds in datasets for k, t in ds.manifest.get("paired_holdouts", {}).items()}
    if additions and (additions.keys() != ADDED_CATEGORIES or set(targets.category) != set(TARGETS)):
        raise ValueError("missing paired circuit categories")
    reserved = {t for ds in datasets for t in ds.manifest["holdouts"].values()} | set(additions.values())
    reserved.update(t for ds in datasets for t, info in ds.roster.items() if info["holdout"])
    excluded = {graphs[t]["cluster"] for t in reserved}
    # The original 132-design threshold is part of the frozen fold assignment.
    eligible = {t for t in targets.loc[targets.train.ge(132), "topology"] if graphs[t]["cluster"] not in excluded}
    folds = assign(graphs, targets.topology, eligible)
    short = set()
    if short_sources:
        short = {r.topology for r in targets.itertuples() if r.train >= SHORT_SUPPORT + SHORT_QUERIES
                 and r.topology not in eligible and graphs[r.topology]["cluster"] not in excluded}
    pool = eligible | short
    sources, tasks = [], []
    for ds in datasets:
        models, points, curves = ds.load("models"), ds.load("conditions"), device_table(ds)
        for kind in ds.categories:
            names = set(targets.loc[targets.category.eq(kind), "topology"])
            if not names:
                continue
            table = performance(ds, kind, features=True)
            keep = table.pdk.isin(pdks) & table.topology.isin(names)
            if method:
                keep |= table.topology.isin(pool) & table.pdk.isin(PILOT_PROCESSES.keys() - set(TEST_PDKS))
            if "extension" in ds.manifest and kind in ("ota", "ldo"):
                keep &= ~ds.table(kind, ["stage"]).stage.eq("extension")
            for (top, pdk), rows in table[keep].groupby(["topology", "pdk"]):
                cell = make_cell(rows, kind, graphs[top], models[pdk], points, curves, method, registry=registry)
                if pdk in pdks:
                    tasks.append(Task("paired" if paired else "asap7", "all", cell))
                else:
                    sources.append(cell)
    n = 202 + len(additions)
    expected = (8632, 16888) if additions else (8582, 16838)
    if (len(tasks) != n * len(pdks) or len(folds) != n or len(eligible) != 63
            or {(t.cell.topology, t.cell.pdk) for t in tasks} != {(t, p) for t in folds for p in pdks}
            or [sum(len(t.cell.indices(s)) for t in tasks) for s in SPLITS] != [q * len(pdks) for q in expected]
            or method and {(c.topology, c.pdk) for c in sources} !=
            {(t, p) for t in pool for p in PILOT_PROCESSES.keys() - set(TEST_PDKS)}):
        raise ValueError("incomplete target population")
    schema = dict(manifests=MANIFESTS, categories=list(TARGETS), slots=SLOTS, nominal_only=list(ONCE),
                  device_types=list(DEVICE_TYPES), paired_holdouts=additions,
                  mask="finite, including zero and nonfunctional", test_pdks=list(TEST_PDKS),
                  targets={k: [[name, unit(name)] for name in registry[k]] for k in sorted(set(targets.category))},
                  folds=folds, clusters={t: graphs[t]["cluster"] for t in folds}, eligible=sorted(eligible),
                  partitions={f"{c.topology}/{c.pdk}": partition(c) for c in [*sources, *(t.cell for t in tasks)]})
    if paired:
        schema["phases"] = {k: ds.phase for ds in datasets for k in ds.categories}
        schema["reserved_clusters"] = sorted(excluded)
    if short_sources:
        schema["short_sources"] = sorted(short)
    if not historical:
        schema["final_only"] = True
    return sources, tasks, schema


def paired_selection(sources, tasks, schema, fold):
    """Use all eligible sources for a fixed holdout, or rotate to cover every target."""
    if fold not in (-1, *range(FOLDS)):
        raise ValueError("invalid fold")
    clusters, assignments = schema["clusters"], schema["folds"]
    pool = set(schema["eligible"])
    # The fixed holdout includes all short cells as targets. Only rotate them
    # into training in folds where their entire cluster is outside evaluation.
    if fold >= 0:
        pool.update(schema.get("short_sources", ()))
    names = {t for t in pool if assignments[t] != fold}
    used = {clusters[t] for t in names}
    targets = {t for t, f in assignments.items() if
               (clusters[t] not in used if fold == -1 else f == fold)}
    train = [c for c in sources if c.topology in names]
    held = [task for task in tasks if task.cell.topology in targets]
    expected = {(t, p) for t in names for p in PILOT_PROCESSES.keys() - set(TEST_PDKS)}
    queries = {(t, p) for t in targets for p in TEST_PDKS}
    if (not names or not targets or used.intersection(schema["reserved_clusters"])
            or used.intersection(clusters[t] for t in targets)
            or any(c.pdk in TEST_PDKS for c in sources)
            or len(train) != len(expected) or {(c.topology, c.pdk) for c in train} != expected
            or len(held) != len(queries) or {(t.cell.topology, t.cell.pdk) for t in held} != queries):
        raise ValueError("invalid paired joint holdout")
    return train, held
