"""Replay both 9,600-update full-data decks and count distinct final targets used as queries."""

import argparse
from dataclasses import asdict
from pathlib import Path
import sys

import pandas as pd
import torch

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.files import read
from anakim.dataset.focus import focused_transfer
from anakim.dataset.phases import Dataset, release_root
from anakim.evaluation.supervision import supervision
from anakim.pdk.catalog import digest
from anakim.training.paired import Experiment, source_ids, training_cells


def sparse_counts(folder, job, cells, restored, schema, device):
    """Reject a different split, episode order, generator stream or training recipe."""
    path = folder / job.name
    result = read(path / "result.json")
    if digest(path / "resume.pt") != result["checkpoint"] or result["torch"] != str(torch.__version__):
        raise ValueError("changed sparse checkpoint or PyTorch version")
    state = torch.load(path / "resume.pt", weights_only=True, map_location="cpu")
    settings = state["contract"]["settings"]
    if (state["contract"]["schema"] != schema or settings["job"] != asdict(job)
            or settings["sources"] != source_ids(cells) or state["step"] != job.steps
            or state["cuda_rng"] is None or state["empty_tasks"]):
        raise ValueError("incompatible sparse fit")
    counts = supervision(cells, job, restored, device=device, expected_rng=state["cuda_rng"])
    if not counts.episodes.eq(settings["episodes"]).all():
        raise ValueError("changed source deck")
    print(job.name, "matched checkpoint, episodes and final CUDA RNG", flush=True)
    return counts.assign(checkpoint=result["checkpoint"])


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", required=True, type=Path, help="output CSV path")
    parser.add_argument("--sparse", nargs=2, type=Path, metavar=("FIRST", "REPEAT"),
                        help="audit the sparse context runs from two experiment directories")
    parser.add_argument("--device", default="cuda:0", help="CUDA device for sparse replay")
    args = parser.parse_args()
    root = release_root()
    sources, _, schema = focused_transfer(root, "graph")
    cells = training_cells(sources, 0)
    del sources
    ota = Dataset("phase1", root).table("ota", ["design_id", "temperature_c", "range_offset_v_outcome", "offset_v"])
    recovered = ota.range_offset_v_outcome.eq("below_dc_resolution") & ota.offset_v.notna()
    restored = set(zip(ota.design_id[recovered], ota.temperature_c[recovered]))
    results = []
    for i, seed in enumerate((20261221, 20261222)):
        job = Experiment("distance_physical", depth=41, mode="asinh_min", seed=seed,
                         context="sparse" if args.sparse else "all")
        if args.sparse:
            torch.cuda.set_device(args.device)
            results.append(sparse_counts(args.sparse[i], job, cells, restored, schema, args.device))
        else:
            results.append(supervision(cells, job, restored))
    table = pd.concat(results, ignore_index=True)
    table.insert(0, "phase", table.category.map(schema["phases"]))
    args.out.parent.mkdir(parents=True, exist_ok=True)
    table.to_csv(args.out, index=False)
    print(table.groupby("seed").sum(numeric_only=True).T.to_string())


if __name__ == "__main__":
    main()
