"""Protocol checks for shared model selection, support-only adaptation and reporting."""

from dataclasses import replace
from importlib.util import find_spec
from pathlib import Path
import sys
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(ROOT / "src"), str(ROOT / "scripts")]
AVAILABLE = all(find_spec(m) for m in ("torch", "numpy", "scipy", "pandas", "sklearn"))
if AVAILABLE:
    import numpy as np
    import pandas as pd
    import torch
    from anakim.dataset.endpoints import PerformanceCell
    from anakim.dataset.focus import CRITICAL
    from anakim.dataset.joint import Task
    from anakim.dataset.performance import FINAL_TARGETS, SLOTS
    from anakim.dataset.phases import TRANSFER_HOLDOUTS
    from anakim.evaluation.joint import checked
    from anakim.evaluation.refinement import Recipe, evaluate_recipe, pack_conditions, relative_sizing
    from anakim.models.circuit import CircuitRegressor
    from extend_precision import better, pair
    from refine_performance import METRIC, SEED, selection_stats
    from report_precision import choose, validate_panel


@unittest.skipUnless(AVAILABLE, "requires training dependencies")
class RefinementTests(unittest.TestCase):
    def task(self, kind="ota"):
        n = 106
        rng = np.random.default_rng(18)
        x = np.zeros((3, n, 109), np.float32)
        x[..., :30] = rng.normal(size=(1, n, 30))
        x[..., 60] = .35
        x[..., 61] = np.array([-.4, .25, 1.25])[:, None]
        x[..., 67 + list(FINAL_TARGETS).index(kind)] = 1
        labels = rng.uniform(.01, 1., (3, n, SLOTS))
        labels[:, :, len(FINAL_TARGETS[kind]):] = np.nan
        labels[:, 0, 0] = 0.
        labels[1, 3:10, 1] = np.nan
        cell = PerformanceCell(kind, TRANSFER_HOLDOUTS[kind], "asap7", "predictive", np.arange(n),
                              np.array(["train"] * 100 + ["validation"] * 3 + ["test"] * 3),
                              [dict(temperature_c=t, vdd_v=.7) for t in (-40,25,125)],
                              (np.eye(11)[:2], np.ones((2,10,3)), np.zeros((3,19))), x,
                              np.ones((3,n,2,8), np.float32), labels, target_names=FINAL_TARGETS[kind])
        return Task("focus", "all", cell)

    def test_unit_recovery_does_not_modify_raw_inputs(self):
        for kind in CRITICAL:
            c = self.task(kind).cell
            x, y = c.x.copy(), c.y.copy()
            for mode in ("native", "input", "scale", "ratio", "combined"):
                new, w = relative_sizing(c, mode)
                np.testing.assert_allclose(new.y * w, y)
                np.testing.assert_array_equal(new.x[..., 30:], x[..., 30:])
                self.assertIs(new.devices, c.devices)
                self.assertTrue((w > 0).all())
            np.testing.assert_equal(c.x,x)
            np.testing.assert_equal(c.y,y)

    def test_sibling_conditions_do_not_cross_design_or_episode(self):
        cell = self.task("opamp").cell
        y = torch.arange(6*4*SLOTS).reshape(6,4,SLOTS).float()
        packed = pack_conditions(cell, y)
        slots = [cell.metrics.index(m) for m in CRITICAL[cell.kind]]
        other = [i for i in range(SLOTS) if i not in slots]
        torch.testing.assert_close(packed[...,slots],y[...,slots])
        torch.testing.assert_close(packed[...,other[:5]],y[[1,2,0,4,5,3]][...,slots])
        self.assertTrue(packed[...,other[10:]].isnan().all())

    def test_new_recipes_reset_and_ignore_every_unused_or_query_label(self):
        torch.manual_seed(7)
        model = CircuitRegressor(109, 16, 1, True, ports=19, coordinates=30, outputs=24,
                                 numeric_only=True, device_types=11).eval().requires_grad_(False)
        before = {n:p.clone() for n,p in model.state_dict().items()}
        for prompt in ("standard","mixed","siblings","siblings_mixed","siblings_joint"):
            task = self.task()
            recipe = Recipe("asinh_signed","ratio",3,1e-5,prompt)
            predictions = []
            def record(*args):
                predictions.append(checked(*args))
                return predictions[-1]
            with patch("anakim.evaluation.refinement.checked",side_effect=record):
                for index in range(2):
                    scores, meta = evaluate_recipe(model,[task],"cpu",recipe,budgets=(10,))
                    self.assertEqual(set(scores.split), {"validation"})
                    self.assertEqual(meta["fits"],1)
                    task.cell.y[:,10:] = np.where(np.isfinite(task.cell.y[:,10:]),np.nan,-100.)
                    task.cell.y[:,:10,2] = -400.  # an auxiliary support label
            np.testing.assert_array_equal(predictions[0],predictions[1])
            torch.testing.assert_close(model.state_dict(),before,rtol=0,atol=0)
        with self.assertRaises(ValueError):
            evaluate_recipe(model,[self.task()],"cpu",recipe,validation_only=False,checkpoints=(2,))

    def test_selection_requires_40_and_ignores_repeat_seed(self):
        with self.assertRaises(ValueError):
            selection_stats(pd.DataFrame([{"split":"test"}]))
        original=replace(METRIC,steps=38400)
        repeat=replace(original,seed=SEED+1)
        jobs={job.name:job for job in (original,repeat)}
        prev=pd.DataFrame([dict(method=m,split="validation",pdk="both",support=100,passed=2,
                                median_mape=50.,median_r2=.5,relative_mae=.4) for m in ("adapted","frozen")])
        common=dict(pairs=1,violation=3.,relative_mae=.3,median_mape=40.,median_r2=.6,updates=0)
        rows=pd.DataFrame([dict(common,candidate="base",passed=8),dict(common,candidate="tuned",passed=10,updates=64),
                           dict(common,candidate="repeat",passed=40),dict(common,candidate="worse",passed=11,median_r2=.1)])
        recipe=Recipe(original.mode)
        runs={"base":(original,recipe),"tuned":(original,replace(recipe,updates=64,lr=1e-5)),
              "repeat":(repeat,recipe),"worse":(original,recipe)}
        choice=choose(rows,runs,jobs,prev)
        self.assertEqual(choice["frozen"]["candidate"],"base")
        self.assertEqual(choice["adapted"]["candidate"],"tuned")
        self.assertEqual(choice["adapted_repeat"]["fit"],repeat.name)

    def test_same_frozen_model_handles_every_circuit_at_zero_and_positive_support(self):
        model = CircuitRegressor(109, 16, 1, True, ports=19, coordinates=30, outputs=24,
                                 numeric_only=True, device_types=11).eval().requires_grad_(False)
        tasks = [self.task(kind) for kind in CRITICAL]
        with patch("anakim.evaluation.refinement.checked", wraps=checked) as predict:
            rows, info = evaluate_recipe(model, tasks, "cpu", Recipe("asinh_signed"), budgets=(0, 5, 20, 100))
        self.assertEqual(info["fits"], 0)
        self.assertEqual(predict.call_count, len(tasks) * 4)
        self.assertTrue(all(call.args[1] is model for call in predict.call_args_list))
        self.assertEqual(set(rows.support), {0, 5, 20, 100})
        self.assertTrue(rows.groupby(["category", "support"]).size().eq(5).all())

    def test_final_panel_requires_complete_shared_predictions(self):
        metrics = pd.read_csv(ROOT / "docs/performance/precision/metrics.csv.gz")
        validate_panel(metrics)
        with self.assertRaises(ValueError):
            validate_panel(metrics.iloc[1:])
        with self.assertRaises(ValueError):
            validate_panel(metrics.replace({"method": {"adapted": "other"}}))
        mismatched = metrics.copy()
        mismatched.loc[0, "missing"] += 1
        with self.assertRaises(ValueError):
            validate_panel(mismatched)
        with self.assertRaises(ValueError):
            validate_panel(metrics.replace({"pdk": {"asap7": "other"}}))
        for method in ("frozen", "adapted"):
            altered = metrics.copy()
            altered.loc[altered.method.eq(method) & altered.category.eq("ota"), "updates"] = 1
            with self.assertRaises(ValueError):
                validate_panel(altered)

    def test_followup_requires_more_passes_and_preserves_other_scores(self):
        previous = dict(passed=10, pairs=2, median_mape=30., median_r2=.86, relative_mae=.18)
        self.assertFalse(better(previous, previous))
        self.assertFalse(better(dict(previous, passed=11, pairs=1), previous))
        self.assertTrue(better(dict(previous, passed=11), previous))

    def test_paired_adaptation_is_independent_of_query_labels(self):
        task = self.task()
        models = [CircuitRegressor(109, 16, 1, True, ports=19, coordinates=30, outputs=24,
                                   numeric_only=True, device_types=11).eval().requires_grad_(False) for _ in range(2)]
        recipe = Recipe("asinh_profile", updates=1, lr=1e-5, prompt="mixed")
        with self.assertRaises(ValueError):
            pair(models[:1], [task], recipe, "cpu", True)
        results = []

        def record(*args):
            results.append(checked(*args))
            return results[-1]

        with patch("extend_precision.checked", side_effect=record):
            pair(models, [task], recipe, "cpu", True)
            task.cell.y[:, 100:] *= -5.
            pair(models, [task], recipe, "cpu", True)
        np.testing.assert_array_equal(*results)
