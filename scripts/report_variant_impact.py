"""Trace the four source families and compare paired frozen fits on identical queries."""

import argparse
from dataclasses import asdict
from hashlib import sha256
from pathlib import Path
import sys

import numpy as np
import pandas as pd
import torch

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from audit_variant_impact import ARMS, EXCLUSIONS, FAMILIES, RECIPE, SCHEDULE, SEED, reduced_quality
from anakim.dataset.extension import QUALITY_PARENTS
from anakim.dataset.files import read
from anakim.dataset.focus import INDEPENDENT
from anakim.dataset.joint import MANIFESTS
from anakim.dataset.phases import Dataset, PHASES
from anakim.dataset.quality import distinct_wiring
from anakim.dataset.transfer import BUDGETS
from anakim.design.scale import transistor_count
from anakim.evaluation.accuracy import passes
from anakim.evaluation.focus import require_panel
from anakim.pdk.catalog import digest
from anakim.simulation.qualification import write_json
from report_focus import export
from report_precision import same_population
from transfer_axes import REFERENCE, study_job

SEEDS = (SEED, SEED+1, SEED+2)


def provenance(datasets):
    """Join each released schematic to its import stage and upstream register."""
    sky = pd.read_csv(REPO / "docs/sky130-circuits.csv").query("outcome == 'adapted'").set_index("topology")
    blocks = pd.read_csv(REPO / "docs/block-sources.csv").query("outcome == 'adapted'").set_index("topology")
    sources, graphs, records = {}, {}, []
    for ds in datasets:
        circuits = ds.load("graphs")
        cells = pd.read_csv(ds.folder / "cells.csv")
        checks = pd.read_csv(ds.folder / "design_checks.csv")
        by_top = checks.groupby("topology")[["designs", "working", "original_working", "full_pass"]].sum()
        for top, group in cells[cells.category.isin(FAMILIES)].groupby("topology"):
            graph = graphs[top] = circuits[top]
            counts = group[["train", "validation", "test"]].sum()
            if counts.sum() != by_top.loc[top, "designs"]:
                raise ValueError("inconsistent source design totals")
            origin = ds.imported.get(top)
            if origin:
                path = origin["space"]
                if path not in sources:
                    sources[path] = read(REPO / path)["circuits"]
                spec = sources[path][top]
                stage = Path(path).stem
                source = spec["source"]
                member = spec.get("member", " ".join(spec.get("members", [])))
                variant = "core"
                if stage == "sky_circuits":
                    entry = sky.loc[top]
                    if entry.base != member or entry.sha256 != spec["sha256"]:
                        raise ValueError(f"unmatched SKY130 adaptation {top}")
                    source = entry.upstream
                if stage == "blocks":
                    entry = blocks.loc[top]
                    if entry.base != member or entry.sha256 != spec["sha256"]:
                        raise ValueError(f"unmatched block {top}")
                    variant = entry.variant
            else:
                stage, source, member, variant = "extension", "anakim", top, "training"
            sparse = group.pdk.tolist() == ["sky130"] and counts.tolist() == [8, 2, 2]
            records.append(dict(category=graph["class"], topology=top, cluster=graph["cluster"],
                                transistors=transistor_count(graph), stage=stage, source=source, member=member,
                                variant=variant, sky130_only_12=sparse, **counts, **by_top.loc[top]))
    if not distinct_wiring(graphs.values()):
        raise ValueError("unresolved duplicate wiring in source audit")
    return pd.DataFrame(records).sort_values(["category", "topology"])


def response_counts(datasets, audit):
    """Count failures of each operating check at any of the three points. Reasons can overlap."""
    for ds in datasets:
        for kind in sorted(set(ds.categories).intersection(FAMILIES)):
            sparse = audit[audit.category.eq(kind) & audit.sky130_only_12]
            frame = ds.table(kind)
            r = frame[frame.topology.isin(sparse.topology)]
            v = r.vdd_v
            checks = dict(output_inside_rails=r.final_output_v.gt(.01*v) & r.final_output_v.lt(.99*v),
                          low_ripple=r.ripple_v.le(.05*v))
            if kind == "samplebank":
                checks.update(first_hold=(r.initial_output_v - .25*v).abs().le(.1*v),
                              second_hold=r.hold_error_v.abs().le(.1*v))
            elif kind == "gainstage":
                checks["step_gain"] = r.step_gain.abs().ge(.1)
            elif kind == "passbank":
                checks["load_regulation"] = r.load_regulation_v.abs().le(.05*v)
            else:
                checks["line_regulation"] = r.line_regulation.abs().le(.5)
            valid = pd.DataFrame(checks).groupby(r.design_id).all()
            if (len(valid) != sparse.designs.sum() or valid.all(axis=1).sum() != sparse.working.sum()
                    or not r.groupby("design_id").size().eq(3).all()):
                raise ValueError(f"unmatched operating checks for {kind}")
            for name, passed in valid.items():
                yield dict(category=kind, check=name, designs=len(valid), failed=(~passed).sum())


def paired_effects(metrics):
    """Average paired score changes across seeds. Positive pass differences favor the full set."""
    scores = metrics.copy()
    scores["passed"] = passes(scores).astype(int)
    keys = ["axis", "seed", "split", "support"]
    paired = [*keys, "category", "topology", "pdk", "metric"]
    full = scores[scores.method.eq("full")].set_index(paired)
    differences = scores[~scores.method.eq("full")].join(
        full[["passed", "mape", "r2", "mae"]].add_prefix("full_"), on=paired, validate="many_to_one")
    differences["win"] = differences.full_passed.gt(differences.passed)
    differences["loss"] = differences.full_passed.lt(differences.passed)
    both = differences.mae.gt(0) & differences.full_mae.gt(0)
    differences["log_mae_ratio"] = np.log(differences.full_mae.where(both) / differences.mae.where(both))
    by_seed = differences.groupby([*keys, "method"], as_index=False).agg(
        full_passes=("full_passed", "sum"), other_passes=("passed", "sum"),
        gained=("win", "sum"), lost=("loss", "sum"),
        full_mape=("full_mape", "median"), other_mape=("mape", "median"),
        full_r2=("full_r2", "median"), other_r2=("r2", "median"),
        mean_log_ratio=("log_mae_ratio", "mean"), comparable=("log_mae_ratio", "count"))
    by_seed["pass_difference"] = by_seed.gained - by_seed.lost
    by_seed["mape_difference"] = by_seed.full_mape - by_seed.other_mape
    by_seed["r2_difference"] = by_seed.full_r2 - by_seed.other_r2
    summary = by_seed.groupby(["axis", "split", "support", "method"], as_index=False).agg(
        full_passes=("full_passes", "mean"), other_passes=("other_passes", "mean"),
        mean_delta=("pass_difference", "mean"), min_delta=("pass_difference", "min"),
        max_delta=("pass_difference", "max"), mean_mape_delta=("mape_difference", "mean"),
        mean_r2_delta=("r2_difference", "mean"), mean_log_ratio=("mean_log_ratio", "mean"))
    for table in (by_seed, summary):
        table["full_to_other_mae"] = np.exp(table.pop("mean_log_ratio"))
    return by_seed, summary


def proportional_sample(audit):
    """Reconstruct the fixed sample independently of the training task indices."""
    group = audit[audit.sky130_only_12].copy()
    group["rank"] = group.topology.map(lambda t: sha256(f"{SEED}/{t}".encode()).hexdigest())
    group.sort_values("rank", inplace=True)
    sizes = group.groupby(["category", "transistors"])
    group["retained"] = 20 * sizes.cumcount() < sizes.topology.transform("size")
    return group[["category", "topology", "transistors", "retained"]].sort_values(["category", "topology"])


def prefer_reduced(effects):
    validation = effects[effects.split.eq("validation") & effects.support.eq(100)
                         & effects.method.eq("proportional")]
    if len(validation) != len(INDEPENDENT) or set(validation.axis) != set(INDEPENDENT):
        raise ValueError("missing validation comparison")
    return bool((validation.other_passes > validation.full_passes).all())


def verify_fit(path, info, baseline, audit, manifests=QUALITY_PARENTS):
    """Check identical initialization settings and the exact removal of the intended source cells."""
    state = torch.load(path, map_location="meta", weights_only=True)
    spec = state["contract"]
    axis, seed, arm = info["axis"], info["seed"], info["method"]
    job = study_job(axis, RECIPE, seed)
    if (state["step"] != job.steps or spec["job"] != asdict(job) or spec["recipe"] != RECIPE
            or spec["manifests"] != manifests or spec["schedule"] != SCHEDULE
            or spec["initialization"] != "scratch" or spec["parent"] is not None
            or (spec["axis"], spec["arm"], spec["episodes"]) != (axis, arm, info["episodes"])):
        raise ValueError(f"invalid variant fit {path}")
    sources = spec["sources"]
    if len(sources) != info["cells"] or sum(n for n, _ in sources.values()) != info["designs"]:
        raise ValueError("source counts disagree with checkpoint")
    if arm == "full":
        return sources
    if arm == "proportional":
        sample = proportional_sample(audit)
        removed = set(sample.loc[~sample.retained, "topology"] + "/sky130")
        if not removed <= baseline.keys():
            raise ValueError("incomplete full roster")
    elif arm in EXCLUSIONS:
        families = set(audit.loc[audit.category.isin(EXCLUSIONS[arm]), "topology"])
        removed = {k for k in baseline if k.split("/")[0] in families}
    else:
        groups = audit[audit.sky130_only_12]
        if arm != "thin_all":
            groups = groups[groups.category.eq(arm)]
        kept = groups[(groups.topology + "/sky130").isin(sources)]
        keys = ["category", "transistors"]
        if kept.duplicated(keys).any() or len(kept) != len(groups.drop_duplicates(keys)):
            raise ValueError("missing size stratum or multiple representatives")
        removed = set(groups.topology + "/sky130") - set(sources)
    if {k: v for k, v in baseline.items() if k not in removed} != sources:
        raise ValueError("changed shared design IDs or unexpected source")
    return baseline


def results(folder, audit, *, manifests=QUALITY_PARENTS, arms=ARMS):
    records, frames = [], []
    for axis in INDEPENDENT:
        for seed in SEEDS:
            baseline = None
            for arm in arms:
                path = folder / axis / str(seed) / arm
                info = read(path / "result.json")
                if ((info["axis"], info["seed"], info["method"]) != (axis, seed, arm)
                        or info["manifests"] != manifests or info["checks"] != 8 * len(BUDGETS)
                        or info["metrics"] != digest(path / "metrics.csv.gz")
                        or info["checkpoint"] != digest(path / "resume.pt")):
                    raise ValueError(f"unmatched fit or panel in {path}")
                baseline = verify_fit(path / "resume.pt", info, baseline, audit, manifests)
                info.pop("manifests")
                records.append(info)
                frame = pd.read_csv(path / "metrics.csv.gz")
                require_panel(frame)
                if not (frame.axis.eq(axis) & frame.seed.eq(seed) & frame.method.eq(arm)).all():
                    raise ValueError(f"score identity mismatch in {path}")
                frames.append(frame)
    scores = pd.concat(frames, ignore_index=True)
    same_population(scores.assign(run=scores.axis + "/" + scores.seed.astype(str) + "/" + scores.method), "run")
    return pd.DataFrame(records), scores


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--parent", type=Path, default=REPO / "data/releases")
    parser.add_argument("--fits", type=Path, help="verify the fits and summarize paired test scores")
    parser.add_argument("--proportional", action="store_true", help="audit the current release's 5%% comparison")
    args = parser.parse_args()
    manifests = MANIFESTS if args.proportional else QUALITY_PARENTS
    arms = ("full", "proportional") if args.proportional else ARMS
    if {p: digest(args.parent / p / "manifest.json") for p in PHASES} != manifests:
        raise ValueError("wrong releases for this experiment")
    datasets = [Dataset(p, args.parent) for p in PHASES]
    audit = provenance(datasets)
    args.out.mkdir(exist_ok=True, parents=True)
    export(audit, args.out / "schematics.csv.gz")
    counts = audit.groupby(["category", "stage", "source", "variant"], as_index=False).agg(
        schematics=("topology", "size"), sky130_only_12=("sky130_only_12", "sum"),
        train=("train", "sum"), designs=("designs", "sum"), full_pass=("full_pass", "sum"))
    export(counts, args.out / "sources.csv")
    export(pd.DataFrame(response_counts(datasets, audit)), args.out / "response.csv")
    if not args.fits:
        return
    fits, scores = results(args.fits, audit, manifests=manifests, arms=arms)
    pairs, effects = paired_effects(scores)
    decision = {}
    if args.proportional:
        sample = proportional_sample(audit)
        quality = reduced_quality(datasets, set(sample.loc[~sample.retained, "topology"]))
        export(sample, args.out / "sample.csv.gz")
        export(quality, args.out / "quality.csv")
        decision["selected"] = "proportional" if prefer_reduced(effects) else "full"
        print(decision)
    targets = pd.concat([paired_effects(group)[1].assign(category=kind)
                         for kind, group in scores.groupby("category")], ignore_index=True)
    export(targets, args.out / "target-effects.csv")
    for table, name in ((fits, "fits.csv"), (scores, "metrics.csv.gz"), (pairs, "paired.csv"), (effects, "effects.csv")):
        export(table, args.out / name)
    write_json(args.out / "audit.json", dict(manifests=manifests, queries=digest(REFERENCE), recipe=RECIPE,
               seeds=SEEDS, arms=arms, **decision, initialization="scratch", steps=study_job("technology", RECIPE, SEED).steps,
               sha256={file.name: digest(file) for file in sorted(args.out.glob("*.csv*"))}))
    print(effects.query("split == 'test' and support == 100").to_string(index=False))


if __name__ == "__main__":
    main()
