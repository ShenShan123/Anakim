"""Regressions for four-scale sampling, multi-point power, AC probes and timing retries."""

from collections import Counter
from importlib.util import find_spec
from pathlib import Path
import shutil
import sys
import unittest

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))


@unittest.skipUnless(find_spec("pandas"), "requires pandas")
class CandidateQuality(unittest.TestCase):
    def test_publication_restores_both_phases_when_second_install_fails(self):
        from tempfile import TemporaryDirectory
        from unittest.mock import patch
        from scripts.datasets import replace

        with TemporaryDirectory() as directory:
            root = Path(directory)
            live, staged, backup = (root / name for name in ("live", "staged", "previous"))
            for folder, value in ((live, "original"), (staged, "expanded")):
                for phase in ("phase1", "phase5"):
                    (folder / phase).mkdir(parents=True)
                    (folder / phase / "value").write_text(value)
            rename = Path.rename
            def fail_second(path, target):
                if path == staged / "phase5":
                    raise OSError("second installation failed")
                return rename(path, target)
            with patch.object(Path, "rename", fail_second), self.assertRaisesRegex(OSError, "second installation"):
                replace(staged, live, backup)
            for phase in ("phase1", "phase5"):
                self.assertEqual((live / phase / "value").read_text(), "original")
                self.assertEqual((staged / phase / "value").read_text(), "expanded")
            replace(staged, live, backup)
            self.assertEqual((backup / "phase5/value").read_text(), "original")
            self.assertEqual((live / "phase5/value").read_text(), "expanded")

    def test_balanced_cells_keep_siblings_and_both_joint_exclusions(self):
        import pandas as pd
        from anakim.dataset.phases import Dataset, PHASES

        for phase in PHASES:
            ds = Dataset(phase, ROOT / "data/releases")
            roster = ds.candidate_roster
            self.assertEqual(Counter(s["scale"] for s in roster.values()),
                             dict(small=8, medium=8, large=8, extra_large=8))
            graphs = ds.load("graphs")
            held = {graphs[t]["cluster"] for t in ds.manifest["holdouts"].values()}
            held.update(s["cluster"] for s in ds.roster.values() if s["holdout"])
            self.assertFalse(held & {s["cluster"] for s in roster.values()})
            fields = ["topology", "pdk", "split", "design_id", "temperature_c"]
            parts = [ds.balanced_candidates(k, fields) for k in {s["category"] for s in roster.values()}]
            rows = pd.concat(parts, ignore_index=True)
            self.assertTrue(rows.groupby("design_id").temperature_c.agg(set).map(lambda t: t == {-40, 25, 125}).all())
            designs = rows.drop_duplicates("design_id")
            by_scale = designs.assign(scale=designs.topology.map(lambda t: roster[t]["scale"]))
            index = pd.read_csv(ds.folder / "candidate_designs.csv")
            fields = ["topology", "pdk", "split", "scale"]
            pd.testing.assert_frame_equal(by_scale.set_index("design_id")[fields].sort_index(),
                                          index.set_index("design_id")[fields].sort_index())
            counts = by_scale.groupby(["scale", "pdk", "split"]).size().unstack()
            self.assertEqual(len(counts), 4 * 6)
            self.assertTrue(counts.eq(dict(train=80, validation=20, test=20)).all().all())
            fields = ["topology", "split", "pdk", "design_id"]
            source = pd.concat([ds.balanced_candidates(k, fields, joint_source=True)
                                for k in {s["category"] for s in roster.values()}], ignore_index=True)
            self.assertTrue(source.split.eq("train").all())
            self.assertFalse(set(source.pdk) & set(ds.manifest["test_pdks"]))
            self.assertFalse(set(source.topology) & set(ds.transfer_holdouts.values()))
            if phase == "phase1":
                self.assertIn("shunt_trim", set(designs.topology))
                self.assertNotIn("shunt_trim", set(source.topology))
            counts = source.groupby(source.topology.map(lambda t: roster[t]["scale"])).design_id.nunique()
            self.assertEqual(counts.to_dict(), dict(small=256 if phase == "phase1" else 320,
                                                    medium=320, large=320, extra_large=320))

    def test_new_sizes_preserve_previous_family_assignments(self):
        import pandas as pd
        from anakim.dataset.phases import Dataset, PHASES
        from anakim.dataset.release import read
        from anakim.dataset.files import original_models
        from anakim.design.modules import CANDIDATE_SPACE, SPACE
        from anakim.design.scale import check_modules, transistor_count
        from anakim.simulation.git_circuits import draw
        from anakim.simulation.scale import PARAMS

        config, parent = (read(ROOT / name) for name in (CANDIDATE_SPACE, SPACE))
        counts = Counter()
        for phase in PHASES:
            ds = Dataset(phase, ROOT / "data/releases")
            graphs, models = ds.load("graphs"), ds.load("models")
            for top in set(graphs) & config["circuits"].keys():
                g = graphs[top]
                check_modules(g)
                self.assertEqual(transistor_count(g), config["circuits"][top]["transistors"])
                counts[phase, config["circuits"][top]["scale"]] += 1
                for kit, model in original_models(ds.manifest, models).items():
                    before = draw(ROOT, parent, g, kit, model, PARAMS)
                    after = draw(ROOT, config, g, kit, model, PARAMS)
                    pd.testing.assert_frame_equal(before, after.iloc[:len(before)])
                    self.assertEqual(len(after), 24)
                    self.assertFalse(after.duplicated(PARAMS).any())
                    self.assertTrue(after.family_group_id.is_unique)
        self.assertEqual(counts, {(p, s): 2 for p in PHASES for s in ("large", "extra_large")})

    def test_input_power_and_functionality_have_independent_masks(self):
        import numpy as np
        import pandas as pd
        from anakim.performance.arrays import dc_points, transfer

        raw = pd.DataFrame(dict(vminput=[.2, .2], vq1=.3, vcenter=.4, vq3=.5, vpinput=.6, vload=.35,
                                i_minus=[-1e-6, 2e-6], i_center=-2e-6, i_plus=-4e-6,
                                i_q1=-5e-6, i_q3=-6e-6, i_load=np.nan))
        vd = pd.Series([1., 2.])
        result = transfer("sensorhub", raw, vd)
        self.assertEqual(result.functionality.tolist(), ["functional", "functional"])
        self.assertTrue(result.loaded_power_w.isna().all())
        powers = dc_points("sensorhub", raw, vd)
        self.assertEqual(powers.power_low_input_w.tolist(), [1e-6, -4e-6])
        self.assertEqual(powers.power_three_quarter_span_w.tolist(), [6e-6, 12e-6])
        self.assertEqual(powers.output_quarter_span_v.tolist(), [.3, .3])
        self.assertEqual(dc_points("gainbank", raw.assign(vsignal=.45), vd).output_low_signal_v.tolist(), [.45, .45])
        self.assertEqual(transfer("sensorhub", raw.assign(vq1=np.nan), vd).functionality.tolist(), ["unknown"] * 2)

    def test_port_digest_binds_ids_order_and_one_ulp_changes(self):
        import numpy as np
        import pandas as pd
        from anakim.dataset.array_ports import readings_hash
        from anakim.performance.arrays import PORT

        rows = pd.DataFrame(dict(design_id=["ab"*32, "cd"*32], condition_id="ef"*32,
                                 **dict.fromkeys(PORT.values(), 0.125)))
        original = readings_hash(rows)
        for changed in (rows.iloc[::-1], rows.assign(condition_id="00"*32),
                        rows.assign(loaded_zout_1mhz_ohm=np.nextafter(.125, 1.))):
            self.assertNotEqual(readings_hash(changed), original)

    def test_dc_only_and_current_metrics_score_their_own_registered_slots(self):
        import numpy as np
        import pandas as pd
        from anakim.dataset.endpoints import PerformanceCell
        from anakim.dataset.performance import SLOTS, schema_targets
        from anakim.dataset.trainability import check_domains
        from anakim.evaluation.performance import performance_scores

        for ports in (False, True):
            targets = schema_targets("flash", array_ports=ports)
            values = np.full((3, 1, SLOTS), np.nan)
            values[..., :len(targets)] = 1.
            check_domains("flash", pd.DataFrame([[1.] * len(targets)], columns=targets))
            points = [dict(vdd_v=1., temperature_c=t) for t in (-40, 25, 125)]
            cell = PerformanceCell("flash", "bank", "kit", "fixture", np.array(["id"]), np.array(["test"]),
                                   points, None, None, None, values, target_names=targets)
            scored = list(performance_scores(cell, values, "anakim", 0))
            self.assertEqual({r["metric"] for r in scored}, set(targets))
            self.assertEqual(sum(r["scored"] for r in scored), 3 * len(targets))

    def test_port_fixtures_use_the_regular_dc_load_and_control(self):
        import re
        from anakim.performance.arrays import PORT, SPAN

        def resistance(deck):
            value = re.search(r"^Rmeter out 0 ([\d.]+)(meg|k)?$", deck, re.M)
            return float(value[1]) * {None: 1, "k": 1e3, "meg": 1e6}[value[2]]

        for kind in SPAN:
            stem = ROOT / "circuits" / kind / "shared"
            dc, ac = ((stem / name).read_text() for name in ("tb_dc.sp", "tb_port.sp"))
            self.assertEqual(resistance(ac), resistance(dc))
            self.assertEqual(re.search(r"^Xdut .+$", ac, re.M)[0], re.search(r"^Xdut .+$", dc, re.M)[0])
            midpoint = float(re.search(r"^Vin vin 0 '([.\d]+)\*vd'$", ac, re.M)[1])
            self.assertEqual(midpoint, {"linearizer": .65, "shunt": .6}.get(kind, .5))
            self.assertEqual(set(re.findall(r"^\.measure ac (\w+) find ", ac, re.M)), set(PORT))
            self.assertIn("Ginject 0 out probe 0 1", ac)
            self.assertIn(".noise v(out) Vprobe", ac)
            if kind == "gainbank":
                self.assertIn("Vsignal a 0 '0.7*vd'", ac)

    def test_port_audit_requires_both_sweep_orders_and_a_replacement_for_each_failure(self):
        import pandas as pd
        from tempfile import TemporaryDirectory
        from unittest.mock import Mock
        from anakim.dataset.array_ports import readings_hash, verify_ports
        from anakim.performance.arrays import PORT

        cid = "c"*64
        prefix = "bank-kit-TT-25-0-port-"
        table = pd.DataFrame(dict(design_id=[f"{i:064x}" for i in range(1, 4)], condition_id=cid,
                                  port_run_id="grid", port_batch=prefix+"batch", port_row_id=[1, 2, 3],
                                  **dict.fromkeys(PORT.values(), .125)))
        pins = {"kit": {"model": "d"*64}}
        ds = Mock(categories=["flash"], manifest={"array_ports": dict(models=pins, run="grid", pilot="pilot",
                                                                      reuse=["earlier"], pilot_reuse=[])})
        ds.table.return_value = table
        catalogs = dict(conditions={cid: dict(topology="bank", pdk="kit", corner="TT", temperature_c=25)},
                        models={"kit": {"sha256": pins["kit"]}})
        ds.load.side_effect = catalogs.__getitem__
        hashes = dict.fromkeys(("deck_sha256", "rows_sha256", "raw_sha256", "listing_sha256"), "d"*64)
        records = []
        for stage in ("pilot", "grid"):
            orders = ("batch", "reverse") if stage == "grid" else ("single-1", "single-2", "single-3", "batch", "reverse")
            for order in orders:
                records.append(dict(kind="flash_port", run_id=stage, stage=stage, batch_id=prefix+order,
                                    rows=1 if order.startswith("single") else 3, condition_id=cid, engine="hspice",
                                    version="fixture", status="completed", **hashes, readings_sha256=(
                                        readings_hash(table) if stage == "grid" and order == "batch" else "")))
        failed = records[-2] | dict(status="unrecorded", run_id="earlier", readings_sha256="")
        with TemporaryDirectory() as directory:
            ds.folder = Path(directory)
            path = ds.folder / "array_port_checks.csv"
            pd.DataFrame([*records, failed]).to_csv(path, index=False)
            verify_ports(ds)
            pd.DataFrame([*records[:-1], failed]).to_csv(path, index=False)
            with self.assertRaisesRegex(ValueError, "reversed port sweep"):
                verify_ports(ds)
            pd.DataFrame([*records, failed | {"rows": 2}]).to_csv(path, index=False)
            with self.assertRaisesRegex(ValueError, "replacement port attempt"):
                verify_ports(ds)

    @unittest.skipUnless(shutil.which("ngspice"), "requires ngspice for the independent RC fixture")
    def test_independent_rc_impedance_and_thermal_noise(self):
        import math
        import re
        import subprocess
        from tempfile import TemporaryDirectory

        circuit = (ROOT / "circuits/smoke/loaded_port.sp").read_text().split(".ac ", 1)[0]
        commands = """.control
set numdgt=14
ac dec 1 1k 1meg
let loaded = mag(v(out))
print loaded[0] loaded[3]
noise v(out) Vprobe dec 1 1k 1meg
print noise1.onoise_spectrum[0] noise1.onoise_spectrum[3]
quit
.endc
.end
"""
        with TemporaryDirectory() as directory:
            path = Path(directory) / "rc.sp"
            path.write_text(circuit + commands)
            run = subprocess.run(["ngspice", "-b", str(path)], cwd=directory, capture_output=True,
                                 text=True, timeout=30, check=True)
        for index, frequency in ((0, 1e3), (3, 1e6)):
            response = 1 / math.hypot(1., 2 * math.pi * frequency * 5000 * 200e-12)
            for signal, dc in (("loaded", 5000), ("noise1.onoise_spectrum", math.sqrt(4 * 1.380649e-23 * 300.15 * 5000))):
                label = re.escape(f"{signal}[{index}]")
                actual = float(re.search(rf"^{label} = (\S+)$", run.stdout, re.M)[1])
                self.assertTrue(math.isclose(actual, dc * response, rel_tol=1e-4), (signal, frequency, actual))

    def test_unstable_or_absent_crossings_do_not_become_timing_labels(self):
        import math
        from anakim.dataset.timing_review import decide, verdict
        from anakim.simulation.confirmation import REVIEW_PAIRS, SLEW_PAIR, settings

        duration = dict(fall_s=2e-9)
        self.assertAlmostEqual(verdict("slew_fall_vps", [duration]*4, 1.)[0], .18 / 2e-9)
        for samples, reason in [([{}, {}], "no_fall_pair_in_window"), ([duration, {}], "solver_disagreement"),
                                ([duration, dict(fall_s=3e-9)], "solver_disagreement")]:
            value, actual = verdict("slew_fall_vps", samples, 1.)
            self.assertTrue(math.isnan(value))
            self.assertEqual(actual, reason)
        consistent = dict.fromkeys((*REVIEW_PAIRS[0], *SLEW_PAIR), [duration]*2)
        self.assertAlmostEqual(decide("opamp", "slew_fall_vps", consistent, 1.)[0], .18 / 2e-9)
        changed = consistent | dict.fromkeys(SLEW_PAIR, [dict(fall_s=3e-9)]*2)
        self.assertEqual(decide("opamp", "slew_fall_vps", changed, 1.)[1], "solver_disagreement")
        with self.assertRaisesRegex(ValueError, "refinement"):
            decide("opamp", "slew_fall_vps", dict.fromkeys(REVIEW_PAIRS[0], [duration]), 1.)
        fixture = (ROOT / "circuits/ldo/shared/tb_load.sp").read_text()
        for level in (level for pair in REVIEW_PAIRS for level in pair):
            deck = settings("ldo_load", fixture, level)
            for line in fixture.splitlines():
                if line.startswith(("Gload", "Vstep", ".tran", ".measure")):
                    self.assertIn(line, deck.splitlines())

    def test_timing_replay_detects_a_misaligned_reverse_sweep(self):
        import numpy as np
        import pandas as pd
        from tempfile import TemporaryDirectory
        from anakim.dataset.ota import key
        from anakim.dataset.timing_review import verify_review
        from anakim.simulation.confirmation import REVIEW_PAIRS, SLEW_PAIR

        metric, design, condition = "slew_fall_vps", "a" * 64, "b" * 64
        rows = pd.DataFrame([dict(topology="amp", pdk="kit", corner="TT", temperature_c=25, vdd_v=1.,
                                  design_id=design, condition_id=condition, slew_fall_vps=.18 / 2e-9)])
        audit = pd.DataFrame({metric + "_reason": [np.nan]})
        evidence, samples = [], []
        for level in (*REVIEW_PAIRS[0], *SLEW_PAIR):
            for order in ("batch", "reverse", "single"):
                batch = f"amp-kit-TT-25-0-opamp_step-{level}-{order}"
                hashes = dict.fromkeys(("deck_sha256", "rows_sha256", "raw_sha256", "listing_sha256"), "d" * 64)
                evidence.append(dict(batch_id=batch, run_id="review", bench="opamp_step", engine="hspice",
                                     version="fixture", rows=1 if order == "single" else 2, **hashes))
                samples.append(dict(category="opamp", design_id=design, condition_id=condition, metric=metric,
                                    row_id=1, batch_id=batch, fall_s=2e-9, rise_s=np.nan))
        info = dict(run="review", population={"opamp": key([(design, condition, metric)])})
        with TemporaryDirectory() as directory:
            folder = Path(directory)
            pd.DataFrame(evidence).to_csv(folder / "timing_review_checks.csv", index=False)
            path = folder / "timing_review_samples.csv.gz"
            pd.DataFrame(samples).to_csv(path, index=False)
            prior, masks = verify_review(folder, info, "opamp", rows, audit)
            self.assertTrue(prior[metric].isna().all())
            self.assertEqual(masks.at[0, metric + "_reason"], "solver_disagreement")
            attempt = dict(batch_id=evidence[0]["batch_id"], path="incomplete/attempt/0",
                           sha256={"deck.sp": "d"*64, "rows.csv": "e"*64})
            with self.assertRaisesRegex(ValueError, "input differs"):
                verify_review(folder, info | dict(interrupted=[attempt]), "opamp", rows, audit)
            with self.assertRaisesRegex(ValueError, "unmatched interrupted"):
                verify_review(folder, info | dict(interrupted=[attempt | dict(batch_id="missing")]), "opamp", rows, audit)
            samples[1]["row_id"] = 2
            pd.DataFrame(samples).to_csv(path, index=False)
            with self.assertRaisesRegex(ValueError, "timing replicas"):
                verify_review(folder, info, "opamp", rows, audit)
