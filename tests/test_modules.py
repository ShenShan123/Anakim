"""Check the hierarchy, terminal binding, DC arithmetic and frozen system draws."""

from collections import Counter
from importlib.util import find_spec
from pathlib import Path
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))

from anakim.dataset.quality import connectivity
from anakim.dataset.release import read
from anakim.design.modules import SPACE, system_graph
from anakim.design.scale import check_modules, tier, transistor_count

SPECS = read(ROOT / SPACE)["circuits"]


def graph(top):
    spec = SPECS[top]
    kind = spec["category"]
    dut = (ROOT / "circuits" / kind / top / "dut.sp").read_text()
    return system_graph(kind, top, dut, spec["cluster"])


class Systems(unittest.TestCase):
    def test_extra_large_needs_more_than_repeated_transistors(self):
        self.assertEqual(
            [tier(i) for i in (499, 500, 999, 1000)], ["large", "very_large", "very_large", "extra_large"]
        )
        sources = read(ROOT / "configs/git_sources.json")
        self.assertEqual(Counter(s["scale"] for s in SPECS.values()), dict(large=24, very_large=12, extra_large=12))
        seen = set()
        for top, spec in SPECS.items():
            g = graph(top)
            count = transistor_count(g)
            self.assertEqual((count, tier(count)), (spec["transistors"], spec["scale"]))
            self.assertEqual(sorted(set(g["blocks"]) - {top}), spec["modules"])
            self.assertTrue(spec["members"] and set(spec["members"]) <= sources.keys())
            signature = connectivity(g)
            self.assertNotIn(signature, seen)
            seen.add(signature)
            if count >= 1000:
                with self.assertRaisesRegex(ValueError, "functional hierarchy"):
                    check_modules(dict(g, blocks={}))
        self.assertEqual(
            {s["category"] for s in SPECS.values() if s["scale"] == "extra_large"},
            {s["category"] for s in SPECS.values()},
        )
        # Naming a second copy of the same stage cannot make an array a system.
        repeated = graph("sys_flash_edge_128")
        repeated["blocks"]["boundary"] = repeated["blocks"]["compare"]
        with self.assertRaisesRegex(ValueError, "functional hierarchy"):
            check_modules(repeated)

    def test_decoder_and_sense_pins_are_bound_through_the_hierarchy(self):
        devices = graph("sys_flash_edge_128")["instances"]
        self.assertEqual(devices["Xedge67.Ebuffer"]["control_nets"], ["ref67", "vss"])
        self.assertEqual(devices["Xedge67.Xpair.h0_0"]["terminals"]["g"], "high67")
        self.assertEqual(devices["Xedge67.Xpair.h0_1"]["terminals"]["g"], "low68")
        devices = graph("sys_powergate_header_88")["instances"]
        self.assertEqual(devices["Xsel11.Xpart.h0_0"]["terminals"]["g"], "r1")
        self.assertEqual(devices["Xsel11.Xpart.h0_1"]["terminals"]["g"], "c3")
        self.assertEqual(devices["Xpower11.h"]["terminals"]["g"], "enb11")
        self.assertEqual(devices["Xpower11.Rballast"]["terminals"]["-"], "rail1")


@unittest.skipUnless(find_spec("pandas"), "install training dependencies")
class SystemMeasurements(unittest.TestCase):
    def test_matrix_retry_preserves_measures_and_partitions_the_same_draw(self):
        import pandas as pd
        from anakim.simulation.benchmarks import refinements

        bench = (ROOT / "circuits/rdac/shared/tb_dc.sp").read_text()
        settings = read(ROOT / "configs/modules_batches.json")
        group = ("sys_rdac_matrix_128", "asap7", "FF", -40, 0.7)
        rows = pd.DataFrame({"design_id": range(12)})
        task = ("rdac_dc", group, [], rows, bench, 0, {})
        name = "rdac_dc/sys_rdac_matrix_128/asap7/FF/-40"
        runs = list(refinements([task], {name: settings[name]}))
        self.assertEqual([r[5] for r in runs], [0, 3, 6, 9])
        pd.testing.assert_frame_equal(pd.concat([r[3] for r in runs]), rows)
        for run in runs:
            self.assertIn("itl1=300 absvdc=1e-10 relvdc=1e-9 dv=0.1", run[4])
            self.assertEqual(run[4].split(".dc ")[1], bench.split(".dc ")[1])

    def test_loaded_measurements_keep_signs_and_signal_gain(self):
        import pandas as pd
        from anakim.performance.arrays import transfer, check_transfer

        raw = pd.DataFrame(
            dict(
                vminput=[0.625, 0.625],
                vq1=[0.8125, 1.1],
                vcenter=1.0,
                vq3=1.1875,
                vpinput=1.375,
                vload=0.9,
                vsignal=0.6,
                i_minus=-1e-3,
                i_q1=-3e-3,
                i_center=-2e-3,
                i_q3=-1e-3,
                i_plus=-1e-3,
                i_load=-4e-3,
                vdd_v=2.0,
            )
        )
        for kind, field, value in [
            ("powergate", "load_power_w", 2e-4),
            ("currentdac", "current_span_a", 1.5e-4),
            ("sensorhub", "readout_error_v", 0.0),
            ("gainbank", "signal_gain", 0.5),
        ]:
            data = transfer(kind, raw, 2.0)
            self.assertEqual(data.functionality.tolist(), ["functional", "nonfunctional"])
            self.assertAlmostEqual(data[field].iloc[0], value)
            self.assertAlmostEqual(data.load_droop_v.iloc[0], 0.1)
            self.assertAlmostEqual(data.peak_power_w.iloc[0], 0.006)
            self.assertAlmostEqual(data.loaded_power_w.iloc[1], 0.008)
            self.assertAlmostEqual(data.minimum_step_v.iloc[1], -0.1)
            self.assertAlmostEqual(data.max_line_error_v.iloc[1], 0.2875)
            check_transfer(kind, raw.join(data))
            with self.assertRaises(ValueError):
                check_transfer(kind, raw.join(data).assign(vload=0.85))
        reversed_gain = transfer("gainbank", raw.assign(vsignal=1.2), 2.0)
        self.assertLess(reversed_gain.signal_gain.iloc[0], 0)
        self.assertEqual(reversed_gain.functionality.iloc[0], "nonfunctional")

    def test_all_designs_have_full_probes_and_a_single_family_split(self):
        import numpy as np
        from anakim.dataset.performance import BALANCED
        from anakim.dataset.phases import Dataset, PHASES
        from anakim.performance.arrays import SYSTEMS, check_transfer, probe_names
        from anakim.simulation import balance55

        self.assertEqual(len(BALANCED), 19)
        self.assertFalse(set(BALANCED).intersection(SYSTEMS))
        sprout = read(ROOT / "configs/spaces/icsprout55.json")["circuits"]
        expanded = read(ROOT / balance55.SPACE)["circuits"]
        count = values = 0
        for phase in PHASES:
            ds = Dataset(phase, ROOT / "data/releases")
            for kind in set(ds.categories) & {s["category"] for s in SPECS.values()}:
                fields = [*ds.targets(kind), *probe_names(kind)]
                rows = ds.table(
                    kind,
                    [
                        "topology",
                        "pdk",
                        "design_id",
                        "family_group_id",
                        "split",
                        "functionality",
                        "vdd_v",
                        "status",
                        "specification",
                        *fields,
                    ],
                )
                added = rows[rows.topology.isin(SPECS)]
                self.assertTrue(added.status.eq("completed").all())
                self.assertTrue(added.specification.eq("not_run").all())
                self.assertTrue(np.isfinite(added[fields]).all().all())
                self.assertTrue(added.groupby("family_group_id").split.nunique().eq(1).all())
                originals = {top for top, spec in SPECS.items() if spec["category"] == kind}
                for pdk, group in added.groupby("pdk"):
                    if pdk == "icsprout55":
                        recent = group[group.topology.isin(expanded)]
                        self.assertEqual(recent.groupby("topology").design_id.nunique().to_dict(),
                                         {t: expanded[t]["train"] for t in originals.intersection(expanded)})
                        self.assertTrue(recent.split.eq("train").all())
                        group = group[~group.topology.isin(expanded)]
                    n = 32 if pdk == "icsprout55" else 12
                    self.assertEqual(set(group.topology), originals.intersection(sprout)
                                     if pdk == "icsprout55" else originals)
                    self.assertTrue(group.groupby("family_group_id").topology.nunique().eq(
                        group.topology.nunique()).all())
                    self.assertTrue(group.groupby("topology").design_id.nunique().eq(n).all())
                check_transfer(kind, added)
                prior = added[~(added.pdk.eq("icsprout55") & added.topology.isin(expanded))]
                count += len(prior)
                values += len(prior) * len(ds.targets(kind))
        self.assertEqual((count, values), (10368 + 4 * 96, 209088 + (24 * 3 + 23) * 96))
