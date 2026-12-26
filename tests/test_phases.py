"""Two datasets, one table per category, and an archive that only audits may read."""

from collections import Counter
from pathlib import Path
import re
import sys
from tempfile import TemporaryDirectory
import unittest
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))

from anakim.dataset.archive import SOURCES, Archive
from anakim.dataset.phases import PHASES, Dataset, observations
from anakim.dataset.quality import combined_coverage


class DatasetTests(unittest.TestCase):
    def test_complete_phase_streams_preserve_design_groups_and_splits(self) -> None:
        expected = {
            "phase1": (10, {"train": 669464, "validation": 32816, "test": 62984}, "ota"),
            "phase5": (19, {"train": 695768, "validation": 20912, "test": 40280}, "sampler"),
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
                expected = sum(data.imported.get(top, {}).get("designs", 4096) * 6
                               for top in data.manifest["topologies"][example])
                self.assertEqual(len(designs), expected)
                self.assertTrue(all(t == {-40, 25, 125} for _, t in designs.values()))
                with self.assertRaises(ValueError):
                    data.file("coverage")
                with self.assertRaises(ValueError):
                    data.file("ota" if phase == "phase5" else "sampler")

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
