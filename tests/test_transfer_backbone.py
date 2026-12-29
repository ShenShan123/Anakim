"""Transfer backbones use the existing checkpoint and hide unrelated queries."""

from importlib.util import find_spec
from pathlib import Path
import sys
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "src"))
sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "scripts"))
AVAILABLE = all(find_spec(p) for p in ("torch", "numpy", "pandas", "scipy", "sklearn"))
if AVAILABLE:
    import numpy as np
    import torch

    from anakim.dataset.endpoints import PerformanceCell
    from anakim.dataset.joint import fingerprint
    from anakim.dataset.performance import SLOTS
    from anakim.models.metric import MetricRegressor, drive_distance, metric_geometry
    from transfer_controls import check_single_tabpfn


@unittest.skipUnless(AVAILABLE, "install training dependencies")
class TransferBackboneTests(unittest.TestCase):
    def setUp(self):
        torch.manual_seed(13)
        self.graph = torch.eye(11)[None, :2], torch.ones(1, 2, 10, 1), torch.zeros(1, 1, 19)
        self.devices = torch.zeros(1, 5, 2, 8)
        self.devices[..., 2] = 1.
        self.devices[..., 3:] = .8
        self.devices[0, :, 0, 1] = torch.tensor([1., 2., 4., 2., 8.]).log() / 3.

    def test_relative_drive_and_repeated_instances(self):
        # The fourth design doubles one transistor, matching the second.
        distance, active = drive_distance(self.graph, self.devices, 3)
        self.assertTrue(active.item())
        torch.testing.assert_close(distance[0, 3], torch.tensor([1.5, 0., 1.5]), atol=1e-5, rtol=1e-5)
        # Doubling both strengths changes neither ratio.
        scaled = self.devices.clone()
        scaled[0, 3, :, 1] += torch.tensor(2.).log() / 3.
        torch.testing.assert_close(drive_distance(self.graph, scaled, 3)[0], distance)
        other = self.devices.clone()
        other[0, 3, 0, 5:] += .1
        self.assertGreater(drive_distance(self.graph, other, 3)[0][0, 3, 1], 0.)
        ids = [0, 0, 1]
        full = (self.graph[0][:, ids], self.graph[1][:, ids], self.graph[2])
        compact = (*self.graph[:2], torch.tensor([[2., 1.]]), None, self.graph[2])
        torch.testing.assert_close(drive_distance(full, self.devices[:, :, ids], 3),
                                   drive_distance(compact, self.devices, 3), atol=5e-5, rtol=5e-5)

    def test_masks_and_constant_fallback(self):
        x, y = torch.randn(1, 5, 30), torch.randn(1, 3, 1)
        args = x, y, y.isfinite()
        features, bias = metric_geometry(*args)
        causal_features, causal = metric_geometry(*args, causal=True)
        torch.testing.assert_close(features, causal_features)
        blocked = torch.ones(3, 3, dtype=torch.bool).triu(1)
        torch.testing.assert_close(causal[..., :3, :3], bias[..., :3, :3].masked_fill(blocked, -torch.inf))
        torch.testing.assert_close(causal[..., 3:, :], bias[..., 3:, :])
        self.assertTrue(causal[..., 4, 3].isneginf().all())
        for devices in [self.devices * 0, self.devices[:, :1].expand_as(self.devices)]:
            drive = drive_distance(self.graph, devices, 3)
            torch.testing.assert_close(metric_geometry(*args, drive=drive), (features, bias))

    def test_identical_weights_zero_shot_and_query_isolation(self):
        x, y = torch.randn(1, 5, 109), torch.randn(1, 3, SLOTS)
        base = MetricRegressor(109, 16, layers=2).eval()
        zero = base(self.graph, x, self.devices, y[:, :0])
        for variant in ("causal", "drive"):
            model = MetricRegressor(109, 16, layers=2, variant=variant).eval()
            model.load_state_dict(base.state_dict())
            torch.testing.assert_close(model(self.graph, x, self.devices, y[:, :0]), zero)
            together = model(self.graph, x, self.devices, y)
            alone = model(self.graph, x[:, :4], self.devices[:, :4], y)
            torch.testing.assert_close(alone, together[:, :1])
            self.assertTrue(torch.isfinite(together).all())
            together.square().sum().backward()
            self.assertTrue(all(p.grad.isfinite().all() for p in model.parameters()))

    def test_tabpfn_checks_partition_and_hidden_outcomes(self):
        ids = np.arange(102)
        queries = ids[100:]
        y = np.ones((3, 102, 1))
        y[0, 100] = np.nan
        cell = PerformanceCell("ota", "fixture", "asap7", "core", ids,
                               np.array(["train"] * 100 + ["validation"] * 2), [], (), None, None, y)
        reference = {"fixture/asap7": dict(support={"100": fingerprint(ids[:100])},
                                          partitions={"validation": fingerprint(queries)})}
        prediction = np.ones((3, 2, 1))
        with patch("transfer_controls.fixed_topology", return_value=prediction) as fit:
            check_single_tabpfn(cell, None, prediction, queries, reference)
            self.assertEqual(fit.call_count, 2)
            alternate = fit.call_args.args[0].y
            np.testing.assert_equal(alternate[:, :100], y[:, :100])
            np.testing.assert_equal(np.isfinite(alternate[:, queries]), ~np.isfinite(y[:, queries]))
            with self.assertRaises(ValueError):
                check_single_tabpfn(cell, None, prediction, queries[::-1], reference)
            fit.return_value = prediction + 1
            with self.assertRaises(ValueError):
                check_single_tabpfn(cell, None, prediction, queries, reference)
