"""Distinct-design operation, complete training populations and independent initialization."""

from importlib.util import find_spec
from pathlib import Path
import sys
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(ROOT / "src"), str(ROOT / "scripts")]
AVAILABLE = all(find_spec(name) for name in ("numpy", "pandas"))

if AVAILABLE:
    import pandas as pd

    from anakim.dataset.files import read
    from anakim.dataset.operation import design_status, operating, require_quality, study_counts
    from anakim.dataset.performance import FINAL_TARGETS
    from anakim.dataset.phases import Dataset, PHASES
    from anakim.simulation import reliability


@unittest.skipUnless(AVAILABLE, "install data dependencies")
class DesignTests(unittest.TestCase):
    def test_all_three_distinct_points_within_one_split(self):
        rows = pd.DataFrame(dict(design_id=["a"] * 3 + ["b"] * 3, split="train", pdk="sky130",
                                 topology="toy", temperature_c=[125, -40, 25] * 2, vdd_v=1.8,
                                 status="completed", functionality="functional"))
        rows.loc[0, "functionality"] = "nonfunctional"
        self.assertEqual(design_status("ota", rows).working.tolist(), [False, True])
        rows.loc[4, ["status", "functionality"]] = ["timeout", "unknown"]
        result = design_status("ota", rows.sample(frac=1, random_state=3))
        self.assertEqual(result.unknown_points.sum(), 1)
        self.assertFalse(result.working.any())
        for field, value in (("temperature_c", 25), ("split", "test"), ("pdk", "asap7")):
            invalid = rows.copy()
            invalid.loc[0, field] = value
            with self.assertRaises(ValueError):
                design_status("ota", invalid)
        with self.assertRaises(ValueError):
            design_status("ota", rows.iloc[:-1])

    def test_weaker_performance_still_requires_an_operating_circuit(self):
        cases = [
            ("opamp", dict(before_v=.6, after_v=.66, step_gain=.6, late_span_v=.04), dict(late_span_v=.07)),
            ("ldo", dict(before_v=.62, after_v=.61, late_span_v=.03, load_regulation_v=.01), dict(after_v=.0)),
            ("differential", dict(stage_v=.2, before_v=-.01, after_v=.01, step_gain=.6,
                                  neg_v=.47, pos_v=.53), dict(before_v=.01)),
            ("buck", dict(supply_power_w=.01, sw_hi=.9, sw_lo=.1, ripple_v=.1,
                          **{f"cy{i}_v": .41 for i in range(1, 6)}), dict(sw_hi=.2)),
            ("converter", dict(ratio=.39, ripple_v=.05, settling_shift_v=.01, supply_power_w=.1),
             dict(supply_power_w=0)),
            ("sampler", dict(low_v=.4, high_v=.7, track_v=.72, droop_v=.02), dict(high_v=.51)),
            ("mux", dict(before_v=.4, high_v=.72, low_v=.36, max_error_v=.2, branch_v=.8), dict(branch_v=.4)),
        ]
        for kind, valid, broken in cases:
            with self.subTest(kind=kind):
                frame = pd.DataFrame([valid, valid | broken]).assign(vdd_v=1.)
                self.assertEqual(operating(kind, frame).tolist(), [True, False])

    def test_exact_cutoff_and_missing_categories(self):
        categories = pd.DataFrame([dict(axis=a, category=k, designs=20, working=10, unknown_points=0)
                                   for a in ("train", "release", "technology", "topology") for k in FINAL_TARGETS])
        require_quality(categories)
        with self.assertRaises(ValueError):
            require_quality(categories.iloc[1:])
        categories.loc[0, ["designs", "working"]] = [100001, 50000]
        with self.assertRaises(ValueError):
            require_quality(categories)

    def test_checked_releases_and_frozen_draw(self):
        datasets = [Dataset(phase, ROOT / "data/releases") for phase in PHASES]
        summary, processes = study_counts(datasets)
        require_quality(summary)
        totals = summary.groupby("axis").sum(numeric_only=True)
        self.assertEqual(totals.added.tolist(), [39696] * 4)
        self.assertFalse(totals.lost.any())
        self.assertEqual(set(processes[processes.added.gt(0)].pdk), {"icsprout55"})
        own = summary[summary.axis.eq("release")].set_index("category")
        checks = datasets[1].design_status("samplebank")
        self.assertTrue(checks.design_id.is_unique)
        self.assertEqual(checks.working.sum(), own.at["samplebank", "working"])
        self.assertTrue(checks.working.equals(checks.points.eq(3)))
        config = read(ROOT / reliability.SPACE)
        model = datasets[0].load("models")["icsprout55"]
        graph = datasets[1].load("graphs")["series_hold_bank"]
        args = (ROOT, config, "series_hold_bank", graph, "icsprout55", model, ["width", "mir", "vb"])
        rows = reliability.draw(*args)
        pd.testing.assert_frame_equal(rows, reliability.draw(*args))
        self.assertTrue(rows.split.eq("train").all())
        self.assertFalse(rows.duplicated(["width", "mir"]).any())
        old = read(ROOT / "configs/spaces/ota_5t/icsprout55.json")["pilot_sizes"]
        self.assertFalse(rows.width.isin(old).any() or rows.mir.isin(old).any())

    @unittest.skipUnless(find_spec("torch") and find_spec("sklearn"), "install training dependencies")
    def test_independent_runs_never_load_a_control(self):
        from transfer_axes import INDEPENDENT, initialize, study_job
        with patch("transfer_axes.parent", side_effect=AssertionError("unexpected joint checkpoint")):
            for axis in INDEPENDENT:
                job = study_job(axis, "matched_both", 17)
                self.assertEqual((job.steps, job.peak_lr), (48000, .0004))
                with self.assertRaises(ValueError):
                    initialize(job, axis, {}, "cpu", {}, "joint")
                with patch.object(type(job), "model") as model:
                    _, checkpoint = initialize(job, axis, {}, "cpu", {}, None)
                    model.assert_called_once_with(109)
                    self.assertIsNone(checkpoint)
