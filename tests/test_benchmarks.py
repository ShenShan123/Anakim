"""Source selection, release coverage and physical conversions for the benchmark imports."""

from collections import Counter
import csv
from importlib.util import find_spec
import json
from pathlib import Path
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))

from anakim.design.benchmarks import blocks, canonical, flatten, graph_of, sky_template, source_graph
from anakim.design.scale import transistor_count
from anakim.dataset.phases import Dataset, PHASES


class Topologies(unittest.TestCase):
    def test_only_reachable_instances_count(self):
        text = """.subckt amp a b c
Xone a b c pair
Xtwo b a c pair
.ends
.subckt pair x y z
M1 x y z z nfet W=3u
+ M=4
.ends
.subckt unused d g s
M3 d g s s pfet
.ends"""
        rows = list(flatten(blocks(text), "amp"))
        self.assertEqual([r[:5] for r in rows], [["xone.m1", "a", "b", "c", "c"],
                                                ["xtwo.m1", "b", "a", "c", "c"]])
        with self.assertRaises(ValueError):
            list(flatten(blocks(".subckt bad a\nX1 a bad\n.ends"), "bad"))

    @unittest.skipUnless(find_spec("igraph"), "install benchmark import dependencies")
    def test_graph_dedup_preserves_terminal_roles(self):
        parts = [("nmos", dict(s="a", g="b", d="c")), ("pmos", dict(s="rail", g="b", d="c"))]
        other = [("pmos", dict(d="z", g="q", s="rail")), ("nmos", dict(d="z", g="q", s="w"))]
        roles = {"rail": "supply"}
        self.assertEqual(canonical(parts, roles), canonical(other, roles))
        other[-1][1]["g"] = "z"
        self.assertNotEqual(canonical(parts, roles), canonical(other, roles))

    def test_source_model_wins_and_diode_definition_is_unique(self):
        graph = dict(devices=[dict(type="nmos", model="sky130_fd_pr__pfet_01v8",
                                   pins=[dict(role="G", net="A")])])
        self.assertEqual(source_graph(graph), [("pmos", {"g": "a"})])
        devices = [("nmos", dict(d="vout1", g="vin1", s="vss", b="vss")),
                   ("pmos", dict(d="vout1", g="vin1", s="vdd", b="vdd")),
                   ("other", dict(x0="vss", x1="vin1", x2="diode")),
                   ("other", dict(x0="vin1", x1="vdd", x2="diode"))]
        _, dut = sky_template("test", "gainstage", devices, dict(vdd="supply_pos", vss="supply_neg",
                                                                  vout1="output_v", vin1="input_v"))
        self.assertEqual(dut.count(".model external_d "), 1)
        self.assertEqual(transistor_count(graph_of("gainstage", "test", dut, "test")), 2)

    def test_source_ledger(self):
        with (ROOT / "docs/sky130-circuits.csv").open() as f:
            data = list(csv.DictReader(f))
        self.assertEqual((len(data), sum(int(r["rows"]) for r in data)), (3210, 30786))
        accepted = [r for r in data if r["outcome"] == "adapted"]
        self.assertEqual(len({r["connectivity"] for r in accepted}), 1493)
        self.assertEqual(sum(r["outcome"] == "duplicate" for r in data), 1681)
        with (ROOT / "docs/benchmark-circuits.csv").open() as f:
            data = list(csv.DictReader(f))
        self.assertEqual(Counter(r["source"] for r in data if r["outcome"] == "adapted"),
                         {"analoggym": 20, "loadbench": 17})
        self.assertEqual(sum(r["outcome"] == "evaluation_only" for r in data), 29)
        self.assertTrue(all(int(r["transistors"]) < 20 for r in data if r["outcome"] == "small"))

    def test_building_blocks_are_distinct_qualified_cores_or_driven_pairs(self):
        from anakim.design.blocks import DRIVER, NATIVE, REGISTER, SPACE, original_devices

        original = original_devices("M1 (out input tail vss) nmos4\nM1 (out input vdd vdd) pmos4")
        self.assertEqual(original[0], ("nmos", dict(d="out", g="input", s="tail", b="vss")))
        self.assertEqual(original[1][0], "pmos")
        with self.assertRaises(ValueError):
            original_devices("M1 (out input vss) nmos4")
        pins = json.loads((ROOT / NATIVE).read_text())["sha256"]
        config = json.loads((ROOT / SPACE).read_text())
        with (ROOT / REGISTER).open() as stream:
            adapted = [row for row in csv.DictReader(stream) if row["outcome"] == "adapted"]
        self.assertEqual(Counter(row["variant"] for row in adapted), dict(core=1540, output=129, clock=460))
        circuits = config["circuits"]
        self.assertEqual(len(circuits), len(adapted))
        self.assertEqual({s["member"] for s in circuits.values() if s["source"] == "analogtobi"},
                         {f"analogtobi_{int(n):04}" for n in pins})
        for row in adapted:
            top, variant = row["topology"], row["variant"]
            spec = circuits[top]
            self.assertEqual((spec["sha256"], spec["member"]), (row["sha256"], row["base"]))
            if variant == "core":
                self.assertTrue(0 < spec["transistors"] < 20)
                self.assertIsNone(spec["driver"])
            else:
                core = circuits[top.removesuffix("_" + variant)]
                self.assertEqual((spec["cluster"], spec["ports"]), (core["cluster"], core["ports"]))
                self.assertEqual(spec["driver"], DRIVER)
                self.assertEqual(spec["transistors"] - core["transistors"], 8 if variant == "clock" else 4)
                self.assertTrue(21 <= spec["transistors"] <= 100)

    def test_output_is_driven_and_clocks_are_buffered(self):
        for kind, top in (("samplebank", "blk_at_0801_clock"), ("gainstage", "blk_at_0628_output")):
            dut = (ROOT / "circuits" / kind / top / "dut.sp").read_text()
            graph = graph_of(kind, top, dut, kind)
            devices = graph["instances"]
            gates = Counter(d["terminals"]["g"] for d in devices.values() if "model" in d)
            if kind == "samplebank":
                self.assertEqual((gates["vclk1"], gates["vclk2"]), (2, 2))
                self.assertNotIn("vout1 vout1 1p", dut)
            else:
                self.assertEqual(sum(n.startswith("R") for n in devices), 3)
                self.assertEqual(sum("vout1" in d["terminals"].values() for d in devices.values()), 3)


@unittest.skipUnless(find_spec("pandas"), "install training dependencies")
class Measurements(unittest.TestCase):
    def test_response_must_fit_the_measured_windows(self):
        import pandas as pd
        from anakim.performance.benchmarks import response
        from anakim.simulation.performance import check_response_labels

        raw = pd.DataFrame(dict(v_pre=[.4], v_early=.55, v_post=.61, v_bottom=.41, v_top=.65,
                                v_min=.60, v_max=.62, i_pre=-1e-6, i_post=-2e-6, p_avg=3e-6))
        self.assertAlmostEqual(response("gainstage", raw, 1.).step_gain[0], 2.1)
        for key, value in (("v_early", .39), ("v_post", .63), ("v_max", .8), ("v_min", .64)):
            with self.subTest(probe=key), self.assertRaisesRegex(ValueError, "transient windows"):
                response("gainstage", raw.assign(**{key: value}), 1.)
        first = raw.assign(v_pre=.6, v_post=.6100001).iloc[0].to_dict()
        with self.assertRaisesRegex(ValueError, "functionality"):
            check_response_labels("gainstage_functional", 1., {1: first}, {1: dict(first, v_post=.6099999)})

    def test_targeted_retry_preserves_frozen_design_and_offset(self):
        import pandas as pd
        from anakim.simulation.benchmarks import refinements

        rows = pd.DataFrame({"design_id": list("abcde")}, index=range(10, 15))
        template = (ROOT / "circuits/opamp/shared/tb_range.sp").read_text()
        task = ("opamp_range", ("amp", "sky130", "SS", 125, 1.8), [], rows, template, 10, {})
        name = "opamp_range/amp/sky130/SS/125"
        self.assertEqual(list(refinements([task], {})), [task])
        parts = list(refinements([task], {name: {"solver": "limited", "batch": 2}}))
        self.assertEqual([part[5] for part in parts], [10, 12, 14])
        pd.testing.assert_frame_equal(pd.concat([part[3] for part in parts]), rows)
        self.assertTrue(all("itl1=250" in part[4] for part in parts))
        self.assertTrue(all(part[4].split(".measure")[1:] == template.split(".measure")[1:] for part in parts))
        isolated = list(refinements([task], {name: {"batch": 2, "isolate": [2], "overrides": {"3": "fine"}}}))
        self.assertEqual([part[5] for part in isolated], [10, 12, 13, 14])
        self.assertIn("dv=0.00625", isolated[2][4])
        pd.testing.assert_frame_equal(pd.concat([part[3] for part in isolated]), rows)
        for settings in ({name: {"batch": 0}}, {name: {"solver": "tracking"}}, {"unmatched": {}}):
            with self.assertRaises(ValueError):
                list(refinements([task], settings))

    def test_unconfirmed_follower_does_not_turn_into_a_zero_width(self):
        import pandas as pd
        from anakim.dataset.outcomes import diagnostics
        from anakim.performance.metrics import convert

        raw = pd.DataFrame({"v_pos": [1.5, 1.2], "v_neg": [0.2, 0.2],
                            **{f"s{i}": [float("nan"), 1.8*i/20] for i in range(21)}})
        values = convert("opamp_range", raw, 1.8, pd.DataFrame())
        self.assertTrue(pd.isna(values.input_range_v[0]))
        self.assertAlmostEqual(values.input_range_v[1], 1.8)
        self.assertAlmostEqual(values.output_swing_v[0], 1.3)
        self.assertEqual(diagnostics("opamp_range", raw, 1.8).input_range_v[0], "unconfirmed_operating_point")

    def test_aborted_follower_retains_only_independently_measured_limits(self):
        from tempfile import TemporaryDirectory
        from unittest.mock import patch
        import pandas as pd
        from anakim.simulation.performance import collect

        template = (ROOT / "circuits/opamp/shared/tb_range.sp").read_text().replace("$top", "amp")
        rows = pd.DataFrame({"design_id": ["a"], "condition_id": ["b"], "width": [1]})
        template = template.replace("inp mir tail drive sink vb ccpf", "width")
        group = ("amp", "sky130", "TT", 25, 1.8)
        def simulate(path, engine, text, batch, fields, *args, **kwargs):
            path.mkdir()
            if "Xfollow" in text:
                (path / "result.lis").write_text("HSPICE -- tool linux64 (build)\n"
                                                 "**error** no convergence in dc sweep curves\njob aborted")
                return {"status": "failed"}
            self.assertIn("Xfree ", text)
            self.assertEqual(fields, ["v_neg", "v_pos"])
            self.assertNotIn("v(out)", text)
            (path / "result.lis").write_text("job concluded")
            return {"status": "completed", "results": {1: {"v_neg": 0.2, "v_pos": 1.5}}}

        with TemporaryDirectory() as tmp, patch("anakim.simulation.performance.simulate", simulate):
            collect(Path(tmp), "opamp_range", group, ["width"], rows, template, 0, False, recover_swing=True)
            self.assertEqual(len(list(Path(tmp).glob("*-swing-*/attempt.json"))), 2)

    def test_currents_have_a_single_sign_convention(self):
        import pandas as pd
        from anakim.performance.benchmarks import response, check_response

        probes = pd.DataFrame(dict(i_up=[5e-6, -2e-6], i_down=-4e-6, i_sup=-20e-6, i_up_mean=4e-6,
                                   i_down_mean=-2e-6, i_off=1e-9, i_both=3e-6, i_after=2e-9, vdd_v=1.8))
        result = response("chargepump", probes, 1.8)
        self.assertAlmostEqual(result.mismatch_a[0], 1e-6)
        self.assertAlmostEqual(result.supply_power_w[1], 36e-6)
        self.assertEqual(list(result.functionality), ["functional", "nonfunctional"])
        check_response("chargepump", probes.join(result))
        with self.assertRaises(ValueError):
            check_response("chargepump", probes.join(result).assign(i_down=4e-6))

    def test_published_candidates_and_source_masks(self):
        from anakim.dataset.benchmarks import verify_benchmarks
        total, observations = 0, 0
        for phase in PHASES:
            ds = Dataset(phase, ROOT / "data/releases")
            verify_benchmarks(ROOT, ds)
            imports = ds.manifest["benchmarks"]["topologies"]
            self.assertFalse(set(imports).intersection(ds.roster))
            total += len(imports)
            additions = ds.manifest.get("extension", {}).get("added", {})
            observations += ds.observation_count - 2242944 - 3 * sum(sum(s.values()) for s in additions.values())
        self.assertEqual((total, observations), (6993, 289440 + 3 * 2 * (7 * 32 + 11 * 12)))

    def test_loaded_rf_fixture_preserves_the_source_and_stimulus(self):
        from anakim.simulation.benchmarks import inputs, loaded_fixture
        for kind in ("pa", "transmitter"):
            for test, path in inputs(ROOT, kind).items():
                source = path.read_text()
                loaded = loaded_fixture(source, test)
                self.assertEqual(loaded.count("cshunt=10f"), 1)
                if test.endswith("_functional"):
                    self.assertIn("method=gear runlvl=6 delmax=1p", loaded)
                def stimulus(text):
                    return [line for line in text.splitlines() if not line.startswith(".option")]
                self.assertEqual(stimulus(source), stimulus(loaded))
