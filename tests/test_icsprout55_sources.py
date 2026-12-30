"""Offline checks for the seventh source process and the ICsprout55 trace audit."""

from importlib.util import find_spec
from pathlib import Path
from tempfile import TemporaryDirectory
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path[:0] = [str(ROOT / "src"), str(ROOT / "scripts")]
AVAILABLE = all(find_spec(name) for name in ("numpy", "pandas"))

if AVAILABLE:
    import pandas as pd
    from anakim.dataset.files import read
    from anakim.dataset.focus import AXES, inventory, split_roster
    from anakim.dataset.performance import FINAL_TARGETS
    from anakim.dataset.phases import Dataset
    from anakim.simulation import balance55, functional, quality, references, reliability
    from anakim.simulation.benchmarks import STRICT_SWITCHES
    from anakim.simulation.icsprout55 import KIT, SPACE, additional_draw
    from anakim.simulation.performance import clean
    from check_extension_waves import measured_trace, sample_trace


@unittest.skipUnless(AVAILABLE, "install the data dependencies")
class SourceProcessTests(unittest.TestCase):
    def test_process_coverage_and_fixed_target_cells(self):
        datasets, graphs, held, sources, targets = inventory(ROOT / "data/releases", axis="deployment")
        roster = pd.concat([sources, targets], ignore_index=True)
        all_new = sources[sources.pdk.eq(KIT)]
        self.assertEqual(set(all_new.category), set(FINAL_TARGETS))
        additions = read(ROOT / functional.SPACE)["circuits"]
        expected = set(read(ROOT / SPACE)["circuits"]) | set(additions) | set(read(ROOT / reliability.SPACE)["circuits"])
        expected.update(read(ROOT / STRICT_SWITCHES)["circuits"])
        expected.update(read(ROOT / balance55.SPACE)["circuits"])
        self.assertTrue(set(read(ROOT / quality.SPACE)["circuits"]) <= expected)
        expected.update(read(ROOT / references.SPACE)["circuits"])
        self.assertEqual(set(all_new.topology), expected)
        self.assertTrue(all_new.groupby("category").functional.sum().gt(0).all())
        self.assertTrue(all_new[all_new.topology.isin(additions)].functional.gt(0).all())
        self.assertEqual(tuple(all_new[["train", "validation", "test"]].sum()), (688496, 184, 264))
        self.assertEqual(len(targets), 8)
        for axis in AXES:
            train, queries = split_roster(roster, graphs, held, axis=axis)
            self.assertEqual(set(zip(queries.topology, queries.pdk)), set(zip(targets.topology, targets.pdk)))
            new = train[train.pdk.eq(KIT)]
            self.assertEqual(set(new.category), set(FINAL_TARGETS))
            included = axis in ("technology", "deployment")
            self.assertEqual(len(new), 121 if included else 117)
            self.assertEqual(set(held.values()) & set(new.topology), set(held.values()) if included else set())
        for ds in datasets:
            curves = pd.read_csv(ds.folder / "device_curves.csv")
            self.assertEqual(len(curves[curves.pdk.eq(KIT)]), 24030)

    def test_reproducible_sizing_without_bias_duplicates(self):
        ds = Dataset("phase1", ROOT / "data/releases")
        graph = ds.load("graphs")["folded_cascode"]
        params = "inp mir tail vb minp mmir mtail".split()
        model = read(ROOT / "configs/pdks/icsprout55.json")
        config = read(ROOT / SPACE)
        draws = additional_draw(ROOT, config, graph, KIT, model, params)
        pd.testing.assert_frame_equal(draws, additional_draw(ROOT, config, graph, KIT, model, params))
        self.assertEqual(draws.split.value_counts().to_dict(), {"train": 132, "validation": 4, "test": 8})
        self.assertFalse(draws.duplicated(["inp", "mir", "tail"]).any())
        self.assertTrue(draws.vb.between(0, .6).all() and draws.group_id.is_unique)
        with self.assertRaises(ValueError):
            additional_draw(ROOT, config, graph, "sky130", model, params)

    def test_either_pivot_change_requires_rechecking_later_rows(self):
        with TemporaryDirectory() as tmp:
            folder = Path(tmp)
            for change in ("with", "without"):
                (folder / "result.lis").write_text(
                    f"data name = candidates , index = 2\n **info** rebuilding matrix {change} pivot option")
                self.assertEqual(clean(folder, [4, 3, 2, 1]), {4})
                self.assertEqual(clean(folder, [3]), {3})

    def test_trace_interpolation_and_missing_samples(self):
        deck = ".measure tran mean_v avg v(out) from=0.5n to=1.5n"
        name, signal, mode, start, end = measured_trace(deck, "tran")
        self.assertEqual((name, signal), ("mean_v", "v(out)"))
        trace = " 0.000e+00 0.000e+00\n 1.000e-09 2.000e+00\n 2.000e-09 4.000e+00\n"
        value, n = sample_trace(trace, mode, start, end)
        self.assertEqual(n, 3)
        self.assertAlmostEqual(value, 2.)
        for bad in ("", trace + trace, trace.split(" 2.000e-09")[0]):
            with self.assertRaises(ValueError):
                sample_trace(bad, mode, start, end)
