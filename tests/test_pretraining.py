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
    from anakim.dataset.operation import additions_needed, design_status, operating, require_quality, study_counts
    from anakim.dataset.performance import FINAL_TARGETS
    from anakim.dataset.phases import Dataset, PHASES
    from anakim.dataset.specifications import LIMITS, check_metric, limits, validate_limits
    from anakim.simulation import reliability
    from anakim.simulation.benchmarks import STRICT_SWITCHES
    from anakim.simulation.performance import check_response_labels


@unittest.skipUnless(AVAILABLE, "install data dependencies")
class DesignTests(unittest.TestCase):
    def test_all_three_distinct_points_within_one_split(self):
        rows = pd.DataFrame(dict(design_id=["a"] * 3 + ["b"] * 3, split="train", pdk="sky130",
                                 topology="toy", temperature_c=[125, -40, 25] * 2, vdd_v=1.8,
                                 status="completed", functionality="functional"))
        rows[list(FINAL_TARGETS["ota"])] = float("nan")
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
        categories = pd.DataFrame([dict(axis=a, category=k, designs=20, working=14, original_working=9,
                                        full_pass=6, unknown_points=0)
                                   for a in ("train", "release", "technology", "topology") for k in FINAL_TARGETS])
        require_quality(categories)
        with self.assertRaises(ValueError):
            require_quality(categories.iloc[1:])
        with self.assertRaises(ValueError):
            require_quality(categories.drop(columns="original_working"))
        for axis in categories.axis.unique():
            for basic, strict, full in ((70000, 45001, 30001), (100001, 45000, 30001), (100001, 100002, 30001),
                                        (100001, None, 30001), (70001, 45001, 30000), (70001, 45001, 45002),
                                        (70001, 45001, None)):
                bad = categories.copy()
                mask = bad.axis.eq(axis) & bad.category.eq("sampler")
                bad.loc[mask, ["designs", "working", "original_working", "full_pass"]] = [100001, basic, strict, full]
                with self.assertRaisesRegex(ValueError, "quality|incomplete"):
                    require_quality(bad)

    def test_additions_grow_the_denominator(self):
        for percent in (30, 45, 70):
            for total in (1, 7, 20, 100001):
                for passes in (0, total // 4, total // 2, total):
                    extra = additions_needed(total, passes, percent)
                    self.assertGreaterEqual(extra, 0)
                    self.assertGreaterEqual((passes + extra) * 100, (total + extra) * percent)
                    if extra:
                        self.assertLess((passes + extra - 1) * 100, (total + extra - 1) * percent)

    def test_one_strict_failure_is_enough_even_if_all_points_work(self):
        rows = pd.DataFrame(dict(design_id="a", split="train", topology="series_hold", pdk="icsprout55",
                                 temperature_c=[25, -40, 125], vdd_v=1., status="completed", low_v=.25,
                                 high_v=.75, track_v=.75, droop_v=[0, 0, .03],
                                 functionality=["functional", "functional", "nonfunctional"]))
        rows[[m for m in FINAL_TARGETS["sampler"] if m not in rows]] = float("nan")
        design = design_status("sampler", rows).iloc[0]
        self.assertTrue(design.working)
        self.assertEqual(design.original_points, 2)
        self.assertFalse(design.original_working)

    def test_every_bound_is_inclusive_and_required_at_its_declared_points(self):
        import numpy as np

        self.assertEqual(sum(map(len, limits().values())), 591)
        for kind, rules in limits().items():
            self.assertEqual(tuple(r.metric for r in rules), FINAL_TARGETS[kind])
            for rule in rules:
                for endpoint in (rule.minimum, rule.maximum):
                    if np.isfinite(endpoint):
                        sample = endpoint * (2 if rule.scale == "VDD" else 1)
                        self.assertTrue(check_metric(rule, np.array([sample]), np.array([2.]))[0])
                        if rule.value == "magnitude":
                            self.assertTrue(check_metric(rule, np.array([-sample]), np.array([2.]))[0])
        rows = pd.DataFrame(dict(design_id="a", split="train", pdk="toy", topology="toy",
                                 temperature_c=[-40, 25, 125], vdd_v=1., status="completed",
                                 functionality="functional"))
        for r in limits()["ota"]:
            value = r.minimum if np.isfinite(r.minimum) else r.maximum
            rows[r.metric] = [np.nan, value, np.nan] if r.pvt == "nominal" else value
        self.assertTrue(design_status("ota", rows).full_pass.item())
        for field, point, value in (("gm_span_s", 1, np.nan), ("noise_1mhz_vrthz", 0, np.inf),
                                    ("phase_margin_deg", 2, 0), ("offset_v", 0, -1)):
            bad = rows.copy()
            bad.loc[point, field] = value
            result = design_status("ota", bad).iloc[0]
            self.assertTrue(result.original_working)
            self.assertFalse(result.full_pass)
            self.assertEqual(result.complete, np.isfinite(value))
        rows.loc[0, "functionality"] = "nonfunctional"
        failed = design_status("ota", rows).iloc[0]
        self.assertTrue(failed.within_limits)
        self.assertFalse(failed.full_pass)
        with self.assertRaises(ValueError):
            design_status("ota", rows.assign(gm_span_s=0.))

    def test_limit_registry_rejects_bad_scales_missing_rules_and_extra_probes(self):
        table = pd.read_csv(ROOT / LIMITS)
        for invalid in (table.iloc[1:], pd.concat([table, table.iloc[:1]]), table.assign(unit="V"),
                        table.assign(pvt="nominal"), table.assign(scale="physical"), table.assign(value="wrong"),
                        table.assign(minimum=1, maximum=0), table.assign(minimum=float("nan"), maximum=float("nan"))):
            with self.assertRaises(ValueError):
                validate_limits(invalid)

    def test_near_threshold_order_changes_are_rejected(self):
        for kind, pair in (
            ("sampler", dict(low_v=.25, high_v=.75, track_v=.75, initial_v=.75, i_vdd=0)),
            ("mux", dict(before_v=.2, high_v=.8, branch_v=.8, low_v=.2, i_vdd=0)),
        ):
            limit = .3 if kind == "sampler" else .28
            with self.assertRaisesRegex(ValueError, "order-dependent"):
                check_response_labels(kind + "_functional", 1., {1: dict(pair, low_v=limit - 1e-9)},
                                      {1: dict(pair, low_v=limit + 1e-9)})

    def test_checked_releases_and_frozen_draw(self):
        datasets = [Dataset(phase, ROOT / "data/releases") for phase in PHASES]
        summary, processes = study_counts(datasets)
        require_quality(summary)
        totals = summary.groupby("axis").sum(numeric_only=True)
        shared = 39696 + 7011 + 201797 + 432396
        self.assertEqual(totals.added.to_dict(), {a: shared + (5 if a == "technology" else 7) * 4096
                                                  for a in totals.index})
        self.assertFalse(summary.shortfall.any())
        self.assertFalse(summary.strict_shortfall.any())
        self.assertFalse(summary.full_shortfall.any())
        self.assertTrue(summary.full_pass.le(summary.within_limits).all())
        self.assertTrue(summary.full_pass.le(summary.original_working).all())
        self.assertTrue(summary.within_limits.le(summary.complete).all())
        self.assertTrue(summary.strict_fraction.eq(summary.original_working / summary.designs).all())
        self.assertFalse(totals.lost.any())
        other = processes.loc[processes.added.gt(0) & processes.pdk.ne("icsprout55")]
        self.assertEqual(set(other.category), {"bandgap"})
        self.assertTrue(other.added.eq(4096).all())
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

    def test_new_cells_use_the_frozen_draw_and_no_evaluation_designs(self):
        ds = Dataset("phase5", ROOT / "data/releases")
        graphs, kit = ds.load("graphs"), "icsprout55"
        config = read(ROOT / STRICT_SWITCHES)
        campaign = ds.manifest["extension"]["campaigns"][STRICT_SWITCHES]
        for top, spec in config["circuits"].items():
            kind = spec["category"]
            args = (ROOT, config, top, graphs[top], kit, ds.load("models")[kit], ["width", *spec["levels"]])
            frozen = reliability.draw(*args)
            self.assertEqual(frozen.design_id.nunique(), spec["train"])
            self.assertTrue(frozen.group_id.is_unique and frozen.split.eq("train").all())
            rows = ds.table(kind, ["topology", "pdk", "design_id", "temperature_c", "split", "run_id"])
            cell = rows[rows.topology.eq(top) & rows.pdk.eq(kit)]
            self.assertTrue(cell.split.eq("train").all())
            cell = cell[cell.run_id.isin([campaign["run"], *campaign["reuse"]])]
            self.assertEqual(set(cell.temperature_c), {-40, 25, 125})
            for _, part in cell.groupby("temperature_c"):
                self.assertTrue(part.design_id.reset_index(drop=True).equals(frozen.design_id))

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
