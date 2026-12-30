"""Circuit, startup and split invariants for the training-only repairs."""

from importlib.util import find_spec
from pathlib import Path
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(ROOT / "src"), str(ROOT / "scripts")]
AVAILABLE = all(find_spec(p) for p in ("numpy", "pandas"))

if AVAILABLE:
    import numpy as np
    import pandas as pd
    from anakim.dataset.extension import appended_rows, campaign_tables
    from anakim.dataset.files import read
    from anakim.dataset.joint import partition
    from anakim.simulation import functional
    from anakim.simulation.analog_extension import disputed_temperature
    from anakim.simulation.benchmarks import inputs
    from anakim.simulation.git_circuits import primary
    from anakim.simulation.performance import break_loop, check_response_labels
    from audit_transfer_variants import device_counts
    from check_extension_waves import additional_checks


@unittest.skipUnless(AVAILABLE, "install the data dependencies")
class FunctionalTests(unittest.TestCase):
    def test_feedback_and_graph_match_at_both_ldos(self):
        for top in ("ag_direct", "git_lead_direct"):
            dut = (ROOT / "circuits/ldo" / top / "dut.sp").read_text()
            graph = functional.graph_for("ldo", top, dut, "ag_basic")
            self.assertEqual(device_counts(graph)[2], "pmos")
            parts = graph["instances"]
            self.assertEqual(parts["10"]["terminals"]["g"], "n12")
            self.assertEqual(parts["10"]["size"], "drive")
            self.assertEqual(parts["7"]["size"], "mir")
            self.assertEqual([parts[str(n)]["multiplicity"] for n in (5, 15, 21)], [2, 4, 8])
            resistors = [int(parts[n]["definition"].split()[-1][:-1]) for n in ("Rref", "Rbase", "Rtop", "Rbot")]
            a, b, c, d = resistors
            self.assertAlmostEqual(.56 * b / (a+b) * (c+d) / d, .70)
            loop = break_loop(dut)
            self.assertIn("Rtop sense fb", loop)
            self.assertEqual("Clead sense fb" in loop, top == "git_lead_direct")

    def test_qualification_rejects_small_label_changes(self):
        for kind, raw, probe in [
            ("ldo", dict(before_v=.65, after_v=.70, low_v=.70, high_v=.70, dip_v=.64, i_vdd=-1e-6), "before_v"),
            ("bandgap", dict(ref_v=.1000001, low_v=.1, high_v=.1, vbe1_v=.62, vbe8_v=.59, i_vdd=-1e-6), "ref_v"),
        ]:
            with self.assertRaisesRegex(ValueError, "order-dependent"):
                check_response_labels(kind + "_functional", 1., {1: raw}, {1: raw | {probe: raw[probe] - 5e-7}})

    def test_receiver_tones_reconstructed_from_printed_voltage(self):
        t = np.linspace(40e-9, 60e-9, 5001)
        v = .002 * np.sin(2*np.pi*300e6*t) + .003 * np.cos(2*np.pi*400e6*t)
        trace = "\n".join(f"{x:.10e} {y:.10e}" for x, y in zip(t, v))
        probes = dict(q_as=.001, q_ac=0, q_bs=0, q_bc=.0015)
        results = list(additional_checks("receiver", trace, probes))
        self.assertEqual(len(results), 2)
        for _, _, actual, recovered in results:
            self.assertAlmostEqual(actual, recovered, places=11)

    def test_train_only_draws_and_three_pvt_siblings(self):
        config = read(ROOT / functional.SPACE)
        models = read(ROOT / "data/releases/phase1/models.json")
        count = 0
        for top, spec in config["circuits"].items():
            kind = spec["category"]
            dut = (ROOT / "circuits" / kind / top / "dut.sp").read_text()
            graph = functional.graph_for(kind, top, dut, spec["cluster"])
            bench = inputs(ROOT, kind)[primary(kind)].read_text()
            params = bench.split(".DATA candidates rid ")[1].splitlines()[0].split()
            for kit in (["icsprout55"] if spec.get("kit_only") else config["pdks"]):
                rows = functional.draw(ROOT, config, top, graph, kit, models[kit], params)
                self.assertEqual(len(rows), spec["train"])
                self.assertEqual(set(rows.split), {"train"})
                self.assertTrue(rows.design_id.is_unique and rows.group_id.is_unique)
                count += len(rows)
        self.assertEqual(count, 668)
        for phase in ("phase1", "phase5"):
            root = ROOT / "data/releases" / phase
            manifest = read(root / "manifest.json")
            parent, stop = campaign_tables(manifest, "functional_parent")
            for name in parent:
                if "_audit" in name:
                    continue
                table = appended_rows(root / name, parent, until=stop)
                self.assertTrue(table.split.eq("train").all())
                self.assertTrue(table.groupby("design_id").temperature_c.nunique().eq(3).all())
                self.assertTrue(table.groupby(["topology", "pdk"]).functionality.apply(
                    lambda y: y.eq("functional").any()).all())
                count -= table.design_id.nunique()
        self.assertEqual(count, 0)

    def test_only_new_source_cells_can_omit_both_evaluation_splits(self):
        class Cell:
            splits = np.array(["train"] * 8)
            ids = np.arange(8)

            def indices(self, split):
                return np.flatnonzero(self.splits == split)
        cell = Cell()
        with self.assertRaises(ValueError):
            partition(cell)
        self.assertEqual(partition(cell, training_only=True)["validation"], partition(cell, training_only=True)["test"])
        cell.splits[0] = "test"
        with self.assertRaises(ValueError):
            partition(cell, training_only=True)

    def test_temperature_review_keeps_all_historical_disputes(self):
        checks = pd.read_csv(ROOT / "data/releases/phase1/temperature_checks.csv", float_precision="round_trip")
        old = checks.ramp_run.eq("analog-ramps")
        refs = ~checks.ramp_batch.str.startswith("current_sum-")
        self.assertEqual((old.sum(), (~old & ~refs).sum(), refs.sum()), (864, 168, 28672))
        self.assertEqual(checks.loc[refs, "ramp_batch"].nunique(), 56)
        self.assertEqual(set(checks.loc[~old, "pdk"]), set(read(ROOT / functional.SPACE)["pdks"]))
        self.assertEqual(checks[old & checks.disputed].groupby("pdk").size().to_dict(), {"asap7": 24, "freepdk3": 18})
        np.testing.assert_array_equal(disputed_temperature(checks), checks.disputed)
