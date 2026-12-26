"""Recover known circuit behavior from synthetic measurements, without a simulator."""

from importlib.util import find_spec
from pathlib import Path
import re
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))

if find_spec("pandas"):
    import numpy as np
    import pandas as pd
    from anakim.performance.metrics import (CYCLES, compression, convert, distortion, dynamic, longest_run,
                                            lowest_supply, quantize, settled)
    from anakim.simulation.performance import (ANALYSES, CROSSINGS, FULL_TESTS, TESTS, bench, break_loop,
                                               category, finer, floor, optional)


def frame(**columns):
    return pd.DataFrame({k: np.atleast_1d(np.asarray(v, dtype=float)) for k, v in columns.items()})


def record(values):
    return pd.DataFrame(np.atleast_2d(values), columns=[f"s{i}" for i in range(np.shape(values)[-1])])


@unittest.skipUnless(find_spec("pandas"), "install pandas")
class Spectra(unittest.TestCase):
    def test_ideal_three_bit_quantizer(self):
        n = np.arange(32)
        x = 0.5 + 0.499 * np.sin(2 * np.pi * CYCLES[32] * n / 32 + 0.05)
        codes = quantize((np.floor(8 * x)[None] / 8) * 1.8, 1.8)
        result = dynamic(codes)
        self.assertAlmostEqual(result["sndr_db"][0], 6.02 * 3 + 1.76, delta=0.5)
        self.assertGreater(result["sfdr_db"][0], result["sndr_db"][0])
        # A constant code carries no signal and has no defined ratio.
        self.assertTrue(np.isnan(dynamic(np.ones((1, 32)))["sndr_db"][0]))

    def test_known_harmonics(self):
        t = np.arange(32) / 32
        y = 2 + np.sin(2 * np.pi * t) + 0.01 * np.sin(4 * np.pi * t) + 0.01 * np.sin(6 * np.pi * t)
        self.assertAlmostEqual(distortion(y[None])[0], 10 * np.log10(2e-4), places=6)
        for size, cycles in CYCLES.items():
            n = np.arange(size)
            z = np.sin(2 * np.pi * cycles * n / size) + 0.1 * np.sin(2 * np.pi * 2 * n / size)
            result = dynamic(z[None])
            self.assertAlmostEqual(result["sndr_db"][0], 20, places=6)
            self.assertAlmostEqual(result["sfdr_db"][0], 20, places=6)


@unittest.skipUnless(find_spec("pandas"), "install pandas")
class Shapes(unittest.TestCase):
    def test_settling_masks_unfinished_and_uncrossed_responses(self):
        raw = frame(below=[20e-9, np.nan, 99e-9, np.nan], above=[30e-9, 15e-9, np.nan, np.nan])
        got = settled(raw, 10e-9, 100e-9)
        np.testing.assert_allclose(got[:2], [20e-9, 5e-9])
        self.assertTrue(got[2:].isna().all())

    def test_compression_and_ranges(self):
        x = np.linspace(0, 1, 201) ** 2
        # tanh(u)/u falls by 1 dB near u = 0.6105.
        self.assertAlmostEqual(compression(x, np.tanh(x)[None])[0], 0.6105, delta=2e-3)
        self.assertTrue(np.isnan(compression(x, x[None])[0]))
        self.assertTrue(np.isnan(compression(x, -x[None])[0]))
        error = np.array([[1., -1., -1., 1., 1.], [1., 1., 1., 1., 1.], [-1., -1., -1., -1., -1.]])
        np.testing.assert_allclose(longest_run(error, 0.25), [0.5, 0, 1])

    def test_lowest_supply_needs_a_lasting_exit(self):
        v = np.array([[0, .2, .4, .6, .6, .6], [0, 0, 0, 0, 0, 0], [.6] * 6])
        got = lowest_supply(v, 1., 0.05)
        self.assertAlmostEqual(got[0], 0.4 + 0.2 * (0.17 / 0.2), places=9)
        self.assertTrue(np.isnan(got[1]) and np.isnan(got[2]))


@unittest.skipUnless(find_spec("pandas"), "install pandas")
class Conversions(unittest.TestCase):
    def test_crossings_belong_to_their_stimulus(self):
        raw = frame(large_s=[1e-9, 40e-9], reset_s=[-50e-12, 60e-9], small_s=[50e-9, 2e-9],
                    kick_hi=[.3, .4], kick_lo=[-.1, -.2])
        edges = convert("comparator_edges", raw, 1., None)
        np.testing.assert_equal(edges.to_numpy(), [[1e-9, np.nan, -50e-12, .3], [np.nan, 2e-9, np.nan, .4]])
        tone = record(np.zeros((3, 32))).assign(up_s=[4e-9, 200e-9, np.nan], down_s=2e-9)
        rate = convert("adc_tone", tone, 1., None).max_rate_hz
        np.testing.assert_allclose(rate, [250e6, np.nan, np.nan])

    def test_converter_linearity(self):
        ramp = {f"t{k}": k / 8 * 1e-3 for k in range(1, 8)}
        ideal = convert("adc_ramp", frame(**ramp), 1.8, None).iloc[0]
        np.testing.assert_allclose(ideal, 0, atol=1e-9)
        wide = convert("adc_ramp", frame(**dict(ramp, t4=(4 / 8 + 0.25 / 8) * 1e-3)), 1.8, None).iloc[0]
        self.assertAlmostEqual(wide.dnl_lsb, 0.25)
        self.assertAlmostEqual(wide.inl_lsb, 0.25)
        lost = convert("adc_ramp", frame(**dict(ramp, t7=np.nan)), 1.8, None).iloc[0]
        self.assertTrue(np.isnan(lost.dnl_lsb) and np.isnan(lost.gain_error_lsb))
        self.assertAlmostEqual(lost.offset_lsb, 0)
        levels = pd.DataFrame([np.arange(8) * 0.9 / 8 + 0.0125])
        dac = convert("dac_dc", levels, 1., None).iloc[0]
        self.assertAlmostEqual(dac.inl_lsb, 0, places=12)
        self.assertAlmostEqual(dac.offset_lsb, 0.1)
        self.assertAlmostEqual(dac.gain_error_lsb, -0.7)

    def test_regulator_and_power_conversion(self):
        v = record(np.minimum(np.linspace(0, 1, 21), 0.7))
        got = convert("ldo_supply", v.assign(i_in=0.7 * 1.5e-5 + 2e-6), 1., None).iloc[0]
        self.assertAlmostEqual(got.output_error_v, 0)
        self.assertAlmostEqual(got.ground_current_a, 2e-6)
        self.assertAlmostEqual(got.dropout_v, 0, places=9)
        buck = frame(rms_v=1., i_in=-0.5e-3, light=1., heavy=0.98, floor=0.99, ceiling=1.01, dip=0.9, rise_at=250e-9)
        got = convert("buck_load", buck, 2., None).iloc[0]
        self.assertAlmostEqual(got.efficiency, 0.5)
        self.assertAlmostEqual(got.undershoot_v, 0.09)
        self.assertAlmostEqual(got.steady_ripple_v, 0.02)
        # A 1 V source behind 100 ohm, loaded by 10k then 5k.
        light, heavy = 1e4 / 10100, 5e3 / 5100
        got = convert("converter_load", frame(light=light, heavy=heavy, rms_v=light, i_in=-1e-4, rise_at=1e-7), 2., None)
        self.assertAlmostEqual(got.rout_ohm[0], 100, places=6)
        raw = frame(i_path=0.01 / 1500)
        self.assertAlmostEqual(convert("mux_switch", raw, 1., frame(rsk=1.)).on_resistance_ohm[0], 500, places=6)

    def test_every_bench_has_a_conversion_and_portable_text(self):
        self.assertEqual(len(FULL_TESTS), len(set(FULL_TESTS)))
        self.assertFalse(set(FULL_TESTS) & set(TESTS))
        params = frame(rsk=1.)
        for analysis, tests in ANALYSES.items():
            for test in tests:
                text = bench(ROOT, test).read_text()
                self.assertIn("$top", text)
                self.assertIn(f".{analysis} ", text)
                fields = re.findall(r"^\.measure \w+ (\w+)", text, re.M)
                self.assertEqual(fields[0], "row_id")
                self.assertEqual(len(fields), len(set(fields)))
                self.assertTrue(set(optional(text)) <= set(fields))
                self.assertTrue(all(floor(f, test) > 0 for f in fields))
                if ".noise" in text:
                    self.assertIn("listfreq=none", text)
                if analysis == "tran":
                    self.assertRegex(text, r"runlvl=[56]")
                raw = pd.DataFrame([[np.nan] * (len(fields) - 1)], columns=fields[1:])
                out = convert(test, raw, 1., params)
                self.assertEqual(len(out), 1)
                self.assertTrue(len(out.columns))

    def test_loop_break_and_refinement(self):
        for path in sorted((ROOT / "circuits/ldo").glob("*/dut.sp")):
            text = break_loop(path.read_text())
            feedback = "fb" if path.parent.name == "ag_active" else "out"
            self.assertEqual(text.count(f"Vloop {feedback} sense 0"), 1)
            if feedback == "fb":
                self.assertIn("n9 sense n7", text)
            self.assertNotRegex(text, r"(Rtop|Clead) out")
        with self.assertRaises(ValueError):
            break_loop("* title\n.subckt x a b\nR1 a b 1k\n.ends x\n")
        self.assertIn("runlvl=6 delmax=0.5u", finer(".option runlvl=5 delmax=1u\n"))
        for test in TESTS:  # The published benches keep their original optional fields.
            text = bench(ROOT, test).read_text()
            named = set(re.findall(r"^\.measure \w+ (\w+)", text, re.M))
            self.assertEqual(set(optional(text)), named & set(CROSSINGS))


if __name__ == "__main__":
    unittest.main()
