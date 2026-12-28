"""Run or resume matched training on both releases with two held-out predictive kits."""

import argparse
from dataclasses import asdict
from itertools import product
import json
import os
from pathlib import Path
import sys

import torch

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.asap7 import FOLDS, all_asap7, paired_selection
from anakim.dataset.files import read
from anakim.dataset.focus import CRITICAL, critical_rows, critical_tasks, focused_transfer
from anakim.dataset.joint import fingerprint
from anakim.dataset.phases import PHASES
from anakim.dataset.transfer import BUDGETS
from anakim.evaluation.paired import evaluate
from anakim.evaluation.support import herd
from anakim.evaluation.transfer import TABPFN_SHA256, tabpfn
from anakim.models.circuit import BACKBONES
from anakim.pdk.catalog import digest
from anakim.simulation.qualification import write_json
from anakim.training.normalization import MODES, Normalization, fit_inputs
from anakim.training.paired import (CAPS, CONTEXTS, GRAPHS, GRAPH_TIERS, METHODS, WIDTHS, Experiment,
                                    episodes, source_ids, train, training_cells, training_grids)
from anakim.training.transfer import OBJECTIVES


def execute(out, cells, held, schema, job, plan, counts, stats, pretrained, args, grid):
    out = out / job.name
    out.mkdir(parents=True, exist_ok=True)
    path = out / "resume.pt"
    phases = {p: sum(len(c.ids) for c in cells if schema["phases"][c.kind] == p) for p in PHASES}
    if not all(phases.values()):
        raise ValueError("both releases must contribute")
    settings = dict(job=asdict(job), sources=source_ids(cells), **counts, phases=phases,
                    calibration=stats, budgets=list(args.budgets), draws=list(args.draws),
                    initialization=TABPFN_SHA256 if job.method == "tabpfn_init" else None)
    if schema.get("final_only"):
        settings["final_only"] = True
    if args.herding:
        settings["support_prefixes"] = {
            f"{t.cell.topology}/{t.cell.pdk}": {str(k): fingerprint(t.cell.ids[:k]) for k in args.budgets
                                              if k <= len(t.cell.indices("train"))} for t in held}
    if args.validation_only:
        settings["validation_only"] = True
    if args.critical:
        settings["critical"] = CRITICAL
    contract = json.loads(json.dumps(dict(schema=schema, settings=settings)))
    if (out / "result.json").is_file():
        old = read(out / "result.json")
        if (read(out / "contract.json") != contract or any(digest(out / name) != old[field] for name, field in
                [("resume.pt", "checkpoint"), ("contract.json", "contract"), ("scores.csv.gz", "scores")])):
            raise ValueError(f"incompatible existing fit in {out}")
        print("verified", job.name, flush=True)
        return grid
    if (out / "contract.json").exists():
        if read(out / "contract.json") != contract:
            raise ValueError(f"changed configuration in {out}")
    else:
        write_json(out / "contract.tmp", contract)
        (out / "contract.tmp").replace(out / "contract.json")
    print("fitting", job.name, phases, counts, flush=True)
    if grid is None:
        grid = training_grids(cells, args.device)
    full, short = grid
    torch.manual_seed(job.seed)
    model = job.model(full.x.size(-1), pretrained)
    params = sum(p.numel() for p in model.parameters() if p.requires_grad)
    norm = Normalization(job.mode, stats, args.device)
    torch.manual_seed(job.seed + 2)
    result = train(model, full, norm, plan, job, path, contract, short_grid=short, interval=args.interval)
    saved = torch.load(path, map_location="cpu", weights_only=True)
    if saved["contract"] != contract or saved["step"] != job.steps:
        raise ValueError("inconsistent final checkpoint")
    model.load_state_dict(saved["model"])
    del saved
    scores, checks = evaluate(model, norm, held, args.budgets, args.draws, args.device,
                              validation_only=args.validation_only)
    if args.critical:
        scores = critical_rows(scores)
    if args.herding:
        scores["draw"] = "herding"
    scores.to_csv(out / "scores.csv.gz", index=False, compression={"method": "gzip", "compresslevel": 1})
    result.update(checks, parameters=params, width=job.width, torch=str(torch.__version__),
                  device=args.device, checkpoint=digest(path), contract=digest(out / "contract.json"),
                  scores=digest(out / "scores.csv.gz"))
    write_json(out / "result.tmp", result)
    (out / "result.tmp").replace(out / "result.json")
    print("finished", job.name, result["train_seconds"], checks, flush=True)
    return grid


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run-id", required=True)
    parser.add_argument("--device", default="cpu")
    parser.add_argument("--methods", nargs="+", choices=METHODS, required=True)
    parser.add_argument("--tabpfn-checkpoint", type=Path, default=Path.home() / ".cache/tabpfn/tabpfn-v2-regressor.ckpt")
    parser.add_argument("--folds", nargs="+", type=int, choices=range(-1, FOLDS),
                        help="replay the earlier 220-topology study (0 1 2) or its fixed split (-1). "
                             "Omit for the four-circuit transfer experiment")
    parser.add_argument("--historical", action="store_true",
                        help="replay the 132+ design split with the current release and transmitter diagnostics")
    parser.add_argument("--caps", nargs="+", type=int, choices=CAPS, default=[0], help="0 uses every train design")
    parser.add_argument("--depths", nargs="+", type=int, choices=(*WIDTHS, *GRAPH_TIERS), default=[2],
                        help="TabPFN depth or equivalent parameter tier. Graph-only widths 768 and 1536 use 41 and 165.")
    parser.add_argument("--modes", nargs="+", choices=MODES, default=["asinh"])
    parser.add_argument("--critical", action="store_true",
                        help="use only the five named metrics per target in support and scoring")
    parser.add_argument("--backbones", nargs="+", choices=("base", *BACKBONES), default=["base"])
    parser.add_argument("--objectives", nargs="+", choices=("default", *OBJECTIVES), default=["default"])
    parser.add_argument("--contexts", nargs="+", choices=CONTEXTS, default=["all"],
                        help="source episode metric sampling")
    parser.add_argument("--pair-modes", action="store_true", help="pair each method with the mode at the same position")
    parser.add_argument("--seeds", nargs="+", type=int, default=[20261221])
    parser.add_argument("--draws", nargs="+", type=int, default=[17])
    parser.add_argument("--herding", action="store_true", help="one deterministic train-only support order")
    parser.add_argument("--validation-only", action="store_true", help="exclude test queries from development runs")
    parser.add_argument("--budgets", nargs="+", type=int, choices=BUDGETS, default=BUDGETS)
    parser.add_argument("--batch", type=int, default=24)
    parser.add_argument("--steps", type=int, default=9600)
    parser.add_argument("--peak-lr", type=float, default=.0002)
    parser.add_argument("--interval", type=int, default=600)
    parser.add_argument("--sweep", action="store_true",
                        help="vary one axis at a time, rotate folds and repeat seeds at the full-data anchor")
    args = parser.parse_args()
    focus = args.folds is None and not args.historical
    if args.critical and not focus:
        parser.error("critical outputs require the four-circuit holdout")
    if (args.backbones, args.objectives, args.contexts) != (["base"], ["default"], ["all"]):
        if not args.critical or set(args.methods) - set(GRAPHS):
            parser.error("graph ablations require --critical and a graph method")
    if args.folds is None:
        args.folds = [-1]
    if not args.run_id or args.run_id == ".." or Path(args.run_id).name != args.run_id:
        parser.error("invalid run ID")
    if (min(args.steps, args.batch, args.interval, args.peak_lr) <= 0 or args.steps % len(BUDGETS)
            or len(set(args.budgets)) != len(args.budgets) or len(set(args.draws)) != len(args.draws)):
        parser.error("use positive settings, complete cycles and distinct budgets and draws")
    if args.sweep and 2 not in args.depths:
        parser.error("the sweep requires depth 2 as its anchor")
    if args.pair_modes and len(args.modes) != len(args.methods):
        parser.error("--pair-modes requires one mode per method")
    if args.herding:
        if args.draws != [17]:
            parser.error("herding replaces random draws")
        args.draws = [None]
    if GRAPH_TIERS.keys() & set(args.depths) and set(args.methods) - set(GRAPHS):
        parser.error("extended tiers require graph models")
    if args.device.startswith("cuda"):
        torch.cuda.set_device(args.device if ":" in args.device else "cuda:0")
    root = Path(os.getenv("ANAKIM_WORKDIR") or REPO)
    out = root / "runs/experiments" / args.run_id
    pretrained = None
    if "tabpfn_init" in args.methods:
        pretrained = tabpfn(args.tabpfn_checkpoint, "cpu").model_path.model.transformer_encoder.layers
    for representation in ("graph", "tokens"):
        methods = [m for m in args.methods if (m in GRAPHS) == (representation == "graph")]
        if not methods:
            continue
        variants = ([(m, mode) for m, mode in zip(args.methods, args.modes) if m in methods]
                    if args.pair_modes else [(m, mode) for mode in args.modes for m in methods])
        print("loading", representation, flush=True)
        if focus:
            sources, tasks, schema = focused_transfer(root / "data/releases", representation)
            if args.critical:
                tasks = list(critical_tasks(tasks))
        else:
            mixed = not args.historical and any(f >= 0 for f in args.folds)
            sources, tasks, schema = all_asap7(root / "data/releases", representation, paired=True,
                                              short_sources=mixed, historical=args.historical)
        for fold in args.folds:
            selected, held = (sources, tasks) if focus else paired_selection(sources, tasks, schema, fold)
            if args.herding:
                held = list(herd(held, max(5, max(args.budgets))))
            for cap in ([0] if args.sweep and fold >= 0 else args.caps):
                cells = training_cells(selected, cap)
                stats = fit_inputs(cells)
                grid = None
                anchor = fold == -1 and cap == 0
                for seed in (args.seeds[:1] if args.sweep and not anchor else args.seeds):
                    job = Experiment(methods[0], 2, cap, fold, args.modes[0], seed,
                                     args.steps, args.batch, args.peak_lr)
                    plan, counts = episodes(cells, job, cover_short=focus)
                    sweep_size = anchor and seed == args.seeds[0]
                    for depth in ([2] if args.sweep and not sweep_size else args.depths):
                        for (method, mode), backbone, objective, context in product(
                                variants, args.backbones, args.objectives, args.contexts):
                            job = Experiment(method, depth, cap, fold, mode, seed,
                                             args.steps, args.batch, args.peak_lr, backbone, objective, context)
                            grid = execute(out, cells, held, schema, job, plan, counts, stats, pretrained, args, grid)
                del grid, cells
        del sources, tasks, selected, held


if __name__ == "__main__":
    main()
