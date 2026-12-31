"""Audit measured and unmeasured process pairs and select engineering baselines."""

import argparse
from concurrent.futures import ProcessPoolExecutor
import json
from pathlib import Path
import sys

import pandas as pd

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.endpoints import TEST_PDKS
from anakim.dataset.focus import inventory
from anakim.dataset.joint import fingerprint
from anakim.dataset.operation import PROBES, design_status, require_quality, study_counts
from anakim.dataset.ota import key
from anakim.dataset.performance import FINAL_TARGETS
from anakim.dataset.phases import IDENTITY, TRANSFER_HOLDOUTS
from anakim.dataset.specifications import check_metric, limits
from anakim.design.scale import transistor_count
from anakim.design.transient import render_dut

PAIR = ["topology", "pdk"]
COUNTS = ["designs", "working", "original_working", "complete", "full_pass", "missing_metrics", "outside_limits"]


def support_ids():
    table = pd.read_csv(REPO / "docs/performance/pretraining/holdouts.csv.gz")
    pins = json.loads((REPO / "docs/performance/challenge/queries.json").read_text())
    selected = table[table.support_rank.between(1, 100)].sort_values("support_rank")
    if not selected.split.eq("train").all() or len(selected) != 800:
        raise ValueError("invalid support population")
    for (top, pdk), group in selected.groupby(PAIR):
        if (group.support_rank.tolist() != list(range(1, 101))
                or fingerprint(group.design_id.to_numpy()) != pins[f"{top}/{pdk}"]["support"]["100"]):
            raise ValueError("changed support prefix")
    return set(selected.design_id)


def shortlist(status, supports):
    """Rank the frozen training draws. Selection for test cells sees only ranked supports."""
    reserved = status.topology.isin(TRANSFER_HOLDOUTS.values()) & status.pdk.isin(TEST_PDKS)
    allowed = status.split.eq("train") & (~reserved | status.design_id.isin(supports))
    eligible = status[allowed].copy()
    eligible["violations"] = eligible.missing_metrics + eligible.outside_limits
    ranked = eligible.sort_values(
        ["working", "full_pass", "original_working", "points", "violations", "missing_metrics", "design_id"],
        ascending=[False, False, False, False, True, True, True])
    return ranked.drop_duplicates(PAIR), eligible


def audit_category(job):
    ds, kind, supports = job
    fields = [*IDENTITY, *ds.variables(kind), "status", "functionality", *FINAL_TARGETS[kind],
              *PROBES.get(kind, "").split()]
    data = ds.table(kind, list(dict.fromkeys(fields)))
    status = design_status(kind, data)
    grouped = status.groupby([*PAIR, "split"])
    counts = grouped[COUNTS[1:]].sum().astype(int)
    counts.insert(0, "designs", grouped.size())
    released = pd.read_csv(ds.folder / "design_checks.csv").query("category == @kind")
    pd.testing.assert_frame_equal(counts, released.set_index([*PAIR, "split"])[COUNTS].sort_index())
    best, pool = shortlist(status, supports)
    choice = data[data.design_id.isin(best.design_id)]
    records = []
    for (top, pdk), group in choice.groupby(PAIR):
        row = group.iloc[0]
        sizes = {p: row[p].item() for p in ds.variables(kind)}
        failures = []
        for rule in limits()[kind]:
            part = group[group.temperature_c.eq(25)] if rule.pvt == "nominal" else group
            if not check_metric(rule, part[rule.metric], part.vdd_v).all():
                failures.append(rule.metric)
        records.append(dict(category=kind, topology=top, pdk=pdk, sizing=json.dumps(sizes, sort_keys=True),
                            missed_limits=" ".join(failures)))
    if not records:
        raise ValueError(f"no target process cells for {kind}")
    info = pd.DataFrame(records).merge(best, on=PAIR, validate="one_to_one")
    info = info.join(pool.groupby(PAIR).size().rename("screened"), on=PAIR)
    return info, counts.reset_index()


def coverage(ds, graphs, counts):
    """Check local netlists and target device substitutions even for unmeasured pairs."""
    totals = counts.groupby(PAIR)[COUNTS].sum()
    train = counts[counts.split.eq("train")].set_index(PAIR)[COUNTS[:5]].add_prefix("train_")
    summaries = totals.join(train)
    models = ds.load("models")
    records = []
    imported = ds.imported
    for top in sorted(ds.load("graphs")):
        graph = graphs[top]
        kind = graph["class"]
        dut = (REPO / "circuits" / kind / top / "dut.sp").read_text()
        if graph["topology_id"] != key(dut):
            raise ValueError(f"changed netlist {top}")
        for kit, model in models.items():
            rendered = render_dut(dut, graph, model)
            sizes = {v["size"] for v in graph["instances"].values() if "size" in v}
            if "${" in rendered or not sizes or any(model["geometry"].format(size=s) not in rendered for s in sizes):
                raise ValueError(f"unbound device geometry in {top}/{kit}")
            records.append(dict(phase=ds.phase, category=kind, topology=top, pdk=kit,
                                cluster=graph["cluster"], transistors=transistor_count(graph),
                                origin=Path(imported.get(top, {}).get("space", "internal")).stem,
                                size_unit=model["size_unit"], rendered=True, measured=(top, kit) in totals.index))
    result = pd.DataFrame(records).join(summaries, on=PAIR)
    if result.measured.sum() != len(totals) or result.duplicated(PAIR).any():
        raise ValueError("missing or duplicated topology/process pairs")
    result[summaries.columns] = result[summaries.columns].astype("Int64")
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--jobs", type=int, default=4)
    args = parser.parse_args()
    args.out.mkdir(exist_ok=True, parents=True)
    datasets, graphs, _, _, _ = inventory(REPO / "data/releases", axis="technology")
    require_quality(study_counts(datasets)[0])
    supports = support_ids()
    frames, chosen = [], []
    with ProcessPoolExecutor(args.jobs) as workers:
        for ds in datasets:
            jobs = [(ds, kind, supports) for kind in ds.categories]
            info, counts = zip(*workers.map(audit_category, jobs))
            chosen.extend(info)
            frames.append(coverage(ds, graphs, pd.concat(counts)))
            print(ds.phase, len(frames[-1]), "pairs checked", flush=True)
    pairs = pd.concat(frames, ignore_index=True)
    base = pd.concat(chosen).sort_values(["category", *PAIR])
    expected = pairs[pairs.measured]
    if set(map(tuple, base[PAIR].values)) != set(map(tuple, expected[PAIR].values)):
        raise ValueError("incomplete target process coverage")
    pairs.to_csv(args.out / "coverage.csv.gz", index=False, compression=dict(method="gzip", mtime=0))
    base.to_csv(args.out / "choices.csv.gz", index=False, compression=dict(method="gzip", mtime=0))
    base[base.pdk.isin(TEST_PDKS)].to_csv(args.out / "baseline.csv", index=False)
    print(base.groupby("pdk")[["working", "original_working", "full_pass"]].sum())


if __name__ == "__main__":
    main()
