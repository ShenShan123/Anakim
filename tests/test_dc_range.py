"""Check the DC extension with synthetic transfers and known threshold crossings."""

from importlib.util import find_spec
from pathlib import Path
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))

from anakim.performance.dc_range import crossing, resolve

if find_spec("pandas"):
    from anakim.simulation.range_check import bracket, focused


class RangeTests(unittest.TestCase):
    def test_signed_offsets_and_independent_checks(self):
        for sign in (-1, 1):
            def response(x):
                return (x - sign * .348) * 1e-6
            scan, raw = {}, {}
            for polarity, direction in (("neg", -1), ("pos", 1)):
                for i in (2, 300, 400):
                    scan[polarity + str(i)] = response(direction * i / 1000)
                raw[polarity + "1"] = scan[polarity + "2"]
                for i in range(21):
                    raw[polarity + str(i + 2)] = response(direction * (.30 + i * .005))
            args = "offset_v", 300 * sign, True, 1., scan
            state, coarse, fine = resolve(*args, [raw, raw])
            self.assertEqual(state, "recovered")
            self.assertAlmostEqual(fine, sign * .348)
            self.assertAlmostEqual(coarse, fine)
            self.assertEqual(resolve(*args, [raw, dict(raw, pos3=1.)])[0], "solver_disagreement")
            with self.assertRaisesRegex(ValueError, "both sweep"):
                resolve(*args, [raw])

    def test_compression_uses_original_small_signal_amplitude(self):
        for ota in (False, True):
            ref = .002 if ota else .001
            raw = dict(pos1=ref, neg1=-ref)
            for i in range(21):
                x = .4 + .005*i
                y = x * (10**(-1/20) + .455 - x)
                raw["pos" + str(i + 2)] = y
                raw["neg" + str(i + 2)] = -y
            for v in crossing("p1db_v", raw, 400, ota, 1.):
                self.assertAlmostEqual(v, .455)
            raw["neg1"], raw["pos1"] = 0., 0.
            self.assertIsNone(crossing("p1db_v", raw, 400, ota, 1.))

    @unittest.skipUnless(find_spec("pandas"), "install pandas")
    def test_sweep_stops_at_rails_and_keeps_first_null(self):
        signals = {f"{s}{x}": 1e-5 for s in ("neg", "pos") for x in range(200, 701, 100)}
        self.assertIsNone(bracket(signals, "offset_v", True))
        self.assertEqual(bracket(dict(signals, neg700=-1e-5, pos400=-1e-5), "offset_v", True), -600)
        self.assertIsNone(bracket(dict(pos1=.001, pos400=.4, pos500=.5, pos600=.6), "p1db_v", False))
        for ota, name in ((True, "ota/shared/tb_clamp_range.sp"), (False, "differential/shared/tb_extended_range.sp")):
            bench = (ROOT / "circuits" / name).read_text()
            for n in (20, 80):
                deck = focused(bench, ota, True, n)
                self.assertIn(" spanlo\n.ENDDATA", deck)
                self.assertIn("dv=0.05", deck)
                self.assertIn(f".measure dc pos{n+2} ", deck)
                self.assertEqual(f".measure dc neg{n+2} " in deck, ota)
                self.assertIn("Ep ip cm x 0 '0.5*vd'", deck)

    def test_grid_sensitivity_masks_a_candidate(self):
        raw = {f"pos{i+2}": ((i/20)**4 - .05)*1e-4 for i in range(21)}
        raw.update({f"neg{i+1}": -1e-4 for i in range(22)})
        raw["pos1"] = -1e-4
        scan = {f"{p}{k}": raw[p+str(j)] for p in ("pos","neg") for j,k in ((1,2),(2,300),(22,400))}
        self.assertEqual(resolve("offset_v", 300, True, 1., scan, [raw, raw])[0], "dc_grid_disagreement")
