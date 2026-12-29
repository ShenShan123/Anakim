"""Verify ICsprout55 bindings and waveform checks without a simulator or model files."""

import json
from pathlib import Path
import sys
from tempfile import TemporaryDirectory
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))

from anakim.dataset.files import read
from anakim.dataset.ota import condition
from anakim.pdk.catalog import digest, inventory, model_lines
from anakim.pdk.characterization import check_trace, parallel_deck

KIT = "icsprout55"
MODEL = read(ROOT / f"configs/pdks/{KIT}.json")
WIDTHS = read(ROOT / f"configs/spaces/ota_5t/{KIT}.json")["pilot_sizes"]


class SourcePDKTests(unittest.TestCase):
    def test_separate_pins_leave_historical_pilot_unchanged(self):
        pilot = {"pdk_pools": {"core": []}}
        with TemporaryDirectory() as tmp:
            repo = Path(tmp)
            config = repo / "configs/pdks"
            config.mkdir(parents=True)
            (config / "checksums.json").write_text("{}")
            card = repo / f"pdks/{KIT}/revision/device.lib"
            card.parent.mkdir(parents=True)
            card.write_text("fixture")
            model = dict(MODEL, revision="revision", files=[card.name], sha256={card.name: digest(card)})
            (config / f"{KIT}.json").write_text(json.dumps(model))
            self.assertEqual(inventory(repo, pilot), ({}, {}))
            for expected in ("ready", "changed", "missing"):
                catalog, _ = inventory(repo, pilot, additional=(KIT,))
                self.assertEqual(catalog[KIT]["status"], expected)
                if expected == "ready":
                    card.write_text("changed")
                elif expected == "changed":
                    card.unlink()

    def test_corner_order_geometry_and_outer_multiplicity(self):
        self.assertEqual(set(MODEL["sha256"]), set(MODEL["files"]))
        self.assertEqual(len(WIDTHS), 8)
        self.assertEqual(sorted(set(WIDTHS)), WIDTHS)
        self.assertTrue(all(w >= 150 and w % 5 == 0 for w in WIDTHS))
        self.assertGreaterEqual(MODEL["length_nm"], 60)
        model = dict(MODEL, status="ready")
        for corner, section in {"TT": "tt", "FF": "ff", "SS": "ss", "FS": "fnsp", "SF": "snfp"}.items():
            lines = model_lines(KIT, model, ROOT, corner, None).splitlines()
            self.assertEqual([line.split()[-1] for line in lines], [section + "_mos", "pre_layout"])
        point = condition(KIT, model, "fixture", "TT", 25)
        _, deck, sizes, fields, ids = parallel_deck(model, ROOT, point, WIDTHS)
        self.assertEqual(list(sizes), list(ids))
        self.assertEqual(len(fields), 40)
        for polarity in "np":
            for count in (2, 8):
                prefix = f"X{polarity}{count}"
                devices = [s for s in deck.splitlines() if s.startswith(prefix)]
                self.assertEqual(len(devices), count + 1)
                self.assertTrue(devices[0].endswith(f"nf=1 mr=1 M={count}"))
                self.assertTrue(all(s.endswith("nf=1 mr=1") for s in devices[1:]))
                self.assertTrue(all(f"{polarity}m1p2_svt_lp L=100n W='sz*1e-9'" in s for s in devices))

    def test_waveforms_join_by_row_and_keep_signed_currents(self):
        trace = " row vout vsup\n-0.001 2 -1e-6 -1e-5\n0 2 0 -1e-5\n0.001 2 1e-6 -1e-5\ny\n"
        expected = {2: dict(i_lo=-1e-6, i_hi=1e-6, i_vdd=-1e-5)}
        check_trace(trace, expected, ota=True)
        for bad in (trace + trace, trace.replace("2", "3", 1), trace.replace("-1e-5", "1e-5"),
                    trace.replace("0.001", "0.002"), trace.replace("-1e-6", "nan")):
            with self.assertRaises(ValueError):
                check_trace(bad, expected, ota=True)
