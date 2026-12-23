"""Masks, physical targets, and the fixed support/query boundary."""

from importlib.util import find_spec
from pathlib import Path
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))

from anakim.simulation.sweep import measurements

DATA = find_spec("pandas") is not None
MODEL = DATA and find_spec("torch") is not None
if DATA:
    import numpy as np
    import pandas as pd
    from anakim.dataset.endpoints import ALL_PORTS, ENDPOINTS, FEATURES, PerformanceCell
    from anakim.dataset.performance import RELEASE, SLOTS, TARGETS, final_labels, order_hash
    from anakim.dataset.performance_release import supplement
    from anakim.dataset.transfer import connectivity
    from anakim.dataset.release import read
    from anakim.pdk.catalog import digest
    from anakim.evaluation.performance import performance_scores, support_mean, fixed_topology
    from anakim.simulation.performance import TESTS, analysis_for, bench, category
if MODEL:
    import torch
    from anakim.models.circuit import support_stats
    from anakim.training.transfer import Grid, Fold, fit, performance_loss


class Crossings(unittest.TestCase):
    def test_only_optional_failed_measurements_are_masked(self):
        raw = "$DATA1\ntitle\nrow_id gain bw_hz temper alter#\n1 0 failed 25 1"
        args = ({1: {}}, ["gain", "bw_hz"], 25)
        self.assertEqual(measurements(raw, *args, ("bw_hz",)), {1: {"gain": 0.}})
        for changed in (raw.replace("1 0", "1 failed"), raw.replace("1 0", "2 0"),
                        raw.replace("failed", "nan"), raw.replace("25", "40")):
            with self.assertRaises(ValueError):
                measurements(changed, *args, ("bw_hz",))
        with self.assertRaises(ValueError):
            measurements(raw, *args)


@unittest.skipUnless(DATA, "install pandas")
class PhysicalTargets(unittest.TestCase):
    def test_published_benches_and_batch_pairs(self):
        release = ROOT / "data/releases" / RELEASE
        manifest = read(release / "manifest.json")
        for name, expected in manifest["inputs"].items():
            self.assertEqual(digest(ROOT / name), expected, name)
        for name, expected in manifest["audit"].items():
            self.assertEqual(digest(release / name), expected, name)
        self.assertEqual(manifest["targets"], {k: list(v) for k, v in TARGETS.items()})
        self.assertEqual(set(manifest["supplements"]), {category(t) for t in TESTS})
        batches = pd.read_csv(release / "batches.csv")
        self.assertFalse(batches.duplicated(["run_id", "batch_id"]).any())
        batches[["batch", "direction"]] = batches.batch_id.str.rsplit("-", n=1, expand=True)
        pairs = batches.pivot(index=["kind", "batch", "version"], columns="direction", values="rows")
        self.assertEqual(set(pairs), {"batch", "reverse"})
        self.assertTrue(pairs.batch.eq(pairs.reverse).all())
        self.assertEqual(pairs.groupby(level="kind").batch.sum().to_dict(),
                         {t: manifest["supplements"][category(t)]["rows"] for t in TESTS})

    def test_coverage(self):
        self.assertEqual(TARGETS.keys(), ENDPOINTS.keys())
        self.assertEqual(len(TESTS), len(set(TESTS)))
        for test in TESTS:
            text = bench(ROOT, test).read_text()
            self.assertIn("$top", text)
            self.assertIn(f".measure {analysis_for(test)} row_id", text)
            self.assertIn(category(test), TARGETS)
        forbidden = {"i_vdd", "idd_a", "preamp_v", "tail_v", "internal_v", "branch_v",
                     "functionality", "stage_v", "low_v", "high_v", "before_v", "after_v"}
        for metrics in TARGETS.values():
            self.assertGreaterEqual(len(metrics), 3)
            self.assertEqual(len(metrics), len(set(metrics)))
            self.assertFalse(forbidden.intersection(metrics))

    def test_physical_units_and_pvt_spans(self):
        ac = pd.DataFrame(dict(gain_db=[20.] * 3, gain1k=18., rail1k=-21.,
                               bw_hz=[3e6, np.nan, 5e6], unity_hz=1e7))
        rows = supplement("ota", ac, 1.).assign(design_id="aa", condition_id=["01", "02", "03"],
            gm_s=[1e-6, -1e-6, 0], temperature_c=[25, -40, 125], supply_power_w=0., pulse_swing_v=0.)
        self.assertNotEqual(order_hash(rows), order_hash(rows.iloc[::-1]))
        y = final_labels("ota", rows)
        self.assertEqual(y.gbw_hz[0], 30e6)
        self.assertTrue(np.isnan(y.gbw_hz[1]))
        self.assertEqual(y.psrr_1khz_db[1], 39)
        self.assertEqual(y.gm_span_s.dropna().tolist(), [2e-6])
        self.assertEqual(y.supply_power_w.tolist(), [0.] * 3)
        self.assertNotIn("rail1k", y)

    def test_zero_rail_response_is_not_finite_psrr(self):
        raw = pd.DataFrame(dict(rail1k=[-560., 0.], rail1m=[-20., -560.]))
        labels = supplement("bandgap", raw, 1.8)
        np.testing.assert_equal(labels.to_numpy(), [[np.nan, 20.], [0., np.nan]])

    def test_dc_and_timing(self):
        codes = pd.DataFrame([np.arange(8) * 0.1])
        np.testing.assert_allclose(supplement("dac_dc", codes, .8), 0., atol=1e-12)
        line = pd.DataFrame(dict(vnom=[.55], vlo=[.549]))
        self.assertAlmostEqual(supplement("ldo_dc", line, 2.).line_regulation[0], .05)
        edges = pd.DataFrame(dict(tplh_s=[1e-10, 11e-9], tphl_s=[2e-9, np.nan]))
        self.assertEqual(supplement("delay", edges, 1.).count().tolist(), [1, 1])


@unittest.skipUnless(MODEL, "install PyTorch and pandas")
class PhysicalModel(unittest.TestCase):
    def test_masked_loss_and_no_support(self):
        support = torch.tensor([[[0., float("nan")], [2., float("nan")]]])
        mean, scale = support_stats(support)
        self.assertEqual(mean.tolist(), [[[1., 0.]]])
        self.assertEqual(scale[0, 0, 1].item(), 1.)
        self.assertTrue((support_stats(support[:, :0])[1] == 1.).all())
        truth = torch.ones(2, 3, SLOTS)
        truth[0, :, 6] = torch.nan
        truth[1] = torch.nan
        pred = torch.zeros_like(truth, requires_grad=True)
        performance_loss(pred, truth, truth[:, :0]).backward()
        self.assertTrue(torch.equal(pred.grad != 0, torch.isfinite(truth)))

    def test_joint_predictions_and_scoring(self):
        graph = read(ROOT / "data/releases/phase5-v4/graphs.json")["delay_four"]
        rng = np.random.default_rng(7)
        y = np.full((3, 125, SLOTS), np.nan)
        y[..., :3] = rng.random((3, 125, 3)) * [1e-9, 1e-9, 1e-4]
        y[0, :, 0] = np.nan
        cell = PerformanceCell("delay", "delay_four", "asap7", "expansion",
            np.array([f"{i:064x}" for i in range(125)]), np.array(["train"] * 120 + ["test"] * 5),
            [dict(vdd_v=.7, temperature_c=t) for t in (-40, 25, 125)], connectivity(graph, ALL_PORTS),
            rng.random((3, 125, FEATURES), dtype=np.float32),
            rng.random((3, 125, len(graph["instances"]), 8), dtype=np.float32), y)
        grid = Grid([cell], "cpu", relative=True)
        model, _ = fit(grid, Fold("", ""), 6, 17, 16, 1, 4, 8)
        for k in (0, 10):
            pred = grid.evaluate(model, 0, k, "test", 17)
            grid.y[:, :, 120:] = -99 if k else torch.nan
            np.testing.assert_array_equal(pred, grid.evaluate(model, 0, k, "test", 17))
            scores = list(performance_scores(cell, pred * cell.unit, "anakim", k))
            self.assertEqual({r["metric"] for r in scores}, set(TARGETS["delay"]))
            self.assertEqual(sum(r["scored"] for r in scores), 40)
        if find_spec("sklearn"):
            gp = fixed_topology(cell, 10, 17, "gp")
            self.assertTrue(np.isfinite(gp[..., :3]).all())
        before = support_mean(cell, 10, 17)
        cell.y[:, 120:] = -999.
        np.testing.assert_array_equal(support_mean(cell, 10, 17), before)
        if find_spec("sklearn"):
            np.testing.assert_array_equal(fixed_topology(cell, 10, 17, "gp"), gp)
