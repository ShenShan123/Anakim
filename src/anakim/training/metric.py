"""Support-only task sampling for the metric-separable regressor."""

from dataclasses import dataclass

import torch

from anakim.models.metric import MetricRegressor
from anakim.training.normalization import Normalization
from anakim.training.paired import Experiment, WIDTHS


class MetricNormalization(Normalization):
    """Select scalar labels for training, preserving the complete evaluation prefix."""

    def __init__(self, mode, stats, device, metrics):
        super().__init__(mode, stats, device)
        self.metrics = metrics

    def targets(self, y, k):
        if k and y.size(1) > k:
            available = y[:, :k].isfinite().any(1)
            keys = torch.rand(available.shape, device=y.device).masked_fill(~available, -1.)
            slots = keys.topk(self.metrics).indices
            keep = torch.zeros_like(available).scatter(1, slots, True) & available
            y = y.masked_fill(~keep[:, None], torch.nan)
        return super().targets(y, k)


@dataclass(frozen=True)
class MetricJob(Experiment):
    method: str = "metric"
    depth: int = 8
    mode: str = "asinh_signed"
    peak_lr: float = .0004
    objective: str = "pooled"
    metrics: int = 2

    @property
    def name(self):
        return f"{super().name}-m{self.metrics}"

    @property
    def width(self):
        return WIDTHS[self.depth][0]

    def model(self, features, pretrained=None):
        return MetricRegressor(features, self.width, self.metrics, variant=self.backbone)
