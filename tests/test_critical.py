"""Protocol tests for sparse support, strategy evaluation and support-only adaptation."""

from importlib.util import find_spec
from dataclasses import replace
from pathlib import Path
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))
sys.path.insert(0, str(ROOT / "scripts"))
AVAILABLE = all(find_spec(p) for p in ("torch", "numpy", "pandas", "scipy", "sklearn"))
if AVAILABLE:
    import numpy as np
    import pandas as pd
    import torch

    from anakim.dataset.endpoints import PerformanceCell
    from anakim.dataset.focus import CRITICAL, critical_rows, critical_tasks
    from anakim.dataset.joint import Task
    from anakim.dataset.performance import FINAL_TARGETS, SLOTS
    from anakim.dataset.phases import TRANSFER_HOLDOUTS
    from anakim.evaluation.critical import Strategy, adapt, bound_by_support, budget_table, evaluate_strategy
    from anakim.evaluation.paired import EvaluationGrid, evaluate
    from anakim.training.normalization import Normalization
    from anakim.training.paired import Experiment, context_slots, sample_context
    from report_critical import CONTROL, select


@unittest.skipUnless(AVAILABLE, "install training dependencies")
class CriticalTests(unittest.TestCase):
    @staticmethod
    def task(kind="ota"):
        rng = np.random.default_rng(20)
        n = 56
        x = rng.normal(size=(3, n, 109)).astype(np.float32)
        x[:, :, 4:30] = 0.
        y = rng.normal(size=(3, n, SLOTS))
        y[:, :, len(FINAL_TARGETS[kind]):] = np.nan
        y[:, 2, 0] = 0.
        y[0, 4, 0] = np.nan
        c = PerformanceCell(kind, TRANSFER_HOLDOUTS[kind], "asap7", "predictive",
                            np.arange(n), np.array(["train"] * 50 + ["validation"] * 3 + ["test"] * 3),
                            [dict(temperature_c=t, vdd_v=.7) for t in (-40, 25, 125)],
                            (np.eye(11)[:2], np.ones((2, 10, 3)), np.zeros((3, 19))),
                            x, np.ones((3, n, 2, 8), np.float32), y, target_names=FINAL_TARGETS[kind])
        return Task("focus", "all", c)

    def setUp(self):
        torch.manual_seed(12)
        self.job = Experiment("distance_physical", mode="asinh_min")
        self.model = self.job.model(109).eval().requires_grad_(False)
        self.norm = Normalization("asinh_min", {}, "cpu")

    def test_slots_and_sparse_pretraining_never_use_query_masks(self):
        tasks = [self.task(k) for k in TRANSFER_HOLDOUTS]
        original = [t.cell.y.copy() for t in tasks]
        masked = list(critical_tasks(tasks))
        grid = EvaluationGrid([t.cell for t in tasks], "cpu", self.norm)
        slots = context_slots(grid)
        for row, task, before in zip(slots, masked, original):
            c = task.cell
            columns = [i for i, m in enumerate(c.metrics) if m in CRITICAL[c.kind]]
            self.assertEqual(len(columns), 5)
            self.assertEqual(row.nonzero().ravel().tolist(), columns)
            self.assertTrue(np.isnan(c.y[..., ~row.numpy()]).all())
            np.testing.assert_equal(c.y[..., columns], before[..., columns])
        for t, a in zip(tasks, original):
            np.testing.assert_equal(t.cell.y, a)
        y = grid.y[:, 0]
        for selector in (None, slots):
            torch.manual_seed(13)
            sample = sample_context(y, 5, selector)
            z = y.clone()
            z[:, 5:] = torch.nan
            torch.manual_seed(13)
            torch.testing.assert_close(sample_context(z, 5, selector)[:, :5], sample[:, :5], equal_nan=True)
            self.assertTrue((sample.isfinite().sum(2) <= y.isfinite().sum(2)).all())

    def test_range_uses_finite_support_preserves_signed_predictions_and_fallback(self):
        y = torch.tensor([[[0., -3., torch.nan], [1., 0., 1.], [1., -2., 2.]]])
        p = torch.tensor([[[-2., -6., 7.], [2., 3., -1.]]])
        torch.testing.assert_close(bound_by_support(p, y), torch.tensor([[[0., -3., 7.], [1., 0., -1.]]]))
        torch.testing.assert_close(bound_by_support(p, y[:, :0]), p)

    def test_validation_requires_both_physical_and_percentage_improvements(self):
        proposal = replace(CONTROL, backbone="spline")
        row = dict(fit=proposal.name, checkpoint_fit=proposal.name, seed=CONTROL.seed, strategy="direct",
                   tuning="frozen", difficulty=12., median_mape=40., median_r2=.7, relative_mae=.35)
        rows = [row, dict(row, fit=CONTROL.name, checkpoint_fit=CONTROL.name, difficulty=13.),
                dict(row, fit="rejected", difficulty=1., relative_mae=.4),
                dict(row, fit="r2", difficulty=1., median_r2=.69),
                dict(row, fit="mape", difficulty=1., median_mape=41.),
                dict(row, fit="replicate", difficulty=.1, seed=CONTROL.seed + 1)]
        for i, tuning in enumerate(("full", "readout", "scratch")):
            rows.append(dict(row, fit=tuning, strategy=tuning, tuning=tuning, difficulty=3. - i))
        selected = select(pd.DataFrame(rows), {proposal.name: proposal})
        self.assertEqual(selected["frozen"], (proposal.name, "direct"))
        self.assertEqual(selected["adapted"], (proposal.name, "readout"))
        self.assertEqual(selected["adapted_repeat"], (replace(proposal, seed=CONTROL.seed+1).name, "readout"))

    def test_direct_matches_original_evaluator_with_critical_mask(self):
        tasks = [self.task()]
        budgets = (0, 5, 50)
        original, _ = evaluate(self.model, self.norm, list(critical_tasks(tasks)), budgets, [None], "cpu")
        data, stats = evaluate_strategy(self.model, self.job, self.norm, tasks, "cpu", Strategy(),
                                        validation_only=False, budgets=budgets)
        self.assertEqual(stats["checks"], 3)
        self.assertEqual(len(data), 30)
        pd.testing.assert_frame_equal(critical_rows(original).drop(columns="draw"), data.drop(columns="draw"))

    def test_nonmonotone_success_must_be_simultaneous_on_both_kits(self):
        rows = []
        for pdk, ok in (("asap7", (5, 20, 50, 100)), ("freepdk3", (10, 20, 100))):
            for k in (0, 5, 10, 20, 50, 100):
                rows.append(dict(method="frozen", topology="folded_cascode", category="ota", metric="gm_s",
                                 pdk=pdk, unit="S", split="test", support=k, mape=10., r2=.9 if k in ok else .8))
        data = pd.DataFrame(rows)
        table = budget_table(data).set_index("pdk")
        self.assertEqual((table.at["both", "first_pass"], table.at["both", "sustained_from"]), (20, 100))
        self.assertEqual((table.at["asap7", "first_pass"], table.at["asap7", "sustained_from"]), (5, 20))
        self.assertTrue(budget_table(data.assign(mape=11.)).first_pass.isna().all())
        with self.assertRaises(ValueError):
            budget_table(data.iloc[1:])

    def test_weights_reset_and_query_labels_never_enter_adaptation(self):
        tasks = [self.task()]
        before = {k: v.clone() for k, v in self.model.state_dict().items()}
        for name in ("readout+bounded", "full", "scratch", "permutation+neighbors+sizing+bounded"):
            strategy = Strategy.parse(name)
            budgets = (0, 5, 50) if strategy.tuning == "frozen" else (0, 5)
            def run():
                return evaluate_strategy(self.model, self.job, self.norm, tasks, "cpu", strategy, budgets=budgets)
            data, stats = run()
            self.assertEqual(set(data.split), {"validation"})
            self.assertEqual(stats["fits"], int(strategy.tuning != "frozen"))
            self.assertTrue(np.isfinite(data.mae).all())
            cell = tasks[0].cell
            cell.y[:, 50:] = np.where(np.isfinite(cell.y[:, 50:]), np.nan, 900.)
            cell.y[:, :50, 2] += 300.  # This support column is outside the critical set.
            # Intercept the forecasts before scoring the altered labels.
            from unittest.mock import patch
            import anakim.evaluation.critical as module
            with patch.object(module, "checked", wraps=module.checked) as check:
                forecasts = []
                def capture(*args):
                    from anakim.evaluation.joint import checked
                    forecasts.append(checked(*args))
                    return forecasts[-1]
                check.side_effect = capture
                run()
                cell.y = self.task().cell.y
                run()
                a, b = np.split(np.array(forecasts), 2)
                np.testing.assert_array_equal(a, b)
            for key, value in self.model.state_dict().items():
                self.assertTrue(torch.equal(before[key], value))
        grid = EvaluationGrid([tasks[0].cell], "cpu", self.norm)
        with self.assertRaises(ValueError):
            adapt(self.model, self.job, self.norm, "full", grid.graph, grid.x[0], grid.devices[0], grid.y[0, :, :5])


if __name__ == "__main__":
    unittest.main()
