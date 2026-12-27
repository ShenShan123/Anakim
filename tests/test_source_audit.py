"""Final source coverage, stimulus binding, and loaded RF targets."""

from collections import Counter
import csv
from importlib.util import find_spec
from pathlib import Path
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))

from anakim.dataset.files import read
from anakim.dataset.quality import connectivity, distinct_wiring, wiring_signature
from anakim.design import aicircuit, ampic, interfaces, source_audit


class Adaptations(unittest.TestCase):
    def test_duplicate_check_follows_neighbors_and_ignores_names(self):
        def graph(edges, prefix=""):
            return {"ports": [], "instances": {
                "R" + prefix + str(i): {"terminals": {"+": prefix + a, "-": prefix + b}}
                for i, (a, b) in enumerate(edges)}}

        ring = graph(["ab", "bc", "cd", "da", "ae"])
        renamed = graph(["cd", "ab", "da", "ae", "bc"], "n")
        other = graph(["ab", "bc", "ca", "ad", "de"])
        self.assertEqual(connectivity(ring), connectivity(other))
        self.assertEqual(wiring_signature(ring), wiring_signature(renamed))
        self.assertFalse(distinct_wiring([ring, renamed]))
        self.assertTrue(distinct_wiring([ring, other]))

    def test_ledger_accounts_for_each_source(self):
        with (ROOT / source_audit.REGISTER).open() as stream:
            rows = list(csv.DictReader(stream))
        grouped = Counter()
        for row in rows:
            grouped[row["source"]] += int(row["bases"])
        self.assertEqual(grouped, {"analogtobi": 3329, "ocb": 60000, "analoggym": 52})
        self.assertEqual(sum(int(r["rows"]) for r in rows if r["family"] != "front_end"), 130409)
        self.assertEqual({r["outcome"] for r in rows if r["source"] == "ocb"}, {"adapted", "previous"})
        with (ROOT / interfaces.REPORT).open() as stream:
            second = list(csv.DictReader(stream))
        self.assertEqual({r["base"] for r in second}, {r["base"] for r in rows if r["source"] == "analogtobi"
                                                       and r["outcome"] not in ("previous", "adapted")})
        audit = [s for space in source_audit.audit_spaces() for s in read(ROOT / space)["circuits"].values()]
        self.assertEqual(Counter(s["source"] for s in audit),
                         dict(loadbench=84, analoggym=30, ocb=2731, analogtobi=382, ampic=8, aicircuit=9))
        self.assertEqual(sum(1 + len(s.get("equivalent", [])) for s in audit if s["source"] == "ampic"), 9)

    def test_noncommercial_rows_are_identifiable(self):
        specs = read(ROOT / ampic.SPACE)["circuits"]
        imports = read(ROOT / "data/releases/phase1/manifest.json")["benchmarks"]["topologies"]
        self.assertEqual({t for t, s in imports.items() if s.get("license") == "CC-BY-NC-4.0"}, set(specs))
        for t, spec in specs.items():
            self.assertEqual(spec["license"], imports[t]["license"])
            self.assertIn("CC BY-NC 4.0", (ROOT / "circuits" / spec["category"] / t / "dut.sp").read_text())

    def test_winding_references_bind_the_four_physical_endpoints(self):
        dut = (ROOT / "circuits/pa/ai_pa/dut.sp").read_text()
        graph = aicircuit.radio_graph("pa", "ai_pa", dut, "pa")
        devices = graph["instances"]
        coupled = [part for part in devices.values() if "windings" in part]
        self.assertEqual(len(coupled), 6)
        for part in coupled:
            expected = [net for winding in part["windings"] for net in devices[winding]["terminals"].values()]
            self.assertEqual(list(part["terminals"].values()), expected)


@unittest.skipUnless(find_spec("pandas"), "requires pandas")
class Measurements(unittest.TestCase):
    def test_tone_and_available_power_use_peak_amplitudes(self):
        import pandas as pd
        from anakim.performance import radio
        raw = pd.DataFrame(0., index=[0], columns=radio.PROBES["lna"].split())
        raw.loc[0, ["q_as", "q_ac", "q_bs", "ac_mid", "i_sup"]] = [.003, .004, .005, .5, -.002]
        row = radio.response("lna", raw, 1.8).iloc[0]
        self.assertAlmostEqual(row.tone1_v, .01)
        self.assertAlmostEqual(row.tone1_power_w, 1e-6)
        self.assertAlmostEqual(row.supply_power_w, .0036)
        self.assertEqual(row.transducer_gain, 1.)
        self.assertEqual(row.functionality, "functional")
        with self.assertRaises(ValueError):
            radio.response("lna", raw.assign(q_as=float("nan")), 1.8)

    def test_frequency_requires_ten_cycles_and_resolved_swing(self):
        import pandas as pd
        from anakim.performance import radio
        raw = pd.DataFrame(0., index=range(3), columns=radio.PROBES["vco"].split())
        raw = raw.assign(cycles_lo_s=1e-8, cycles_hi_s=[8e-9, float("nan"), 8e-9], rms_lo=.3, rms_hi=[.2, .2, .001])
        rows = radio.response("vco", raw, 1.)
        self.assertEqual(list(rows.functionality), ["functional", "nonfunctional", "nonfunctional"])
        self.assertAlmostEqual(rows.tuning_slope_hz_per_v[0], 5e8)
        self.assertTrue(rows.frequency_hi_hz[1:].isna().all())
        self.assertTrue(rows.tuning_slope_hz_per_v[1:].isna().all())
        self.assertTrue(rows.output_rms_hi_v.notna().all())
        with self.assertRaises(ValueError):
            radio.response("vco", raw.assign(cycles_lo_s=42e-9), 1.)

    def test_injected_current_response(self):
        import pandas as pd
        from anakim.performance.benchmarks import response
        raw = pd.DataFrame(dict(v_pre=[.4], v_early=.425, v_post=.44, v_bottom=.4, v_top=.45,
                                v_min=.43, v_max=.45, i_pre=-2e-5, i_post=-2e-5, p_avg=2e-5))
        row = response("currentport", raw, 1.).iloc[0]
        self.assertAlmostEqual(row.current_gain, 1.)
        self.assertAlmostEqual(row.transimpedance_ohm, 10000.)
        self.assertAlmostEqual(row.output_current_a, .44 / 10000)
