"""Summarize the appended HSPICE rows and verify the unchanged eight transfer tasks."""

import argparse
import os
from pathlib import Path
import sys
from types import SimpleNamespace

import pandas as pd

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.endpoints import COORDINATES, coordinates
from anakim.dataset.extension import appended_rows, campaign_tables
from anakim.dataset.files import read
from anakim.dataset.focus import AXES, inventory, split_roster
from anakim.dataset.joint import MANIFESTS, fingerprint
from anakim.dataset.operation import MINIMUM, PROBES, additions_needed, design_status, require_quality, study_counts
from anakim.dataset.performance import FINAL_TARGETS, ONCE
from anakim.dataset.specifications import LIMITS, check_metric, limits
from anakim.dataset.transfer import BUDGETS
from anakim.evaluation.support import select
from anakim.pdk.catalog import digest
from anakim.simulation import references
from anakim.simulation.icsprout55 import KIT
from anakim.simulation.qualification import write_json
from anakim.training.paired import FULL_LENGTH, episodes
from transfer_axes import INDEPENDENT, LONG, RUNS, SEED, study_job


def count_cells(ds, prior=None, until=None, *, include_checks=False):
    if prior is None:
        prior = ds.manifest["extension"]["prior_tables"]
    for kind in ds.categories:
        if ds.file(kind).name not in prior:
            continue
        table = appended_rows(ds.file(kind), prior, until=until, extra=ds.files(kind)[1:])
        fields = list(FINAL_TARGETS[kind])
        if include_checks:
            audit = appended_rows(ds.file(kind, audit=True), prior, until=until)
            keys = ["design_id", "condition_id"]
            if not table[keys].equals(audit[keys]):
                raise ValueError(f"misaligned campaign probes in {kind}")
            probes = ["status", *PROBES.get(kind, "").split()]
            table = table.join(audit[[p for p in probes if p not in table]])
        for (top, pdk, split), group in table.groupby(["topology", "pdk", "split"]):
            measured = group[fields].notna()
            eligible = measured.size - sum(f in ONCE for f in fields) * group.temperature_c.ne(25).sum()
            failed = group.functionality.eq("nonfunctional")
            counts = int(measured.sum().sum())
            extra = {}
            if include_checks:
                designs = design_status(kind, group)
                extra = dict(working=designs.working.sum(), original_working=designs.original_working.sum(),
                             complete=designs.complete.sum(), full_pass=designs.full_pass.sum())
            yield dict(phase=ds.phase, category=kind, topology=top, pdk=pdk, split=split,
                       designs=group.design_id.nunique(), observations=len(group),
                       nonfunctional=failed.sum(), measured=counts, missing=eligible-counts,
                       from_nonfunctional=measured.loc[failed].sum().sum(), **extra)


def check_balance(roster, changes, folder, growth):
    """Verify the earlier balancing draw on its original cells and report current process totals."""
    keys = ["category", "topology", "pdk"]
    parent = roster.merge(growth[[*keys, "designs"]].rename(columns={"designs": "new_designs"}),
                          on=keys, how="left", validate="one_to_one")
    parent["train"] -= parent.new_designs.fillna(0).astype(int)
    if parent.train.lt(0).any():
        raise ValueError("invalid parent train counts")
    parent = parent[parent.train.gt(0)]
    columns = ["train", "validation", "test"]
    by_kit = roster.groupby("pdk")[columns].sum()
    by_kit["designs"] = by_kit[columns].sum(axis=1)
    by_kit["observations"] = 3 * by_kit.designs
    by_kit["added"] = growth.groupby("pdk").designs.sum().reindex(by_kit.index, fill_value=0)
    by_kit["before"] = by_kit.designs - by_kit.added
    by_kit["before_train"] = by_kit.train - by_kit.added
    by_kit.to_csv(folder / "technologies.csv")
    if (not changes.pdk.eq(KIT).all() or changes.duplicated(keys).any() or not changes.split.eq("train").all()):
        raise ValueError("expected unique ICsprout55 training cells")
    totals = parent.groupby("pdk")[columns].sum().sum(axis=1)
    sizes = parent.groupby(["category", "pdk"])[columns].sum().sum(axis=1).unstack(fill_value=0)
    comparison = pd.DataFrame(dict(reference_median=sizes.drop(columns=["sky130", KIT]).median(axis=1).astype(int),
                                   designs=sizes[KIT]))
    comparison["added"] = changes.groupby("category").designs.sum().reindex(sizes.index, fill_value=0)
    comparison["before"] = comparison.designs - comparison.added
    if (not comparison.added.gt(0).equals(comparison.before.lt(comparison.reference_median))
            or (comparison.added.gt(0) & comparison.designs.gt(comparison.reference_median)).any()
            or totals[KIT] != totals.drop(index=["sky130", KIT]).median()):
        raise ValueError("technology balance does not match the planned gaps")
    comparison.to_csv(folder / "balance-categories.csv")


def full_comparison(categories, changes, roster, graphs, held):
    """Reconstruct the parent under the same gates, including kit-specific source exclusions."""
    fields = ["designs", *MINIMUM]
    keys = ["axis", "category"]
    growth = []
    for axis in ("release", "train", "technology", "topology"):
        eligible = changes
        if axis in INDEPENDENT:
            active, _ = split_roster(roster, graphs, held, axis=axis)
            eligible = changes.merge(active[["topology", "pdk"]], validate="one_to_one")
        growth.append(eligible.groupby("category", as_index=False)[fields].sum().assign(axis=axis))
    added = pd.concat(growth).set_index(keys).add_prefix("new_")
    report = categories.set_index(keys)[fields].join(added).fillna(0).astype(int)
    for field in fields:
        report["prior_" + field] = report[field] - report["new_" + field]
    for field, name in (("full_pass", "full_fraction"), ("original_working", "strict_fraction"),
                        ("working", "working_fraction")):
        report[name] = report[field] / report.designs
        report["prior_" + name] = report["prior_" + field] / report.prior_designs
        report["needed_" + field] = additions_needed(report.prior_designs, report["prior_" + field], MINIMUM[field])
    return report.reset_index()


def reference_limits(rows):
    """Count distinct designs missing or violating each limit in every new reference cell."""
    status = design_status("bandgap", rows)
    cells = ["topology", "pdk"]
    failures = []
    for rule in limits()["bandgap"]:
        part = rows[rows.temperature_c.eq(25)] if rule.pvt == "nominal" else rows
        values = part[rule.metric].to_numpy()
        missing = part[rule.metric].isna()
        valid = check_metric(rule, values, part.vdd_v.to_numpy())
        flags = pd.DataFrame(dict(missing=missing, outside=~missing & ~valid))
        by_design = flags.groupby(part.design_id).any()
        combined = status.join(by_design, on="design_id", validate="one_to_one")
        if combined[["missing", "outside"]].isna().any().any():
            raise ValueError("incomplete reference limit audit")
        failures.append(combined.groupby(cells, as_index=False).agg(
            designs=("design_id", "size"), functional=("original_working", "sum"),
            complete=("complete", "sum"), full_pass=("full_pass", "sum"),
            missing=("missing", "sum"), outside=("outside", "sum")).assign(metric=rule.metric))
    return pd.concat(failures, ignore_index=True)


def full_chart(categories, folder):
    """Print the unrounded gate's four rates side by side, lowest category first."""
    import matplotlib.pyplot as plt

    axes = ["release", "train", "technology", "topology"]
    rates = categories.pivot(index="category", columns="axis", values="full_fraction")[axes]
    rates = rates.loc[rates.min(axis=1).sort_values(kind="stable").index]
    half = (len(rates) + 1) // 2
    ink = "#142f45"
    with plt.rc_context({"svg.hashsalt": "full-performance", "svg.fonttype": "none", "font.size": 10}):
        fig, panels = plt.subplots(1, 2, figsize=(13, 8))
        fig.subplots_adjust(left=.025, right=.985, bottom=.04, top=.83, wspace=.08)
        fig.text(.025, .94, "Designs meeting every performance limit", fontsize=18, color=ink, weight="bold")
        fig.text(.025, .899, f"All three operating points   /   {MINIMUM['full_pass']}% minimum in each column   /   "
                 "Darker shading marks higher pass rates", fontsize=11, color="#476071")
        for ax, part in zip(panels, (rates.iloc[:half], rates.iloc[half:])):
            ax.set(xlim=(-1.55, 4), ylim=(half, -1))
            ax.axis("off")
            for j, label in enumerate(["Category", "Release", "Train", "Technology", "Topology"]):
                ax.text(-1.55 if not j else j - .5, -.55, label, ha="left" if not j else "center",
                        va="center", color=ink, weight="bold")
            for i, (category, row) in enumerate(part.iterrows()):
                ax.text(-1.55, i + .5, category, va="center", color=ink)
                for j, rate in enumerate(row):
                    ax.add_patch(plt.Rectangle((j, i), 1, 1, facecolor=plt.cm.GnBu(.08 + .84 * rate), ec="white"))
                    ax.text(j + .5, i + .5, f"{rate:.2%}", ha="center", va="center",
                            color="white" if rate > .79 else "#041925")
        path = folder / "full-performance.svg"
        fig.savefig(path, metadata={"Date": None})
        plt.close(fig)
        path.write_text("".join(line.rstrip() + "\n" for line in path.read_text().splitlines()))


def operating_ranges(ds, folder):
    """Show the measured ranges of the new training rows on each process."""
    import matplotlib.pyplot as plt

    parent, stop = campaign_tables(ds.manifest, "functional_parent")
    regulators = appended_rows(ds.file("ldo"), parent, until=stop)
    raw = appended_rows(ds.file("ldo", audit=True), parent, until=stop)
    regulators = regulators.merge(raw, on=["design_id", "condition_id"], validate="one_to_one")
    regulators = regulators[regulators.topology.isin(["ag_direct", "git_lead_direct"])]
    references = appended_rows(ds.file("bandgap"), parent, until=stop)
    kits = {"sky130": "SKY130", "gf180mcu": "GF180MCU", "ihp_sg13g2": "IHP SG13G2",
            "freepdk45": "FreePDK45", "asap7": "ASAP7", "freepdk3": "FreePDK3", KIT: "ICsprout55"}
    with plt.rc_context({"svg.hashsalt": "functional", "svg.fonttype": "none", "font.size": 11,
                         "text.color": "#162942", "xtick.color": "#334963", "ytick.color": "#162942"}):
        fig, (load, drift) = plt.subplots(1, 2, figsize=(12, 4.8), sharey=True)
        fig.subplots_adjust(left=.15, right=.965, bottom=.14, top=.79, wspace=.16)
        load.set_yticks(range(len(kits)), kits.values())
        load.set_ylim(len(kits) - .5, -.5)
        load.set_xlim(64.5, 75.5)
        load.set_xticks([65, 67.5, 70, 72.5, 75], ["65%", "67.5%", "70%", "72.5%", "75%"])
        load.axvspan(65, 75, color="#eef6f4")
        load.axvline(70, linestyle="--", color="#547982", lw=1)
        drift.set_xlim(0, 6000)
        drift.set_xticks(range(0, 6001, 1500), ["0", "1,500", "3,000", "4,500", "6,000"])
        for ax, title in [(load, "LDO output as a share of supply"), (drift, "Bandgap drift in ppm/°C")]:
            ax.set_title(title, loc="left", weight="bold", fontsize=14, pad=35)
            ax.spines[:].set_visible(False)
            ax.tick_params(length=0, pad=8)
            ax.grid(axis="y", color="#dae3ec", linewidth=.8)
            ax.set_axisbelow(True)
        for i, kit in enumerate(kits):
            cell = regulators[regulators.pdk.eq(kit)]
            tc = references.loc[references.pdk.eq(kit), "tempco_ppm_c"].dropna()
            for ax, y, x, color, label in (
                (load, i-.12, 100*cell.before_v/cell.vdd_v, "#096c81", "Before load step"),
                (load, i+.12, 100*cell.after_v/cell.vdd_v, "#c14f18", "After load step"),
                (drift, i, tc, "#5746aa", "Temperature coefficient"),
            ):
                ax.plot([x.min(), x.max()], [y, y], color=color, lw=3, solid_capstyle="round",
                        label=label if i == 0 else None)
                ax.plot(x.median(), y, "o", color=color, mec="white", mew=1, ms=8)
        load.legend(loc="lower left", bbox_to_anchor=(0, 1), ncol=2, frameon=False, borderaxespad=0, fontsize=10)
        drift.text(0, 1.036, "Lines show the full range. Dots show medians.", transform=drift.transAxes, fontsize=10)
        chart = folder / "operating-ranges.svg"
        fig.savefig(chart, metadata={"Date": None})
        chart.write_text("".join(line.rstrip() + "\n" for line in chart.read_text().splitlines()))
        plt.close(fig)


def verify_targets(ds, targets):
    """Rebuild kernel-herding prefixes from sizing alone and hash all split IDs."""
    pins = read(REPO / "docs/performance/challenge/queries.json")
    models = ds.load("models")
    panel = []
    for kind, group in targets.groupby("category"):
        fields = ["design_id", "split", "topology", "pdk", "temperature_c", "vdd_v", "corner", *ds.variables(kind)]
        rows = ds.table(kind, fields)
        nominal = rows[rows.temperature_c.eq(25)].sort_values("design_id")
        for row in group.itertuples():
            data = nominal[nominal.topology.eq(row.topology) & nominal.pdk.eq(row.pdk)]
            parts = {s: fingerprint(frame.design_id) for s, frame in data.groupby("split")}
            train = data[data.split.eq("train")]
            x = coordinates(train, models[row.pdk], train.iloc[0], kind, multi=True)
            order = select(x[:, :COORDINATES], max(BUDGETS), "herding")
            ids = train.design_id.to_numpy()[order]
            actual = dict(partitions=parts, support={str(k): fingerprint(ids[:k]) for k in BUDGETS})
            if pins.pop(f"{row.topology}/{row.pdk}") != actual:
                raise ValueError(f"changed {kind} transfer panel on {row.pdk}")
            ranks = {did: rank for rank, did in enumerate(ids, 1)}
            panel.append(data[["topology", "pdk", "split", "design_id"]].assign(
                category=kind, support_rank=data.design_id.map(ranks).astype("Int64")))
    if pins:
        raise ValueError("missing original transfer tasks")
    result = pd.concat(panel, ignore_index=True)
    if not result.design_id.is_unique:
        raise ValueError("reused design in the evaluation panel")
    return result


def operating_chart(comparison, folder):
    """Compare the same category denominators before and after the training additions."""
    import matplotlib.pyplot as plt

    rows = comparison.query("axis == 'release' and new_designs > 0").sort_values("prior_full_fraction")
    ink, gray, green = "#142f45", "#65798a", "#007f76"
    with plt.rc_context({"svg.hashsalt": "operating", "svg.fonttype": "none", "font.size": 10}):
        fig, panels = plt.subplots(1, 3, figsize=(13, 9), sharey=True)
        fig.subplots_adjust(left=.13, right=.98, bottom=.06, top=.84, wspace=.12)
        fig.text(.03, .94, "Designs passing at all three operating points", color=ink, fontsize=18, weight="bold")
        fig.text(.03, .898, "Categories with new designs   /   Gray shows the previous release and teal shows the expanded release",
                 color=gray, fontsize=11)
        for ax, field, title, gate in zip(panels, ("full_fraction", "strict_fraction", "working_fraction"),
                                          ("Full performance", "Original function", "Basic operation"),
                                          ("full_pass", "original_working", "working")):
            ax.set(xlim=(0, 114), ylim=(len(rows) - .5, -.5))
            ax.set_title(f"{title}  ·  {MINIMUM[gate]}% minimum", color=ink, fontsize=11, weight="bold")
            ax.set_yticks(range(len(rows)), rows.category)
            ax.set_xticks(range(0, 101, 25), [f"{x}%" for x in range(0, 101, 25)])
            ax.tick_params(length=0, pad=8, colors=ink)
            ax.spines[:].set_visible(False)
            for i in range(0, len(rows), 2):
                ax.axhspan(i-.5, i+.5, color="#f2f6f8")
            ax.axvline(MINIMUM[gate], color=ink, lw=1, ls="--")
            for i, row in enumerate(rows.to_dict("records")):
                before, after = 100 * row["prior_" + field], 100 * row[field]
                ax.plot([before, after], [i, i], lw=1.5, color=gray)
                ax.plot(before, i, "o", color=gray, markersize=4)
                ax.plot(after, i, "o", color=green, markersize=6)
                ax.text(114, i, f"{after:.1f}%", ha="right", va="center", color=ink)
        path = folder / "operation.svg"
        fig.savefig(path, metadata={"Date": None})
        path.write_text("".join(line.rstrip() + "\n" for line in path.read_text().splitlines()))
        plt.close(fig)


def check_schedule(axis, active, datasets):
    """Replay task indices from the actual cell order and train counts, without fitting a model."""
    recipe = {"joint": "uniform", "deployment": "focused"}.get(axis, "matched_both")
    _, weights = RUNS[recipe]
    budgets = (*BUDGETS, 100, 100) if recipe in LONG else BUDGETS
    groups = {k: frame.sort_values(["topology", "pdk"]) for k, frame in active.groupby("category")}
    cells = [SimpleNamespace(kind=k, topology=c.topology, pdk=c.pdk, ids=range(c.train))
             for ds in datasets for k in ds.categories for c in groups[k].itertuples()]
    cells.sort(key=lambda c: len(c.ids) < FULL_LENGTH)
    for seed in ([SEED] if axis in INDEPENDENT else [SEED, SEED + 1]):
        job = study_job(axis, recipe, seed)
        plan, counts = episodes(cells, job, cover_short=True,
                                category_weight=weights, budgets=budgets)
        if (counts["sampled_designs"] != active.train.sum() or counts["sampled_pvts"] != 3 * active.train.sum()
                or plan.size(0) != job.steps):
            raise ValueError(f"incomplete training coverage for {axis}/{seed}")
        yield dict(axis=axis, seed=seed, recipe=recipe, steps=job.steps,
                   initialization="scratch" if axis in INDEPENDENT else "joint", **counts)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=Path, required=True)
    args = parser.parse_args()
    root = Path(os.getenv("ANAKIM_WORKDIR") or REPO) / "data/releases"
    datasets, graphs, held, sources, targets = inventory(root, axis="deployment")
    panel = verify_targets(datasets[0], targets)
    roster = pd.concat([sources, targets], ignore_index=True)
    args.out.mkdir(exist_ok=True, parents=True)
    compression = {"method": "gzip", "mtime": 0}
    panel.to_csv(args.out / "holdouts.csv.gz", index=False, compression=compression)
    added = pd.DataFrame(r for ds in datasets for r in count_cells(ds))
    if "design_checks" in datasets[0].manifest:
        categories, processes = study_counts(datasets)
        require_quality(categories)
        growth = pd.DataFrame(r for ds in datasets for r in count_cells(
            ds, *campaign_tables(ds.manifest, "quality_parent"), include_checks=True))
        if not growth.split.eq("train").all() or not growth.observations.eq(3 * growth.designs).all():
            raise ValueError("invalid quality additions")
        growth.to_csv(args.out / "quality.csv", index=False)
        reference_names = read(REPO / references.SPACE)["circuits"]
        ds = datasets[0]
        parent, stop = campaign_tables(ds.manifest, "quality_parent")
        refs = appended_rows(ds.file("bandgap"), parent, until=stop)
        audit = appended_rows(ds.file("bandgap", audit=True), parent, until=stop)
        refs = refs.join(audit.status)
        reference_limits(refs[refs.topology.isin(reference_names)]).to_csv(args.out / "references.csv", index=False)
        comparison = full_comparison(categories, growth, roster, graphs, held)
        comparison.to_csv(args.out / "full-performance.csv", index=False)
        operating_chart(comparison, args.out)
        full_chart(categories, args.out)
        categories.to_csv(args.out / "categories.csv", index=False)
        processes.to_csv(args.out / "processes.csv", index=False)
        for label, report in (("reliability_parent", "reliability"), ("switch_parent", "switches"),
                              ("balance_parent", "balance55")):
            if label not in datasets[0].manifest["extension"]:
                continue
            changes = pd.DataFrame(r for ds in datasets for r in count_cells(
                ds, *campaign_tables(ds.manifest, label), include_checks=report != "reliability"))
            if (changes.empty or not changes.split.eq("train").all()
                    or not changes.observations.eq(3 * changes.designs).all()):
                raise ValueError(f"incomplete three-point audit for {report}")
            changes.to_csv(args.out / f"{report}.csv", index=False)
            if label == "balance_parent":
                check_balance(roster, changes, args.out, growth)
    if "functional_parent" in datasets[0].manifest["extension"]:
        changes = pd.DataFrame(r for ds in datasets for r in count_cells(
            ds, *campaign_tables(ds.manifest, "functional_parent")))
        if not changes.split.eq("train").all() or not changes.observations.eq(3 * changes.designs).all():
            raise ValueError("unexpected training additions")
        changes.to_csv(args.out / "functional.csv", index=False)
        operating_ranges(datasets[0], args.out)
    if set(added[added.pdk.eq(KIT)].category) != FINAL_TARGETS.keys():
        raise ValueError("new process is missing a category")
    records, operating, schedules = [], [], []
    for ds in datasets:
        runs = {r for c in ds.manifest["extension"]["campaigns"].values() for r in (c["run"], *c["reuse"])}
        points = ds.load("conditions")
        for step, filename in (("pilot", "extension_pilot.csv"), ("grid", "attempts.csv")):
            attempts = pd.read_csv(ds.folder / filename, low_memory=False)
            if step == "grid":
                attempts = attempts[attempts.run_id.isin(runs)]
            attempts["pdk"] = attempts.condition_id.map(lambda cid: points[cid]["pdk"])
            for (pdk, status), rows in attempts.groupby(["pdk", "status"]):
                records.append(dict(phase=ds.phase, stage=step, pdk=pdk, status=status, attempts=len(rows),
                                    seconds=round(rows.elapsed_s.sum(), 3), warnings=rows.warnings.sum()))
    for axis in AXES:
        active, query = split_roster(roster, graphs, held, axis=axis)
        if axis == "joint":
            fields = ["phase", "category", "topology", "pdk", "train"]
            active[fields].assign(cluster=active.topology.map(lambda t: graphs[t]["cluster"])).to_csv(
                args.out / "sources.csv.gz", index=False, compression={"method": "gzip", "mtime": 0})
        if axis in INDEPENDENT:
            active[["phase", "category", "topology", "pdk", "train"]].to_csv(
                args.out / f"{axis}.csv.gz", index=False, compression=compression)
        if set(zip(query.topology, query.pdk)) != set(zip(targets.topology, targets.pdk)):
            raise ValueError("target roster changed")
        train = added[added.split.eq("train")].merge(active[["topology", "pdk"]], validate="many_to_one")
        schedules.extend(check_schedule(axis, active, datasets))
        operating.append(dict(axis=axis, categories=active.category.nunique(), topologies=active.topology.nunique(),
                              cells=len(active), train=int(active.train.sum()), observations=int(3*active.train.sum()),
                              added_train=int(train.designs.sum()), added_values=int(train.measured.sum())))
    added.to_csv(args.out / "additions.csv", index=False)
    pd.DataFrame(records).to_csv(args.out / "cost.csv", index=False)
    pd.DataFrame(schedules).to_csv(args.out / "sampling.csv", index=False)
    write_json(args.out / "audit.json", dict(manifests=MANIFESTS, studies=operating,
               limits=digest(REPO / LIMITS),
               design_audits={name: digest(args.out / name) for name in
                              ("categories.csv", "processes.csv", "full-performance.csv", "balance55.csv", "quality.csv",
                               "technologies.csv", "balance-categories.csv", "references.csv")},
               queries=digest(REPO / "docs/performance/challenge/queries.json"),
               holdouts=digest(args.out / "holdouts.csv.gz"),
               rosters={axis: digest(args.out / f"{axis}.csv.gz") for axis in INDEPENDENT},
               cells=digest(args.out / "additions.csv"), cost=digest(args.out / "cost.csv"),
               sampling=digest(args.out / "sampling.csv"), sources=digest(args.out / "sources.csv.gz")))
    print(added.groupby("pdk").sum(numeric_only=True).to_string())
    print(pd.DataFrame(operating).to_string(index=False))


if __name__ == "__main__":
    main()
