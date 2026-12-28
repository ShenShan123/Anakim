"""Compare validation-only sweeps and optionally evaluate the chosen frozen graph on both kits."""

import argparse
from dataclasses import asdict, replace
import os
from pathlib import Path
import sys

import numpy as np
import pandas as pd
import torch

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.files import read
from anakim.dataset.focus import CRITICAL, focused_transfer, inventory
from anakim.dataset.joint import MANIFESTS, fingerprint, unit
from anakim.dataset.performance import FINAL_TARGETS, ONCE
from anakim.dataset.transfer import BUDGETS
from anakim.evaluation.focus import (local_comparison, scaling_curves, scaling_figure, scaling_forecasts,
                                      summary, validation_order)
from anakim.evaluation.paired import evaluate
from anakim.evaluation.paired_report import QUERY
from anakim.evaluation.support import herd
from anakim.evaluation.transfer import TABPFN_SHA256
from anakim.pdk.catalog import digest
from anakim.simulation.qualification import write_json
from anakim.training.normalization import Normalization
from anakim.training.paired import Experiment, episodes, source_ids, training_cells

SEED = 20261221


def study(folders, held, sources, targets, *, critical=False):
    records, tables, paths, matched = [], [], {}, {}
    registry = CRITICAL if critical else FINAL_TARGETS
    target_mask = {k: list(v) for k, v in CRITICAL.items()} if critical else None
    expected = {(r.topology, r.pdk, r.category, m, k, r.validation)
                for r in targets.itertuples() for k in BUDGETS for m in registry[r.category]}
    for folder in folders:
        results = sorted(folder.glob("*/result.json"))
        if not results or {p.parent for p in results} != {p.parent for p in folder.glob("*/contract.json")}:
            raise ValueError(f"no fits or unfinished experiments in {folder}")
        for path in results:
            base, info = path.parent, read(path)
            for name, key in (("resume.pt", "checkpoint"), ("contract.json", "contract"), ("scores.csv.gz", "scores")):
                if digest(base / name) != info[key]:
                    raise ValueError(f"changed {name} in {base}")
            contract = read(base / "contract.json")
            schema, settings = contract["schema"], contract["settings"]
            job = Experiment(**settings["job"])
            sizes = {f"{r.topology}/{r.pdk}": min(job.cap or r.train, r.train) for r in sources.itertuples()}
            if (schema["manifests"] != MANIFESTS or schema.get("holdouts") != held or not schema.get("final_only")
                    or settings.get("budgets") != list(BUDGETS) or not settings.get("validation_only")
                    or not settings.get("support_prefixes") or job.name in paths or job.fold != -1
                    or settings.get("critical") != target_mask or job.name != base.name
                    or info["empty_tasks"] or info["history"][-1]["step"] != job.steps
                    or {t: v[0] for t, v in settings["sources"].items()} != sizes
                    or settings["sampled_designs"] != sum(sizes.values())
                    or settings["sampled_pvts"] != 3 * sum(sizes.values())
                    or info["checks"] != len(targets) * len(BUDGETS)):
                raise ValueError(f"incomplete or incompatible fit in {base}")
            for key, value in (("schema", schema), ("prefixes", settings["support_prefixes"]),
                               (("sources", job.cap), settings["sources"]),
                               ((job.seed, job.cap, job.steps, job.batch), settings["episodes"])):
                if matched.setdefault(key, value) != value:
                    raise ValueError(f"unmatched {key} in {base}")
            data = pd.read_csv(base / "scores.csv.gz", float_precision="round_trip")
            actual = set(zip(data.topology, data.pdk, data.category, data.metric, data.support, data.queries))
            if (actual != expected or len(data) != len(expected) or not data.split.eq("validation").all()
                    or not data.draw.eq("herding").all() or not data.metric.map(unit).equals(data.unit)
                    or not (data.scored + data.missing).eq(data.queries * np.where(data.metric.isin(ONCE), 1, 3)).all()):
                raise ValueError("incomplete validation coverage")
            paths[job.name] = base
            tables.append(data.assign(fit=job.name))
            records.append(dict(fit=job.name, **asdict(job), designs=sum(sizes.values()), **settings["phases"],
                                **{k: settings[k] for k in ("episodes", "sampled_pvts", "short_updates")},
                                **{k: info[k] for k in ("width", "parameters", "checks", "empty_tasks", "train_seconds",
                                                        "evaluation_seconds", "contract", "checkpoint", "scores")},
                                final_loss=info["history"][-1]["loss"]))
    scores = pd.concat(tables, ignore_index=True)
    if scores.groupby(QUERY)[["scored", "missing", "mape_n"]].nunique().gt(1).any().any():
        raise ValueError("changed validation measurements")
    fits = pd.DataFrame(records).join(validation_order(scores), on="fit")
    return fits.sort_values(["difficulty", "parameters", "fit"]), scores, paths, matched


def frozen_scores(dataset, paths, selected, matched, device):
    sources, tasks, schema = dataset
    held = list(herd(tasks, max(BUDGETS)))
    prefixes = {f"{t.cell.topology}/{t.cell.pdk}": {str(k): fingerprint(t.cell.ids[:k]) for k in BUDGETS}
                for t in held}
    if schema != matched["schema"] or prefixes != matched["prefixes"]:
        raise ValueError("changed releases or herded support")
    cells = training_cells(sources, 0)
    if source_ids(cells) != matched["sources", 0]:
        raise ValueError("changed source designs")
    records, tables = {}, []
    for label, name in selected.items():
        path = paths[name]
        state = torch.load(path / "resume.pt", map_location="cpu", weights_only=True)
        contract = state["contract"]
        settings = contract["settings"]
        job = Experiment(**settings["job"])
        if (contract != read(path / "contract.json") or state["step"] != job.steps or job.cap
                or episodes(cells, job, cover_short=True)[1]["episodes"] != settings["episodes"]):
            raise ValueError("incompatible checkpoint or changed training episodes")
        model = job.model(cells[0].x.shape[-1])
        model.load_state_dict(state["model"])
        model.eval().requires_grad_(False).to(device)
        norm = Normalization(job.mode, settings["calibration"], device)
        scores, stats = evaluate(model, norm, held, BUDGETS, [None], device)
        records[label] = dict(fit=name, **stats)
        tables.append(scores.assign(method=label, draw="herding"))
        del state, model
    return pd.concat(tables, ignore_index=True), records


def export(table, path):
    table.to_csv(path, index=False, float_format="%.12g",
                 compression={"method": "gzip", "mtime": 0} if path.suffix == ".gz" else None)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--runs", nargs="+", type=Path, required=True)
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--controls", type=Path, help="also evaluate the selected model and its second seed")
    parser.add_argument("--device", default="cpu")
    args = parser.parse_args()
    root = Path(os.getenv("ANAKIM_WORKDIR") or REPO) / "data/releases"
    _, _, held, train, targets = inventory(root)
    fits, scores, paths, matched = study(args.runs, held, train, targets)
    curves = scaling_curves(scores, fits)
    anchors = fits[(fits.method == "distance_permuted") & (fits["mode"] == "asinh_mid") & fits.steps.eq(9600)]
    forecasts = [scaling_forecasts(curves[curves.fit.isin(anchor.fit)]).assign(seed=seed)
                 for seed, anchor in anchors.groupby("seed")]
    laws = pd.concat(forecasts, ignore_index=True) if forecasts else pd.DataFrame()
    args.out.mkdir(parents=True, exist_ok=True)
    for name, table in (("fits.csv", fits), ("validation.csv", curves), ("forecasts.csv", laws),
                        ("validation-metrics.csv.gz", scores)):
        export(table, args.out / name)
    if not laws.empty:
        figure = scaling_figure(curves, anchors, laws)
        chart = args.out / "scaling.svg"
        figure.savefig(chart, metadata={"Date": None})
        chart.write_text("\n".join(line.rstrip() for line in chart.read_text().splitlines()) + "\n")
    # Only the first seed and the full source population are candidates.
    candidates = fits[fits.seed.eq(SEED) & fits.cap.eq(0)]
    if candidates.empty:
        raise ValueError("model selection requires full-data validation with the first seed")
    best = candidates.iloc[0].fit
    print("validation choice", best, flush=True)
    if not args.controls:
        return
    queries = {k: dict(partitions=matched["schema"]["partitions"][k], support=v)
               for k, v in matched["prefixes"].items()}
    if queries != read(REPO / "docs/performance/challenge/queries.json"):
        raise ValueError("historical and current support or query IDs differ")
    job = Experiment(**read(paths[best] / "contract.json")["settings"]["job"])
    selected = {"selected": best, "replication": replace(job, seed=SEED + 1).name}
    control = Experiment("distance_permuted", depth=41, mode="asinh_mid")
    if control.name != best:
        selected["control"] = control.name
    # Report the matched duration ablation separately, without picking a
    # different model for each support budget after seeing test results.
    alternative = replace(job, steps=38400 if job.steps == 9600 else 9600)
    if alternative.name in paths and alternative.name not in selected.values():
        selected["duration"] = alternative.name
        selected["duration_repeat"] = replace(alternative, seed=SEED + 1).name
    if not set(selected.values()) <= paths.keys():
        raise ValueError("supply the control and second-seed validation runs before scoring test")
    meta = read(args.controls / "controls.json")
    path = args.controls / "controls.csv.gz"
    if meta["tabpfn"] != TABPFN_SHA256 or meta["manifests"] != MANIFESTS or digest(path) != meta["scores"]:
        raise ValueError("changed baseline results")
    if args.device.startswith("cuda"):
        torch.cuda.set_device(args.device)
    metrics, checks = frozen_scores(focused_transfer(root, "graph"), paths, selected, matched, args.device)
    local = local_comparison(pd.read_csv(path), metrics, matched["schema"]["partitions"], matched["prefixes"])
    previous = pd.read_csv(REPO / "docs/performance/systems/blend-metrics.csv.gz")
    previous = previous[previous.method.eq("graph") & previous.topology.isin(held.values())]
    # Historical scores cover the original outputs only.
    current = metrics.merge(previous[["category", "metric"]].drop_duplicates(), on=["category", "metric"])
    all_scores = pd.concat([current, previous[metrics.columns].assign(method="previous")], ignore_index=True)
    grouped = all_scores.groupby([*QUERY, "support"])
    if (grouped.size().ne(len(selected) + 1).any()
            or grouped[["scored", "missing", "queries", "mape_n"]].nunique().gt(1).any().any()):
        raise ValueError("different historical query populations")
    groups = ["method", "split", "support"]
    export(summary(all_scores, groups), args.out / "curves.csv")
    export(summary(all_scores, [*groups, "category"]), args.out / "categories.csv")
    export(all_scores, args.out / "metrics.csv.gz")
    export(local, args.out / "controls.csv")
    write_json(args.out / "evaluation.json", dict(checks=checks, controls=meta, device=args.device,
                                                  support=matched["prefixes"], manifests=MANIFESTS))


if __name__ == "__main__":
    main()
