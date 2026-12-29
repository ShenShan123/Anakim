"""Preserve parent rows and audit each additional topology–process campaign independently."""

from importlib.util import find_spec
import json
from pathlib import Path
import sys
from tempfile import TemporaryDirectory
from types import SimpleNamespace
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))

AVAILABLE = all(find_spec(name) for name in ("numpy", "pandas"))
if AVAILABLE:
    import numpy as np
    import pandas as pd

    from anakim.dataset.benchmarks import append_rows, convert
    from anakim.dataset.extension import (HASHES, KIT, appended_rows, compare_singles, temperature_checks,
                                          update_cells, verify_extension, verify_links, verify_sweeps)
    from anakim.dataset.files import original_cells
    from anakim.dataset.phases import Dataset, PHASES
    from anakim.dataset.updates import write_table
    from anakim.pdk.catalog import digest
    from anakim.performance.arrays import PORT, array_targets
    from anakim.simulation.analog_extension import RAMP_COLUMNS


@unittest.skipUnless(AVAILABLE, "install training dependencies")
class DatasetExtensionTests(unittest.TestCase):
    def test_append_preserves_the_parent_gzip_member(self):
        with TemporaryDirectory() as name:
            path = Path(name) / "sample.csv.gz"
            before = pd.DataFrame(dict(design_id=["original"], gain_db=[-1.2]))
            after = pd.DataFrame(dict(design_id=["new"], gain_db=[0.]))
            write_table(before, path)
            prior = {path.name: [path.stat().st_size, digest(path)]}
            append_rows(after, path)
            pd.testing.assert_frame_equal(appended_rows(path, prior), after)
            pd.testing.assert_frame_equal(pd.read_csv(path), pd.concat([before, after], ignore_index=True))
            prior[path.name][1] = "e" * 64
            with self.assertRaisesRegex(ValueError, "original rows changed"):
                appended_rows(path, prior)

    def test_existing_cell_updates_only_its_training_partition(self):
        old = pd.DataFrame(dict(topology=["amp"], pdk="sky130", train=8, validation=2, test=2,
                                functional=32, nonfunctional=4, failed_attempts=0, job_seconds=1.))
        cells = old.set_index(["topology", "pdk"])
        rows = pd.DataFrame(dict(topology="amp", pdk="sky130", split="train", design_id=range(124),
                                 functionality="functional", condition_id="c", temperature_c=25))
        events = pd.DataFrame(dict(condition_id=["c"], status="completed", warnings=1, elapsed_s=1.))
        added = {}
        fixes = pd.DataFrame(dict(design_id=[]))
        update_cells(cells, "ldo", rows, events, fixes, {}, added)
        self.assertEqual(added, {"amp/sky130": {"train": 124, "validation": 0, "test": 0}})
        self.assertEqual(cells.iloc[0].train, 132)
        with TemporaryDirectory() as name:
            ds = SimpleNamespace(folder=Path(name), manifest={"extension": {"added": added}})
            cells.reset_index().to_csv(ds.folder / "cells.csv", index=False)
            self.assertEqual(original_cells(ds).iloc[0].train, 8)
        with self.assertRaisesRegex(ValueError, "existing holdout"):
            update_cells(old.set_index(["topology", "pdk"]), "ldo", rows.assign(split="test"),
                         events, fixes, {}, {})

    def test_port_pair_produces_one_complete_row(self):
        rows = pd.DataFrame(dict(vdd_v=[1.2]))
        dc = pd.DataFrame(dict(vminput=[.2], vcenter=.6, vpinput=1., i_minus=-.001, i_center=-.002, i_plus=-.003))
        probes = {"flash_dc": dc, "flash_port": pd.DataFrame([dict.fromkeys(PORT, .25)])}
        result = convert("flash", rows, probes)
        self.assertTrue(result[list(array_targets("flash"))].notna().all().all())
        self.assertEqual(result.loaded_zout_1khz_ohm.iloc[0], .25)
        probes["flash_port"]["z1k"] = 0.
        with self.assertRaisesRegex(ValueError, "array port"):
            convert("flash", rows, probes)

    def test_unchanged_numeric_tolerance_can_hide_a_functionality_change(self):
        with TemporaryDirectory() as folder:
            path = Path(folder) / "pilot" / "batch-single-1"
            path.mkdir(parents=True)
            (path / "rows.csv").write_text("condition_id,design_id,row_id\ncid,design,1\n")
            (path / "attempt.json").write_text(json.dumps({"results": {"1": {"i_hi": 2e-9, "i_lo": 0}}}))
            trials = pd.DataFrame(dict(rows=[1], bench="ota_dc", run_id="pilot", batch_id=path.name,
                                       condition_id="cid"))
            rows = pd.DataFrame(dict(split=["train"], condition_id="cid", design_id="design",
                                     topology="amp", pdk=KIT, vdd_v=1.2))
            _, compare = compare_singles(Path(folder), trials)
            # A 0.1 pA change is within tolerance but crosses the OTA 1 µS threshold.
            with self.assertRaisesRegex(ValueError, "functionality"):
                compare(rows, {"ota_dc": pd.DataFrame(dict(i_hi=[2e-9 - 1e-13], i_lo=0))})

    def test_wrong_simulator_missing_reverse_and_unlinked_rows(self):
        campaign = dict(pilot="qualify", run="collect", pilot_reuse=[], reuse=[], version="fixture")
        point = dict(topology="amp", pdk=KIT, temperature_c=-40, corner="FF")
        expected = {("cid", "ota_dc"): (point, 3, campaign)}
        tag = f"amp-{KIT}-FF--40-0-"
        hashes = dict.fromkeys(["deck_sha256", "rows_sha256", "listing_sha256", "raw_sha256"], "d" * 64)
        events = pd.DataFrame(dict(run_id="collect", batch_id=[tag + s for s in ("batch", "reverse")],
                                   topology="amp", condition_id="cid", rows=3, analysis="dc", bench="ota_dc",
                                   status="completed", engine="hspice", version="fixture",
                                   **{"class": "ota"}, **hashes))
        verify_sweeps(events, expected, pilot=False)
        with self.assertRaisesRegex(ValueError, "version"):
            verify_sweeps(events.assign(version="other"), expected, pilot=False)
        with self.assertRaisesRegex(ValueError, "missing reverse"):
            verify_sweeps(events.iloc[:1], expected, pilot=False)
        jobs = events.set_index(["run_id", "batch_id"], drop=False)
        rows = pd.DataFrame(dict(**point, condition_id="cid", run_id="collect", batch_id=tag + "batch",
                                 row_id=[1, 2, 3]))
        verify_links(rows, jobs, "ota_dc")
        with self.assertRaisesRegex(ValueError, "measurement link"):
            verify_links(rows.iloc[::-1], jobs, "ota_dc")

    def test_ramp_disagreement_masks_only_the_reviewed_temperature_coefficient(self):
        rows = pd.DataFrame(dict(topology=["current_sum"] * 3 + ["shunt_trim"], pdk="asap7",
                                 design_id=["a", "b", "a", "c"], condition_id=["nom", "nom", "cold", "orig"],
                                 temperature_c=[25, 25, -40, 25], vdd_v=.7, ref_v=[.35, .4, .36, .48],
                                 ref_min=.4, ref_mean=.4, ref_max=.4,
                                 tempco_ppm_c=[0., 0., np.nan, 100.], tempco_ppm_c_reason=None,
                                 dc_run_id="grid", dc_batch_id="dc", dc_row_id=[1., 2., np.nan, np.nan]))
        fields = ["pdk", "design_id", "condition_id", "ref_min", "ref_mean", "ref_max",
                  "dc_run_id", "dc_batch_id", "dc_row_id"]
        review = rows.loc[:1, fields].assign(
            ramp_run="ramps", ramp_batch="current_sum-asap7-TT-ramps-batch", version="W-2024.09-SP1 linux64",
            row_id=[1, 2], disputed=[True, False], **dict.fromkeys([*HASHES, "all_orders_sha256"], "a" * 64))
        for field in [*RAMP_COLUMNS, "ramp_mean", "ramp_min", "ramp_max"]:
            review[field] = [.35, .4]
        prior = rows.copy()
        for altered in [review.iloc[::-1], review.assign(disputed=False), review.assign(ref_mean=.25),
                        review.assign(ramp_min=.2), review.assign(rows_sha256="bad")]:
            with self.assertRaises(ValueError):
                temperature_checks(rows, altered, published=False)
            pd.testing.assert_frame_equal(rows, prior)
        proof = temperature_checks(rows, review, published=False)
        self.assertEqual((proof["designs"], proof["disputed"], proof["masked"]), (2, 1, 1))
        self.assertEqual(proof["by_pdk"], {"asap7": 1})
        self.assertTrue(np.isnan(rows.at[0, "tempco_ppm_c"]))
        self.assertEqual(rows.at[0, "tempco_ppm_c_reason"], "solver_disagreement")
        pd.testing.assert_frame_equal(rows.iloc[1:], prior.iloc[1:])
        pd.testing.assert_series_equal(rows.ref_v, prior.ref_v)
        self.assertEqual(temperature_checks(rows, review, published=True), proof)
        rows.loc[1, ["tempco_ppm_c", "tempco_ppm_c_reason"]] = [np.nan, "solver_disagreement"]
        with self.assertRaises(ValueError):
            temperature_checks(rows, review, published=True)

    def test_published_additions_replay_the_frozen_draws(self):
        datasets = [Dataset(phase, ROOT / "data/releases") for phase in PHASES]
        if all("extension" not in ds.manifest for ds in datasets):
            self.skipTest("extension not yet published")
        verify_extension(ROOT, datasets)
