"""Protocol checks for adaptation, physical baselines and validation routing."""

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
    from anakim.evaluation.nested import nested_power
    from anakim.evaluation.physical import folded_gain_candidates, physical_predict
    from anakim.evaluation.refinement import (Recipe, evaluate_recipe, local_scores, pack_conditions,
                                              relative_sizing)
    from anakim.models.circuit import CircuitRegressor
    from anakim.evaluation.regulator import regulator_power
    from anakim.evaluation.shunt import reference_candidates, weighted_median
    from audit_signed import mape_constant
    from extend_precision import better, gain_rows, pair, power_rows
    from refine_performance import METRIC, SEED, selection_stats
    from report_precision import choose, stack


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

    def test_local_regression_hides_outcomes_and_is_invariant_to_other_queries(self):
        for kind in ("ldo", "opamp"):
            task = self.task(kind)
            scores, meta = local_scores([task],physical_predict,budgets=(20,))
            self.assertEqual((len(scores),meta["checks"]),(5,1))
            c=task.cell
            y=c.y[:,:20,[c.metrics.index(m) for m in CRITICAL[kind]]]
            p=physical_predict(kind,c.x[:,:20],y,c.x[:,100:])
            q=physical_predict(kind,c.x[:,:20],y,c.x[:,[104,101]])
            np.testing.assert_allclose(p[:,[4,1]],q,rtol=1e-8,atol=1e-9)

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

    def test_specialist_route_cannot_depend_on_a_score(self):
        df=pd.DataFrame([dict(category=c,support=k,method="neural",mape=1.) for c in CRITICAL for k in (0,5,20)])
        tab=stack(df,df[df.support>0].assign(mape=500.),"hybrid")
        self.assertEqual(len(tab),len(df))
        self.assertEqual(set(zip(tab[tab.mape.eq(500)].category,tab[tab.mape.eq(500)].support)),
                         {("bandgap",5),("bandgap",20),("ota",20)})

    def test_constant_uses_nonzero_denominators_and_zero_for_empty_neighborhood(self):
        values = np.array([-7., 0., np.nan, 1., 4.]) * 1e-26
        self.assertEqual(mape_constant(values), 1e-26)
        result = weighted_median(np.array([3., -1.]), np.array([[0., 0.], [1., 3.]]))
        np.testing.assert_array_equal(result, [0., -1.])

    def test_nested_power_uses_only_positive_support_power_and_query_sizing(self):
        task = self.task("opamp")
        c = task.cell
        slot = c.metrics.index("supply_power_w")
        c.y[:, :100, slot] = 1e-6 * (np.exp(c.x[:, :100, 22]) + 4 * np.exp(c.x[:, :100, 24]))
        x = c.x[0]
        values = c.y[0, :100, slot]
        with self.assertRaises(ValueError):
            nested_power(x[:100], values * 0, x[100:])
        with self.assertRaises(ValueError):
            nested_power(x[:100], values[:99], x[100:])
        first = power_rows([task], True)
        self.assertEqual(first.metric.tolist(), ["supply_power_w"])
        c.y[:, :100, :slot] = np.nan
        c.y[:, :100, slot+1:] = np.nan
        pd.testing.assert_frame_equal(first, power_rows([task], False).query("split == 'validation'"))

    def test_followup_requires_more_passes_and_preserves_other_scores(self):
        previous = dict(passed=10, pairs=2, median_mape=30., median_r2=.86, relative_mae=.18)
        self.assertFalse(better(previous, previous))
        self.assertFalse(better(dict(previous, passed=11, pairs=1), previous))
        self.assertTrue(better(dict(previous, passed=11), previous))

    def test_regulator_power_uses_support_and_is_query_independent(self):
        x = self.task("ldo").cell.x[0].astype(float)
        values = np.full(100, .7 * 17e-6 * .7**2)
        with self.assertRaises(ValueError):
            regulator_power(x[:100], -values, x[100:])
        pred = regulator_power(x[:100], values, x[100:])
        self.assertTrue(np.isfinite(pred).all())
        np.testing.assert_allclose(pred[1:2], regulator_power(x[:100], values, x[101:102]))

    def test_folded_gain_calibration_reuses_only_the_ordered_support(self):
        with self.assertRaises(ValueError):
            gain_rows([], False, (0., 1.))
        task = self.task()
        x = task.cell.x[0]
        y = np.arange(100, dtype=float)
        calls = []

        def prediction(features, targets, q):
            calls.append(targets.copy())
            return np.full(len(q), .001)

        with patch("anakim.evaluation.physical._kernel", side_effect=prediction):
            estimates = folded_gain_candidates(x[:100], y, x[100:], (0., 1.))
        np.testing.assert_equal(estimates[0], np.full(6, .001))
        np.testing.assert_equal(estimates[1], np.zeros(6))
        for i, seen in enumerate(calls[1:]):
            np.testing.assert_equal(seen, y[y % 5 != i])

    def test_reference_calibration_only_adjusts_estimates_inside_the_support_error_band(self):
        x = np.zeros((3, 104, 109))
        x[:, :, 60] = .35
        x[:, :, 62] = .04
        x[:, :, 25:27] = np.log(3.) - 1.3
        x[:, 101:, 2] = np.log(np.array([501, 502, 503]) / 500)
        labels = np.zeros((3, 100, 5))
        labels[0, :, 0] = -2e-25
        labels[:, 0, 0] = .001

        def raw(params, rows, supply, temperature):
            return (rows[:, 1] - 500.) * .001001, np.ones(len(rows))

        with patch("anakim.evaluation.shunt._fit_corner", return_value=None), \
                patch("anakim.evaluation.shunt._response", side_effect=raw):
            pred = reference_candidates(x[:, :100], labels, x[:, 100:], (0., 1.5))
        self.assertEqual(pred.shape, (2, 3, 4))
        np.testing.assert_allclose(pred[0, 0], [-2e-25, .001, .002, .003], atol=1e-30)
        np.testing.assert_allclose(pred[1, 0], [-2e-25, -2e-25, .002, .003], atol=1e-30)
        np.testing.assert_allclose(pred[1, 1], [0., 0., .002, .003], atol=1e-30)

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
