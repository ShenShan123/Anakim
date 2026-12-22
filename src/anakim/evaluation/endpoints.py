"""Report physical endpoint errors before combining cells on a dimensionless scale."""

from pathlib import Path

import numpy as np
import pandas as pd

from anakim.dataset.endpoints import ENDPOINTS, INPUTS, TEST_PDKS
from anakim.dataset.release import read
from anakim.dataset.transfer import BUDGETS
from anakim.evaluation.scaling import forecast
from anakim.evaluation.transfer import TABPFN_SHA256
from anakim.pdk.catalog import digest
from anakim.training.endpoints import ANCHOR, DRAWS, EXCLUSIONS, schedule, targets
from anakim.training.scaling import SEEDS, STEPS

CONFIG = ["method", "width", "parameters", "designs", "steps"]
CELL = ["split", "circuit", "topology", "metric", "pdk", "queries"]


def checked_scores(path: Path, checksum: str, method: str) -> pd.DataFrame:
    if digest(path) != checksum:
        raise ValueError(f"changed scores at {path}")
    data = pd.read_csv(path, float_precision="round_trip")
    neural = method in EXCLUSIONS
    kinds = targets(method) if neural else ENDPOINTS
    splits = ("validation", "test") if neural or method == "mean" else ("test",)
    expected = {(split, kind, top, metric, pdk, k, draw, temp)
                for kind in kinds for top, metric, _ in [ENDPOINTS[kind]]
                for split in splits for pdk in TEST_PDKS for k in (BUDGETS if neural else BUDGETS[1:])
                for draw in (DRAWS if k else DRAWS[:1]) for temp in (-40, 25, 125)}
    keys = data[["split", "circuit", "topology", "metric", "pdk", "support", "draw", "temperature_c"]]
    if (len(data) != len(expected) or set(keys.itertuples(index=False, name=None)) != expected
            or not data.method.eq(method).all() or not np.isfinite(data.mae).all() or (data.mae < 0).any()):
        raise ValueError(f"incorrect endpoint or scoring coverage at {path}")
    return data


def load(root: Path) -> tuple[pd.DataFrame, pd.DataFrame]:
    scores, runs = [], []
    for group in EXCLUSIONS:
        for seed in SEEDS:
            for scale in schedule(group):
                path = root / group / str(seed) / scale.name
                stats = read(path / "training.json")
                audit = read(path / "evaluation.json")
                if (audit["checkpoint"] != stats["sha256"] or digest(path / "model.pt") != stats["sha256"]
                        or audit["draws"] != list(DRAWS)):
                    raise ValueError(f"incorrect checkpoint at {path}")
                data = checked_scores(path / "scores.csv", audit["sha256"], group)
                if audit["checks"] * 3 != len(data):
                    raise ValueError(f"missing label checks at {path}")
                method = "topology" if group == "topology" else "family"
                config = dict(method=method, width=scale.width, steps=scale.steps, designs=scale.limit,
                              parameters=stats["parameters"], seed=seed)
                runs.append(dict(config, group=group, cells=stats["source_cells"], sampled=stats["sampled_designs"],
                                 flops=stats["estimated_flops"], seconds=stats["train_seconds"],
                                 checks=audit["checks"], evaluation_seconds=audit["seconds"],
                                 checkpoint=stats["sha256"], scores=audit["sha256"]))
                scores.append(data.assign(**config))
    for method in ("mean", "trees", "gp", "tabpfn"):
        path = root / "baselines" / f"{method}.csv"
        audit = read(path.with_suffix(".json"))
        if (audit["releases"] != INPUTS or audit["draws"] != list(DRAWS)
                or (method == "tabpfn" and audit["checkpoint"] != TABPFN_SHA256)):
            raise ValueError(f"incorrect baseline configuration at {path}")
        data = checked_scores(path, audit["sha256"], method)
        scores.append(data.assign(width=0, steps=0, designs=0, parameters=0, seed=0))
    return pd.DataFrame(runs), pd.concat(scores, ignore_index=True)


def summarize(scores: pd.DataFrame) -> tuple[pd.DataFrame, pd.DataFrame]:
    """Average MAE within a cell before taking an equal-weight geometric mean of ratios."""
    keys = [*CONFIG, "support", *CELL]
    trials = scores.groupby([*keys, "seed", "draw"]).mae.agg(mae="mean", worst_pvt="max").reset_index()
    cells = trials.groupby(keys).agg(mae=("mae", "mean"), worst_pvt=("worst_pvt", "mean"),
                                     trials=("mae", "size")).reset_index()
    reference = cells[(cells.method == "mean") & (cells.support == 10)][[*CELL, "mae"]]
    cells = cells.merge(reference.rename(columns={"mae": "mean10"}), on=CELL, how="left", validate="many_to_one")
    if not (cells.mean10 > 0).all() or not (cells.mae > 0).all():
        raise ValueError("missing or nonpositive endpoint MAE, cannot form log ratios")
    cells["relative_mae"] = cells.mae / cells.mean10
    rows = pd.concat([cells, cells.assign(pdk="both")], ignore_index=True)
    groups = [*CONFIG, "split", "pdk", "support"]
    curves = rows.assign(log_ratio=np.log(rows.relative_mae)).groupby(groups).agg(
        log_ratio=("log_ratio", "mean"), cells=("mae", "size"), queries=("queries", "sum")).reset_index()
    curves["relative_mae"] = np.exp(curves.pop("log_ratio"))
    return cells, curves


def axes(data: pd.DataFrame) -> pd.DataFrame:
    data = data[data.method.isin(["topology", "family"])]
    full = data.designs == data.groupby("method").designs.transform("max")
    fixed = data.steps == STEPS
    anchor = data.width == ANCHOR
    return pd.concat([data[fixed & anchor].assign(axis="data", scale=lambda d: d.designs),
                      data[fixed & full].assign(axis="parameters", scale=lambda d: d.parameters),
                      data[full & (~fixed | anchor)].assign(axis="compute", scale=lambda d: d.parameters)])


def forecasts(curves: pd.DataFrame) -> pd.DataFrame:
    """Fit on smaller validation scales only. Test errors never identify the exponent."""
    keys = ["method", "axis", "pdk", "support"]
    validation = axes(curves[curves.split == "validation"])
    rows = []
    for key, group in validation.groupby(keys):
        ordered = group.sort_values("scale")
        fit = forecast(ordered.scale.to_numpy(), ordered.relative_mae.to_numpy())
        rows.append(dict(zip(keys, key), **fit))
    return pd.DataFrame(rows)
