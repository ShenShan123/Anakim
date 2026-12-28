"""Exploratory follow-ups to the locked five-output model comparison at K = 100."""

import argparse
from dataclasses import replace
import os
from pathlib import Path
import sys
from time import monotonic

import numpy as np
import pandas as pd
import torch

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from refine_performance import CONTROL, METRIC, SEED, load_fit, selection_stats, tasks_and_schema
from report_focus import export
from report_precision import same_population
from anakim.dataset.files import read
from anakim.dataset.focus import CRITICAL
from anakim.dataset.joint import MANIFESTS
from anakim.evaluation.critical import ContextGrid, Strategy
from anakim.evaluation.joint import checked
from anakim.evaluation.nested import nested_power
from anakim.evaluation.physical import folded_gain_candidates
from anakim.evaluation.refinement import Recipe, evaluate_recipe, partition, physical_scores, refine, scorecard
from anakim.evaluation.regulator import regulator_power
from anakim.evaluation.shunt import reference_candidates
from anakim.simulation.qualification import write_json
from anakim.training.normalization import Normalization


def better(candidate, control):
    """A strict validation improvement on pass count with no losses on the aggregate checks."""
    return (candidate["passed"] > control["passed"] and candidate["pairs"] >= control["pairs"]
            and candidate["relative_mae"] <= control["relative_mae"]
            and candidate["median_mape"] <= control["median_mape"]
            and candidate["median_r2"] >= control["median_r2"])


def pair(models, tasks, recipe, device, validation_only):
    """Average two independent source seeds in the same transformed space after support-only fitting."""
    if len(models) != 2 or not recipe.updates or recipe.view != "direct":
        raise ValueError("expected two independent fits with the same adaptation recipe")
    rows = []
    for task in tasks:
        cell, splits = partition(task, validation_only)
        grid = ContextGrid(cell, device, Normalization(recipe.mode, {}, device), Strategy())
        active = [next(refine(model, recipe, grid, 100, (recipe.updates,)))[1] for model in models]

        def joint(*args):
            return .5 * (active[0](*args) + active[1](*args))

        estimate = checked(grid, joint, 100, 100)[0]
        rows.append(physical_scores(cell, estimate * cell.unit, 100, splits))
    return pd.concat(rows, ignore_index=True)


def evaluate(models, tasks, recipe, device, validation_only):
    if len(models) == 2:
        return pair(models, tasks, recipe, device, validation_only)
    return evaluate_recipe(models[0], tasks, device, recipe, validation_only=validation_only, budgets=(100,))[0]


def power_rows(tasks, validation_only):
    """Score only the new power predictions. Reorder queries and check the physical fit."""
    rows = []
    for task in tasks:
        if task.cell.kind != "opamp":
            continue
        cell, splits = partition(task, validation_only)
        slot = cell.metrics.index("supply_power_w")
        estimates = np.zeros_like(cell.y[:, 100:])
        for pvt in range(3):
            inputs = cell.x[pvt, :100]
            y = cell.y[pvt, :100, slot]
            queries = cell.x[pvt, 100:]
            pred = nested_power(inputs, y, queries)
            np.testing.assert_allclose(pred, nested_power(inputs, y, queries[::-1])[::-1], rtol=1e-10, atol=1e-15)
            estimates[pvt, :, slot] = pred
        scores = physical_scores(cell, estimates, 100, splits)
        rows.append(scores[scores.metric.eq("supply_power_w")])
    return pd.concat(rows, ignore_index=True)


def power_study(tasks, out, test):
    """Replace just op-amp power in the earlier hybrid when validation passes on both kits."""
    start = monotonic()
    validation = power_rows(tasks, True)
    if len(validation) != 2 or set(validation.pdk) != {"asap7", "freepdk3"}:
        raise ValueError("incomplete op-amp validation")
    passed = bool((validation.mape.le(10) & validation.r2.ge(.9)).all())
    export(validation, out / "power-validation.csv")
    write_json(out / "power.json", dict(manifests=MANIFESTS, passed=passed, seconds=monotonic()-start,
                                        reordered_pvts=6))
    if passed and test:
        new = power_rows(tasks, False)
        previous = pd.read_csv(REPO / "docs/performance/precision/metrics.csv.gz")
        old = previous[previous.method.eq("hybrid") & previous.support.eq(100)]
        kept = old[~(old.category.eq("opamp") & old.metric.eq("supply_power_w"))]
        stack = pd.concat([kept, new], ignore_index=True).assign(method="hybrid_power")
        comparison = pd.concat([old, stack], ignore_index=True)
        same_population(comparison, "method")
        if len(stack) != 80:
            raise ValueError("expected 40 comparisons on each split")
        export(stack, out / "power-stack.csv")


def regulator_rows(model, tasks, recipe, device, validation_only):
    rows = []
    for task in tasks:
        if task.cell.kind != "ldo":
            continue
        cell, splits = partition(task, validation_only)
        slot = cell.metrics.index("supply_power_w")
        grid = ContextGrid(cell, device, Normalization(recipe.mode, {}, device), Strategy())
        tuned = next(refine(model, recipe, grid, 100, (recipe.updates,)))[1]
        estimate = checked(grid, tuned, 100, 100)[0] * cell.unit
        for j in range(3):
            x, values, q = cell.x[j, :100], cell.y[j, :100, slot], cell.x[j, 100:]
            prior = regulator_power(x, values, q)
            np.testing.assert_allclose(prior, regulator_power(x, values, q[::-1])[::-1], rtol=1e-10, atol=1e-15)
            estimate[j, :, slot] = .5 * (estimate[j, :, slot] + prior)
        scores = physical_scores(cell, estimate, 100, splits)
        rows.append(scores[scores.metric.eq("supply_power_w")])
    return pd.concat(rows, ignore_index=True)


def regulator_study(root, schema, tasks, device, out, test):
    """Evaluate an equal blend with a support-only approximation of load-step settling."""
    base = REPO / "docs/performance/precision"
    spec = read(base / "selection.json")["neural"]["adapted"]
    model, _, _, info = load_fit(root / "precision-duration" / spec["fit"], schema, device)
    recipe = Recipe(**spec["recipe"])
    previous = pd.read_csv(base / "extra/power-stack.csv")
    mask = previous.category.eq("ldo") & previous.metric.eq("supply_power_w")
    reference = previous[mask & previous.split.eq("validation")]
    start = monotonic()
    validation = regulator_rows(model, tasks, recipe, device, True)
    if len(validation) != 2 or set(validation.pdk) != {"asap7", "freepdk3"}:
        raise ValueError("incomplete regulator validation")
    passed = bool((validation.mape.le(10) & validation.r2.ge(.9)).all() and validation.r2.min() > reference.r2.min())
    export(validation, out / "regulator-validation.csv")
    write_json(out / "regulator.json", dict(manifests=MANIFESTS, checkpoint=info["checkpoint"],
                                            passed=passed, seconds=monotonic()-start, checks=2, reordered_pvts=6))
    if passed and test:
        new = regulator_rows(model, tasks, recipe, device, False)
        stack = pd.concat([previous[~mask], new], ignore_index=True).assign(method="hybrid_regulator")
        same_population(pd.concat([previous, stack], ignore_index=True), "method")
        export(stack, out / "regulator-stack.csv")


def reference_rows(tasks, widths, validation_only):
    rows = []
    for task in tasks:
        if task.cell.kind != "bandgap":
            continue
        cell, splits = partition(task, validation_only)
        columns = [cell.metrics.index(m) for m in CRITICAL["bandgap"]]
        x, q = cell.x[:, :100], cell.x[:, 100:]
        y = cell.y[:, :100, columns]
        values = reference_candidates(x, y, q, widths)
        np.testing.assert_allclose(values, reference_candidates(x, y, q[:, ::-1], widths)[:, :, ::-1],
                                   rtol=1e-10, atol=1e-30)
        for width, prediction in zip(widths, values, strict=True):
            estimate = np.zeros_like(cell.y[:, 100:])
            estimate[:, :, columns[0]] = prediction
            scores = physical_scores(cell, estimate, 100, splits)
            rows.append(scores[scores.metric.eq("ref_v")].assign(width=width))
    return pd.concat(rows, ignore_index=True)


def reference_study(tasks, out, test):
    """Require lower validation MAPE on both kits and retain both R² passes."""
    old = pd.read_csv(REPO / "docs/performance/precision/extra/power-stack.csv")
    replace_ref = old.category.eq("bandgap") & old.metric.eq("ref_v")
    control = old[replace_ref & old.split.eq("validation")].set_index("pdk").mape
    start = monotonic()
    validation = reference_rows(tasks, (0., .5, 1., 1.5, 2., 3.), True)
    export(validation, out / "reference-validation.csv")
    candidates = []
    for width, group in validation.groupby("width"):
        if len(group) != 2 or set(group.pdk) != {"asap7", "freepdk3"}:
            raise ValueError("missing reference predictions")
        if group.r2.ge(.9).all() and group.mape.lt(group.pdk.map(control) - 1e-8).all():
            candidates.append((group.mape.mean(), width))
    selected = min(candidates)[1] if candidates else None
    write_json(out / "reference.json", dict(manifests=MANIFESTS, seconds=monotonic()-start,
                                            width=selected, reordered_pvts=6))
    if selected is not None and test:
        new = reference_rows(tasks, [selected], False)
        stack = pd.concat([old[~replace_ref], new], ignore_index=True).assign(method="hybrid_reference")
        same_population(pd.concat([old, stack], ignore_index=True), "method")
        export(stack, out / "reference-stack.csv")
        comparison_chart(stack, out)


def comparison_chart(stack, out):
    original = pd.read_csv(REPO / "docs/performance/precision/metrics.csv.gz")
    data = pd.concat([original, stack], ignore_index=True)
    chart = out / "scorecard.svg"
    scorecard(data, follow_up=True).savefig(chart, metadata={"Date": None})
    chart.write_text("\n".join(line.rstrip() for line in chart.read_text().splitlines()) + "\n")


def gain_rows(tasks, validation_only, scales):
    if not validation_only and len(scales) != 1:
        raise ValueError("a test run requires a single selected gain threshold")
    panels = []
    for task in tasks:
        if task.cell.kind != "ota":
            continue
        cell, splits = partition(task, validation_only)
        idx = cell.metrics.index("gain_db")
        vals = np.stack([folded_gain_candidates(x[:100], y[:100, idx], x[100:], scales)
                         for x, y in zip(cell.x, cell.y, strict=True)], axis=1)
        for scale, pred in zip(scales, vals, strict=True):
            estimates = np.zeros_like(cell.y[:, 100:])
            estimates[:, :, idx] = pred
            scores = physical_scores(cell, estimates, 100, splits)
            panels.append(scores[scores.metric.eq("gain_db")].assign(sigma_factor=scale))
    return pd.concat(panels, ignore_index=True)


def targeted_study(root, schema, tasks, device, out, test):
    """Two final validation candidates, applied in sequence to the exploratory panel."""
    base = REPO / "docs/performance/precision"
    spec = read(base / "selection.json")["neural"]["adapted"]
    model, _, _, info = load_fit(root / "precision-duration" / spec["fit"], schema, device)
    recipe = replace(Recipe(**spec["recipe"]), mode="asinh_signed")
    old = pd.read_csv(base / "extra/reference-stack.csv")
    start = monotonic()

    def signed(validation_only):
        ldos = [task for task in tasks if task.cell.kind == "ldo"]
        result, _ = evaluate_recipe(model, ldos, device, recipe, validation_only=validation_only, budgets=(100,))
        return result[result.metric.eq("supply_power_w")]

    def improved(sample, category, metric):
        prev = old[old.category.eq(category) & old.metric.eq(metric) & old.split.eq("validation")]
        if len(sample) != 2 or set(sample.pdk) != set(prev.pdk) or not sample.split.eq("validation").all():
            raise ValueError("incomplete targeted comparison")
        paired = sample.merge(prev, on="pdk", suffixes=("", "_old"), validate="one_to_one")
        return bool(paired.mape.le(10).all() and paired.r2.ge(.9).all()
                    and paired.mape.lt(paired.mape_old - 1e-6).all())

    power = signed(True)
    gain = gain_rows(tasks, True, (0., .5, 1., 1.5, 2., 2.5, 3.))
    baseline = old[old.category.eq("ldo") & old.metric.eq("supply_power_w") & old.split.eq("validation")]
    power_ok = improved(power, "ldo", "supply_power_w") and bool(power.r2.min() > baseline.r2.min())
    options = [(block.mape.mean(), factor) for factor, block in gain.groupby("sigma_factor")
               if factor > 0 and improved(block, "ota", "gain_db")]
    factor = min(options)[1] if options else None
    export(pd.concat([power, gain], ignore_index=True), out / "targeted-validation.csv")
    write_json(out / "targeted.json", dict(manifests=MANIFESTS, seconds=monotonic()-start,
                                           checkpoint=info["checkpoint"], power=power_ok, gain=factor))
    if not test:
        return
    stack = old

    def update(previous, values, name):
        keys = ["category", "pdk", "metric", "split"]
        replace_ids = pd.MultiIndex.from_frame(values[keys])
        drop = pd.MultiIndex.from_frame(previous[keys]).isin(replace_ids)
        result = pd.concat([previous[~drop], values], ignore_index=True).assign(method=name)
        same_population(pd.concat([previous, result], ignore_index=True), "method")
        export(result, out / f"{name}.csv")
        return result

    if power_ok:
        stack = update(stack, signed(False), "hybrid_signed")
    if factor is not None:
        update(stack, gain_rows(tasks, False, (factor,)), "hybrid_gain")


def study(group, root, schema, tasks, device, out, test):
    base = REPO / "docs/performance/precision"
    selected = read(base / "selection.json")["neural"]
    previous = pd.read_csv(base / "metrics.csv.gz")
    previous = previous[(previous.split == "validation") & (previous.support == 100)]
    proposals = []
    if group == "ensemble":
        method = "adapted"
        jobs = [replace(CONTROL, steps=38400, seed=s) for s in (SEED, SEED+1)]
        proposals.append((method, "ensemble", "precision-duration", jobs))
    else:
        method = "frozen"
        for s, label in [(SEED, method), (SEED+1, method + "_repeat")]:
            proposals.append((label, "double_" + label, "precision-length", [replace(METRIC, steps=76800, seed=s)]))
        proposals.append((method, "homogeneous", "precision-length",
                          [replace(METRIC, steps=38400, backbone="homogeneous")]))
    recipe = Recipe(**selected[method]["recipe"])
    metadata, validation = {}, []

    def load(folder, jobs):
        models, checkpoints = [], []
        for job in jobs:
            model, actual, settings, info = load_fit(root / folder / job.name, schema, device)
            if actual != job:
                raise ValueError("unexpected comparison checkpoint")
            if group == "ensemble" and selected[method + ("_repeat" if job.seed != SEED else "")]["fit"] != job.name:
                raise ValueError("unexpected ensemble component")
            checkpoints.append(dict(fit=job.name, episodes=settings["episodes"],
                                    **{k: info[k] for k in ("parameters", "train_seconds", "checks", "empty_tasks",
                                                            "contract", "checkpoint", "scores")}))
            models.append(model)
        return models, checkpoints

    for reference, name, folder, jobs in proposals:
        models, checkpoints = load(folder, jobs)
        start = monotonic()
        scores = evaluate(models, tasks, recipe, device, True)
        stats = selection_stats(scores)
        control = selection_stats(previous[previous.method.eq(reference)])
        metadata[name] = dict(reference=reference, sources=checkpoints, validation=stats,
                              seconds=monotonic()-start, checks=8, improved=bool(better(stats, control)))
        validation.append(scores.assign(method=name))
        print(name, stats, flush=True)
    panel = pd.concat(validation, ignore_index=True)
    same_population(panel, "method")
    export(panel, out / f"{group}-validation.csv.gz")
    # One seed for the homogeneity check, so it stays on validation.
    eligible = [p for p in proposals if p[1] != "homogeneous"]
    passed = all(metadata[p[1]]["improved"] for p in eligible)
    write_json(out / f"{group}.json", dict(manifests=MANIFESTS, trials=metadata, passed=passed))
    if test and passed:
        rows = []
        for _, name, folder, jobs in eligible:
            models, _ = load(folder, jobs)
            scores = evaluate(models, tasks, recipe, device, False)
            rows.append(scores[scores.split.eq("test")].assign(method=name))
        frame = pd.concat(rows, ignore_index=True)
        same_population(frame, "method")
        export(frame, out / f"{group}-test.csv.gz")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--device", default="cpu")
    parser.add_argument("--group", choices=("ensemble", "length", "power", "regulator", "reference", "targeted"), required=True)
    parser.add_argument("--test", action="store_true", help="score qualifying follow-ups on the familiar test panel")
    args = parser.parse_args()
    if args.device.startswith("cuda"):
        torch.cuda.set_device(args.device)
    root = Path(os.getenv("ANAKIM_WORKDIR") or REPO)
    args.out.mkdir(parents=True, exist_ok=True)
    tasks, schema, _ = tasks_and_schema(root / "data/releases")
    if args.group == "targeted":
        targeted_study(root / "runs/experiments", schema, tasks, args.device, args.out, args.test)
        return
    if args.group == "reference":
        reference_study(tasks, args.out, args.test)
        return
    if args.group == "power":
        power_study(tasks, args.out, args.test)
        return
    if args.group == "regulator":
        regulator_study(root / "runs/experiments", schema, tasks, args.device, args.out, args.test)
        return
    study(args.group, root / "runs/experiments", schema, tasks, args.device, args.out, args.test)


if __name__ == "__main__":
    main()
