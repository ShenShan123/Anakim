"""Cross-check a replayed query deck against explicit observation and label identities."""

from dataclasses import replace
from importlib.util import find_spec
from pathlib import Path
import sys
from tempfile import TemporaryDirectory
from types import SimpleNamespace
import unittest

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "src"))
AVAILABLE = all(find_spec(p) for p in ("torch", "numpy", "pandas", "scipy", "sklearn"))
if AVAILABLE:
    import numpy as np
    import torch
    from anakim.dataset.endpoints import PerformanceCell
    from anakim.dataset.transfer import BUDGETS
    from anakim.evaluation.supervision import query_visits, sparse_visits, supervision
    from anakim.training.normalization import Normalization
    from anakim.training.paired import Experiment, episodes, train, training_grids


@unittest.skipUnless(AVAILABLE, "install training dependencies")
class SupervisionTests(unittest.TestCase):
    def test_unique_query_counts_include_zeros_nominal_spans_and_restored_offsets(self):
        def cell(kind, names, size):
            return SimpleNamespace(kind=kind, metrics=names, pdk="sky130", ids=np.arange(size),
                                   conditions=[dict(temperature_c=t) for t in (-40, 25, 125)],
                                   y=np.zeros((3, size, len(names))), splits=np.repeat("train", size))
        long = cell("ldo", ("supply_power_w", "transient_error_v"), 132)
        short = cell("ota", ("gm_s", "gm_span_s", "offset_v"), 8)
        short.y[[0, 2], :, 1] = np.nan
        short.y[1, :4, 2] = np.nan
        cells = [long, short]
        job = Experiment("distance_physical", steps=24, batch=3)
        plan, info = episodes(cells, job, cover_short=True)
        visits = []
        for i, batch in enumerate(plan.tolist()):
            start = 2 + BUDGETS[i % len(BUDGETS)]
            for row in batch:
                cell_id, pvt = row[:2]
                visits.extend((cell_id, pvt, j) for j in row[start:start + (3 if cell_id else 32)])
        recovered = {(j, -40) for j in short.ids}
        result = supervision(cells, job, recovered)
        self.assertEqual(set(result.episodes), {info["episodes"]})
        self.assertEqual(result.query_visits.sum(), len(visits))
        self.assertGreater(len(visits), len(set(visits)))
        self.assertEqual(result.query_designs.sum(), len({(i, j) for i, p, j in visits}))
        self.assertEqual(result.query_pvts.sum(), len(set(visits)))
        self.assertEqual(result.query_values.sum(), sum(np.isfinite(cells[i].y[p, j]).sum() for i, p, j in set(visits)))
        self.assertEqual(result.label_visits.sum(), sum(np.isfinite(cells[i].y[p, j]).sum() for i, p, j in visits))
        self.assertEqual(result.query_new_values.sum(), sum(i == 0 for i, p, j in set(visits)))
        self.assertEqual(result.query_restored_offsets.sum(), 3)
        self.assertEqual(result.source_restored_offsets.sum(), 8)
        self.assertEqual(result.source_values.sum(), 3 * 132 * 2 + 3 * 8 + 8 + 20)
        with self.assertRaises(ValueError):
            supervision(cells, replace(job, context="critical"), recovered)
        plan[1, 0, 7] = plan[1, 0, 2]
        with self.assertRaisesRegex(ValueError, "repeated"):
            query_visits(cells, plan.numpy())

    def test_sparse_replay_matches_each_recorded_label_including_graph_replays(self):
        def cell(n):
            y = np.full((3, n, 24), np.nan)
            y[..., :7] = 0.
            y[:, ::3, 6] = np.nan
            graph = (np.eye(11)[:2], np.ones((2, 10, 3)), np.zeros((3, 19)))
            kind = "ldo" if n > 8 else "ota"
            names = ("supply_power_w", "psrr_1khz_db", "gain_margin_db", "phase_margin_deg",
                     "noise_1khz_vrthz", "noise_1mhz_vrthz", "transient_error_v" if n > 8 else "offset_v")
            return PerformanceCell(kind, str(n), "sky130", "core", np.arange(n), np.repeat("train", n),
                                   [dict(vdd_v=1., temperature_c=t) for t in (-40, 25, 125)],
                                   graph, np.zeros((3, n, 109)), np.ones((3, n, 2, 8)), y, target_names=names)

        cells = [cell(132), cell(8)]
        before = [cell(132), cell(8)]
        before[0].y[..., 6] = np.nan
        before[1].y[0, :, 6] = np.nan
        restored = {(j, -40) for j in (1, 2, 4, 5, 7)}
        job = Experiment("distance_physical", steps=24, batch=3, mode="asinh_min", context="sparse")
        plan, info = episodes(cells, job, cover_short=True)
        with self.assertRaisesRegex(ValueError, "checkpoint RNG"):
            supervision(cells, job, set())
        for device in (["cpu", "cuda:0"] if torch.cuda.is_available() else ["cpu"]):
            grid, short = training_grids(cells, device)
            seen = torch.zeros(job.steps, job.batch, 32, 24, dtype=torch.bool, device=device)
            index = torch.zeros(1, dtype=torch.long, device=device)

            class Recorder(Normalization):
                def targets(self, y, k):
                    valid = y[:, k:].isfinite()
                    padded = torch.nn.functional.pad(valid, (0, 0, 0, 32 - valid.size(1)))
                    seen.index_copy_(0, index, padded[None])
                    index.add_(1)
                    return super().targets(y, k)

            with TemporaryDirectory() as root:
                model = job.model(109)
                path = Path(root) / "model.pt"
                torch.manual_seed(job.seed + 2)
                train(model, grid, Recorder(job.mode, {}, device), plan, job, path, info, short_grid=short)
                state = torch.load(path, map_location="cpu", weights_only=True)
            actual, rng = sparse_visits(cells, job, plan, device)
            self.assertTrue(torch.equal(rng, state["cpu_rng" if device == "cpu" else "cuda_rng"]))
            with self.assertRaisesRegex(ValueError, "different sparse replay RNG"):
                supervision(cells, job, set(), device=device, expected_rng=rng.flip(0))
            self.assertEqual(index.item(), job.steps)
            expected = [np.zeros_like(x) for x in actual]
            for i, masks in enumerate(seen.cpu().numpy()):
                start = 2 + BUDGETS[i % len(BUDGETS)]
                for row, mask in zip(plan[i].tolist(), masks):
                    c, pvt = row[:2]
                    q = 3 if c else 32
                    expected[c][pvt, row[start:start + q]] += mask[:q]
            for observed, reference in zip(actual, expected):
                np.testing.assert_array_equal(observed, reference)
            counts = supervision(cells, job, restored, device=device, expected_rng=rng)
            self.assertEqual(counts.label_visits.sum(), sum(x.sum() for x in expected))
            self.assertEqual(counts.query_values.sum(), sum(np.count_nonzero(x) for x in expected))
            prior, prior_rng = sparse_visits(before, job, plan, device)
            self.assertTrue(torch.equal(prior_rng, rng))
            self.assertEqual(counts.prior_query_values.sum(), sum(np.count_nonzero(x) for x in prior))
            self.assertTrue(counts.net_gain.eq(counts.query_values - counts.prior_query_values).all())
            self.assertEqual(counts.query_new_values.sum(), np.count_nonzero(expected[0][..., 6]))
            self.assertEqual(counts.query_restored_offsets.sum(), np.count_nonzero(expected[1][0, :, 6]))
            for c in cells:
                np.testing.assert_equal(c.y, cell(len(c.ids)).y)
