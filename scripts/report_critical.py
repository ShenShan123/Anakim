"""Compare frozen and adapted graphs on five outputs per circuit, selecting on validation."""

import argparse
from dataclasses import replace
import os
from pathlib import Path
import sys

import numpy as np
import pandas as pd
import torch

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from report_focus import SEED, export, study
from anakim.dataset.files import read
from anakim.dataset.focus import CRITICAL, focused_transfer, inventory
from anakim.dataset.joint import MANIFESTS, fingerprint
from anakim.dataset.transfer import BUDGETS
from anakim.evaluation.critical import ADAPTATION, Strategy, budget_table, evaluate_strategy, transfer_figure
from anakim.evaluation.focus import local_comparison, scaling_curves, summary, validation_order
from anakim.evaluation.paired_report import QUERY
from anakim.evaluation.support import herd
from anakim.evaluation.transfer import TABPFN_SHA256
from anakim.pdk.catalog import digest
from anakim.simulation.qualification import write_json
from anakim.training.normalization import Normalization
from anakim.training.paired import Experiment, episodes, save_checkpoint, source_ids, training_cells

CONTROL = Experiment("distance_physical", depth=41, mode="asinh_min")


def prepare(dataset, matched, final):
    sources, tasks, schema = dataset
    held = list(herd(tasks, max(BUDGETS)))
    prefixes = {f"{t.cell.topology}/{t.cell.pdk}": {str(k): fingerprint(t.cell.ids[:k]) for k in BUDGETS}
                for t in held}
    expected = matched["schema"].copy()
    if not final:
        expected["partitions"] = {key: expected["partitions"][key] for key in prefixes}
    queries = {key: dict(partitions=schema["partitions"][key], support=prefix) for key, prefix in prefixes.items()}
    if (schema != expected or prefixes != matched["prefixes"]
            or queries != read(REPO / "docs/performance/challenge/queries.json")):
        raise ValueError("changed input schema, query IDs or support prefixes")
    if final:
        cells = training_cells(sources, 0)
        if source_ids(cells) != matched["sources", 0]:
            raise ValueError("changed source designs")
        for seed in (SEED, SEED + 1):
            job = replace(CONTROL, seed=seed)
            if episodes(cells, job, cover_short=True)[1]["episodes"] != matched[seed, 0, job.steps, job.batch]:
                raise ValueError("changed training episodes")
    return held


def infer(base, held, device, strategies, *, final=False):
    state = torch.load(base / "resume.pt", map_location="cpu", weights_only=True)
    contract = read(base / "contract.json")
    settings = contract["settings"]
    job = Experiment(**settings["job"])
    if state["contract"] != contract or state["step"] != job.steps:
        raise ValueError("mismatched checkpoint")
    model = job.model(held[0].cell.x.shape[-1])
    model.load_state_dict(state["model"])
    del state
    model.eval().requires_grad_(False).to(device)
    norm = Normalization(job.mode, settings["calibration"], device)
    for name in strategies:
        strategy = Strategy.parse(name)
        scores, stats = evaluate_strategy(model, job, norm, held, device, strategy, validation_only=not final)
        print(job.name, name, stats, flush=True)
        yield name, scores, stats


def validate(fits, scores, paths, held, device, probes):
    rows = [scores]
    trials = []
    for r in fits.itertuples():
        if (r.cap or r.fold != -1 or r.steps != CONTROL.steps or r.batch != CONTROL.batch
                or r.depth != CONTROL.depth or r.peak_lr != CONTROL.peak_lr or r.seed not in (SEED, SEED+1)):
            raise ValueError("expected matched full-data fits")
        meta = dict(checkpoint_fit=r.fit, seed=r.seed, parameters=r.parameters, designs=r.designs)
        trials.append(dict(fit=r.fit, strategy="direct", tuning="frozen", checks=r.checks, fits=0,
                           adapt_seconds=0., updated_parameters=0, evaluation_seconds=r.evaluation_seconds, **meta))
        if r.fit not in probes:
            continue
        for name, data, stats in infer(paths[r.fit], held, device, probes[r.fit]):
            key = f"{r.fit}/{name}"
            rows.append(data.assign(fit=key))
            trials.append(dict(fit=key, strategy=name, tuning=Strategy.parse(name).tuning, **meta, **stats))
    if set(probes) - paths.keys():
        raise ValueError("no fit for one or more inference strategies")
    metrics, labels = pd.concat(rows, ignore_index=True), pd.DataFrame(trials)
    grouped = metrics.groupby([*QUERY, "support"])
    if (not metrics.split.eq("validation").all() or labels.fit.duplicated().any()
            or grouped.size().ne(len(labels)).any() or metrics.duplicated([*QUERY, "support", "fit"]).any()
            or grouped[["scored", "missing", "mape_n", "queries"]].nunique().gt(1).any().any()):
        raise ValueError("incomplete or unmatched validation results")
    curves = scaling_curves(metrics, labels)
    cols = ["median_mape", "median_r2", "relative_mae", "passed", "passed_both_kits"]
    hundred = curves[curves.support.eq(100) & curves.pdk.eq("both")].set_index("fit")[cols]
    rank = labels.join(validation_order(metrics), on="fit").join(hundred, on="fit").sort_values(["difficulty", "fit"])
    return rank, curves, metrics


def select(rank, jobs):
    """Require simultaneous improvement over the direct control before recommending a change."""
    order = rank[rank.seed.eq(SEED)].sort_values(["difficulty", "fit"])
    baseline = order.set_index("fit").loc[CONTROL.name]
    eligible = order[(order.difficulty <= baseline.difficulty) & (order.median_mape <= baseline.median_mape)
                     & (order.median_r2 >= baseline.median_r2) & (order.relative_mae <= baseline.relative_mae)]
    frozen = eligible[eligible.tuning.eq("frozen")].iloc[0]
    # Adaptation trials on the selected graph are a separate comparison.
    same = order[order.checkpoint_fit.eq(frozen.checkpoint_fit)]
    tuned = same[same.tuning.isin(set(ADAPTATION) - {"scratch"})]
    if tuned.empty or not same.strategy.eq("scratch").any():
        raise ValueError("evaluate adaptation and random initialization on the selected graph first")
    tuned = tuned.iloc[0]
    job = jobs[frozen.checkpoint_fit]
    repeat = replace(job, seed=SEED + 1).name
    return dict(control=(CONTROL.name, "direct"), control_repeat=(replace(CONTROL, seed=SEED+1).name, "direct"),
                frozen=(job.name, frozen.strategy), frozen_repeat=(repeat, frozen.strategy),
                adapted=(job.name, tuned.strategy), adapted_repeat=(repeat, tuned.strategy),
                scratch=(job.name, "scratch"))


def export_selected(paths, selected, out, *, job_type=Experiment):
    """Keep a portable local inference checkpoint without optimizer or target-specific weights."""
    fit, strategy = selected["frozen"]
    base = paths[fit]
    path = base / "resume.pt"
    checksum = digest(path)
    if checksum != read(base / "result.json")["checkpoint"]:
        raise ValueError("changed selected checkpoint")
    state = torch.load(path, map_location="cpu", weights_only=True)
    if (state["contract"] != read(base / "contract.json")
            or job_type(**state["contract"]["settings"]["job"]).name != fit
            or state["contract"]["schema"]["manifests"] != MANIFESTS):
        raise ValueError("incompatible selected checkpoint")
    save_checkpoint(out / "frozen.pt", dict(model=state["model"], contract=state["contract"],
                                             checkpoint=checksum, strategy=strategy))


def final_curves(rows):
    """Compare MAEs against the common PVT-specific mean in each physical unit."""
    groups = ["method", "split", "support"]
    valid = rows.mae.gt(0) & rows.ref_mae.gt(0) & rows.scored.eq(rows.ref_scored)
    common = valid.groupby([rows[k] for k in [*QUERY, "support"]]).transform("all")
    logs = np.log(rows.mae.where(common) / rows.ref_mae.where(common))
    cells = rows.assign(log_ratio=logs).groupby([*groups, "category", "pdk"]).log_ratio.agg(
        log_ratio="mean", compared="count")
    both = cells.groupby(level=groups).agg(dict(log_ratio="mean", compared="sum")).reset_index().assign(pdk="both")
    kits = cells.groupby(level=[*groups, "pdk"]).agg(dict(log_ratio="mean", compared="sum")).reset_index()
    ratios = pd.concat([both, kits], ignore_index=True)
    ratios["relative_mae"] = np.exp(ratios.pop("log_ratio"))
    return summary(rows, groups).merge(ratios, on=[*groups, "pdk"], validate="one_to_one")


def test(selected, held, paths, matched, device, controls, out):
    meta = read(controls / "controls.json")
    path = controls / "controls.csv.gz"
    if (meta["tabpfn"] != TABPFN_SHA256 or meta["manifests"] != MANIFESTS or digest(path) != meta["scores"]
            or meta.get("critical") != {k: list(v) for k, v in CRITICAL.items()}):
        raise ValueError("changed baseline results")
    records, tables = {}, []
    for fit in sorted({v[0] for v in selected.values()}):
        methods = {m: v for m, (base, v) in selected.items() if base == fit}
        for name, data, stats in infer(paths[fit], held, device, sorted(set(methods.values())), final=True):
            for label, strategy in methods.items():
                if strategy == name:
                    records[label] = dict(fit=fit, strategy=name, **stats)
                    tables.append(data.assign(method=label))
    metrics = pd.concat(tables, ignore_index=True)
    grouped = metrics.groupby([*QUERY, "support"])
    if (grouped.size().ne(len(selected)).any() or grouped[["scored", "missing", "mape_n"]].nunique().gt(1).any().any()
            or len(metrics) != 2 * len(selected) * len(BUDGETS) * 2 * sum(map(len, CRITICAL.values()))):
        raise ValueError("inconsistent final measurements")
    local = pd.read_csv(path)
    comparisons = local_comparison(local, metrics, matched["schema"]["partitions"], matched["prefixes"])
    export(local, out / "local-metrics.csv.gz")
    export(comparisons, out / "controls.csv")
    groups = ["method", "split", "support"]
    curves = final_curves(metrics)
    export(curves, out / "curves.csv")
    export(summary(metrics, [*groups, "category"]), out / "categories.csv")
    export(metrics, out / "metrics.csv.gz")
    export(budget_table(metrics), out / "budgets.csv")
    write_json(out / "evaluation.json", dict(manifests=MANIFESTS, critical=CRITICAL, device=device, checks=records,
                                             controls=meta, adaptation=ADAPTATION, support=matched["prefixes"]))
    chart = out / "transfer.svg"
    transfer_figure(curves, local).savefig(chart, metadata={"Date": None})
    chart.write_text("\n".join(line.rstrip() for line in chart.read_text().splitlines()) + "\n")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--runs", type=Path, nargs="+", required=True)
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--device", default="cpu")
    parser.add_argument("--probes", type=Path, help="JSON map of validation fit names to inference strategies")
    parser.add_argument("--controls", type=Path, help="include final evaluation after validation selection")
    args = parser.parse_args()
    root = Path(os.getenv("ANAKIM_WORKDIR") or REPO) / "data/releases"
    if args.device.startswith("cuda"):
        torch.cuda.set_device(args.device)
    probes = read(args.probes) if args.probes else {}
    dataset = None
    if probes or args.controls:
        dataset = focused_transfer(root, "graph", targets_only=not args.controls)
    _, _, holdouts, train, targets = inventory(root)
    fits, scores, paths, matched = study(args.runs, holdouts, train, targets, critical=True)
    held = prepare(dataset, matched, bool(args.controls)) if dataset else None
    del dataset
    rank, curves, metrics = validate(fits, scores, paths, held, args.device, probes)
    args.out.mkdir(parents=True, exist_ok=True)
    for name, table in (("fits.csv", fits), ("validation.csv", curves), ("validation-metrics.csv.gz", metrics),
                        ("ranking.csv", rank)):
        export(table, args.out / name)
    print(rank[["fit", "difficulty", "median_mape", "median_r2", "relative_mae", "passed"]].to_string(index=False))
    if args.controls:
        jobs = {k: Experiment(**read(p / "contract.json")["settings"]["job"]) for k, p in paths.items()}
        selected = select(rank, jobs)
        write_json(args.out / "selection.json", selected)
        export_selected(paths, selected, args.out)
        test(selected, held, paths, matched, args.device, args.controls, args.out)


if __name__ == "__main__":
    main()
