"""Validation and transfer of fixed neural recipes with strictly isolated support."""

from copy import deepcopy
from dataclasses import dataclass, replace
from time import monotonic

import numpy as np
import pandas as pd
import torch

from anakim.dataset.endpoints import PARAMETERS, WIDTHS
from anakim.dataset.focus import CRITICAL, critical_rows, critical_tasks
from anakim.dataset.joint import SPLITS
from anakim.dataset.transfer import BUDGETS
from anakim.evaluation.critical import ContextGrid, Strategy
from anakim.evaluation.joint import checked, subset
from anakim.evaluation.paired import scores
from anakim.evaluation.performance import support_mean
from anakim.training.normalization import Normalization
from anakim.training.transfer import performance_loss

COLUMNS = {name: j for j, name in enumerate((*PARAMETERS, *WIDTHS))}


@dataclass(frozen=True)
class Recipe:
    """An inference rule fixed for all kits, budgets and metrics of one model."""

    mode: str
    sizing: str = "native"
    updates: int = 0
    lr: float = 0.
    prompt: str = "standard"
    objective: str = "pooled"
    view: str = "direct"

    def __post_init__(self):
        if (self.updates < 0 or (self.updates > 0) != (self.lr > 0)
                or self.sizing not in ("native", "input", "scale", "ratio", "combined")
                or self.prompt not in ("standard", "mixed", "siblings", "siblings_mixed", "siblings_joint")):
            raise ValueError("invalid refinement settings")
        if Strategy.parse(self.view).tuning != "frozen":
            raise ValueError("use the updates field for adaptation")

    def steps(self, k):
        return max(1, round(self.updates * (k / max(BUDGETS)) ** 1.5)) if k and self.updates else 0


def relative_sizing(c, mode):
    """Re-express global sizes while keeping the original per-instance graph bindings.

    Return a design-dependent output multiplier so each decoded estimate can
    be scored in the original units. No measured responses define the factors.
    """
    x = c.x.copy()
    factor = np.ones_like(c.y)
    if mode == "native":
        return c, factor
    use_inputs = mode != "scale"
    rescale = mode != "input"
    ratios = mode == "ratio"

    def col(name):
        return c.x[..., COLUMNS[name]]

    def diff(name, base):
        x[..., COLUMNS[name]] -= col(base)

    def scale(name, weight):
        if rescale:
            factor[..., c.metrics.index(name)] = weight

    if c.kind in ("ota", "opamp", "ldo") and use_inputs:
        diff("inp", "tail")
        diff("mir", "tail")
    if c.kind == "ota":
        if ratios:
            x[..., COLUMNS["tail"]] = 0
        for name in ("gm_s", "supply_power_w", "gbw_hz"):
            scale(name, np.exp(col("tail")))
    elif c.kind == "opamp":
        if use_inputs:
            diff("drive", "sink")
            diff("tail", "sink")
        if ratios:
            diff("ccpf", "sink")
            x[..., COLUMNS["sink"]] = 0
        scale("gbw_hz", np.exp(col("tail") - col("ccpf")))
        scale("supply_power_w", np.exp(col("tail")) + 3 * np.exp(col("sink")))
    elif c.kind == "ldo":
        if ratios:
            diff("ccpf", "inp")
    elif c.kind == "bandgap":
        if use_inputs:
            x[..., COLUMNS["rbk"]] += col("biasw")
        if ratios:
            x[..., COLUMNS["biasw"]] = 0
        scale("supply_power_w", np.exp(col("biasw")) + 2 * np.exp(col("branch")))
    else:
        raise ValueError("unknown transfer class")
    if ratios:
        x[..., COLUMNS["vb"]] *= 1.6
    return replace(c, x=x, y=c.y / factor), factor


def pack_conditions(cell, y):
    """Place the other two support PVTs in unused slots, in cyclic order."""
    slots = [cell.metrics.index(m) for m in CRITICAL[cell.kind]]
    free = [i for i in range(y.size(-1)) if i not in slots]
    block = y[..., slots].reshape(-1, 3, y.size(1), len(slots))
    packed = torch.full_like(y, torch.nan)
    for i, columns in enumerate([slots, free[:5], free[5:10]]):
        packed[..., columns] = block.roll(-i, 1).flatten(0, 1)
    return packed


class SiblingGrid(ContextGrid):
    def predict(self, model, cell, pvt, indices, k):
        graph, x, d = self.inputs(cell, pvt, indices)
        x, d = self.norm.inputs(x, d)
        y = self.y[cell[:, None], pvt[:, None], indices[:, :k]]
        visible = pack_conditions(self.cells[0], y) if k else y
        support, scale = self.norm.targets(visible, k)
        return self.norm.decode(model(graph, x, d, support), scale)


def refine(model, recipe, grid, k, checkpoints):
    """Yield the same fitted model at specified steps. Consume each yield before resuming."""
    if not checkpoints or min(checkpoints) <= 0 or not k:
        raise ValueError("expected positive update counts and a support prefix")
    cell = grid.cells[0]
    if not np.all(cell.splits[:k] == "train"):
        raise ValueError("non-training design in the adaptation set")
    fitted = deepcopy(model).eval().requires_grad_(True)
    x, d = grid.norm.inputs(grid.x[0, :, :k], grid.devices[0, :, :k])
    y = grid.y[0, :, :k]
    pvt = torch.arange(3, device=x.device).repeat(4)
    graph = tuple(a.expand(len(pvt), *a.shape[1:]) for a in grid.graph)
    generator = torch.Generator().manual_seed(20261228 + k)
    order = torch.rand((max(checkpoints), 4, k), generator=generator).argsort(-1).to(x.device)
    optimizer = torch.optim.AdamW(fitted.parameters(), lr=recipe.lr, weight_decay=0., fused=x.is_cuda)
    for i, indices in enumerate(order):
        ids = indices.repeat_interleave(3, dim=0)
        batch = (pvt[:, None], ids)
        prefix = k - max(1, k // 4)
        if recipe.prompt in ("mixed", "siblings_mixed", "siblings_joint"):
            prefix = (k // 4, k // 2, prefix, prefix)[i % 4]
        labels = y[batch]
        if recipe.prompt.startswith("siblings"):
            labels = pack_conditions(cell, labels)
            if recipe.prompt != "siblings_joint":
                labels[:, prefix:] = y[batch][:, prefix:]
        targets, _ = grid.norm.targets(labels, prefix)
        pred = fitted(graph, x[batch], d[batch], targets[:, :prefix])
        loss = performance_loss(pred, targets[:, prefix:], targets[:, :prefix],
                                physical=True, objective=recipe.objective)
        optimizer.zero_grad(set_to_none=True)
        loss.backward()
        torch.nn.utils.clip_grad_norm_(fitted.parameters(), 1., error_if_nonfinite=True)
        optimizer.step()
        if i + 1 in checkpoints:
            yield i + 1, fitted


def partition(task, validation_only):
    """Keep the frozen 100-design prefix and only the requested queries."""
    c = task.cell
    support = c.indices("train")
    splits = SPLITS[:1] if validation_only else SPLITS
    ids = np.concatenate([support, *(c.indices(s) for s in splits)])
    if len(support) != max(BUDGETS) or len(set(c.ids[ids])) != len(ids):
        raise ValueError("expected distinct herded support and query designs")
    return subset(c, ids), splits


def physical_scores(c, pred, k, splits):
    rows = []
    for split in splits:
        ref = support_mean(c, 5 if k <= 5 else 10, None, split)
        values = pred[:, c.indices(split) - max(BUDGETS)]
        rows.extend(scores(c, values, split, k, "herding", ref))
    return critical_rows(pd.DataFrame(rows))


def evaluate_recipe(model, held, device, recipe, *, validation_only=True, budgets=BUDGETS, checkpoints=None):
    if model.training or any(p.requires_grad for p in model.parameters()):
        raise ValueError("expected a frozen source model")
    if checkpoints and (not validation_only or tuple(budgets) != (100,) or not recipe.updates):
        raise ValueError("a length sweep requires 100 examples on validation")
    start = monotonic()
    norm = Normalization(recipe.mode, {}, device)
    rows, checks, seconds, fits = [], 0, 0., 0
    grid_type = SiblingGrid if recipe.prompt.startswith("siblings") else ContextGrid
    for task in critical_tasks(held):
        c, splits = partition(task, validation_only)
        converted, weight = relative_sizing(c, recipe.sizing)
        for k in budgets:
            grid = grid_type(converted if k else c, device, norm, Strategy.parse(recipe.view))
            steps = recipe.steps(k)
            before = monotonic()
            path = refine(model, recipe, grid, k, checkpoints or (steps,)) if steps else [(0, model)]
            fits += int(steps > 0)
            for count, active in path:
                if steps:
                    if grid.x.is_cuda:
                        torch.cuda.synchronize(device)
                    seconds += monotonic() - before
                prediction = checked(grid, active, max(BUDGETS), k)[0] * c.unit
                if k:
                    prediction *= weight[:, max(BUDGETS):]
                rows.append(physical_scores(c, prediction, k, splits).assign(updates=count))
                checks += 1
                before = monotonic()
    return pd.concat(rows, ignore_index=True), dict(checks=checks, fits=fits, adapt_seconds=seconds,
                                                    evaluation_seconds=monotonic() - start - seconds)


def local_scores(held, predictor, *, validation_only=True, budgets=BUDGETS[1:]):
    """Use only features and the K shown measurements. Repeat after changing all hidden outcomes."""
    rows, checks, seconds = [], 0, 0.
    maximum = max(BUDGETS)
    for task in critical_tasks(held):
        c, splits = partition(task, validation_only)
        columns = [c.metrics.index(name) for name in CRITICAL[c.kind]]
        for k in budgets:
            if not 0 < k <= maximum:
                raise ValueError("local fit requires support")

            def run(labels):
                return predictor(c.kind, c.x[:, :k], labels[:, :k, columns].copy(), c.x[:, maximum:])

            start = monotonic()
            prediction = run(c.y)
            seconds += monotonic() - start
            hidden = c.y.copy()
            hidden[:, k:] = np.where(np.isfinite(hidden[:, k:]), np.nan, 1e6)
            if not np.array_equal(prediction, run(hidden)) or not np.isfinite(prediction).all():
                raise ValueError("invalid prediction or dependence on hidden query outcomes")
            checks += 1
            padded = np.zeros_like(c.y[:, maximum:])
            padded[..., columns] = prediction
            rows.append(physical_scores(c, padded, k, splits))
    return pd.concat(rows, ignore_index=True), dict(checks=checks, fit_predict_seconds=seconds)


def scorecard(metrics, *, follow_up=False):
    """Display each original-unit comparison separately so a median cannot conceal a miss."""
    from matplotlib.patches import Rectangle
    from anakim.evaluation.figures import INK, MUTED, plt

    labels = {"gm_s": "Transconductance", "gain_db": "Gain", "gbw_hz": "GBW",
              "phase_margin_deg": "Phase margin", "supply_power_w": "Supply power",
              "step_gain": "Step gain", "ref_v": "Reference voltage", "tempco_ppm_c": "Temperature coefficient",
              "line_regulation": "Line regulation", "psrr_1khz_db": "PSRR at 1 kHz",
              "load_regulation_v": "Load regulation", "dropout_v": "Dropout"}
    data = metrics[metrics.split.eq("test") & metrics.support.eq(100)].set_index(
        ["method", "pdk", "category", "metric"], verify_integrity=True)
    columns = [("frozen", "Frozen"), ("adapted", "Fine-tuned"), ("physical", "Circuit fit"), ("hybrid", "Hybrid")]
    if follow_up:
        columns = [*columns[:2], ("hybrid", "Hybrid"), ("hybrid_reference", "Follow-up")]
    fig, ax = plt.subplots(figsize=(15.5, 9.8))
    fig.subplots_adjust(left=.03, right=.98, bottom=.045, top=.87)
    fig.text(.03, .942, "Which metrics pass at 100 examples?", fontsize=21, weight="bold")
    label = "Exploratory follow-up after power and voltage fits" if follow_up else "First seed"
    fig.text(.031, .898, f"Test MAPE (%)  /  R²     •     {label}     •     Green meets both targets on unrounded scores",
             color=MUTED, fontsize=12)
    ax.set_axis_off()
    ax.set_xlim(-2.55, 8.15)
    ax.set_ylim(21.8, -2.1)
    for kit, (pdk, label) in enumerate((("asap7", "ASAP7"), ("freepdk3", "FreePDK3"))):
        offset = 4.15 * kit
        ax.text(offset+2, -1.53, label, weight="bold", ha="center", va="center", fontsize=13)
        for j, (method, title) in enumerate(columns):
            left = offset + j
            ax.text(left + .5, -.53, title, ha="center", va="center", weight="bold", fontsize=11)
            successes = 0
            for group, (kind, category) in enumerate(zip(CRITICAL, ("OTA", "Op-amp", "Bandgap", "LDO"))):
                y = group * 5.2
                if not (kit or j):
                    ax.text(-2.53, y+.5, category, weight="bold", va="center", fontsize=11)
                for i, metric in enumerate(CRITICAL[kind]):
                    row = data.loc[method, pdk, kind, metric]
                    if not (kit or j):
                        ax.text(-1.78, y+i+.5, labels[metric], va="center", color=MUTED, fontsize=10)
                    passed = (row.mape <= 10) and (row.r2 >= .9)
                    successes += int(passed)
                    ax.add_patch(Rectangle((left, y+i), 1., 1., edgecolor="white", linewidth=1.2,
                                           facecolor="#c1ebde" if passed else "#edf2f6"))
                    percent = f"{row.mape:.1f}" if row.mape < 1000 else f"{row.mape:.1e}"
                    r2 = f"{row.r2:.3f}" if row.r2 > -10 else f"{row.r2:.1e}"
                    ax.text(left+.5, y+i+.5, f"{percent} / {r2}", va="center", ha="center", size=9,
                            color="#065342" if passed else INK, weight="bold" if passed else "normal")
            ax.text(left+.5, 21.32, f"{successes} / 20", ha="center", va="center", weight="bold", fontsize=11)
    ax.text(-2.53, 21.32, "MAPE ≤ 10% and R² ≥ 0.9", weight="bold", va="center", fontsize=11)
    return fig
