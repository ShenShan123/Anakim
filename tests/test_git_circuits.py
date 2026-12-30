"""Check the complete Git circuit roster and the point evidence behind recovered ranges."""

from collections import Counter
from importlib.util import find_spec
from pathlib import Path
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))

from anakim.dataset.release import read
from anakim.design.scale import tier, transistor_count
from anakim.dataset.quality import connectivity


class GitCircuits(unittest.TestCase):
    def test_all_categories_have_a_pinned_medium_or_larger_addition(self):
        from anakim.design.git_circuits import PINS, SPACE, graph_for_git
        from anakim.pdk.catalog import digest

        sources = read(ROOT / PINS)
        for name, path in (("LICENSE", "SkyWater-HD-Apache-2.0.txt"), ("LICENSE-AnalogToBi", "AnalogToBi-MIT.txt")):
            self.assertEqual(sources[name]["sha256"], digest(ROOT / "docs/licenses/benchmarks" / path))
        specs = read(ROOT / SPACE)["circuits"]
        categories = set()
        seen = set()
        for phase in ("phase1", "phase5"):
            previous = read(ROOT / "data/releases" / phase / "graphs.json")
            # The original Git campaign covered the 29 categories available at that time.
            manifest = read(ROOT / "data/releases" / phase / "manifest.json")
            imported = manifest["benchmarks"]["topologies"]
            later = set(manifest.get("extension", {}).get("new_topologies", []))
            initial = {"configs/spaces/benchmarks.json", "configs/spaces/sky_circuits.json"}
            categories.update(g["class"] for t, g in previous.items()
                              if t not in later and (t not in imported or imported[t]["space"] in initial))
            seen.update(connectivity(g) for t, g in previous.items() if t not in specs)
        self.assertEqual({s["category"] for s in specs.values()}, categories)
        self.assertEqual(Counter(s["scale"] for s in specs.values()), {"medium": 31, "large": 3})
        for top, spec in specs.items():
            kind = spec["category"]
            self.assertTrue(spec["members"])
            for member in spec["members"]:
                if member.startswith("circuits/"):
                    self.assertTrue((ROOT / member).is_file())
                else:
                    self.assertIn(member, sources)
            dut = (ROOT / "circuits" / kind / top / "dut.sp").read_text()
            graph = graph_for_git(kind, top, dut, spec["cluster"])
            count = transistor_count(graph)
            self.assertGreaterEqual(count, 21)
            self.assertEqual((count, tier(count)), (spec["transistors"], spec["scale"]))
            self.assertNotIn(connectivity(graph), seen)
            seen.add(connectivity(graph))


@unittest.skipUnless(find_spec("pandas"), "install training dependencies")
class Benchmarks(unittest.TestCase):
    def test_zero_tone_is_undefined_and_disputed_sample_is_distinct(self):
        import pandas as pd
        from anakim.dataset.outcomes import diagnostics
        from anakim.performance.metrics import convert

        probes = pd.DataFrame(dict(initial=0., final=0., below=float("nan"), above=float("nan"),
                                  **{f"s{i}": [0., 0.] for i in range(32)}))
        probes.loc[1, "s4"] = float("nan")
        self.assertTrue(convert("differential_tone", probes, 1.8, pd.DataFrame()).thd_db.isna().all())
        self.assertEqual(list(diagnostics("differential_tone", probes, 1.8).thd_db),
                         ["undefined_spectral_ratio", "solver_disagreement"])

    def test_confirmed_range_requires_each_sample_and_each_solver_start(self):
        import pandas as pd
        from anakim.dataset.followers import ranges

        point = dict(design_id="a", condition_id="b")
        rows = pd.DataFrame([dict(**point, topology="amp", pdk="sky130", corner="TT",
                                  temperature_c=25, offset=2, vdd_v=1.8)])
        hashes = {k + "_sha256": "a" * 64 for k in ("deck", "rows", "listing", "raw")}
        jobs = pd.DataFrame([
            dict(**point, **hashes, run_id="run", row_id=1, status="completed", version="v1",
                 batch_id=f"amp-sky130-TT-25-2-range-s{i}-{j}", sample=i, value_v=1.8*i/20,
                 limit=limit, reason="")
            for i in range(21) for j, limit in enumerate([0.1, 0.025])
        ])
        self.assertAlmostEqual(ranges(jobs, rows, "run")[0], 1.8)
        for bad in (jobs.iloc[:-1], jobs.iloc[2:], jobs.assign(limit=.1), jobs.assign(row_id=2),
                    jobs.assign(raw_sha256=None), jobs.assign(status="rejected"), jobs.assign(run_id="other")):
            with self.assertRaises(ValueError):
                ranges(bad, rows, "run")
        jobs.loc[0, "value_v"] = .1
        with self.assertRaisesRegex(ValueError, "unconfirmed"):
            ranges(jobs, rows, "run")

    def test_point_deck_preserves_only_the_follower(self):
        from anakim.simulation.followers import isolated

        template = (ROOT / "circuits/opamp/shared/tb_range.sp").read_text().replace("$top", "amp")
        deck = isolated(template, 5, "0.025")
        self.assertIn("Xfollow vin out out bias vdd 0 amp", deck)
        self.assertIn(".dc Vin 'vd*0.25' 'vd*0.25'", deck)
        self.assertIn("find v(out) at='vd*0.25'", deck)
        self.assertNotIn("Xfree", deck)
        self.assertNotIn("gmindc", deck.lower())
        for sample in (-1, 21):
            with self.assertRaises(ValueError):
                isolated(template, sample, "0.025")
