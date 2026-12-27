"""Offline checks for the accuracy study and label-free support selection."""

from importlib.util import find_spec
from pathlib import Path
import sys
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "src"))
AVAILABLE = all(find_spec(p) for p in ("torch", "numpy", "pandas", "scipy", "sklearn"))
if AVAILABLE:
    import numpy as np
    import pandas as pd
    import torch
    from anakim.dataset.endpoints import PerformanceCell
    from anakim.evaluation.accuracy import curves, results, support_summary
    from anakim.evaluation.support import ordered_cell, select
    from anakim.training.paired import Experiment


@unittest.skipUnless(AVAILABLE, "install training dependencies")
class AccuracyTests(unittest.TestCase):
    def test_graph_only_capacity(self):
        with torch.device("meta"):
            for tier, n in [(12, 7088156), (41, 24415032), (165, 97186872)]:
                model = Experiment("graph", tier).model(109)
                self.assertEqual(sum(p.numel() for p in model.parameters()), n)
                self.assertEqual(len(model.blocks), 4)
        with self.assertRaises(ValueError):
            Experiment("scratch", 41).model(109)

    def test_selection_is_nested_and_ignores_outcomes_and_query_inputs(self):
        x = np.zeros((3, 8, 109))
        x[:, :, 0] = [0, 1, 2, 3, 4, 5, 6, 7]
        y = np.ones((3, 8, 24))
        c = PerformanceCell("delay", "t", "asap7", "expansion", np.arange(8),
                            np.array(["train"] * 5 + ["validation", "test", "test"]), [], (),
                            x, np.zeros((3, 8, 1, 8)), y)
        for rule in ("gsx", "herding"):
            a = ordered_cell(c, rule, 5)
            x[:, 5:, 0] += 1000
            y[:] *= -1
            b = ordered_cell(c, rule, 3, include_test=True)
            self.assertEqual(a.ids[0], 2)
            np.testing.assert_equal(a.ids[:3], b.ids[:3])
            np.testing.assert_equal(b.ids[3:], [5, 6, 7])
            self.assertEqual(len(set(select(np.array([[0], [0], [1], [1]]), 4, rule))), 4)
            with self.assertRaises(ValueError):
                ordered_cell(c, rule, 6)

    def test_thresholds_and_common_roster(self):
        rows = []
        for k in (10, 100):
            for t in (["dense", "sparse"] if k == 10 else ["dense"]):
                for draw in (17, 29):
                    for name, mape, r2 in [("a", 10., .9), ("b", 0., .4), ("c", 20., 1.),
                                           ("d", 0., np.nan), ("e", 6. if draw == 17 else 14., .95)]:
                        row = dict(population="fixed", method="graph", mode="asinh", depth=12, parameters=7088156,
                                   cap=0, seed=1, steps=9600, batch=24, peak_lr=.0002, fold=-1, support=k,
                                   split="test", pdk="asap7", category="delay", topology=t, metric=name, unit="s",
                                   first=False, queries=2, scored=6, mape_n=6, missing=0, draw=draw,
                                   mae=0., worst_pvt=0., mape=mape, r2=r2)
                        rows.append(dict(row, **{"ref_" + j: row[j] for j in
                                                 ("scored", "mape_n", "mae", "worst_pvt", "mape", "r2")}))
        data = pd.DataFrame(rows)
        table = curves(results(data))
        full = table.query("cohort == 'eligible' and support == 10 and pdk == 'both'").iloc[0]
        fixed = table.query("cohort == 'common100' and support == 10 and pdk == 'both'").iloc[0]
        self.assertEqual((full.topologies, full.query_designs, full.support_designs), (2, 4, 20))
        self.assertEqual((fixed.triples, fixed.joint_n, fixed.passed, fixed.passed_all_draws), (5, 4, 2, 1))
        self.assertEqual((fixed.pass_pct, fixed.mape_only, fixed.r2_only), (50., 1, 1))
        with self.assertRaises(ValueError):
            results(pd.concat([data, data.iloc[:1]]))

    def test_common_controls_keep_abstentions_visible(self):
        data = pd.DataFrame([dict(rule="random", method=m, prefix="x", pdk="asap7", topology="t", metric=j,
                                  support=10, measured=4, scored=0 if j == "b" and m == "gp" else 4, mape=1., r2=1.)
                             for m in ("gp", "graph") for j in ("a", "b")])
        out = support_summary(data)
        self.assertEqual(list(out.common), [1, 1])
        self.assertEqual(list(out.scored), [4, 8])
        data.loc[0, "prefix"] = "wrong"
        with self.assertRaises(ValueError):
            support_summary(data)
