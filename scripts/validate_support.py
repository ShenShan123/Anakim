"""Compare support policies on validation, or apply the selected policy to frozen fits."""

import argparse
from collections import Counter
from dataclasses import asdict
import os
from pathlib import Path
import sys
import time

import pandas as pd
import torch

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.asap7 import all_asap7, paired_selection
from anakim.dataset.files import read
from anakim.dataset.joint import fingerprint
from anakim.dataset.transfer import BUDGETS
from anakim.evaluation.accuracy import curves, results
from anakim.evaluation.paired import evaluate
from anakim.evaluation.support import compare, herd
from anakim.evaluation.transfer import TABPFN_SHA256, tabpfn
from anakim.pdk.catalog import digest
from anakim.simulation.qualification import write_json
from anakim.training.normalization import SUPPORT_SCALES, Normalization
from anakim.training.paired import GRAPHS, Experiment, source_ids, training_cells


def fit_dataset(root, folder):
    schema = read(folder / "contract.json")["schema"]
    return all_asap7(root / "data/releases", "graph", paired=True, short_sources="short_sources" in schema,
                     historical=not schema.get("final_only"))


def restore(folder, dataset, device):
    sources, tasks, schema = dataset
    info = read(folder / "result.json")
    for filename, key in (("contract.json", "contract"), ("resume.pt", "checkpoint")):
        if digest(folder / filename) != info[key]:
            raise ValueError(f"changed {filename}")
    contract = read(folder / "contract.json")
    job = Experiment(**contract["settings"]["job"])
    if job.method not in GRAPHS or job.mode not in SUPPORT_SCALES or job.cap:
        raise ValueError("use a graph checkpoint trained on the full pool with asinh targets")
    selected, held = paired_selection(sources, tasks, schema, job.fold)
    if schema != contract["schema"] or source_ids(training_cells(selected, job.cap)) != contract["settings"]["sources"]:
        raise ValueError("changed roster, inputs, split or schema")
    state = torch.load(folder / "resume.pt", map_location="cpu", weights_only=True)
    if state["contract"] != contract or state["step"] != job.steps:
        raise ValueError("incomplete or incompatible checkpoint")
    model = job.model(held[0].cell.x.shape[-1])
    model.load_state_dict(state["model"])
    del state
    model.eval().requires_grad_(False).to(device)
    norm = Normalization(job.mode, contract["settings"]["calibration"], device)
    return job, info, model, norm, held


def apply_herding(args, dataset):
    records, checks = [], {}
    for folder in args.fit:
        job, info, model, norm, held = restore(folder, dataset, args.device)
        ordered = list(herd(held, max(BUDGETS)))
        scores, stats = evaluate(model, norm, ordered, BUDGETS, [None], args.device)
        prefixes = {f"{t.cell.topology}/{t.cell.pdk}": fingerprint(t.cell.ids[t.cell.support()]) for t in ordered}
        checks[job.name] = dict(**stats, checkpoint=info["checkpoint"], prefixes=prefixes)
        population = "fixed" if job.fold == -1 else "rotating"
        records.append(scores.assign(**asdict(job), draw="herding", population=population,
                                     parameters=info["parameters"]))
        print(job.name, stats, flush=True)
    metrics = results(pd.concat(records, ignore_index=True))
    for (population, *_), group in metrics.groupby(["population", "method", "mode", "seed", "parameters", "steps"]):
        expected = 157 if population == "fixed" else 220
        if group.topology.nunique() != expected:
            raise ValueError("incomplete study, supply every fold for the requested configuration")
    args.out.mkdir(parents=True, exist_ok=True)
    write_json(args.out / "checks.json", checks)
    curves(metrics).to_csv(args.out / "accuracy-herding.csv", index=False, float_format="%.10g")
    metrics.to_csv(args.out / "accuracy-herding-metrics.csv.gz", index=False, float_format="%.12g",
                   compression={"method": "gzip", "mtime": 0})


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--fit", type=Path, required=True, nargs="+", help="directories of completed graph fits")
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--device", default="cpu")
    parser.add_argument("--tabpfn-checkpoint", type=Path, help="include local TabPFN on random draw 17")
    parser.add_argument("--herding", action="store_true", help="apply kernel herding to validation and test")
    args = parser.parse_args()
    if args.herding and args.tabpfn_checkpoint or not args.herding and len(args.fit) != 1:
        parser.error("use a single fit for validation controls and omit TabPFN for --herding")
    root = Path(os.getenv("ANAKIM_WORKDIR") or REPO)
    dataset = fit_dataset(root, args.fit[0])
    if args.herding:
        return apply_herding(args, dataset)
    job, info, model, norm, held = restore(args.fit[0], dataset, args.device)
    if job.fold != -1:
        parser.error("validation controls require a fixed fit")
    del dataset
    budgets = [10, 20, 50, 100]
    cells = [t.cell for t in held if len(t.cell.indices("train")) >= max(budgets)]
    if len(cells) != 42 or sum(len(c.indices("validation")) for c in cells) != 4752:
        raise ValueError("unexpected validation population")
    estimator = tabpfn(args.tabpfn_checkpoint, args.device) if args.tabpfn_checkpoint else None
    rows, timings = [], Counter()
    start = time.monotonic()
    for rule in ("gsx", "herding", "random"):
        for c in cells:
            rows.extend(compare(c, rule, budgets, model, norm, args.device,
                                estimator if rule == "random" else None, timings))
            print(rule, c.topology, c.pdk, round(time.monotonic() - start, 1), flush=True)
    table = pd.DataFrame(rows)
    if table.groupby(["rule", "topology", "pdk", "support"]).prefix.nunique().ne(1).any():
        raise ValueError("mismatched support")
    args.out.mkdir(parents=True, exist_ok=True)
    table.to_csv(args.out / "validation.csv.gz", index=False, compression={"method": "gzip", "mtime": 0})
    write_json(args.out / "support.json", dict(
        contract=info["contract"], checkpoint=info["checkpoint"], parameters=info["parameters"],
        scores=digest(args.out / "validation.csv.gz"), budgets=budgets, random_draw=17,
        device=args.device, checks=3 * len(cells) * len(budgets), seconds=time.monotonic() - start,
        tabpfn=TABPFN_SHA256 if estimator else None, tabpfn_timings=timings))


if __name__ == "__main__":
    main()
