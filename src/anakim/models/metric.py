"""A single graph Transformer shared across scalar in-context regression tasks."""

import torch
from torch import nn
from torch.nn import functional as F

from anakim.dataset.asap7 import DEVICE_TYPES
from anakim.dataset.endpoints import ALL_PORTS, COORDINATES, PARAMETERS, WIDTHS
from anakim.dataset.focus import CRITICAL
from anakim.dataset.performance import FINAL_TARGETS, SLOTS
from anakim.models.circuit import (CircuitEncoder, DecoderBlock, linear_attention_features, retrieval_features,
                                    support_coordinates, support_stats)

VARIANTS = ("base", "ratio", "kernel", "ratio_kernel", "homogeneous", "causal", "drive")
COLUMNS = {name: j for j, name in enumerate((*PARAMETERS, *WIDTHS))}


def homogeneous_geometry(x, slots, k):
    """Approximate size homogeneity in four source and target circuit classes."""
    raw = x[..., :COORDINATES]
    design = raw.clone()
    classes = x[:, :1, -len(FINAL_TARGETS):]

    def kind(name):
        return classes[..., list(FINAL_TARGETS).index(name)]

    def field(name):
        return raw[..., COLUMNS[name]]

    def factor(category, name, log_value):
        selected = slots == FINAL_TARGETS[category].index(name)
        return selected[..., None] * (kind(category) * log_value)[:, None]

    ota, amp, ref, ldo = (kind(name) for name in ("ota", "opamp", "bandgap", "ldo"))
    tail, sink, bias = field("tail"), field("sink"), field("biasw")
    design[..., COLUMNS["inp"]] -= (ota + amp + ldo) * tail
    design[..., COLUMNS["mir"]] -= (ota + amp + ldo) * tail
    design[..., COLUMNS["tail"]] -= ota * tail + amp * sink
    design[..., COLUMNS["drive"]] -= amp * sink
    design[..., COLUMNS["ccpf"]] -= amp * sink + ldo * field("inp")
    design[..., COLUMNS["sink"]] -= amp * sink
    design[..., COLUMNS["rbk"]] += ref * bias
    design[..., COLUMNS["biasw"]] -= ref * bias
    # Each multiplier is a known function of the input, never a fitted
    # coefficient. Center on support so inverse scaling preserves its range.
    log_weight = sum(factor("ota", m, tail) for m in ("gm_s", "gbw_hz", "supply_power_w"))
    log_weight += factor("opamp", "gbw_hz", tail - field("ccpf"))
    log_weight += factor("opamp", "supply_power_w", (tail.exp() + 3 * sink.exp()).log())
    log_weight += factor("bandgap", "supply_power_w", (bias.exp() + 2 * field("branch").exp()).log())
    weight = (log_weight - log_weight[:, :, :k].mean(-1, keepdim=True)).exp()
    return design, weight.flatten(0, 1).unsqueeze(-1)


def ratio_coordinates(x):
    """Express transistor groups relative to their bias or mirror devices."""
    values = x[..., :COORDINATES]
    present = x[..., COORDINATES:2 * COORDINATES]
    # Log differences encode ratios. For a mirror, Rbias times the
    # reference-device width/length ratio controls the gate bias.
    result = values.clone()
    for name, base in (("inp", "tail"), ("mir", "tail"), ("drive", "sink"), ("sink", "tail"),
                       ("ccpf", "tail"), ("rbk", "biasw"), ("branch", "biasw")):
        i, j = COLUMNS[name], COLUMNS[base]
        adjustment = present[..., i] * present[..., j] * values[..., j]
        result[..., i] += adjustment if name == "rbk" else -adjustment
    return result


def kernel_skip(bias, support, valid):
    """Masked Matérn-5/2 interpolation in standardized transformed units.

    Solve the regularized support systems by batched conjugate gradients.
    Keep the loop length fixed for CUDA graph replay. Each column stops
    updating when its squared residual falls below a relative tolerance.
    """
    k = support.size(1)
    distance = -.125 * (bias[:, 1, :, :k] + 3 * bias[:, 2, :, :k])
    radius = distance.sqrt() * (5**.5 / 1.5)
    kernel = (1 + radius + radius.square() / 3) * (-radius).exp()
    kernel = kernel * valid.transpose(1, 2)
    eye = torch.eye(k, dtype=kernel.dtype, device=kernel.device)
    system = kernel[:, :k] * valid + .001 * eye
    residual = direction = support
    weights = torch.zeros_like(support)
    squared = residual.square().sum(1, keepdim=True)
    threshold = 1e-8 * squared
    for _ in range(min(32, 2 * k)):
        product = system @ direction
        step = squared / (direction * product).sum(1, keepdim=True).clamp_min(1e-20)
        step = step.masked_fill(squared <= threshold, 0.)
        weights = weights + step * direction
        residual = residual - step * product
        updated = residual.square().sum(1, keepdim=True)
        direction = residual + (updated / squared.clamp_min(1e-20)) * direction
        squared = updated
    return kernel[:, k:] @ weights


def drive_distance(graph, devices, k):
    """Compare relative MOS strengths using only independent device sweeps.

    Use the three highest gate biases. A parallel multiplier scales the
    measured current. A compact graph count repeats the device in the mean.
    """
    counts = graph[2] if len(graph) == 5 else graph[0].sum(-1)
    count = counts[:, None, :, None] * devices[:, :1, :, 2:3]
    current = (20 * devices[..., 5:]).sinh().abs() * (3 * devices[..., 1:2]).exp()
    log_drive = current.clamp_min(1.).log()  # currents in pA
    relative = log_drive - (count * log_drive).sum(2, keepdim=True) / count.sum(2, keepdim=True).clamp_min(1)
    variance, mean = torch.var_mean(relative[:, :k], dim=1, correction=0, keepdim=True)
    weight = count * (variance > 1e-8)
    total = weight.sum((2, 3), keepdim=True)
    z = (relative - mean) * variance.clamp_min(1e-8).rsqrt()
    rows = (z.clamp(-5., 5.) * (weight / total.clamp_min(1)).sqrt()).flatten(2)
    norm = rows.square().sum(-1, keepdim=True)
    distance = norm + norm[:, :k].transpose(1, 2) - 2 * rows @ rows[:, :k].transpose(1, 2)
    return distance.clamp_min(0), total.squeeze(-1) > 0


def metric_geometry(coordinates, support, valid, *, drive=None, causal=False):
    """Support-only marginal associations determine a second sizing distance."""
    k = support.size(1)
    x, dimensions = support_coordinates(coordinates, k)
    x = x.clamp(-5., 5.)
    quadratic = x.square() - x[:, :k].square().mean(1, keepdim=True)
    labelled = support.transpose(1, 2) / valid.sum(1, keepdim=True).clamp_min(1)
    slope = labelled @ x[:, :k]
    bend = labelled @ quadratic[:, :k]
    # Retain a uniform component for unseen interactions and unreliable
    # correlations. Tied fields have zero distance at both scales.
    weight = .08 + slope.square() + .25 * bend.square()
    weight = weight / (weight.sum(-1, keepdim=True) - .08 * (x.size(-1) - dimensions)).clamp_min(.08)
    weighted = x * weight.sqrt()
    rows = torch.stack((x / dimensions.sqrt(), weighted), 2).transpose(1, 2)
    norm = rows.square().sum(-1, keepdim=True)
    distance = norm + norm[:, :, :k].transpose(-1, -2) - 2 * rows @ rows[:, :, :k].transpose(-1, -2)
    plain, adaptive = distance.clamp_min(0).unbind(1)
    if drive is not None:
        current, varying = drive
        plain = torch.where(varying, .5 * (plain + current), plain)
    bias = torch.stack((torch.zeros_like(plain), -2 * plain, -2 * adaptive, -8 * adaptive), dim=1)
    bias = F.pad(bias, (0, coordinates.size(1) - k), value=-torch.inf)
    bias.diagonal(dim1=-2, dim2=-1).zero_()
    if causal:
        # Keep the same support-set normalization. Only attention changes.
        bias[:, :, :k, :k].masked_fill_(torch.ones(k, k, dtype=torch.bool, device=x.device).triu(1), -torch.inf)
    features = torch.cat((x, quadratic, x * slope, quadratic * bend), -1)
    local = retrieval_features(bias, support, valid)
    linear = linear_attention_features(x, support, valid)
    hints = F.pad(torch.cat((linear, local), -1), (0, 0, k, 0))
    return torch.cat((features, hints), -1), bias


class MetricRegressor(nn.Module):
    """Share one scalar readout and all hidden layers across outputs and categories."""

    def __init__(self, features, width, metrics=2, layers=4, variant="base"):
        super().__init__()
        if variant not in VARIANTS:
            raise ValueError("unknown metric architecture")
        self.ratios = variant in ("ratio", "ratio_kernel")
        self.kernel = variant in ("kernel", "ratio_kernel")
        self.homogeneous = variant == "homogeneous"
        self.causal = variant == "causal"
        self.drive = variant == "drive"
        # Scale the input projection once, before attention. Zero-shot stays unchanged.
        self.prior_gain = 1.
        self.center_prior = False
        self.n_coordinates = COORDINATES
        self.metrics = metrics
        self.graph = CircuitEncoder(len(ALL_PORTS), len(DEVICE_TYPES))
        self.design = nn.Sequential(nn.Linear(features + 32, width), nn.SiLU(), nn.Linear(width, width))
        self.geometry = nn.Linear(4 * COORDINATES + 8 + int(self.kernel), width, bias=False)
        self.example = nn.Sequential(nn.Linear(6, 64), nn.SiLU(), nn.Linear(64, width))
        self.slot = nn.Embedding(SLOTS, width)
        self.blocks = nn.ModuleList(DecoderBlock(width) for _ in range(layers))
        self.readout = nn.Sequential(nn.LayerNorm(width), nn.Linear(width, 1))
        # The held-out requests depend on category and never on the validity
        # of the answers. Other categories default to their first five outputs.
        slots = [[names.index(m) for m in CRITICAL.get(kind, names[:5])] for kind, names in FINAL_TARGETS.items()]
        self.register_buffer("requested", torch.tensor(slots, dtype=torch.long))

    def zero_shot(self, inputs):
        """Evaluate all slot conditions jointly when there are no examples."""
        h = self.design(inputs)
        allowed = torch.eye(h.size(1), device=h.device, dtype=torch.bool)
        for block in self.blocks:
            h = block(h, allowed)
        return self.readout(F.silu(h.unsqueeze(2) + self.slot.weight.to(h.dtype))).squeeze(-1).float()

    def forward(self, graph, x, devices, support, *, sizing_only=False, requested=None):
        b, n = x.shape[:2]
        k = support.size(1)
        inputs = torch.cat((x, self.graph(graph, devices)), -1)
        if not k:
            return self.zero_shot(inputs)

        if self.training:
            # The training sampler has already masked all but these slots.
            slots = support.isfinite().any(1).float().topk(self.metrics).indices
        elif requested is not None:
            slots = requested
        else:
            category = x[:, 0, -len(FINAL_TARGETS):].argmax(-1)
            slots = self.requested[category]
        m = slots.size(1)
        labels = support.transpose(1, 2).gather(1, slots[..., None].expand(-1, -1, k)).reshape(b * m, k, 1)
        coordinates = ratio_coordinates(x) if self.ratios else x[..., :COORDINATES]
        with torch.autocast(x.device.type, enabled=False):
            if self.homogeneous:
                coordinates, weight = homogeneous_geometry(x, slots, k)
                labels = (labels.sinh() / weight[:, :k]).asinh()
            valid = labels.isfinite()
            mean, scale = support_stats(labels)
            raw = labels.masked_fill(~valid, 0.)
            residual = (raw - mean) * valid / scale
            drive = None
            if self.drive:
                drive = tuple(t.repeat_interleave(m, 0) for t in drive_distance(graph, devices, k))
            features, bias = metric_geometry(coordinates.repeat_interleave(m, 0), residual, valid,
                                             drive=drive, causal=self.causal)
            prior = 0.
            if self.kernel:
                prior = kernel_skip(bias, residual, valid)
                features = torch.cat((features, F.pad(prior, (0, 0, k, 0))), -1)
            context = torch.cat((residual, residual.abs(), raw.asinh(), raw.sign(),
                                 valid.float(), torch.ones_like(raw)), -1)
            context = F.pad(context, (0, 0, 0, n - k))

        # Keep sizing geometry visible when masking the circuit prior.
        physical = self.design(inputs).repeat_interleave(m, 0)
        physical = physical + .15 * self.slot(slots.flatten())[:, None].to(physical.dtype)
        if self.center_prior:
            physical = physical - physical[:, :k].mean(1, keepdim=True)
        if self.prior_gain != 1.:
            physical = physical * self.prior_gain
        if self.training:
            physical = physical * (torch.rand(b * m, 1, 1, device=x.device) > .5)
        elif sizing_only:
            physical = torch.zeros_like(physical)
        h = physical + self.geometry(features) + self.example(context)
        for block in self.blocks:
            h = block(h, bias)
        estimate = (self.readout(h[:, k:]).float() + prior) * scale + mean
        if self.homogeneous:
            estimate = (estimate.sinh() * weight[:, k:]).asinh()
        estimate = estimate.reshape(b, m, n - k).transpose(1, 2)
        result = estimate.new_zeros(b, n - k, SLOTS).scatter(2, slots[:, None].expand(-1, n - k, -1), estimate)
        if not self.training:
            # A completely missing support column uses the separately trained
            # zero-example computation. No query outcome is available here.
            result = torch.where(support.isfinite().any(1, keepdim=True), result, self.zero_shot(inputs[:, k:]))
        return result
