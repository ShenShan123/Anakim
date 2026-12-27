"""Topology-free Transformer controls for the joint performance benchmark."""

import torch
from torch import nn
from torch.nn import functional as F

from anakim.dataset.encoding import BINDINGS, BINDING_DIM
from anakim.dataset.endpoints import COORDINATES
from anakim.dataset.performance import SLOTS
from anakim.models.circuit import DecoderBlock, support_stats

PVT = 7
SMALL = 32
LATENTS = 4
GROUPS = 4


def labels(support, n):
    """One value, standardized value and availability bit per visible metric."""
    mean, scale = support_stats(support)
    visible = torch.isfinite(support)
    y = torch.where(visible, support, 0.)
    values = torch.stack((y, (y - mean) * visible / scale, visible.float()), -1)
    return F.pad(values, (0, 0, 0, 0, 0, n - support.size(1))), mean, scale


def inputs(x, devices, k):
    """Apply availability before normalization, using the support prefix only."""
    values, present = x[..., :COORDINATES], x[..., COORDINATES:2 * COORDINATES].bool()
    values = values.masked_fill(~present, 0.)
    if k:
        values = values - .75 * values[:, :k].mean(1, keepdim=True)
    valid = devices[..., 2] > 0
    return values, present, devices.masked_fill(~valid[..., None], 0.), valid


class ScratchTabPFN(nn.Module):
    """Upstream TabPFN v2 axial layers, initialized randomly, with circuit feature groups."""

    def __init__(self, features, width, layers=4, *, heads=4):
        super().__init__()
        from tabpfn.architectures.base.config import ModelConfig
        from tabpfn.architectures.base.layer import PerFeatureEncoderLayer

        config = ModelConfig(max_num_classes=0, num_buckets=0, emsize=width, nhead=heads, nlayers=layers)
        self.sizing = nn.Linear(2 * COORDINATES, width)
        self.pvt = nn.Linear(features - 2 * COORDINATES, width)
        self.binding = nn.Linear(BINDINGS * BINDING_DIM, width)
        self.y = nn.Linear(3 * SLOTS + 1, width)
        self.prior = nn.Parameter(torch.randn(1, 1, GROUPS, width) * .02)
        self.blocks = nn.ModuleList(
            PerFeatureEncoderLayer(config=config, dim_feedforward=4 * width, activation="gelu")
            for _ in range(layers))
        self.readout = nn.Linear(width, SLOTS)

    def forward(self, graph, x, devices, support):
        b, n, _ = x.shape
        k = support.size(1)
        values, present, devices, _ = inputs(x, devices, k)
        metrics, mean, scale = labels(support, n)
        flag = F.pad(x.new_ones(b, k, 1), (0, 0, 0, n - k))
        state = torch.stack((self.sizing(torch.cat((values, present.float()), -1)),
                             self.pvt(x[..., 2 * COORDINATES:]), self.binding(devices.flatten(2)),
                             self.y(torch.cat((metrics.flatten(2), flag), -1))), 2)
        if not k:
            # A trainable, label-free prior row avoids the upstream cache-only k=0 path.
            state = torch.cat((self.prior.to(state).expand(b, -1, -1, -1), state), 1)
        for layer in self.blocks:
            state = layer(state, single_eval_pos=max(k, 1))
        return self.readout(state[:, max(k, 1):, -1]).float() * scale + mean


class TokenTransformer(nn.Module):
    """Encode source and measured metric tokens per row, then decode one token per output."""

    def __init__(self, features, width, layers=4):
        super().__init__()
        fields = COORDINATES + PVT
        self.offset = nn.Parameter(torch.randn(fields, SMALL) * .1)
        self.slope = nn.Parameter(torch.randn(fields, SMALL) * .1)
        self.bench = nn.Linear(features - 2 * COORDINATES - PVT, SMALL)
        self.binding = nn.Linear(BINDING_DIM, SMALL)
        self.target = nn.Parameter(torch.randn(SLOTS, SMALL) * .1)
        self.measured = nn.Linear(3, SMALL)
        self.pool = nn.Parameter(torch.randn(LATENTS, SMALL))
        self.project = nn.Linear(LATENTS * SMALL, width)
        self.blocks = nn.ModuleList(DecoderBlock(width) for _ in range(layers))
        self.memory = nn.Sequential(nn.LayerNorm(width), nn.Linear(width, LATENTS * SMALL))
        self.readout = nn.Sequential(nn.LayerNorm(SMALL), nn.Linear(SMALL, 1))

    def forward(self, graph, x, devices, support):
        b, n, _ = x.shape
        k = support.size(1)
        values, present, devices, active = inputs(x, devices, k)
        context = x[..., 2 * COORDINATES:]
        scalars = torch.cat((values, context[..., :PVT]), -1)
        fields = self.offset + self.slope * scalars[..., None]
        bench = self.bench(context[..., PVT:]).unsqueeze(2)
        metrics, mean, scale = labels(support, n)
        measured = self.target + self.measured(metrics)
        tokens = torch.cat((fields, bench, self.binding(devices), measured), dim=2)
        available = torch.cat((F.pad(present, (0, PVT + 1), value=True), active, metrics[..., 2].bool()), -1)
        # Cross-attention within each design. Absent fields and unmeasured targets are invisible.
        pooled = F.scaled_dot_product_attention(self.pool.expand(b, n, -1, -1), tokens, tokens,
                                                attn_mask=available.unsqueeze(2))
        rows = self.project(pooled.flatten(2))
        allowed = torch.eye(n, device=x.device, dtype=torch.bool)
        allowed[:, :k] = True
        for layer in self.blocks:
            rows = layer(rows, allowed)
        memory = self.memory(rows[:, k:]).view(b, n - k, LATENTS, SMALL)
        targets = self.target.expand(b, n - k, -1, -1)
        decoded = targets + F.scaled_dot_product_attention(targets, memory, memory)
        return self.readout(decoded).squeeze(-1).float() * scale + mean


def tabular_macs(method, w, t, q):
    """Dense projection and attention MACs on the balanced roster."""
    if method == "tokens":
        count = COORDINATES + PVT + 1 + BINDINGS + SLOTS
        return (t * SMALL * (19 + BINDINGS * BINDING_DIM + 3*SLOTS + 2*LATENTS*count + LATENTS*w)
                + q * SMALL * (w*LATENTS + 2*LATENTS*SLOTS + SLOTS))
    if method != "scratch":
        raise ValueError(method)
    k = t - q
    prefix = k.clip(min=1)
    n = q + prefix
    # Feature attention, item attention (queries reuse one support KV head), MLP.
    projections = n*(86 + BINDINGS*BINDING_DIM + 3*SLOTS + 1)*w + q*w*SLOTS
    block = ((14*n + 2.5*prefix)*w*w + 2*n*(GROUPS + prefix)*w) * GROUPS
    return projections + 4*block
