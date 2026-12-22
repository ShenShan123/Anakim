"""A phase is a single population, even when its source files overlap in scope."""

from collections import Counter
from pathlib import Path
import sys
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))

from anakim.dataset.phases import Dataset, SOURCES, observations
from anakim.dataset.quality import combined_coverage


class DatasetTests(unittest.TestCase):
    def test_complete_phase_streams_preserve_design_groups_and_splits(self) -> None:
        expected = {
            "phase1": (5, {"train": 647640, "validation": 29880, "test": 59760}, "ota"),
            "phase5": (10, {"train": 680040, "validation": 19080, "test": 38160}, "sampler"),
        }
        for phase, (categories, splits, example) in expected.items():
            with self.subTest(phase=phase):
                data = Dataset(phase, ROOT / "data/releases")
                self.assertEqual((data.designs, data.observation_count), (737280, 2211840))
                self.assertEqual(data.splits, splits)
                self.assertEqual(len(data.categories), categories)
                for kind in data.categories:
                    self.assertTrue(all(p.is_file() for p in data.files(kind)))
                designs: dict[str, tuple[str, set[int]]] = {}
                for row in data.rows(example):
                    split, temperatures = designs.setdefault(row["design_id"], (row["split"], set()))
                    self.assertEqual(split, row["split"])
                    temperature = int(row["temperature_c"])
                    self.assertNotIn(temperature, temperatures)
                    temperatures.add(temperature)
                self.assertEqual(len(designs), data.designs // categories)
                self.assertTrue(all(t == {-40, 25, 125} for _, t in designs.values()))
                with self.assertRaises(ValueError):
                    data.files("coverage")
                with self.assertRaises(ValueError):
                    data.files("ota" if phase == "phase5" else "sampler")

    def test_changed_manifest_cannot_silently_redefine_a_phase(self) -> None:
        with TemporaryDirectory() as tmp:
            root = Path(tmp)
            folder = root / "data/releases" / next(iter(SOURCES["phase1"]))
            folder.mkdir(parents=True)
            (folder / "manifest.json").write_text("{}")
            with patch.dict("os.environ", ANAKIM_WORKDIR=tmp):
                with self.assertRaisesRegex(ValueError, "changed manifest"):
                    list(observations("phase1", "ota"))
        with self.assertRaisesRegex(ValueError, "unknown dataset"):
            Dataset("pilot")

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
