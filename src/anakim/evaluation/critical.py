"""Critical-output transfer with fixed weights or independent, support-only updates."""

from copy import deepcopy
from dataclasses import dataclass
import time

import numpy as np
import pandas as pd
import torch

from anakim.dataset.focus import critical_rows, critical_tasks
from anakim.dataset.joint import SPLITS
from anakim.dataset.transfer import BUDGETS
from anakim.evaluation.accuracy import passes
from anakim.evaluation.joint import checked, subset
from anakim.evaluation.paired import EvaluationGrid, scores
from anakim.evaluation.performance import support_mean
from anakim.models.circuit import support_coordinates
from anakim.training.joint import transform
from anakim.training.transfer import performance_loss

# Each update uses four random splits of K, shared across the three PVTs.
ADAPTATION = {"readout": (16, 2e-4), "full": (16, 1e-5), "full64": (64, 1e-5),
              "proportional": (64, 1e-5), "scratch": (16, 2e-4)}
VIEWS = ("sizing", "permutation", "neighbors", "bounded")


@dataclass(frozen=True)
class Strategy:
    tuning: str = "frozen"
    views: tuple[str, ...] = ()

    @classmethod
    def parse(cls, text):
        tokens = text.split("+")
        tuning = tokens.pop(0) if tokens[0] in ADAPTATION else "frozen"
        if tokens == ["direct"] and tuning == "frozen":
            tokens = []
        if len(tokens) != len(set(tokens)) or set(tokens) - set(VIEWS):
            raise ValueError(f"unknown or duplicate strategy in {text}")
        return cls(tuning, tuple(tokens))


def bound_by_support(prediction, support):
    """Test restricting extrapolation only in columns with at least three measurements."""
    if not support.size(1):
        return prediction
    ok = support.isfinite()
    low = support.masked_fill(~ok, torch.inf).amin(1, keepdim=True)
    high = support.masked_fill(~ok, -torch.inf).amax(1, keepdim=True)
    return torch.where(ok.sum(1, keepdim=True) >= 3, prediction.clamp(min=low, max=high), prediction)


def nearest_context(model, norm, graph, x, d, y, count=20):
    """Retrieve the closest measured designs separately for each query in a fixed budget."""
    b, k = y.shape[:2]
    q = x.size(1) - k
    z, _ = support_coordinates(x[..., :model.n_coordinates], k)
    dist = torch.cdist(z[:, k:], z[:, :k])
    prefix = dist.argsort(stable=True)[..., :count]
    query = torch.arange(k, k + q, device=x.device).expand(b, -1)
    order = torch.cat((prefix, query[..., None]), -1).reshape(b * q, count + 1)
    tasks = torch.arange(b, device=x.device).repeat_interleave(q)
    predictions = []
    for cells, ids in zip(tasks.split(128), order.split(128)):
        g = tuple(a[cells] for a in graph)
        visible = y[cells[:, None], ids[:, :count]]
        support, scale = norm.targets(visible, count)
        features, devices = x[cells[:, None], ids], d[cells[:, None], ids]
        predictions.append(norm.decode(model(g, features, devices, support), scale))
    return torch.cat(predictions).view(b, q, -1)


class ContextGrid(EvaluationGrid):
    """Apply deterministic views to the same five supported metrics, with no query-dependent fit."""

    def __init__(self, cell, device, norm, strategy):
        super().__init__([cell], device, norm)
        self.views = strategy.views
        rng = torch.Generator().manual_seed(20261228)
        self.orders = []
        if "permutation" in self.views:
            for _ in range(3):
                order = torch.randperm(self.y.size(-1), generator=rng, device="cpu").to(device)
                self.orders.append((order, order.argsort()))

    def predict(self, model, cell, pvt, indices, k):
        graph, x, d = self.inputs(cell, pvt, indices)
        x, d = self.norm.inputs(x, d)
        y = self.y[cell[:, None], pvt[:, None], indices[:, :k]]
        support, scale = self.norm.targets(y, k)
        pred = model(graph, x, d, support)
        if k:
            if self.orders:
                for order, inverse in self.orders:
                    pred = pred + model(graph, x, d, support[..., order])[..., inverse]
                pred = pred / (1 + len(self.orders))
            if "sizing" in self.views:
                pred = torch.lerp(pred, model(graph, x, d, support, sizing_only=True), .5)
            if "neighbors" in self.views and k > 20:
                local = nearest_context(model, self.norm, graph, x, d, y)
                local = transform(local, "signed_log") if scale is None else torch.asinh(local / scale)
                pred = torch.lerp(pred, local.float(), .5)
            if "bounded" in self.views:
                pred = bound_by_support(pred, support)
        return self.norm.decode(pred, scale)


def random_model(job, width, device):
    """Match the selected graph's initialization before pretraining."""
    with torch.random.fork_rng(devices=[]):
        torch.random.default_generator.manual_seed(job.seed)
        return job.model(width).eval().requires_grad_(False).to(device)


def adapt(model, job, norm, mode, graph, x, devices, y):
    """Train a fresh copy on K designs. No validation or test tensors enter this function."""
    k = y.size(1)
    if mode not in ADAPTATION or x.size(1) != k or devices.size(1) != k or y.size(0) != 3 or k < 2:
        raise ValueError("expected only supported designs at all three conditions")
    fitted = random_model(job, x.size(-1), x.device) if mode == "scratch" else deepcopy(model)
    # Keep stochastic source augmentation disabled even when computing gradients.
    fitted.eval().requires_grad_(mode != "readout")
    if mode == "readout":
        fitted.readout[-1].requires_grad_(True)
    parameters = [p for p in fitted.parameters() if p.requires_grad]
    steps, lr = ADAPTATION[mode]
    if mode == "proportional":
        steps = max(1, round(steps * k / max(BUDGETS)))
    optimizer = torch.optim.AdamW(parameters, lr=lr, weight_decay=0.)
    generator = torch.Generator().manual_seed(20261228 + k)
    order = torch.rand((steps, 4, k), generator=generator).argsort(-1).to(x.device)
    prefix = k - max(1, k // 4)
    pvt = torch.arange(3, device=x.device).repeat(4)
    graph = tuple(a.expand(len(pvt), *a.shape[1:]) for a in graph)
    x, devices = norm.inputs(x, devices)
    for indices in order:
        ids = indices.repeat_interleave(3, dim=0)
        batch = (pvt[:, None], ids)
        labels, _ = norm.targets(y[batch], prefix)
        optimizer.zero_grad(set_to_none=True)
        prediction = fitted(graph, x[batch], devices[batch], labels[:, :prefix])
        loss = performance_loss(prediction, labels[:, prefix:], labels[:, :prefix],
                                physical=job.method == "distance_physical", objective=job.objective)
        loss.backward()
        torch.nn.utils.clip_grad_norm_(parameters, 1., error_if_nonfinite=True)
        optimizer.step()
    return fitted.eval().requires_grad_(False), sum(p.numel() for p in parameters)


def evaluate_strategy(model, job, norm, held, device, strategy, *, validation_only=True, budgets=BUDGETS):
    """Score frozen ICL first. Each adapted model belongs to one topology, kit and K."""
    if model.training or any(p.requires_grad for p in model.parameters()):
        raise ValueError("expected a frozen base model")
    start = time.monotonic()
    rows, checks, fits, params, seconds = [], 0, 0, 0, 0.
    maximum = max(budgets)
    splits = SPLITS[:1] if validation_only else SPLITS
    for task in critical_tasks(held):
        c = task.cell
        support = c.indices("train")[:maximum]
        ids = np.concatenate([support, *(c.indices(s) for s in splits)])
        if len(support) != maximum or len(set(c.ids[ids])) != len(ids):
            raise ValueError("overlapping or incomplete herded partition")
        cell = subset(c, ids)
        grid = ContextGrid(cell, device, norm, strategy)
        for k in budgets:
            active = model
            if not k and strategy.tuning == "scratch":
                active = random_model(job, grid.x.size(-1), device)
            if k and strategy.tuning != "frozen":
                before = time.monotonic()
                active, params = adapt(model, job, norm, strategy.tuning, grid.graph,
                                       grid.x[0, :, :k], grid.devices[0, :, :k], grid.y[0, :, :k])
                if grid.x.is_cuda:
                    torch.cuda.synchronize(device)
                seconds += time.monotonic() - before
                fits += 1
            pred = checked(grid, active, maximum, k)[0] * cell.unit
            checks += 1
            for split in splits:
                ref = support_mean(c, 5 if k <= 5 else 10, None, split)
                values = pred[:, cell.indices(split) - maximum]
                rows.extend(scores(cell, values, split, k, "herding", ref))
            del active
    return critical_rows(pd.DataFrame(rows)), dict(checks=checks, fits=fits, updated_parameters=params,
                adapt_seconds=seconds, evaluation_seconds=time.monotonic() - start - seconds)


def budget_table(rows):
    """First observed success and first budget passing at every larger tested K."""
    keys = ["method", "category", "topology", "metric", "unit"]
    test = rows[rows.split.eq("test")].copy()
    test["success"] = passes(test)
    by_kit = test.pivot(index=[*keys, "pdk"], columns="support", values="success")
    if (list(by_kit) != list(BUDGETS) or by_kit.isna().any().any()
            or by_kit.groupby(level=keys).size().ne(2).any()):
        raise ValueError("budget curves must cover both kits and all support counts")
    both = by_kit.groupby(level=keys).all().assign(pdk="both").set_index("pdk", append=True)
    table = pd.concat([by_kit, both]).sort_index()
    sustained = table.iloc[:, ::-1].cummin(axis=1).iloc[:, ::-1]
    result = table.add_prefix("pass_at_")
    for name, data in (("first_pass", table), ("sustained_from", sustained)):
        result[name] = data.idxmax(axis=1).where(data.any(axis=1)).astype("Int64")
    return result.reset_index()


def transfer_figure(curves, local):
    """Compare the same 40 critical metrics on the test designs at positive budgets."""
    from anakim.evaluation.figures import Line2D, MUTED, plt, style
    from matplotlib.ticker import MaxNLocator, ScalarFormatter

    data = curves[curves.pdk.eq("both") & curves.split.eq("test") & curves.support.gt(0)]
    tab = local[local.method.eq("tabpfn") & local.split.eq("test")]
    keys = ["method", "support"]
    if not tab.scored.eq(tab.measured).all() or tab.groupby(keys).size().ne(data.triples.iloc[0]).any():
        raise ValueError("incomplete TabPFN control")
    tab = tab.assign(passed=tab.mape.le(10) & tab.r2.ge(.9)).groupby(keys).agg(
        median_mape=("mape", "median"), median_r2=("r2", "median"), passed=("passed", "sum")).reset_index()
    methods = [("control", "Graph control", "#718398"), ("frozen", "Selected frozen", "#007971"),
               ("adapted", "Fine-tuned", "#b65325"), ("tabpfn", "TabPFN v2", "#6755ad")]
    fig, axes = plt.subplots(1, 3, figsize=(13, 5))
    fig.subplots_adjust(left=.061, right=.97, top=.66, bottom=.18, wspace=.24)
    fig.text(.034, .907, "Transfer on five critical metrics per circuit", size=19, weight="bold")
    fig.text(.035, .84, "Four held-out circuits   /   ASAP7 and FreePDK3   /   3,696 test designs   /   First seed",
             size=11, color=MUTED)
    handles = [Line2D([], [], color=c, label=label, marker="o", lw=2, ms=5) for _, label, c in methods]
    fig.legend(handles=handles, frameon=False, loc="center left", bbox_to_anchor=(.027, .768), ncol=4)
    for ax, (metric, title) in zip(axes, [("median_mape", "Median MAPE (%)"), ("median_r2", "Median R²"),
                                          ("passed", "Meeting both goals out of 40")]):
        ax.set_title(title, loc="left", pad=9, weight="bold", fontsize=11)
        for key, _, color in methods:
            frame = tab if key == "tabpfn" else data[data.method.eq(key)]
            series = frame.sort_values("support")
            ax.plot(series.support, series[metric], color=color, lw=2, ms=4.5, marker="o")
        ax.set_xscale("log")
        ax.set_xticks(BUDGETS[1:], [str(k) for k in BUDGETS[1:]])
        ax.set_xlabel("Support designs per circuit and kit", labelpad=8)
        style(ax)
        if metric == "passed":
            ax.set_ylim(bottom=0)
            ax.yaxis.set_major_locator(MaxNLocator(5, integer=True))
        else:
            ax.axhline(10 if metric == "median_mape" else .9, color=MUTED, ls=":", lw=1.2)
            if metric == "median_mape":
                ax.set_yscale("log")
                ax.set_yticks([10, 20, 50, 100, 200, 500])
                ax.yaxis.set_major_formatter(ScalarFormatter())
                ax.minorticks_off()
    return fig
