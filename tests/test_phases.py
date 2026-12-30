"""Two datasets, one table per category, and an archive that only audits may read."""

from collections import Counter
from importlib.util import find_spec
from pathlib import Path
import re
import sys
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))

from anakim.dataset.archive import SOURCES, Archive
from anakim.dataset import Dataset, Samples, load_samples, observations
from anakim.dataset.phases import PHASES
from anakim.dataset.quality import combined_coverage


class DatasetTests(unittest.TestCase):
    def test_complete_phase_streams_preserve_design_groups_and_splits(self) -> None:
        expected = {
            "phase1": (17, {"train": 1115058, "validation": 42010, "test": 72238}, "ota"),
            "phase5": (25, {"train": 1014278, "validation": 23594, "test": 43006}, "sampler"),
        }
        for phase, (categories, splits, example) in expected.items():
            with self.subTest(phase=phase):
                data = Dataset(phase, ROOT / "data/releases")
                self.assertEqual((data.designs, data.observation_count), (sum(splits.values()), 3 * sum(splits.values())))
                self.assertEqual(data.splits, splits)
                self.assertEqual(len(data.categories), categories)
                for kind in data.categories:
                    self.assertTrue(data.file(kind).is_file() and data.file(kind, audit=True).is_file())
                designs: dict[str, tuple[str, set[int]]] = {}
                for row in data.rows(example):
                    split, temperatures = designs.setdefault(row["design_id"], (row["split"], set()))
                    self.assertEqual(split, row["split"])
                    temperature = int(row["temperature_c"])
                    self.assertNotIn(temperature, temperatures)
                    temperatures.add(temperature)
                topologies = data.manifest["topologies"][example]
                original = sum(data.imported.get(top, {}).get("designs", 4096) * 6 for top in topologies)
                added = sum(sum(counts.values()) for cell, counts in data.manifest["extension"]["added"].items()
                            if cell.split("/")[0] in topologies)
                self.assertEqual(len(designs), original + added)
                self.assertEqual(len(data.files(example)), 2 if example == "ota" else 1)
                self.assertTrue(all(t == {-40, 25, 125} for _, t in designs.values()))
                with self.assertRaises(ValueError):
                    data.file("coverage")
                with self.assertRaises(ValueError):
                    data.file("ota" if phase == "phase5" else "sampler")

    @unittest.skipUnless(find_spec("pandas"), "install training dependencies")
    def test_samples_in_both_phases_keep_labels_and_ids_out_of_inputs(self):
        from anakim.dataset.performance import TARGETS

        for kind, scale, expected in (("gainstage", "small", 853), ("samplebank", "medium", 460)):
            batch = load_samples(kind, root=ROOT / "data/releases", scale=scale, pdk="sky130", split="train")
            self.assertIsInstance(batch, Samples)
            self.assertEqual(tuple(batch.inputs), ("topology", "pdk", "corner", "temperature_c", "vdd_v",
                                                  "width", "mir", "vb"))
            self.assertEqual(tuple(batch.targets), TARGETS[kind])
            self.assertEqual(tuple(batch.keys), ("design_id", "condition_id", "split"))
            self.assertTrue(batch.keys.split.eq("train").all() and batch.inputs.pdk.eq("sky130").all())
            self.assertTrue(batch.keys.groupby("design_id").size().eq(3).all())
            chosen = batch.inputs.topology.str.startswith("blk_")
            self.assertEqual(chosen.sum(), expected * 8 * 3)
            self.assertTrue(batch.target_mask[chosen].all().all())
            source = load_samples(kind, root=ROOT / "data/releases", joint_source=True)
            self.assertTrue(source.inputs.topology.str.startswith("blk_").any())
            self.assertEqual(set(source.inputs.topology),
                             set(Dataset("phase1" if kind == "gainstage" else "phase5",
                                         ROOT / "data/releases").manifest["topologies"][kind]))
            self.assertFalse(source.inputs.pdk.isin(["asap7", "freepdk3"]).any())

    @unittest.skipUnless(find_spec("pandas"), "install training dependencies")
    def test_transmitter_tank_is_audit_only(self):
        from anakim.dataset.performance import FINAL_TARGETS, TANK_DIAGNOSTICS
        ds = Dataset("phase5", ROOT / "data/releases")
        self.assertEqual(sum(map(len, FINAL_TARGETS.values())), 591)
        output = ds.samples("transmitter")
        self.assertEqual(tuple(output.targets), FINAL_TARGETS["transmitter"])
        self.assertEqual(len(output.targets.columns), 10)
        self.assertEqual(set(ds.targets("transmitter")) - set(output.targets), TANK_DIAGNOSTICS)
        self.assertTrue(ds.table("transmitter", sorted(TANK_DIAGNOSTICS)).notna().all().all())
        self.assertIn("frequency_hi_hz", ds.samples("vco").targets)
        self.assertIn("load_power_hi_w", output.targets)

    @unittest.skipUnless(find_spec("pandas"), "install training dependencies")
    def test_device_grid_rejects_mislabelled_sweeps(self):
        import pandas as pd
        from anakim.dataset.trainability import check_curves
        ds = Dataset("phase1", ROOT / "data/releases")
        points, models = ds.load("conditions"), ds.load("models")
        curves = pd.read_csv(ds.folder / "device_curves.csv")
        check_curves(curves.sample(frac=1, random_state=12), models, points)
        for field, value in (("abs_vgs_v", 0.45), ("length_nm", 20), ("vbs_v", 1), ("size_unit", "fin")):
            broken = curves.copy()
            broken.loc[0, field] = value
            with self.subTest(field=field), self.assertRaises(ValueError):
                check_curves(broken, models, points)
        points["another"] = dict(next(iter(points.values())), temperature_c=75)
        with self.assertRaisesRegex(ValueError, "multiple circuit PVTs"):
            check_curves(curves, models, points)

    @unittest.skipUnless(find_spec("pandas"), "install training dependencies")
    def test_sample_masks_and_joint_source_exclusions(self):
        ds = Dataset("phase1", ROOT / "data/releases")
        batch = ds.samples("ota", joint_source=True)
        self.assertFalse(batch.inputs.pdk.isin(ds.manifest["test_pdks"]).any())
        self.assertFalse(batch.inputs.topology.isin(ds.manifest["holdouts"].values()).any())
        self.assertTrue(batch.keys.split.eq("train").all())
        self.assertTrue(batch.target_mask.gm_span_s.equals(batch.inputs.temperature_c.eq(25)))
        zeros = batch.targets.eq(0)
        self.assertTrue(zeros.any().any())
        self.assertFalse((zeros & ~batch.target_mask).any().any())
        for kind, held, returned in (("ldo", "pmos_input", "nmos_pass"),
                                     ("bandgap", "shunt_trim", "cascode_reference")):
            source = ds.samples(kind, joint_source=True, pdk="sky130")
            self.assertNotIn(held, set(source.inputs.topology))
            self.assertIn(returned, set(source.inputs.topology))
        for kwargs in ({"scale": "tiny"}, {"split": "all"}, {"pdk": "fake"},
                       {"joint_source": True, "split": "test"}, {"joint_source": True, "pdk": "asap7"}):
            with self.subTest(kwargs=kwargs), self.assertRaises(ValueError):
                ds.samples("ota", **kwargs)
        with self.assertRaises(ValueError):
            load_samples("unknown", root=ROOT / "data/releases")
        ds.manifest["variables"]["ota"]["vb"] = "V"
        with self.assertRaisesRegex(ValueError, "sizing units"):
            ds.samples("ota")

    def test_changed_manifest_cannot_silently_redefine_a_phase(self) -> None:
        with TemporaryDirectory() as tmp:
            root = Path(tmp)
            folder = root / "data/releases" / next(iter(SOURCES["phase1"]))
            folder.mkdir(parents=True)
            (folder / "manifest.json").write_text("{}")
            with patch.dict("os.environ", ANAKIM_WORKDIR=tmp):
                with self.assertRaisesRegex(ValueError, "changed manifest"):
                    Archive("phase1")
                with self.assertRaises(FileNotFoundError):
                    list(observations("phase1", "ota"))
        with self.assertRaisesRegex(ValueError, "unknown dataset"):
            Dataset("pilot")

    def test_only_historical_tools_read_the_archive(self) -> None:
        """Loaders, training and evaluation must never select between source exports."""
        allowed = {"archive.py", "consolidate.py", "expansion.py", "expanded_release.py", "systems.py",
                   "system_completion.py", "transfer.py", "endpoints.py", "audit_phase1.py", "phase5.py"}
        users = {p.name for d in ("src", "scripts") for p in (ROOT / d).rglob("*.py")
                 if "dataset.archive" in p.read_text() or re.search(r"\bsources\.json\b", p.read_text())}
        self.assertLessEqual(users, allowed)
        for name in ("transfer", "endpoints"):
            text = (ROOT / f"src/anakim/dataset/{name}.py").read_text()
            self.assertIn("from anakim.dataset.archive import SOURCES\n", text)  # Recorded pins only, no files.
        self.assertEqual(PHASES, ("phase1", "phase5"))

    def test_phase1_audit_aggregates_counts_and_failure_reasons_per_cell(self) -> None:
        def shard(size: int) -> list[dict]:
            return [dict(circuit="ota", topology=f"t{i}", pool="core", pdk=f"p{j}",
                         train=size, validation=0, test=0, functional=2*size, nonfunctional=size,
                         job_seconds=.25, failures=f"low_gm={size}")
                    for i in range(30) for j in range(6)]

        folders = (Path("first"), Path("second"))
        with patch("anakim.dataset.quality.coverage", side_effect=[shard(1000), shard(3096)]):
            cells = combined_coverage(folders)
        self.assertEqual(len(cells), 180)
        self.assertEqual(Counter(r["failures"] for r in cells), {"low_gm=4096": 180})
        self.assertTrue(all(r["job_seconds"] == .5 for r in cells))
        with patch("anakim.dataset.quality.coverage", side_effect=[shard(1000), shard(1000)]):
            with self.assertRaisesRegex(ValueError, "incomplete"):
                combined_coverage(folders)
