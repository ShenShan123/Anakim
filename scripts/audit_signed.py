"""Validation-only stress test of signed corrections to the shunt_trim cold output clamp.

Run from the repository root. Fit on the 100 frozen supports only. Validation
labels are loaded after every support-only forecast has been computed.
"""

import argparse
import gzip
from io import StringIO
import json
import os
from pathlib import Path
import sys

import numpy as np
import pandas as pd
from scipy.optimize import linprog
from scipy.spatial.distance import cdist
from sklearn.ensemble import ExtraTreesRegressor

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.endpoints import coordinates
from anakim.dataset.files import read
from anakim.dataset.focus import CRITICAL
from anakim.dataset.joint import fingerprint, MANIFESTS
from anakim.dataset.phases import Dataset
from anakim.evaluation.paired import errors
from anakim.evaluation.physical import physical_predict
from anakim.evaluation.shunt import _sizing, weighted_median
from anakim.evaluation.support import select
from anakim.pdk.catalog import digest

TOP, KIT = "shunt_trim", "asap7"
KEY = f"{TOP}/{KIT}"
PANEL = (-40, 25, 125)
K = 100


def table(ds, partition, fields, ids=None):
    """Discard all rows outside this panel before parsing the requested columns."""
    if partition not in ("train", "validation") or (ids is None and "ref_v" in fields):
        raise ValueError("unexpected partition or unbounded label request")
    accepted = set(ids) if ids is not None else None
    selected = StringIO()
    with gzip.open(ds.file("bandgap"), "rt") as stream:
        header = next(stream)
        if not header.startswith("topology,pdk,design_id,condition_id,split,"):
            raise ValueError("unexpected file schema")
        selected.write(header)
        for line in stream:
            if line.startswith(f"{TOP},{KIT},"):
                _, _, design, _, split, _ = line.split(",", 5)
                if split == partition and (accepted is None or design in accepted):
                    selected.write(line)
    selected.seek(0)
    return pd.read_csv(selected, usecols=["design_id", "temperature_c", *fields], float_precision="round_trip")


def align(rows, ids, fields):
    by_id = rows.set_index(["temperature_c", "design_id"], verify_integrity=True)
    return np.stack([by_id.loc[t].loc[ids, list(fields)].to_numpy() for t in PANEL])


def inputs(ds):
    schema = read(REPO / "docs/performance/challenge/queries.json")[KEY]
    model = ds.load("models")[KIT]
    fields = ["condition_id", *ds.variables("bandgap")]
    records = ds.load("conditions")
    parts = []
    for split in ("train", "validation"):
        rows = table(ds, split, fields)
        ids = np.sort(rows.design_id.unique())
        if fingerprint(ids) != schema["partitions"][split]:
            raise ValueError("changed partition")
        arrays = []
        for temp in PANEL:
            at = rows[rows.temperature_c.eq(temp)].set_index("design_id", verify_integrity=True).loc[ids]
            point = records[at.condition_id.unique().item()]
            if point["temperature_c"] != temp or point["pdk"] != KIT:
                raise ValueError("misaligned PVT")
            arrays.append(coordinates(at, model, point, "bandgap", multi=True))
        x = np.stack(arrays)
        if split == "train":
            order = select(x[1, :, :30], K, "herding")
            ids, x = ids[order], x[:, order]
            if fingerprint(ids) != schema["support"][str(K)]:
                raise ValueError("changed herding prefix")
        parts.append((ids, x))
    (support_ids, support), (query_ids, query) = parts
    if set(support_ids) & set(query_ids):
        raise ValueError("support/query overlap")
    names = CRITICAL["bandgap"]
    y = align(table(ds, "train", names, support_ids), support_ids, names)
    return support, y, query, support_ids, query_ids


def mape_constant(y):
    y = y[np.isfinite(y) & (y != 0)]
    return float(weighted_median(y, (1 / np.abs(y))[None])[0])


def lad(x, y, query):
    """Minimize mean absolute percentage error in a signed affine model via a linear program."""
    center, scale = x.mean(0), np.maximum(x.std(0), 1e-6)
    x = np.column_stack([np.ones(len(x)), (x - center) / scale])
    query = np.column_stack([np.ones(len(query)), (query - center) / scale])
    norm = np.median(abs(y))
    matrix = x * (norm / y)[:, None]
    n, p = x.shape
    lhs = np.block([[matrix, -np.eye(n)], [-matrix, -np.eye(n)]])
    result = linprog(np.r_[np.zeros(p), np.ones(n)], A_ub=lhs,
                     b_ub=np.r_[np.ones(n), -np.ones(n)],
                     bounds=[(None, None)] * p + [(0., None)] * n, method="highs")
    if not result.success:
        raise ValueError(result.message)
    return norm * (query @ result.x[:p])


def forecasts(x, y, query):
    # Use only the physical model to locate the zero clamp. Probes, query
    # validity and measured query voltages are absent from this calculation.
    pred = physical_predict("bandgap", x, y, np.concatenate([x, query], axis=1))[:, :, 0]
    active = (pred[0, :K] == 0) & np.isfinite(y[0, :, 0]) & (y[0, :, 0] != 0)
    base = pred[:, K:].copy()
    cold = base[0] == 0
    seen, future = _sizing(x[0, active].astype(float)), _sizing(query[0, cold].astype(float))
    target = y[0, active, 0]
    options = {"physical_clamp": np.zeros(cold.sum()),
               "signed_median": np.full(cold.sum(), np.median(target)),
               "mape_median": np.full(cold.sum(), mape_constant(target))}
    # Treat the PTAT weight as a multiplier on the residual. The other
    # three variables determine the circuit before its ideal output summer.
    source, new = seen[:, [1, 3, 4]], future[:, [1, 3, 4]]
    response = target / seen[:, 2]
    multiplier = future[:, 2]
    options["ptat_mape_median"] = multiplier * mape_constant(response)
    options["log_sizing_lad"] = lad(np.log(seen[:, 1:]), target, np.log(future[:, 1:]))
    options["ptat_log_sizing_lad"] = multiplier * lad(np.log(source), response, np.log(new))
    norm = np.median(abs(response))
    trees = ExtraTreesRegressor(n_estimators=64, criterion="absolute_error", min_samples_leaf=3, random_state=17)
    trees.fit(np.log(source), response / norm, sample_weight=norm / abs(response))
    options["ptat_weighted_trees"] = multiplier * norm * trees.predict(np.log(new))
    distance = cdist(np.log(new), np.log(source), "sqeuclidean")
    options["ptat_exact_match"] = multiplier * weighted_median(response, (distance == 0) / abs(response))
    # The fitted mirror uses Rbias times width. Test exact matches on this
    # product and the branch size, even when the individual values differ.
    product = source[:, 0] * source[:, 1]
    product_query = new[:, 0] * new[:, 1]
    same = (product_query[:, None] == product) & (new[:, 2:3] == source[:, 2])
    options["ptat_product_match"] = multiplier * weighted_median(response, same / abs(response))
    for width in (.1, .3, .7, 1.5):
        weights = np.exp(-.5 * distance / width**2) / abs(response)
        options[f"ptat_local_{width}"] = multiplier * weighted_median(response, weights)
    options["ptat_match_or_local"] = np.where((distance == 0).any(1),
                                             options["ptat_exact_match"], options["ptat_local_0.7"])
    info = dict(support_clamp=int((pred[0, :K] == 0).sum()), support_nonzero_clamp=len(target),
                support_nonzero=int(np.count_nonzero(y[:, :, 0])),
                support_constant_v=mape_constant(target), validation_clamp=int(cold.sum()),
                exact_matches=int((distance == 0).any(1).sum()))
    return base, cold, options, info


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, required=True)
    args = parser.parse_args()
    releases = Path(os.getenv("ANAKIM_WORKDIR") or REPO) / "data/releases"
    if digest(releases / "phase1/manifest.json") != MANIFESTS["phase1"]:
        raise ValueError("unexpected dataset")
    ds = Dataset("phase1", releases)
    x, y, q, support_ids, query_ids = inputs(ds)
    base, cold, options, info = forecasts(x, y, q)
    # Only here load validation outcomes. This oracle is diagnostic only
    # and its signed constant is never applied to a support-only method.
    truth = align(table(ds, "validation", ["ref_v"], query_ids), query_ids, ["ref_v"])[:, :, 0]
    subset = truth[0, cold]
    active = subset[np.isfinite(subset) & (subset != 0)]
    count = int(np.count_nonzero(np.isfinite(truth) & (truth != 0)))
    oracle = mape_constant(active)
    options["validation_oracle_constant"] = np.full(len(subset), oracle)
    # The convex objective is linear between successive distinct readings.
    # Checking every breakpoint independently verifies the weighted median.
    costs = (abs(active[:, None] - active) / abs(active)).sum(axis=1) * 100 / count
    info.update(phase1=MANIFESTS["phase1"], support=fingerprint(support_ids), validation=fingerprint(query_ids),
                validation_designs=len(query_ids), validation_nonzero=count, validation_nonzero_clamp=len(active),
                validation_min_abs_v=float(abs(active).min()), validation_max_abs_v=float(abs(active).max()),
                oracle_constant_v=oracle, oracle_floor_pct=float(costs.min()))
    rows = []
    for method, correction in options.items():
        values = base.copy()
        values[0, cold] = correction
        if not np.isfinite(values).all():
            raise ValueError("invalid prediction")
        observed = np.isfinite(subset) & (subset != 0)
        contribution = 100 * np.sum(abs(correction[observed] - active) / abs(active)) / count
        score = errors(truth[..., None], values[..., None])
        if "oracle" in method and not np.isclose(contribution, costs.min(), atol=1e-12, rtol=0):
            raise ValueError("oracle is not optimal among constant values")
        rows.append(dict(method=method, uses_validation_labels="oracle" in method,
                         nonzero_predictions=int(np.count_nonzero(correction)), clamp_mape_points=contribution,
                         mape_pct=score["mape"][0], mae_v=score["mae"][0], r2=score["r2"][0]))
    report = pd.DataFrame(rows)
    print(report.to_string(index=False))
    print(json.dumps(info, indent=2))
    args.out.mkdir(parents=True, exist_ok=True)
    report.to_csv(args.out / "signed-validation.csv", index=False, float_format="%.14g")
    (args.out / "signed-audit.json").write_text(json.dumps(info, indent=2) + "\n")


if __name__ == "__main__":
    main()
