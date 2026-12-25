"""Evidence, mask and split invariants of performance recovery."""

from importlib.util import find_spec
from io import StringIO
from pathlib import Path
import sys
import unittest
from unittest.mock import Mock, patch

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))

if find_spec("pandas"):
    import numpy as np
    import pandas as pd
    from anakim.dataset.confirmation import confirmed
    from anakim.dataset.outcomes import annotate, diagnostics, validate_reasons
    from anakim.dataset.performance import TARGETS, outcomes
    from anakim.design.retune import retune
    from anakim.simulation.confirmation import recovery, samples_for, settings


@unittest.skipUnless(find_spec("pandas"), "install pandas")
class ConfirmationTests(unittest.TestCase):
    def test_zero_requires_voltage_bounds_and_no_later_crossing(self):
        s = dict(heavy=.7, step_min=.694, step_max=.706)
        self.assertEqual(recovery([s, s]), (0., None))
        for change in (dict(step_min=.692), dict(step_max=.708), dict(heavy=0.),
                       dict(step_min=.695), dict(step_hi=12e-6)):
            value, reason = recovery([s, dict(s, **change)])
            self.assertTrue(np.isnan(value))
            self.assertEqual(reason, "solver_disagreement")
        entered = dict(s, step_min=.691, step_lo=11.005e-6)
        self.assertAlmostEqual(recovery([entered, entered])[0], 1e-6, places=14)
        self.assertEqual(recovery([dict(s, step_hi=19.9e-6)] * 2)[1], "late_band_crossing")

    def test_refinement_selects_both_orders_by_id(self):
        readings = {(level, direction): {1: level, 2: level} for level in ("base", "fine")
                    for direction in ("batch", "reverse")}
        readings.update({(level, direction): {2: level} for level in ("tight", "tighter")
                         for direction in ("batch", "reverse", "single")})
        self.assertEqual(samples_for(readings, 1), ["base", "base", "fine", "fine"])
        self.assertCountEqual(samples_for(readings, 2), ["tight", "tighter"] * 3)
        del readings["tighter", "reverse"]
        with self.assertRaises(KeyError):
            samples_for(readings, 2)

    def test_disputed_slew_needs_agreement_and_an_in_window_pair(self):
        s = dict(peak=.75, final=.7, initial=.6, rise_s=1e-9)
        value, reason = confirmed("opamp_step", "slew_rise_vps", [s] * 6, 1.)
        self.assertAlmostEqual(value, 1.8e8)
        self.assertIsNone(reason)
        for different in (dict(s, rise_s=1.1e-9), {}):
            self.assertEqual(confirmed("opamp_step", "slew_rise_vps", [s, different], 1.)[1], "solver_disagreement")
        missing = dict(s)
        del missing["rise_s"]
        value, reason = confirmed("opamp_step", "slew_rise_vps", [missing] * 6, 1.)
        self.assertTrue(np.isnan(value))
        self.assertIsNone(reason)

    def test_refinement_keeps_the_load_step(self):
        original = (ROOT / "circuits/ldo/shared/tb_load.sp").read_text()
        for level in ("base", "fine", "tight", "tighter", "grid", "dense"):
            deck = settings("ldo_load", original, level)
            self.assertIn("step_min min v(out) from=10.005u to=20u", deck)
            for line in original.splitlines():
                if line.startswith(("Vstep", "Gload", "Xdut")):
                    self.assertIn(line, deck)
            self.assertEqual("Rgrid grid 0 1meg" in deck, level in ("grid", "dense"))

    def test_reasons_match_only_eligible_blanks(self):
        rows = pd.DataFrame(0., index=range(3), columns=TARGETS["bandgap"])
        rows = rows.assign(temperature_c=[-40, 25, 125], pdk="sky130", tempco_ppm_c=np.nan,
                           startup_time_s=[np.nan, np.nan, 0.])
        rows.loc[[0, 2], "ref_span_v"] = np.nan
        raw = pd.DataFrame(dict(final=[.001, .7, .7], below=[np.nan, 9.9e-6, 25e-9], above=np.nan))
        audit = pd.DataFrame(index=rows.index)
        annotate("bandgap", rows, audit, diagnostics("bandgap_start", raw, 1.))
        counts = validate_reasons("bandgap", rows, audit)
        self.assertEqual(sum(x["missing"] for x in counts), 3)
        self.assertEqual(audit.startup_time_s_reason[:2].tolist(), ["reference_too_small", "late_band_crossing"])
        self.assertTrue(pd.isna(audit.startup_time_s_reason[2]))
        for i in (0, 1):
            wrong = audit.copy()
            wrong.loc[i, "tempco_ppm_c_reason"] = "reference_too_small" if i == 0 else None
            with self.assertRaisesRegex(ValueError, "mask"):
                validate_reasons("bandgap", rows, wrong)

    def test_reader_separates_zero_missing_and_off_nominal(self):
        dataset = Mock()
        dataset.table.return_value = pd.DataFrame(dict(
            design_id=["a"] * 3, condition_id=["cold", "nominal", "hot"], temperature_c=[-40, 25, 125],
            ref_span_v=[np.nan, 0., np.nan], startup_time_s=[0., np.nan, 1e-8]))
        audit = "design_id,condition_id,startup_time_s_reason\na,cold,\na,nominal,late_band_crossing\na,hot,\n"
        with patch.dict(TARGETS, example=("ref_span_v", "startup_time_s")):
            dataset.file.return_value = StringIO(audit)
            state = outcomes(dataset, "example")
            self.assertEqual(state.ref_span_v.tolist(), ["nominal_only", "measured", "nominal_only"])
            self.assertEqual(state.startup_time_s.tolist(), ["measured", "late_band_crossing", "measured"])
            dataset.file.return_value = StringIO(audit.replace("late_band_crossing", ""))
            with self.assertRaisesRegex(ValueError, "unexplained"):
                outcomes(dataset, "example")
            dataset.file.return_value = StringIO(audit.replace("a,cold", "b,cold"))
            with self.assertRaisesRegex(ValueError, "misaligned"):
                outcomes(dataset, "example")

    def test_retune_keeps_all_pvts_and_never_uses_an_evaluation_candidate(self):
        rows = []
        for design, width in zip("abcde", [1, 2, 3, 4, 5]):
            for temp in (-40, 25, 125):
                rows.append(dict(design_id=design, topology="c", pdk="kit", corner="TT", temperature_c=temp,
                                 vdd_v=1., width=width, split="test" if design == "b" else "train",
                                 functionality="nonfunctional" if design == "d" and temp == 125 else "functional",
                                 x=np.nan if design == "a" else 0., y=np.nan if design == "c" and temp == -40 else 0.))
        frame = pd.DataFrame(rows).sample(frac=1, random_state=3)
        with patch.dict(TARGETS, example=("x", "y")):
            links = retune("example", frame, ["width"])
            self.assertTrue(links.retune_design_id[frame.design_id.eq("a")].eq("e").all())
            self.assertTrue(links[frame.split.eq("test")].isna().all().all())
            without = frame[~frame.design_id.eq("e")]
            links = retune("example", without, ["width"])
            self.assertTrue(links.retune_outcome[without.design_id.eq("a")].eq("no_improvement").all())


if __name__ == "__main__":
    unittest.main()
