"""Transfer sampling, query-only supervision weights and pooled calibration."""

from dataclasses import asdict
from importlib.util import find_spec
from pathlib import Path
import sys
from tempfile import TemporaryDirectory
from types import SimpleNamespace
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(ROOT / "src"), str(ROOT / "scripts")]
AVAILABLE = all(find_spec(p) for p in ("torch", "numpy", "pandas", "scipy", "sklearn"))
if AVAILABLE:
    import numpy as np
    import torch

    from anakim.dataset.endpoints import PerformanceCell
    from anakim.dataset.joint import MANIFESTS
    from anakim.dataset.performance import SLOTS
    from anakim.dataset.transfer import BUDGETS
    from anakim.evaluation.axes import Inference, load_frozen
    from anakim.evaluation.calibration import cross_fit, train_calibrator
    from anakim.evaluation.joint import checked, subset
    from anakim.evaluation.paired import EvaluationGrid
    from anakim.models.metric import MetricRegressor
    from anakim.training.metric import MetricJob
    from anakim.training.paired import episodes, task_weights
    from anakim.training.transfer import Grid, performance_loss
    from transfer_axes import MATCHED, sensitivity_weights


@unittest.skipUnless(AVAILABLE, "install training dependencies")
class StudyTests(unittest.TestCase):
    def cell(self):
        rng = np.random.default_rng(17)
        n = 22
        x = np.zeros((3, n, 109), np.float32)
        x[:, :, 67] = 1
        x[:, :, 0] = np.arange(n)
        y = np.full((3, n, SLOTS), np.nan)
        y[:, :, 0] = rng.normal(size=(3, n)) * 1e-4
        graph = np.eye(11)[:2], np.ones((2, 10, 2)), np.zeros((2, 19))
        return PerformanceCell("ota", "fixture", "asap7", "core", np.arange(n),
                               np.array(["train"] * 20 + ["validation", "test"]),
                               [dict(vdd_v=.7)] * 3, graph, x, np.ones((3, n, 2, 8)), y)

    def test_task_ratios_and_short_repeats(self):
        def cell(kind, pdk, top, size=132):
            return SimpleNamespace(kind=kind, pdk=pdk, topology=top, ids=np.arange(size))

        cells = [cell("ota", "asap7", "ota_5t"), cell("ota", "sky130", "folded_cascode"),
                 cell("ldo", "sky130", "ag_active"), cell("adc", "asap7", "other"),
                 cell("opamp", "asap7", "short", 8), cell("adc", "sky130", "short2", 8)]
        np.testing.assert_array_equal(task_weights(cells, MATCHED), [12, 12, 2, 1, 1, 1])
        targeted = MATCHED | {"short": {"short": 32}}
        np.testing.assert_array_equal(task_weights(cells, targeted), [12, 12, 2, 1, 32, 1])
        cycle = (*BUDGETS, 100, 100)
        job = MetricJob(steps=48, batch=3)
        plan, counts = episodes(cells, job, cover_short=True, category_weight={"short": 2}, budgets=cycle)
        self.assertEqual(counts["short_updates"], 3)
        self.assertEqual(counts["short_pvts"], 48)
        for i, repeats in [(4, 2), (5, 1)]:
            for pvt in range(3):
                ids = plan[(plan[..., 0] == i) & (plan[..., 1] == pvt)][:, 2:10]
                self.assertEqual(sorted(ids.flatten().tolist()), sorted(list(range(8)) * repeats))
        for invalid in [{"typo": 2}, {"ldo": 0}, {"short": 20}, {"short": {"missing": 2}}]:
            with self.assertRaises(ValueError):
                episodes(cells, job, cover_short=True, category_weight=invalid, budgets=cycle)

    def test_sensitivity_masks_are_train_only(self):
        c = self.cell()
        train = subset(c, np.arange(20))
        grid = Grid([train], "cpu", relative=True)
        outer, record = sensitivity_weights([grid], "outer", 3)
        control, random = sensitivity_weights([grid], "random", 3)
        self.assertEqual(record["downweighted"], random["downweighted"])
        self.assertEqual(record["downweighted"], 2)
        self.assertFalse(torch.equal(outer[grid], control[grid]))
        self.assertTrue(outer[grid][0, [0, -1]].eq(.25).all())
        with self.assertRaises(ValueError):
            sensitivity_weights([Grid([c], "cpu", relative=True)], "outer", 3)

    def test_weighted_loss_matches_replication_including_zero_and_masks(self):
        truth = torch.tensor([[[1., 0.], [0., torch.nan], [2., -1.]]])
        pred = torch.tensor([[[.9, .1], [0., 1.], [1., -2.]]], requires_grad=True)
        support = torch.tensor([[[1., 3.], [2., -4.]]])
        weights = torch.tensor([[[1.], [.25], [.25]]])
        ids = [0, 0, 0, 0, 1, 2]
        actual = performance_loss(pred, truth, support, objective="pooled", query_weight=weights)
        expected = performance_loss(pred[:, ids], truth[:, ids], support, objective="pooled")
        torch.testing.assert_close(actual, expected)
        actual.backward()
        self.assertTrue(pred.grad.isfinite().all())
        self.assertEqual(pred.grad[0, 1, 1].item(), 0.)

    def test_calibration_is_cross_fitted_and_query_blind(self):
        torch.manual_seed(24)
        model = MetricRegressor(109, 16, layers=1).eval().requires_grad_(False)
        norm = Inference().configure(model, "cpu")
        c = self.cell()
        train = subset(c, np.arange(20))
        records = []

        def record(_, args):
            x = args[1]
            k = args[3].shape[1]
            self.assertTrue(torch.equal(x[0], x[1]) and torch.equal(x[0], x[2]))
            self.assertEqual(x[0, :, 0].unique().numel(), 20)
            records.extend(x[0, k:, 0].tolist())

        handle = model.register_forward_pre_hook(record)
        data, target = cross_fit(model, norm, [train], "cpu", 7)
        handle.remove()
        self.assertEqual(sorted(records), list(range(20)))
        self.assertEqual((len(data), len(target)), (60, 60))
        train.y[:] *= 2
        calibrated, info = next(train_calibrator(model, norm, [train], "cpu", (5,)))
        self.assertEqual(info["examples"], 60)
        self.assertIs(calibrated.model, model)
        grid = EvaluationGrid([c], "cpu", norm)
        self.assertTrue(np.isfinite(checked(grid, calibrated, 20, 20)).all())
        np.testing.assert_equal(checked(grid, calibrated, 20, 0), checked(grid, model, 20, 0))
        with self.assertRaises(ValueError):
            cross_fit(model, norm, [subset(c, np.arange(2, 22))], "cpu", 7)

    def test_pretraining_axis_must_match_the_export(self):
        job = MetricJob(depth=2, backbone="drive")
        model = job.model(109)
        with TemporaryDirectory() as tmp:
            path = Path(tmp) / "transfer.pt"
            torch.save(dict(job=asdict(job), model=model.state_dict(), manifests=MANIFESTS,
                            inference=asdict(Inference()), axis="technology"), path)
            with self.assertRaises(ValueError):
                load_frozen(path)
            with self.assertRaises(ValueError):
                load_frozen(path, axis="topology")
            restored, _ = load_frozen(path, axis="technology")
            torch.testing.assert_close(restored.state_dict(), model.state_dict())
            self.assertTrue(restored.drive)
            self.assertFalse(restored.training)
