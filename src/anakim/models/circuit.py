"""Permutation-invariant graph encoding and a prefix-masked numerical decoder."""

import torch
from torch import Tensor, nn
from torch.nn import functional as F

from anakim.dataset.transfer import PARAMS, PINS, PORTS, SIZES, TYPES

BACKBONES = ("spline", "retrieval", "linear_attention", "anchored", "gated")


def configure_backbone(model, name):
    """Choose an attention prior or extra feature stream before optimization."""
    if name == "base":
        return model
    if name not in BACKBONES or not model.numeric_only or not model.relative or model.backbone != "base":
        raise ValueError("expected a fresh numeric graph regressor and a known backbone")
    model.backbone = name
    if name == "anchored":
        model.distance_attention = True
        return model
    width, slots = model.readout[-1].in_features, model.readout[-1].out_features
    if name == "gated":
        for block in model.blocks:
            block.gate = nn.Linear(width, 4)
            nn.init.zeros_(block.gate.weight)
            nn.init.zeros_(block.gate.bias)
            block.log_scale = nn.Parameter(torch.full((4, 1, 1), (width // 4)**.5).log())
        return model
    size = {"spline": 6 * model.n_coordinates, "retrieval": 6 * slots, "linear_attention": 2 * slots}
    model.extra = nn.Linear(size[name], width, bias=False)
    return model


class CircuitEncoder(nn.Module):
    """Pass device messages to nets and back through separate terminal roles."""

    def __init__(self, ports: int = len(PORTS), device_types: int = len(TYPES)) -> None:
        super().__init__()
        self.net = nn.Linear(len(PINS) * device_types + ports, 16)
        self.device = nn.Linear(16 * len(PINS) + device_types, 32)
        self.binding = nn.Linear(8, 32)
        self.pool = nn.Sequential(nn.SiLU(), nn.Linear(32, 32), nn.SiLU())

    def forward(self, graph: tuple[Tensor, ...], devices: Tensor) -> Tensor:
        # Static graph per task. Bind independent device features per design afterwards.
        types, pins, *compact, ports = graph
        b, d, r, n = pins.shape
        if compact:
            counts, messages = compact
        else:
            counts = types.sum(-1)
            messages = pins.transpose(1, 3).reshape(b, n * r, d) @ types
        nets = F.silu(self.net(torch.cat((messages.reshape(b, n, -1), ports), -1)))
        neighbors = (pins.reshape(b, d * r, n) @ nets).reshape(b, d, -1)
        static = self.device(torch.cat((types, neighbors), -1))
        tokens = self.pool(static[:, None] + self.binding(devices))
        valid = counts[:, None, :, None]
        return (tokens * valid).sum(2) / valid.sum(2).sqrt()


class DecoderBlock(nn.Module):
    def __init__(self, width: int) -> None:
        super().__init__()
        self.qkv = nn.Sequential(nn.LayerNorm(width), nn.Linear(width, width * 3))
        self.out = nn.Linear(width, width)
        self.gate = None
        self.ff = nn.Sequential(nn.LayerNorm(width), nn.Linear(width, 3 * width),
                                nn.GELU(), nn.Linear(3 * width, width))

    def forward(self, x: Tensor, allowed: Tensor) -> Tensor:
        b, n, w = x.shape
        normalized = self.qkv[0](x)
        q, k, v = self.qkv[1](normalized).view(b, n, 3, 4, w // 4).permute(2, 0, 3, 1, 4)
        if self.gate is None:
            update = F.scaled_dot_product_attention(q, k, v, attn_mask=allowed)
        else:
            # Normalize each head within a single row. Only the masked
            # attention can mix rows. The sigmoid starts at unit gain.
            q = (F.normalize(q.float(), dim=-1) * self.log_scale.exp()).to(v.dtype)
            k = F.normalize(k.float(), dim=-1).to(v.dtype)
            update = F.scaled_dot_product_attention(q, k, v, attn_mask=allowed, scale=1.)
            gates = self.gate(normalized).sigmoid().transpose(1, 2).unsqueeze(-1)
            update = update * (2 * gates)
        x = x + self.out(update.transpose(1, 2).reshape(b, n, w))
        return x + self.ff(x)


def support_stats(support: Tensor) -> tuple[Tensor, Tensor]:
    """Per-slot support statistics with a unit fallback where no labels are visible."""
    mask = torch.isfinite(support)
    labels = torch.where(mask, support, 0.)
    count = mask.sum(1, keepdim=True).clamp_min(1)
    mean = labels.sum(1, keepdim=True) / count
    variance = ((labels - mean) * mask).square().sum(1, keepdim=True) / count
    return mean, torch.where(mask.any(1, keepdim=True), (variance + 1e-6).sqrt(), 1.)


def support_coordinates(coordinates: Tensor, k: int) -> tuple[Tensor, Tensor]:
    """Standardize sizing on the measured prefix. Ignore constant and padded fields."""
    x = coordinates.float()
    var, mean = torch.var_mean(x[:, :k], dim=1, correction=0, keepdim=True)
    varying = var > 1e-8
    z = (x - mean) * varying * var.clamp_min(1e-8).rsqrt()
    return z, varying.sum(-1, keepdim=True).clamp_min(1)


def distance_bias(coordinates: Tensor, k: int, allowed: Tensor, *, anchored: bool = False) -> Tensor:
    """Gaussian attention priors at three length scales and one unrestricted head.

    Estimate scale on the prefix only. Distances to any other query are masked.
    Tied coordinates (including padding) carry no weight.
    """
    with torch.autocast(coordinates.device.type, enabled=False):
        z, dimensions = support_coordinates(coordinates, k)
        prefix = z[:, :k]
        norm = z.square().sum(-1, keepdim=True)
        squared = norm + norm[:, :k].transpose(1, 2) - 2 * (z @ prefix.transpose(1, 2))
        distance = squared.clamp_min(0) / dimensions
        if anchored:
            # Let the nearest example compete with the query's unpenalized
            # self logit. Relative logits among examples stay unchanged.
            query = distance[:, k:]
            distance = torch.cat((distance[:, :k], query - query.amin(-1, keepdim=True)), 1)
        bias = F.pad(distance, (0, z.size(1) - k))
        bias.diagonal(dim1=1, dim2=2).zero_()
        # A separate constant per head, with no new trainable parameters.
        weights = torch.arange(4, device=z.device, dtype=z.dtype)
        weights = torch.where(weights == 0, 0., -0.5 * 4 ** (weights - 1))
        return (bias[:, None] * weights[:, None, None]).masked_fill(~allowed, -torch.inf)


def spline_features(z: Tensor) -> Tensor:
    """Six continuous ramps per coordinate across ±2.4 support deviations."""
    left = torch.arange(-3, 3, device=z.device, dtype=z.dtype)
    ramps = (1.25 * z.unsqueeze(-1) - left).clamp(0, 1)
    return (ramps - (-left).clamp(0, 1)).flatten(2)


def retrieval_features(bias: Tensor, values: Tensor, visible: Tensor) -> Tensor:
    """Query-local mean, dispersion and observed mass at two Gaussian widths."""
    k = values.size(1)
    weights = bias[:, 2:, k:, :k].softmax(-1)
    moments = torch.cat((values, values.square(), visible.float()), -1)
    first, second, mass = (weights @ moments[:, None]).chunk(3, -1)
    denom = mass.clamp_min(1e-7)
    mean = first / denom
    std = (second / denom - mean.square()).clamp_min(0).sqrt()
    return torch.cat((mean, std, mass), -1).transpose(1, 2).flatten(2)


def linear_attention_features(z: Tensor, values: Tensor, visible: Tensor) -> Tensor:
    """One and four steps of linear attention with masked residual feedback.

    The largest absolute row sum bounds the squared spectral norm of the
    support matrix, even when a metric uses only a subset of the rows.
    """
    k = values.size(1)
    x, query = z[:, :k], z[:, k:]
    xt = x.transpose(1, 2)
    bound = (xt @ x).abs().sum(-1).amax(-1, keepdim=True).unsqueeze(-1)
    attention = xt / bound.clamp_min(1.)
    coeff = attention @ values
    first = query @ coeff
    for _ in range(3):
        coeff = coeff + attention @ ((values - x @ coeff) * visible)
    return torch.cat((first, query @ coeff), -1)


class CircuitRegressor(nn.Module):
    """Each query attends to the measured prefix and itself. No query labels enter."""

    def __init__(self, features: int, width: int = 128, layers: int = 4, relative: bool = False,
                 *, ports: int = len(PORTS), coordinates: int = len(PARAMS) + len(SIZES),
                 outputs: int = 4, numeric_only: bool = False, device_types: int = len(TYPES)) -> None:
        super().__init__()
        self.relative = relative
        self.numeric_only = numeric_only
        self.distance_attention = False
        self.backbone = "base"
        self.extra = None
        self.n_coordinates = coordinates
        self.graph = CircuitEncoder(ports, device_types)
        self.design = nn.Sequential(nn.Linear(features + 32, width), nn.SiLU(), nn.Linear(width, width))
        self.example = nn.Linear((3 if relative else 2) * outputs + 1, width)
        self.blocks = nn.ModuleList(DecoderBlock(width) for _ in range(layers))
        self.readout = nn.Sequential(nn.LayerNorm(width), nn.Linear(width, outputs))

    def coordinates(self, inputs: Tensor, k: int) -> Tensor:
        """Apply one coordinate change to the whole episode, including its queries."""
        split = self.n_coordinates
        a, context = inputs[..., :split], inputs[..., split:]
        if self.training:
            draw = torch.rand((len(a), 1, 1), device=a.device)
            scale = 1 + torch.randn_like(a[:, :1]) * .2 * (draw < .75)
            shift = torch.randn_like(a[:, :1]) * .35 * (draw < .8)
            a = a * scale + shift
            # Make support useful even when topology and device signatures identify a source task.
            context = context * (draw > .65)
        return torch.cat((a - .75 * a[:, :k].mean(1, keepdim=True), context), -1)

    def forward(self, graph: tuple[Tensor, ...], x: Tensor, devices: Tensor, support: Tensor,
                *, sizing_only: bool = False) -> Tensor:
        # x and devices contain support followed by one or more independent queries.
        b, n, _ = x.shape
        k = support.size(1)
        inputs = torch.cat((x, self.graph(graph, devices)), -1)
        if self.relative and k:
            inputs = self.coordinates(inputs, k)
        if sizing_only:
            # Reuse the context dropout from supported pretraining tasks.
            if self.training or not self.relative or not k:
                raise ValueError("sizing-only inference requires a supported relative task")
            inputs = F.pad(inputs[..., :self.n_coordinates], (0, inputs.size(-1) - self.n_coordinates))
        design = self.design(inputs)
        visible = torch.isfinite(support)
        labels = torch.where(visible, support, 0.)
        count = visible.sum(1, keepdim=True).clamp_min(1)
        mean = labels.sum(1, keepdim=True) / count
        scale = torch.ones_like(mean)
        if self.numeric_only:
            mean, scale = support_stats(support)
        elif self.relative and k:
            centered = (labels - mean) * visible
            floor = .001 if support.size(-1) == 1 else .15
            scale = (centered.square().sum(1, keepdim=True) / count + floor**2).sqrt()
        values = torch.cat((labels, (labels - mean) * visible / scale), -1) if self.relative else labels
        context = torch.cat((values, visible.float(), x.new_ones(b, k, 1)), -1)
        tokens = design + self.example(F.pad(context, (0, 0, 0, n - k)))
        allowed = torch.eye(n, dtype=torch.bool, device=x.device)
        allowed[:, :k] = True
        coordinates = x[..., :self.n_coordinates]
        if k and (self.distance_attention or self.backbone == "retrieval"):
            bias = distance_bias(coordinates, k, allowed, anchored=self.backbone == "anchored")
            if self.distance_attention:
                allowed = bias
        if k and self.extra is not None:
            with torch.autocast(x.device.type, enabled=False):
                residuals = values[..., support.size(-1):]
                if self.backbone == "retrieval":
                    features = retrieval_features(bias, residuals, visible)
                else:
                    z, _ = support_coordinates(coordinates, k)
                    if self.backbone == "spline":
                        features = spline_features(z)
                    else:
                        features = linear_attention_features(z, residuals, visible)
            tokens = tokens + F.pad(self.extra(features), (0, 0, n - features.size(1), 0))
        for block in self.blocks:
            tokens = block(tokens, allowed)
        # Regress deviations from the measured support mean in transformed units.
        z = self.readout(tokens[:, k:]).float()
        if self.numeric_only:
            return z * scale + mean
        return torch.cat((z[..., :3] * scale[..., :3] + mean[..., :3], z[..., 3:]), -1)
