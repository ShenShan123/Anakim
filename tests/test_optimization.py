"""Check the targeted sizing constraints and separation of delayed responses from targets."""

from importlib.util import find_spec
from pathlib import Path
import sys
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))

if find_spec("pandas"):
    import numpy as np
    import pandas as pd

    from anakim.dataset.optimization import require_passes
    from anakim.dataset.performance import TARGETS
    from anakim.design.optimization import EXTRA, extend, geometry, parents, select
    from anakim.performance.metrics import convert
    from anakim.simulation.performance import bench
    from anakim.simulation.optimization import bind_lengths
    from anakim.simulation.windows import classify, extended


@unittest.skipUnless(find_spec("pandas"), "install pandas")
class OptimizationTests(unittest.TestCase):
    def setUp(self):
        def design(name, width, **kwargs):
            return pd.DataFrame(dict(design_id=name, width=width, topology="unit", pdk="kit", split="train",
                                     corner="TT", temperature_c=[-40, 25, 125], condition_id=list("abc"),
                                     vdd_v=1., functionality="functional", x=1., y=0., z=1.)).assign(**kwargs)
        self.rows = pd.concat([
            design("source", 2, y=np.nan, z=np.nan, retune_outcome="partial", retune_design_id="old"),
            design("old", 1, z=np.nan),
            design("held", 3, split="test")], ignore_index=True)
        self.new = pd.concat([
            design("lost_zero", 3, y=[0., 0., np.nan]),
            design("lost_pass", 4, functionality=["functional", "nonfunctional", "functional"]),
            design("balanced", 6, z=[0., np.nan, 1.]),
            design("same_distance", 6, z=[0., 1., np.nan])], ignore_index=True)
        self.targets = patch.dict(TARGETS, example=("x", "y", "z"))
        self.targets.start()
        self.addCleanup(self.targets.stop)

    def test_one_vector_retains_incumbent_zeros_and_passes_on_every_pvt(self):
        original = self.rows.copy()
        chosen = select("example", self.rows, self.new.sample(frac=1, random_state=1), ["width"])
        self.assertEqual(chosen.optimized_design_id.tolist(), ["balanced"] * 3)
        self.assertEqual(chosen.optimized_z.isna().tolist(), [False, True, False])
        self.assertTrue(chosen.optimization_outcome.eq("partial").all())
        self.assertTrue(chosen.optimized_width.eq(6).all())
        pd.testing.assert_frame_equal(original, self.rows)
        no_gain = select("example", self.rows, self.new.iloc[:6], ["width"])
        self.assertTrue(no_gain.optimization_outcome.eq("unchanged").all())
        self.assertTrue(no_gain.optimized_design_id.isna().all())

    def test_rejects_holdouts_mismatched_pvts_and_inconsistent_vectors(self):
        with self.assertRaises(ValueError):
            parents("example", self.rows, ["width"])
        for name, value in (("split", "validation"), ("width", 9), ("vdd_v", .9), ("pdk", "other")):
            changed = self.new.copy()
            changed.loc[0, name] = value
            with self.assertRaises(ValueError):
                select("example", self.rows, changed, ["width"])
        g = dict(inp=2, mir=4, tail=6, minp=2, mmir=1, mtail=1)
        self.assertEqual(geometry("ota", g), geometry("ota", dict(g, inp=4, minp=1, vb=.7)))

    def test_no_credit_for_numerical_disputes(self):
        result = select("example", self.rows.assign(z_reason="solver_disagreement"), self.new, ["width"])
        self.assertTrue(result.optimization_outcome.eq("unchanged").all())

    def test_finalists_must_pass_even_if_another_setting_is_selected(self):
        good = self.new.assign(functionality="functional", y=0., z=0.)
        require_passes("example", good)
        for name, value in (("y", np.nan), ("z", np.inf), ("functionality", "nonfunctional"),
                            ("temperature_c", 25), ("split", "test")):
            bad = good.copy()
            bad.loc[0, name] = value
            with self.assertRaises(ValueError):
                require_passes("example", bad)
        with self.assertRaises(ValueError):
            require_passes("example", good.iloc[1:])

    def test_follow_up_sizing_excludes_held_out_geometries(self):
        base = self.new.iloc[:3]
        settings = [dict(width=7, lch=150), dict(width=8, lch=250)]
        with patch("anakim.design.optimization.finalists", return_value=settings):
            args = ROOT, "comparator", "unit", "sky130", self.rows, ["width"], base
            result = extend(*args)
            self.assertEqual(result.lch.tolist(), [500] * 3 + [150] * 3 + [250] * 3)
            settings[1]["width"] = 3
            with self.assertRaises(ValueError):
                extend(*args)
            settings[1] = dict(width=8, lch=149)
            with self.assertRaises(ValueError):
                extend(*args)

    def test_length_and_pass_count_only_bind_to_the_pass_device(self):
        source = ("X1 ref in src 0 n L=0.5 W='inp*0.001'\n"
                  "X6 vdd gate out 0 n L=0.5 W='drive*0.001' M=8\n"
                  ".DATA candidates rid inp drive\n.ENDDATA\n")
        deck = bind_lengths(source, "ldo", "nmos_pass", "sky130")
        self.assertEqual(deck.splitlines()[0], source.splitlines()[0])
        self.assertIn("L='ldrive*0.001' W='drive*0.001' M='mdrive'", deck)
        self.assertTrue(deck.splitlines()[2].endswith(" ".join(EXTRA["ldo"])))
        with self.assertRaises(ValueError):
            bind_lengths(source.replace("X6", "X7"), "ldo", "nmos_pass", "sky130")

    def test_extended_holds_exclude_subsequent_stimuli(self):
        amp = bench(ROOT, "opamp_step").read_text()
        self.assertNotIn("10.001u", extended(amp, "settling_time_s"))
        rise = extended(amp, "slew_rise_vps")
        self.assertIn("15.001u '0.8*vd'", rise)
        self.assertNotIn("20.001u", rise)
        self.assertIn("20.001u", extended(amp, "slew_fall_vps"))
        ldo = bench(ROOT, "ldo_load").read_text()
        self.assertNotIn("10.01u", extended(ldo, "startup_time_s"))
        load = extended(ldo, "recovery_time_s")
        self.assertIn("10.01u 1)", load)
        self.assertNotIn("20.01u", load)

    def test_late_is_diagnostic_even_with_clean_replays(self):
        probe = dict(final=.7, bottom=.699, peak=.701, above=19.6e-6)
        self.assertEqual(classify("recovery_time_s", [probe] * 4, 1.)[0], "late")
        missing = dict(final=.7, bottom=.699, peak=.701)
        self.assertEqual(classify("recovery_time_s", [probe, missing], 1.)[0], "unstable")
        # Even numerically close crossings can straddle the final settling guard.
        cutoff = 40e-6 - .05 * (40e-6 - 25e-9)
        borderline = [dict(probe, above=cutoff + dt) for dt in (-1e-10, 1e-10)]
        self.assertEqual(classify("startup_time_s", borderline, 1.), ("unstable", None))
        slew = dict(first_at=19.99e-6, last_at=20.01e-6)
        self.assertEqual(classify("slew_rise_vps", [slew] * 4, 1.)[0], "late")
        crossing = dict(small_s=50e-9, large_s=10e-9, reset_s=2e-9, kick_hi=.1, kick_lo=-.2)
        self.assertEqual(classify("delay_small_s", [crossing] * 4, 1.)[0], "late")
        labels = convert("comparator_edges", pd.DataFrame([crossing]), 1., None)
        self.assertTrue(labels.delay_small_s.isna().all())
        self.assertEqual(labels.delay_s.iloc[0], 10e-9)
        self.assertEqual(classify("delay_small_s", [{}] * 4, 1.), ("absent", None))


if __name__ == "__main__":
    unittest.main()
