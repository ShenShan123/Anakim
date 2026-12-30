"""Check feature construction and measured labels on the full grid, before applying joint holdouts."""

from concurrent.futures import ProcessPoolExecutor
import math

import numpy as np
import pandas as pd

from anakim.dataset.candidate_balance import held_clusters
from anakim.dataset.endpoints import ALL_PORTS, ENDPOINTS, TEST_PDKS, coordinates
from anakim.dataset.joint import unit
from anakim.dataset.performance import ONCE, TARGETS, schema_targets
from anakim.dataset.phases import Dataset, PHASES
from anakim.dataset.transfer import connectivity, device_inputs, device_table
from anakim.performance.benchmarks import PROBES as IMPORTED_PROBES, check_response
from anakim.performance.interfaces import metrics
from anakim.performance.arrays import SPAN, check_transfer, probe_names

PROBES = {
    "opamp": "before_v after_v low_v high_v",
    "ldo": "before_v after_v low_v high_v dip_v",
    "bandgap": "ref_v vbe1_v vbe8_v low_v high_v",
    "buck": "avg_v low_v high_v rms_v sw_lo sw_hi cy1_v cy2_v cy3_v cy4_v cy5_v",
    "sensor": "bridge_v preamp_v before_v after_v",
    "differential": "stage_v before_v after_v pos_v neg_v",
    "filter": "pass_v stop_v band_v",
    "adc": "d0_v d1_v d2_v d3_v d4_v d5_v d6_v d7_v mid_v",
    "converter": "early_v avg_v high_v low_v fly_v",
    "sampler": "low_v track_v initial_v high_v",
    "mux": "before_v branch_v high_v low_v",
    "comparator": "negative_v reset_v positive_v tail_v",
    "delay": "rise_mean_v fall_mean_v internal_v high_v low_v",
}
PROBES.update(IMPORTED_PROBES)
PROBES["dac"] = PROBES["adc"]
PROBES.update({kind: " ".join(probe_names(kind)) for kind in SPAN})


def check_curves(curves, models, conditions):
    """Reject mismatched PVT joins or incomplete gate sweeps before sorting samples by voltage."""
    from anakim.simulation.quality import COARSE, WIDTHS

    points = {}
    for p in conditions.values():
        cid = p["device_condition_id"]
        signature = tuple(p[k] for k in ("pdk", "revision", "corner", "temperature_c", "vdd_v"))
        if points.setdefault(cid, signature) != signature:
            raise ValueError("multiple circuit PVTs bound to one device sweep")
    if set(curves.condition_id) != set(points) or curves.isna().any().any():
        raise ValueError("missing or unreferenced device conditions")
    sizes = {}
    for cid, group in curves.groupby("condition_id"):
        kit, revision, corner, temp, vd = points[cid]
        model = models[kit]
        widths = tuple(sorted(group["size"].unique()))
        expected_corner = "TT" if kit == "freepdk3" else {-40: "FF", 25: "TT", 125: "SS"}.get(temp)
        if (revision != model["revision"] or corner != expected_corner or vd != model["nominal_vdd_v"]
                or not group.pdk.eq(kit).all() or not group.size_unit.eq(model["size_unit"]).all()
                or not group.length_nm.eq(model["length_nm"]).all() or not group.vbs_v.eq(0).all()
                or not group.abs_vds_v.eq(vd / 2).all() or not np.isfinite(group.id_a).all()
                or not (len(widths) == 8 or kit == "icsprout55" and widths in (COARSE, WIDTHS))
                or min(widths) <= 0 or sizes.setdefault(kit, widths) != widths
                or set(group.model) != set(model["models"].values())):
            raise ValueError(f"invalid device grid for {kit} at {temp} C")
        gates = group.sort_values(["model", "size", "abs_vgs_v"])
        if (not gates.groupby(["model", "size"]).size().eq(5).all() or len(gates) != 10 * len(widths)
                or not np.allclose(gates.abs_vgs_v.to_numpy().reshape(-1, 5),
                                   np.linspace(0, vd, 5), rtol=0, atol=1e-12)):
            raise ValueError(f"invalid gate sweep for {kit} at {temp} C")


def check_domains(kind, rows):
    """Enforce bench limits without censoring outliers or signed responses."""
    windows = {
        "opamp": {"settling_time_s": .95 * (10e-6 - 100.5e-9)},
        "bandgap": {"startup_time_s": .95 * (10e-6 - 25e-9)},
        "ldo": {"startup_time_s": .95 * (10e-6 - 25e-9), "recovery_time_s": .95 * (20e-6 - 10.005e-6)},
        "buck": {"startup_time_s": 7e-6 - 50e-9},
        "converter": {"startup_time_s": 2e-6 - 10e-9},
        "sensor": {"settling_time_s": .95 * (210e-9 - 10.05e-9)},
        "differential": {"settling_time_s": .95 * (500e-9 - 10.05e-9)},
        "filter": {"settling_time_s": .95 * (10e-6 - 100.5e-9)},
        "dac": {"settling_time_s": .95 * (3.8e-6 - 3.401e-6)},
        "sampler": {"acquisition_time_s": .95 * (600e-9 - 30.1e-9)},
        "mux": {"switch_time_s": .95 * (500e-9 - 10.1e-9)},
        "comparator": {"delay_s": 39.9e-9, "delay_small_s": 49.9e-9, "reset_time_s": 29.9e-9},
        "delay": {"tplh_s": 9.9e-9, "tphl_s": 9.9e-9, "rise_time_s": 390e-9, "fall_time_s": 400e-9},
    }
    for name, limit in windows.get(kind, {}).items():
        lower = -1e-10 if name in ("delay_s", "delay_small_s", "reset_time_s", "tplh_s", "tphl_s") else 0
        if not rows[name].dropna().between(lower, limit * (1 + 1e-7)).all():
            raise ValueError(f"{kind} {name} outside stimulus window")
    for name in schema_targets(kind, array_ports="power_low_input_w" in rows):
        if name.endswith(("_hz", "_vps", "_vrthz", "_vrms")) or name.startswith("strain_noise"):
            if rows[name].le(0).any():
                raise ValueError(f"nonpositive {kind} {name}")
    if "sfdr_db" in rows and ((rows.sfdr_db < rows.sndr_db).any()
                              or not rows.sfdr_db.isna().equals(rows.sndr_db.isna())):
        raise ValueError(f"inconsistent {kind} spectral ratios")
    if kind == "adc" and rows.max_rate_hz.lt((1 - 1e-7) / 199.5e-9).any():
        raise ValueError("ADC conversion exceeds stimulus window")


def check_probes(kind, rows):
    """Replay base functionality and regression arithmetic, including on nonfunctional circuits."""
    if kind in IMPORTED_PROBES:
        return check_response(kind, rows)
    if kind in SPAN:
        return check_transfer(kind, rows)
    if kind == "ota":
        # These two columns were independently rounded to eight significant digits.
        ok = np.isclose(rows.idd_a * rows.vdd_v, rows.supply_power_w, rtol=1e-7, atol=0)
        ok &= rows.functionality.eq(np.where(rows.gm_s >= 1e-6, "functional", "nonfunctional"))
        if not ok.all():
            raise ValueError("inconsistent OTA power or functionality")
        return
    fields = PROBES[kind].split()
    probes = rows[fields].copy()
    if kind != "filter":
        probes["i_vdd"] = -rows.idd_a if "idd_a" in rows else rows.i_vdd
    if not np.isfinite(probes.to_numpy()).all():
        raise ValueError(f"invalid {kind} probes")
    for values, vd, measured, did in zip(probes.itertuples(index=False, name=None), rows.vdd_v,
                                          rows[[*TARGETS[kind], "functionality"]].itertuples(index=False, name=None),
                                          rows.design_id, strict=True):
        derived = metrics(kind, dict(zip(probes.columns, values)), vd)
        if measured[-1] != derived["functionality"]:
            raise ValueError(f"incorrect {kind} functionality for {did}")
        for name, actual in zip(TARGETS[kind], measured):
            if name in derived and not math.isclose(actual, derived[name], rel_tol=1e-12, abs_tol=1e-18):
                raise ValueError(f"incorrect {kind} {name} for {did}")


def check_designs(rows, variables, targets):
    """Require one sizing and partition at all three PVTs and a usable regression mask at each."""
    keys = ["design_id", "topology", "pdk", "split", "group_id", *variables]
    designs = rows[keys].drop_duplicates()
    if (not designs.design_id.is_unique or not designs.group_id.is_unique or designs.isna().any().any()
            or not designs.split.isin(["train", "validation", "test"]).all()
            or not np.isfinite(designs[list(variables)]).all().all()
            or not designs[[v for v in variables if v != "vb"]].gt(0).all().all()
            or ("vb" in variables and not designs.vb.between(0, 1).all())
            or not rows.temperature_c.isin([-40, 25, 125]).all() or len(rows) != 3 * len(designs)
            or rows.duplicated(["design_id", "temperature_c"]).any()):
        raise ValueError("invalid sizing, geometry group, split or PVT")
    labels = rows[list(targets)].to_numpy()
    if np.isinf(labels).any() or not np.isfinite(labels).any(axis=1).all():
        raise ValueError("unusable regression row")
    if not rows.status.eq("completed").all() or not rows.specification.eq("not_run").all():
        raise ValueError("unexpected attempt or specification status")
    return designs


def partition_index(rows, designs, variables, graphs):
    """Compare physical sizing independently of stored group IDs and PVT row order."""
    families = rows.get("family_group_id", rows.group_id).fillna(rows.group_id)
    assignments = rows[["design_id"]].assign(family=families).drop_duplicates()
    if not assignments.design_id.is_unique:
        raise ValueError("family assignment changes between operating conditions")
    index = designs.join(assignments.set_index("design_id"), on="design_id")
    index["cluster"] = index.topology.map({t: g["cluster"] for t, g in graphs.items()})
    if index.cluster.isna().any():
        raise ValueError("missing topology cluster")
    # Bias-only changes are near duplicates. Compare effective OTA widths, including multiplicity.
    geometry = [v for v in variables if v != "vb"]
    for name in ("inp", "mir", "tail"):
        if "m" + name in variables:
            index[name] *= index["m" + name]
            geometry.remove("m" + name)
    if index.duplicated(["topology", "pdk", *geometry]).any():
        raise ValueError("duplicate geometry within a topology")
    if index.groupby(["cluster", "pdk", *geometry], sort=False).split.nunique().gt(1).any():
        raise ValueError("related geometries cross design splits")
    return index[["design_id", "group_id", "family", "cluster", "split"]]


def check_partitions(indices):
    """Check the union, so two individually valid category tables cannot reuse a design."""
    designs = pd.concat(indices, ignore_index=True)
    if not designs.design_id.is_unique or not designs.group_id.is_unique:
        raise ValueError("design or geometry ID reused across categories")
    families = designs[["family", "cluster", "split"]].drop_duplicates()
    if not families.family.is_unique:
        raise ValueError("family crosses clusters or partitions")
    return len(designs), len(families)


def correction_counts(rows, targets, points):
    """Separate changed targets from repeated readings, auxiliary labels and raw probes."""
    counts = pd.Series(0, index=rows.index)
    flips = pd.Series(False, index=rows.index)
    for name in targets:
        original = "original_" + name
        if original in rows:
            counts += rows[original].notna()
    if not points.empty:
        index = pd.MultiIndex.from_frame(rows[["design_id", "condition_id"]])
        for point in points.itertuples():
            i = index.get_loc((point.design_id, point.condition_id))
            if point.field == "functionality":
                flips.iat[i] = point.original != point.confirmed
            elif point.field in targets and float(point.original) != float(point.confirmed):
                counts.iat[i] += 1
    return counts, flips


def audit_category(ds, kind):
    variables, targets = ds.variables(kind), ds.targets(kind)
    rows = ds.table(kind)
    originals = {"original_" + m for m in ds.manifest.get("supply_corrections", {}) if m in targets}
    audit = pd.read_csv(ds.file(kind, audit=True), float_precision="round_trip", low_memory=False,
                        usecols=lambda c: c in {"design_id", "condition_id", "status", "specification", "group_id",
                                                 "family_group_id", "idd_a", "i_vdd", *PROBES.get(kind, "").split(),
                                                 *originals})
    keys = ["design_id", "condition_id"]
    if not rows[keys].equals(audit[keys]):
        raise ValueError(f"misaligned {kind} probes")
    rows = rows.join(audit.drop(columns=keys))
    designs = check_designs(rows, variables, targets)
    check_domains(kind, rows)
    check_probes(kind, rows)
    points = pd.DataFrame()
    if ds.manifest.get("point_run"):
        points = pd.read_csv(ds.folder / "point_results.csv", dtype=str)
        points = points[points.category.eq(kind)]
    rows["corrected"], rows["flipped"] = correction_counts(rows, targets, points)
    graphs, models, points = (ds.load(k) for k in ("graphs", "models", "conditions"))
    partitions = partition_index(rows, designs, variables, graphs)
    curves = device_table(ds)
    for (top, pdk), cell in rows.groupby(["topology", "pdk"]):
        graph, model = graphs[top], models[pdk]
        if graph["class"] != kind:
            raise ValueError(f"wrong category for {top}")
        connectivity(graph, ALL_PORTS)
        for cid, part in cell.groupby("condition_id"):
            pt = points[cid]
            if (pt["condition_id"] != cid or pt.get("circuit_class", kind) != kind
                    or pt.get("topology", top) != top or pt["pdk"] != pdk or pt["revision"] != model["revision"]
                    or any(not part[c].eq(pt[c]).all() for c in ("corner", "temperature_c", "vdd_v"))):
                raise ValueError(f"mismatched PVT or model for {cid}")
            coordinates(part, model, pt, kind, multi=True)
            devices = device_inputs(part, graph, model, curves.loc[pt["device_condition_id"]])
            if not np.isfinite(devices).all():
                raise ValueError(f"invalid device inputs in {top} {pdk}")
    cells = pd.read_csv(ds.folder / "cells.csv")
    failed = cells[cells.category.eq(kind)].groupby("pdk").failed_attempts.sum()
    port_failures = pd.Series(dtype=int)
    unrecorded = pd.Series(dtype=int)
    if kind in SPAN and "array_ports" in ds.manifest:
        checks = pd.read_csv(ds.folder / "array_port_checks.csv", usecols=["kind", "condition_id", "status"])
        other = checks[checks.kind.eq(kind + "_port") & checks.status.ne("completed")]
        processes = other.condition_id.map(lambda cid: points[cid]["pdk"])
        port_failures = processes[other.status.eq("rejected")].value_counts()
        unrecorded = processes[other.status.eq("unrecorded")].value_counts()
    disputed = pd.Series(dtype=int)
    if ds.manifest.get("confirmation_run"):
        reasons = pd.read_csv(ds.folder / "outcomes.csv")
        disputed = reasons[reasons.category.eq(kind) & reasons.reason.eq("solver_disagreement")].groupby("pdk").missing.sum()
    reviewed = pd.DataFrame(columns=["pdk", "measured"])
    timing_interruptions = pd.Series(dtype=int)
    if "timing_review" in ds.manifest and kind in ds.manifest["timing_review"]["population"]:
        history = pd.read_csv(ds.folder / "timing_review_samples.csv.gz", usecols=["category", *keys, "metric", "batch_id"])
        history = history[history.category.eq(kind)]
        conditions = history[["batch_id", "condition_id"]].drop_duplicates().set_index("batch_id", verify_integrity=True)
        retries = [entry["batch_id"] for entry in ds.manifest["timing_review"].get("interrupted", [])
                   if entry["batch_id"] in conditions.index]
        timing_interruptions = conditions.loc[retries, "condition_id"].map(lambda cid: points[cid]["pdk"]).value_counts()
        by_design = rows.set_index(keys)
        pieces = []
        for metric, group in history[[*keys, "metric"]].drop_duplicates().groupby("metric"):
            outcome = by_design.loc[pd.MultiIndex.from_frame(group[keys]), ["pdk", metric]]
            pieces.append(outcome.assign(measured=outcome[metric].notna())[["pdk", "measured"]])
        reviewed = pd.concat(pieces)
    report = []
    for pdk, part in rows.groupby("pdk"):
        labels = part[list(targets)]
        eligible = labels.size - sum(t in ONCE for t in targets) * part.temperature_c.ne(25).sum()
        measured = labels.count().sum()
        changed = part.corrected.gt(0)
        train = part.split.eq("train")
        report.append(dict(phase=ds.phase, category=kind, pdk=pdk, pool=models[pdk]["pool"],
                           designs=part.design_id.nunique(), observations=len(part), eligible=eligible,
                           measured=measured, missing=eligible - measured, zeros=labels.eq(0).sum().sum(),
                           nonfunctional=part.functionality.eq("nonfunctional").sum(),
                           failed_simulations=part.status.ne("completed").sum(),
                           failed_cell_attempts=int(failed.get(pdk, 0)),
                           rejected_port_attempts=int(port_failures.get(pdk, 0)),
                           interrupted_port_attempts=int(unrecorded.get(pdk, 0)),
                           interrupted_timing_attempts=int(timing_interruptions.get(pdk, 0)),
                           disputed_values=int(disputed.get(pdk, 0)),
                           reviewed_timing_values=reviewed.pdk.eq(pdk).sum(),
                           recovered_timing_values=reviewed.loc[reviewed.pdk.eq(pdk), "measured"].sum(),
                           train_rows=train.sum(), train_values=labels[train].count().sum(),
                           corrected_designs=part.loc[changed, "design_id"].nunique(), corrected_rows=changed.sum(),
                           corrected_targets=part.corrected.sum(), corrected_train_rows=(changed & train).sum(),
                           functionality_changes=part.flipped.sum()))
    return report, partitions


def audit_training(root, jobs):
    datasets = [Dataset(phase, root) for phase in PHASES]
    cases = [(ds, k) for ds in datasets for k in ds.categories]
    clusters = {}
    for ds in datasets:
        for kind in ds.categories:
            for metric in ds.targets(kind):
                unit(metric)
        check_curves(pd.read_csv(ds.folder / "device_curves.csv", float_precision="round_trip"),
                     ds.load("models"), ds.load("conditions"))
        expected = {k: ENDPOINTS[k][0] for k in ds.categories if k in ENDPOINTS}
        if ds.manifest["holdouts"] != expected or ds.manifest["test_pdks"] != list(TEST_PDKS):
            raise ValueError("historical joint holdout changed")
        graphs = ds.load("graphs")
        held = held_clusters(graphs, expected | ds.manifest.get("paired_holdouts", {}), ds.roster)
        if "paired_holdouts" in ds.manifest:
            cells = pd.read_csv(ds.folder / "cells.csv")
            for kit in TEST_PDKS:
                test = cells[cells.pdk.eq(kit) & cells.test.gt(0) & cells.train.ge(5)]
                if set(test.category) != set(ds.categories):
                    raise ValueError(f"incomplete target category coverage on {kit}")
        if held.intersection(s["cluster"] for s in ds.candidate_roster.values()):
            raise ValueError("candidate population overlaps a held-out family")
        for graph in graphs.values():
            if clusters.setdefault(graph["cluster"], graph["class"]) != graph["class"]:
                raise ValueError("ambiguous cluster across categories")
    with ProcessPoolExecutor(jobs) as pool:
        reports, indices = zip(*pool.map(audit_category, *zip(*cases)))
    designs, families = check_partitions(indices)
    print(f"Verified {designs:,} designs in {families:,} geometry groups across both releases")
    return pd.DataFrame([r for report in reports for r in report])
