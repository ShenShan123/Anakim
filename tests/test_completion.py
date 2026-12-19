"""The final Phase 1 collection covers exactly the unselected frozen designs."""

from collections import Counter
from itertools import islice
from pathlib import Path
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))

from anakim.dataset.expansion import batch_limit, pending_rows
from anakim.dataset.phase1 import check_files
from anakim.dataset.quality import check_completion, table
from anakim.dataset.release import read

GRID = ROOT / "data/releases/phase1-v3"
COMPLETE = ROOT / "data/releases/phase1-v4"


class CompletionTests(unittest.TestCase):
    def test_frozen_measurement_flag_sizing_and_split_must_match(self) -> None:
        # Measuring the same design twice or moving a holdout would bias the completed grid.
        frozen = list(islice(table(GRID, "ota_candidates"), 129))
        params = ("inp", "mir", "tail", "minp", "mmir", "mtail")
        designs = [dict(r, parameters={**{k: int(r[k]) for k in params}, "vb": float(r["vb"])}) for r in frozen]
        published = {r["design_id"]: r for r in frozen}
        self.assertEqual(pending_rows(designs, published.copy(), 128), designs[128:])
        for field, value in (("selected", "1"), ("split", "invalid"), ("minp", "0"), ("vb", "-1")):
            rows = published.copy()
            changed = frozen[-1]
            rows[changed["design_id"]] = dict(changed, **{field: value})
            with self.subTest(field=field), self.assertRaisesRegex(ValueError, "changed frozen"):
                pending_rows(designs, rows, 128)

    def test_large_switching_batches_are_bounded_by_the_model_and_circuit(self) -> None:
        self.assertLess(batch_limit("buck", "interleaved_pwm", "ihp_sg13g2"),
                        batch_limit("buck", "synchronous_pwm", "ihp_sg13g2"))
        self.assertLess(batch_limit("buck", "cmos_driver", "ihp_sg13g2"),
                        batch_limit("buck", "cmos_driver", "sky130"))

    def test_no_candidate_or_pvt_hole_across_the_three_disjoint_releases(self) -> None:
        manifest = read(COMPLETE / "manifest.json")
        check_files(COMPLETE, manifest)
        check_files(ROOT, {"sha256": manifest["inputs_sha256"]})
        check_completion(COMPLETE)
        self.assertEqual((manifest["designs"], manifest["observations"]), (414240, 1242720))
        self.assertEqual(manifest["splits"], {"train": 369600, "validation": 14880, "test": 29760})
        self.assertEqual((manifest["combined_designs"], manifest["combined_observations"]), (737280, 2211840))
        sizes, outcomes = Counter(), Counter()
        for folder in (GRID.parent / "phase1-v2", GRID, COMPLETE):
            for r in table(folder, "coverage"):
                cell = (r["topology"], r["pdk"])
                sizes[cell] += sum(int(r[k]) for k in ("train", "validation", "test"))
                outcomes[cell] += int(r["functional"]) + int(r["nonfunctional"])
        self.assertEqual(len(sizes), 30*6)
        self.assertEqual(set(sizes.values()), {4096})
        self.assertEqual(set(outcomes.values()), {3*4096})
