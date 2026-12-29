"""Reproduce the six-kit extension without running a simulator."""

from importlib.util import find_spec
from pathlib import Path
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))

from anakim.dataset.quality import connectivity
from anakim.dataset.release import read
from anakim.design.git_circuits import graph_for_git


class AnalogExtension(unittest.TestCase):
    def test_reference_has_finite_gain_and_resistive_current_sum(self):
        source = (ROOT / "circuits/bandgap/current_sum/dut.sp").read_text()
        graph = graph_for_git("bandgap", "current_sum", source, "current_sum")
        devices = graph["instances"]
        self.assertEqual(graph["ports"], ["out", "vdd", "vss"])
        self.assertFalse(any(name.startswith(("E", "G")) for name in devices))
        self.assertEqual([devices[name]["terminals"]["emitter"] for name in ("Qsmall", "Qlarge")],
                         ["e1", "e8"])
        self.assertIn("kptat", devices["Rptat"]["definition"])
        self.assertIn("rbk", devices["Rbias"]["definition"])
        self.assertEqual({d["size"] for d in devices.values() if "size" in d}, {"biasw", "branch"})
        graphs = read(ROOT / "data/releases/phase1/graphs.json")
        for top, prior in graphs.items():
            if prior["class"] == "bandgap" and top != "current_sum":
                self.assertNotEqual(connectivity(prior), connectivity(graph))

    @unittest.skipUnless(find_spec("pandas"), "install training dependencies")
    def test_retries_preserve_ordered_probes_and_row_offsets(self):
        import pandas as pd
        from anakim.simulation.benchmarks import refinements

        name = "bandgap_supply/current_sum/sky130/FF/-40"
        deck = (ROOT / "circuits/bandgap/shared/tb_supply.sp").read_text()
        rows = pd.DataFrame({"id": range(144)})
        task = ("bandgap_supply", ("current_sum", "sky130", "FF", -40, 1.8), [], rows, deck, 0, {})
        retry = {"cuts": [85, 86], "overrides": {"85": "limited"}}
        groups = list(refinements([task], {name: retry}))
        self.assertEqual([t[5] for t in groups], [0, 85, 86])
        pd.testing.assert_frame_equal(pd.concat([t[3] for t in groups]), rows)
        self.assertIn("itl1=200 itl2=100 dv=0.1", groups[1][4])
        for t in groups:
            self.assertEqual(t[4].split(".measure")[1:], deck.split(".measure")[1:])
        for cuts in ([-1], [0], [144], [1, 1], [5, 4], [3.5]):
            with self.assertRaises(ValueError):
                list(refinements([task], {name: {"cuts": cuts}}))

    @unittest.skipUnless(find_spec("pandas"), "install training dependencies")
    def test_printed_windows_and_endpoints(self):
        from anakim.simulation.analog_extension import waveform_measurements

        for test, count, step, expected in (
                ("ota_pulse", 31, 1e-10, {"pre_v": 4, "post_v": 30}),
                ("ldo_functional", 201, 1e-8, {"before_v": 89.5, "after_v": 190}),
                ("bandgap_functional", 201, 5e-9, {"ref_v": 180})):
            lines = [f"{i*step} {i} 1.8" for i in range(count)]
            listing = "  out   vdd\n" + "\n".join(lines) + "\ny\n"
            _, result = waveform_measurements(test, listing)
            self.assertEqual(result, expected)
            with self.assertRaises(ValueError):
                waveform_measurements(test, listing.replace(lines[-1], ""))

    @unittest.skipUnless(find_spec("pandas"), "install training dependencies")
    def test_new_training_draws_keep_all_parent_partitions(self):
        import pandas as pd
        from anakim.design.git_circuits import SPACE as git
        from anakim.simulation.analog_extension import SPACE, additional_draw
        from anakim.simulation.benchmarks import SPACE as gym, inputs
        from anakim.simulation.git_circuits import draw, primary

        config = read(ROOT / SPACE)
        graphs = read(ROOT / "data/releases/phase1/graphs.json")
        models = read(ROOT / "data/releases/phase1/models.json")
        self.assertEqual(len(config["pdks"]), 6)
        totals = {"ota": 0, "ldo": 0, "bandgap": 0}
        for kit in config["pdks"]:
            families = {}
            widths = read(ROOT / f"configs/spaces/ota_5t/{kit}.json")["pilot_sizes"]
            for top, spec in config["circuits"].items():
                kind, cluster = spec["category"], spec["cluster"]
                bench = inputs(ROOT, kind)[primary(kind)].read_text()
                params = bench.split(".DATA candidates rid ")[1].splitlines()[0].split()
                if kind == "bandgap":
                    dut = (ROOT / "circuits/bandgap" / top / "dut.sp").read_text()
                    graph = graph_for_git(kind, top, dut, cluster)
                else:
                    graph = graphs[top]
                extra = additional_draw(ROOT, config, graph, kit, models[kit], params)
                totals[kind] += len(extra)
                for d in graph["instances"].values():
                    if "size" in d:
                        self.assertTrue(extra[d["size"]].isin(widths).all())
                if kind == "bandgap":
                    self.assertEqual(extra.split.value_counts().to_dict(),
                                     {"train": 132, "validation": 4, "test": 8})
                    self.assertTrue(extra.family_group_id.is_unique)
                    continue
                parent = read(ROOT / (git if spec["source"] == "git" else gym))
                prior = draw(ROOT, parent, graph, kit, models[kit], params)
                self.assertTrue(extra.split.eq("train").all())
                whole = pd.concat([prior, extra], ignore_index=True)
                self.assertTrue(whole.design_id.is_unique and whole.family_group_id.is_unique)
                train = whole[whole.split.eq("train")].set_index("family_group_id")[params]
                self.assertEqual(len(train), 132)
                if cluster in families:
                    pd.testing.assert_frame_equal(train, families[cluster])
                families[cluster] = train
        self.assertEqual(totals, {"ota": 1488, "ldo": 1392, "bandgap": 864})
