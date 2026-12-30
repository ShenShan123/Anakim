"""Add measured metrics to the Phase 1 and Phase 5 datasets from successful paired HSPICE sweeps."""

from concurrent.futures import ProcessPoolExecutor
import hashlib
from pathlib import Path
import shutil
from tempfile import TemporaryDirectory

import numpy as np
import pandas as pd

from anakim.dataset.endpoints import ENDPOINTS, TEST_PDKS
from anakim.dataset.files import original_attempts
from anakim.dataset.operation import design_counts
from anakim.dataset.outcomes import annotate, check_confirmations, check_dc_range, diagnostics, validate_reasons
from anakim.dataset.performance import ONCE, TARGETS
from anakim.dataset.phases import IDENTITY, PHASES, Dataset, read_targets
from anakim.dataset.release import read
from anakim.design.retune import retune
from anakim.pdk.catalog import digest, inventory, model_lines
from anakim.performance.metrics import convert
from anakim.performance.benchmarks import METRICS as BENCHMARKS, check_response
from anakim.performance.arrays import SPAN, check_transfer
from anakim.simulation.performance import (FULL_TESTS, NOMINAL, SOURCED, TESTS, analysis_for, bench, category, collect,
                                           groups, header, template)
from anakim.simulation.qualification import write_json

# Computed by derive() from stored measurements.
DERIVED = {"gm_span_s", "ref_span_v", "late_span_v", "cycle_span_v", "settling_shift_v", "reset_error_v",
           "pedestal_v", "gbw_hz", "transient_error_v", "rms_error_lsb"}
CORRECTIONS = ["topology", "design_id", "run_id", "original_condition_id", "original_batch", "original_row_id",
               "disputed_check", "control_design_id", "signal", "original", "check", "comparison_condition_id",
               "comparison", "condition_id", "corrected"]


def order_hash(rows, variables=()):
    """Identify the exact observations, their order and optionally their design variables."""
    h = hashlib.sha256()
    for design, condition in zip(rows.design_id, rows.condition_id, strict=True):
        h.update(bytes.fromhex(design))
        h.update(bytes.fromhex(condition))
    for name in variables:
        h.update(name.encode() + rows[name].to_csv(index=False, header=False).encode())
    return h.hexdigest()


def write_table(frame, path):
    frame.to_csv(path, index=False, compression=dict(method="gzip", compresslevel=6, mtime=0))
    if path.stat().st_size > 95e6:
        raise ValueError(f"{path.name} is too large for the repository")


def rounded(values):
    """HSPICE prints ten digits and replays agree within 1e-3. Eight digits keep the tables small."""
    return values.map(lambda v: float(f"{v:.8g}"), na_action="ignore")


def coverage(kind, rows, scale=None, paired=None):
    """Count measured values per process and metric, separating the held-out test intersections."""
    counts = []
    for pdk, group in rows.groupby("pdk"):
        if kind in SPAN:
            selected = [t for t, spec in scale["topologies"].items() if spec["holdout"]]
        elif paired and kind in paired:
            selected = [paired[kind]]
        else:
            selected = [ENDPOINTS[kind][0]] if kind in ENDPOINTS else []
        test = group.topology.isin(selected) & (pdk in TEST_PDKS) & group.split.eq("test")
        for name in TARGETS[kind]:
            if name not in rows:
                continue
            values = group[name]
            eligible = group.temperature_c.eq(25) if name in ONCE else pd.Series(True, index=group.index)
            measured = values.notna()
            if (measured & ~eligible).any() or np.isinf(values).any():
                raise ValueError(f"invalid values or PVT mask in {kind} {name}")
            counts.append(dict(category=kind, pdk=pdk, metric=name, eligible=int(eligible.sum()),
                               measured=int(measured.sum()), missing=int((eligible & ~measured).sum()),
                               test_eligible=int((eligible & test).sum()), test_measured=int((measured & test).sum())))
    return counts


def check_audit(folder, kind, rows, manifest):
    """Recompute derived targets from stored probes and recount every topology and process."""
    keys = ["design_id", "condition_id"]
    audit = pd.read_csv(folder / f"{kind}_audit.csv.gz", float_precision="round_trip", low_memory=False)
    groups = audit[["design_id", "group_id"]].drop_duplicates()
    if (not audit[keys].equals(rows[keys]) or groups.group_id.isna().any()
            or not groups.design_id.is_unique or not groups.group_id.is_unique):
        raise ValueError(f"misaligned audit table or shared geometry in {kind}")
    if kind in SPAN:
        check_transfer(kind, rows.join(audit.drop(columns=keys)))
    if kind in BENCHMARKS:
        check_response(kind, rows.join(audit.drop(columns=keys)))
    again = derive(kind, rows.drop(columns=[c for c in DERIVED if c in rows]).join(audit.drop(columns=keys)))
    for name in DERIVED.intersection(rows):
        if name not in again or not again[name].equals(rows[name]):
            raise ValueError(f"{kind} {name} disagrees with its source measurements")
    if not again.functionality.equals(rows.functionality):
        raise ValueError(f"{kind} functionality disagrees with its source measurements")
    cells = pd.read_csv(folder / "cells.csv")
    cells = cells[cells.category.eq(kind)].set_index(["topology", "pdk"]).sort_index()
    index = [rows.topology, rows.pdk]
    counted = pd.concat([pd.crosstab(index, rows.split) // 3, pd.crosstab(index, rows.functionality)], axis=1)
    names = ["train", "validation", "test", "functional", "nonfunctional"]
    if not counted.reindex(columns=names, fill_value=0).equals(cells[names]):
        raise ValueError(f"{kind} counts disagree with cells.csv")
    checks = (design_counts(kind, rows, audit, manifest["design_checks"]["runs"])
              if "design_checks" in manifest else None)
    if not manifest.get("confirmation_run"):
        return [], checks
    reasons = validate_reasons(kind, rows, audit)
    if "extension" in manifest:
        # Confirmation, optimization and retuning links refer to the original draw only.
        previous = ~audit.stage.eq("extension")
        if kind == "bandgap":
            disputed = ~previous & audit.tempco_ppm_c_reason.eq("solver_disagreement")
            declared = manifest["extension"]["temperature_review"]["by_pdk"]
            found = rows.loc[disputed].groupby("pdk").size().to_dict()
            review = pd.read_csv(folder / "temperature_checks.csv", usecols=[*keys, "disputed"])
            if (not rows.loc[disputed, keys].reset_index(drop=True).equals(
                    review.loc[review.disputed, keys].reset_index(drop=True))
                    or not rows.loc[disputed, "temperature_c"].eq(25).all()
                    or found != {p: n for p, n in declared.items() if n}):
                raise ValueError("unverified bandgap temperature mask")
        rows, audit = rows[previous].reset_index(drop=True), audit[previous].reset_index(drop=True)
    original = ~rows.topology.isin(manifest.get("benchmarks", {}).get("topologies", {}))
    # Imports have their own training-only sizing grid. No historical confirmation or optimization applies.
    if not original.all() and "retune_outcome" in audit and audit.loc[~original, "retune_outcome"].notna().any():
        links = retune(kind, rows.loc[~original], manifest["variables"][kind])
        if not audit.loc[~original, links.columns].fillna("").equals(links.fillna("")):
            raise ValueError(f"inconsistent imported training retunes in {kind}")
    if not original.any():
        return reasons, checks
    if not original.all():
        rows, audit = rows.loc[original].reset_index(drop=True), audit.loc[original].reset_index(drop=True)
    if manifest.get("point_run"):
        from anakim.dataset.repair import check_points
        check_points(folder, kind, rows, audit, manifest)
    original_rows, original_audit = rows, audit
    if kind == "ota" and "offset_review" in manifest:
        from anakim.dataset.recovery import verify_offsets
        original_rows, original_audit = verify_offsets(folder, manifest, rows, audit)
    if kind in manifest.get("timing_review", {}).get("population", {}):
        from anakim.dataset.timing_review import verify_review
        original_rows, original_audit = verify_review(folder, manifest["timing_review"], kind, rows, audit)
        # The optimization campaign chose its trial settings before these measurements.
        links = retune(kind, original_rows, manifest["variables"][kind])
        original_audit[links.columns] = links
    check_confirmations(folder, kind, original_rows, original_audit, manifest["confirmation_run"])
    check_dc_range(folder, kind, original_rows, original_audit, manifest.get("dc_range_run"))
    if "retune_design_id" in audit or any(audit[c].notna().any() for c in audit if c.endswith("_reason")):
        links = retune(kind, rows, manifest["variables"][kind])
        if not audit[links.columns].fillna("").equals(links.fillna("")):
            raise ValueError(f"inconsistent training retunes in {kind}")
    if manifest.get("optimization_run"):
        from anakim.dataset.optimization import check_optimization
        check_optimization(folder, manifest, kind, original_rows, original_audit)
    return reasons, checks


def summarize(folder, manifest, kind):
    """Check identities and count one written table."""
    rows = read_targets(folder, manifest, kind)
    variables = list(manifest["variables"][kind])
    targets = [t for t in TARGETS[kind] if t in rows]
    if list(rows) != [*IDENTITY, *variables, *targets, "functionality"]:
        raise ValueError(f"unexpected columns in {kind}")
    if order_hash(rows, variables) != manifest["rows_sha256"][kind]:
        raise ValueError(f"changed designs or conditions in {kind}")
    cells = rows.groupby(["topology", "pdk"])
    designs = rows.drop_duplicates("design_id")
    expected = sum(manifest["scale"]["per_split"].values()) if kind in SPAN else 4096
    imports = manifest.get("benchmarks", {}).get("topologies", {})
    if imports:
        expected = pd.Series([imports.get(t, {}).get("designs", expected) for t, _ in cells.groups],
                             index=cells.size().index)
    if "extension" in manifest:
        for identity, counts in manifest["extension"]["added"].items():
            top, kit = identity.split("/")
            if (top, kit) in expected.index:
                prior = imports[top]["designs"] if kit != "icsprout55" and top in imports else 0
                expected.loc[(top, kit)] = prior + sum(counts.values())
    if (rows.duplicated(["design_id", "condition_id"]).any() or set(rows.topology) != set(manifest["topologies"][kind])
            or not cells.design_id.nunique().eq(expected).all() or not cells.size().eq(3 * expected).all()
            or not rows.groupby("design_id").agg(dict(split="nunique", temperature_c="nunique")).eq([1, 3]).all().all()):
        raise ValueError(f"incomplete designs or inconsistent splits in {kind}")
    conditions = read(folder / "conditions.json")
    fields = ["pdk", "corner", "temperature_c", "vdd_v"]
    for cid, *pvt in rows[["condition_id", *fields]].drop_duplicates().itertuples(index=False, name=None):
        if cid not in conditions or pvt != [conditions[cid].get(f) for f in fields]:
            raise ValueError(f"unknown or mismatched condition in {kind}: {cid}")
    reasons, checks = check_audit(folder, kind, rows, manifest)
    counts = coverage(kind, rows, manifest.get("scale"), manifest.get("paired_holdouts"))
    return targets, designs.split.value_counts().to_dict(), len(rows), counts, reasons, checks


def check_sweeps(dataset):
    """Verify that the accepted pairs partition each bench, topology and PVT into contiguous batches."""
    attempts = pd.read_csv(dataset.folder / "attempts.csv", low_memory=False)
    if attempts.duplicated(["run_id", "batch_id"]).any():
        raise ValueError("duplicate attempt identity")
    # Additional runs can reuse a batch name on an existing topology and PVT.
    # Their separate verification also checks qualification and row mappings.
    extra = original_attempts(dataset.manifest, attempts[attempts.bench.notna()])
    checksums = ["deck_sha256", "rows_sha256", "raw_sha256"]
    steps = extra[extra.bench.eq("opamp_step")]
    if len(steps) and ("listing_sha256" not in steps or steps.listing_sha256.isna().any()):
        raise ValueError("missing op-amp slew listing checksum")
    if (not extra.engine.eq("hspice").all() or not extra.status.isin(["completed", "rejected"]).all()
            or extra[checksums + ["version"]].isna().any().any()
            or not extra.analysis.eq(extra.bench.map(analysis_for)).all()):
        raise ValueError("invalid supplementary sweep evidence")
    # Isolated and refined attempts are replacements within a pair. Counting them again inflates coverage.
    main = extra[extra.status.eq("completed") & ~extra.batch_id.str.contains("-(?:finer|isolated)-")].copy()
    main[["batch", "order"]] = main.batch_id.str.rsplit("-", n=1, expand=True)
    pairs = main.pivot(index=["bench", "batch", "version"], columns="order", values="rows")
    if set(pairs) != {"batch", "reverse"} or not pairs.batch.eq(pairs.reverse).all():
        raise ValueError("missing or inconsistent sweep replay")
    points = {(p["pdk"], p["corner"], p["temperature_c"]) for p in dataset.load("conditions").values()}
    if "extension" in dataset.manifest:
        points = {p for p in points if p[0] != "icsprout55"}
    needed = {(test, top, pdk, corner, temp)
              for test in (*TESTS, *FULL_TESTS) for top in dataset.manifest["topologies"].get(category(test), [])
              if top not in dataset.manifest.get("extension", {}).get("new_topologies", [])
              for pdk, corner, temp in points if test not in NOMINAL or temp == 25}
    scale = dataset.manifest.get("scale")
    if scale:
        needed.update((kind+"_dc", top, pdk, corner, temp) for kind in SPAN
                      for top in dataset.manifest["topologies"].get(kind, []) for pdk, corner, temp in points)
    imports = dataset.manifest.get("benchmarks", {}).get("topologies", {})
    if imports:
        from anakim.simulation.benchmarks import tests
        needed = {cell for cell in needed if cell[1] not in imports}
        needed.update((test, top, pdk, corner, temp) for top, spec in imports.items()
                      for test in tests(spec["category"]) for pdk, corner, temp in points if pdk in spec["pdks"]
                      and (test not in NOMINAL or temp == 25))
    forward = main[main.order.eq("batch")].copy()
    fields = ["topology", "pdk", "corner", "temperature", "offset"]
    parsed = forward.batch.str.extract(r"^(\w+)-(\w+)-(\w+)-(-?\d+)(?:-(\d+))?(?:-[a-z]+)*$")
    parsed.columns = fields
    if not parsed.topology.equals(forward.topology):
        raise ValueError("inconsistent topology in batch register")
    forward[fields] = parsed
    forward.temperature = forward.temperature.astype(int)
    forward.offset = forward.offset.fillna("0").astype(int)
    forward.sort_values("offset", inplace=True)
    grouped = forward.groupby(["bench", *fields[:-1]])
    totals = grouped.rows.sum()
    expected = [imports[top]["designs"] if top in imports else
                sum(scale["per_split"].values()) if category(t) in SPAN else 4096
                for t, top, *_ in totals.index]
    if (set(totals.index) != needed or not totals.eq(expected).all() or not forward.rows.gt(0).all()
            or not (grouped.rows.cumsum() - forward.rows).equals(forward.offset)):
        raise ValueError("incomplete or overlapping bench coverage")


def finish(folder, manifest, jobs=5):
    """Derive counts and checksums from the written tables, then store the manifest."""
    kinds = list(manifest["topologies"])
    if "candidate_balance" in manifest and not (folder / "candidate_designs.csv").exists():
        from anakim.dataset.candidate_balance import design_index
        index = design_index(folder, manifest["candidate_balance"], read(folder / "models.json"))
        index.to_csv(folder / "candidate_designs.csv", index=False)
    with ProcessPoolExecutor(max_workers=jobs) as pool:
        parts = list(pool.map(summarize, [folder] * len(kinds), [manifest] * len(kinds), kinds))
    pd.DataFrame([row for p in parts for row in p[3]]).to_csv(folder / "coverage.csv", index=False)
    if "design_checks" in manifest:
        pd.concat([p[5] for p in parts]).to_csv(folder / "design_checks.csv", index=False)
    if manifest.get("confirmation_run"):
        pd.DataFrame([row for p in parts for row in p[4]]).to_csv(folder / "outcomes.csv", index=False)
    splits = {s: sum(p[1].get(s, 0) for p in parts) for s in ("train", "validation", "test")}
    manifest = dict(manifest, targets={k: p[0] for k, p in zip(kinds, parts)}, splits=splits,
                    designs=sum(splits.values()), observations=sum(p[2] for p in parts),
                    holdouts={k: ENDPOINTS[k][0] for k in kinds if k in ENDPOINTS}, test_pdks=list(TEST_PDKS),
                    sha256={p.name: digest(p) for p in sorted(folder.iterdir()) if p.name != "manifest.json"})
    write_json(folder / "manifest.json", manifest)


def derive(kind: str, rows: pd.DataFrame) -> pd.DataFrame:
    """Targets computed from stored measurements. PVT spreads are defined once at the nominal row."""
    if kind == "ota":
        if rows.gm_s.isna().any():
            raise ValueError("incomplete clamped OTA current readings")
        rows["functionality"] = np.where(rows.gm_s >= 1e-6, "functional", "nonfunctional")
    if kind in ("ota", "bandgap"):
        name, target = ("gm_s", "gm_span_s") if kind == "ota" else ("ref_v", "ref_span_v")
        group = rows.groupby("design_id")[name]
        spread = group.transform("max") - group.transform("min")
        rows[target] = spread.where((rows.temperature_c == 25) & (group.transform("count") == 3))
    if "late_span_v" in TARGETS[kind]:
        rows["late_span_v"] = rows.high_v - rows.low_v
    if kind == "ldo":
        rows["transient_error_v"] = rows.after_v - .70 * rows.vdd_v
    if kind in ("adc", "dac"):
        outputs = rows[[f"d{i}_v" for i in range(8)]].to_numpy()
        error = 8 * outputs / rows.vdd_v.to_numpy()[:, None] - np.arange(8)
        rows["rms_error_lsb"] = np.sqrt(np.mean(error ** 2, axis=1))
    if kind == "buck":
        cycles = rows[[f"cy{i}_v" for i in range(1, 6)]]
        rows["cycle_span_v"] = cycles.max(axis=1, skipna=False) - cycles.min(axis=1, skipna=False)
    if kind == "converter":
        rows["settling_shift_v"] = rows.avg_v - rows.early_v
    if kind == "comparator":
        rows["reset_error_v"] = rows.reset_v.abs()
    if kind == "sampler":
        rows["pedestal_v"] = rows.initial_v - rows.track_v
    if kind in ("ota", "opamp", "differential"):
        rows["gbw_hz"] = 10 ** (rows.gain_db / 20) * rows.bw_hz
    return rows


def supplement(kind, raw, vd):
    """Convert the DC, transfer and timing benches in tb_ac, tb_dc, tb_pulse and tb_timing."""
    if kind == "ota_dc":
        return pd.DataFrame(dict(gm_s=(raw.i_hi - raw.i_lo) / 2e-3, supply_power_w=-raw.i_vdd * vd, idd_a=-raw.i_vdd))
    if kind == "ota_pulse":
        return (raw.post_v - raw.pre_v).to_frame("pulse_swing_v")
    if kind == "opamp_dc":
        return (raw.dc_out - 0.65 * vd).to_frame("dc_error_v")
    if kind in ("bandgap_dc", "ldo_dc"):
        return ((raw.vnom - raw.vlo) / (0.01 * vd)).to_frame("line_regulation")
    if kind == "sensor_dc":
        return ((raw.vhi - raw.vlo) / 0.02).to_frame("dc_sensitivity_v")
    if kind in ("differential_dc", "filter_dc"):
        return ((raw.vhi - raw.vlo) / (0.02 * vd)).to_frame("dc_gain")
    if kind in ("adc_dc", "dac_dc"):
        codes = raw.to_numpy() * (8 / vd)
        result = pd.DataFrame({"dc_max_error_lsb": np.abs(codes - np.arange(8)).max(1)}, index=raw.index)
        if kind == "dac_dc":
            result["dc_max_dnl_lsb"] = np.abs(np.diff(codes, axis=1) - 1).max(1)
        return result
    if kind in ("mux_dc", "sampler_dc"):
        error = np.maximum(abs(raw.vlo - 0.25 * vd), abs(raw.vhi - 0.75 * vd))
        return error.to_frame("track_error_v")
    if kind in ("sensor", "mux", "sampler"):
        gains = raw.rename(columns={"signal1m": "gain_1mhz", "signal100m": "gain_100mhz"})
        return gains / vd if kind == "sensor" else gains
    # The zero-response probe in circuits/smoke/psrr_floor.sp reports VDB = -560.
    # A clipped log magnitude cannot identify a finite gain or rejection.
    for column in ("gain_db", "gain1k", "rail1k", "rail1m"):
        if column in raw:
            raw[column] = raw[column].mask(raw[column].eq(-560.))
    if kind in ("ota", "opamp"):
        return raw[["gain_db", "bw_hz", "unity_hz"]].assign(psrr_1khz_db=raw.gain1k - raw.rail1k)
    if kind in ("ldo", "bandgap"):
        return pd.DataFrame(dict(psrr_1khz_db=-raw.rail1k, psrr_1mhz_db=-raw.rail1m))
    if kind == "delay":
        # Each trigger is 100 ps into its 10 ns response window.
        return raw.where(raw.ge(-1e-10) & raw.le(9.9e-9))
    return raw[["gain_db", "bw_hz"]]


def physical(kind, raw, vd, batch):
    """Convert one bench. The static DAC levels give both ideal-code errors and endpoint-fit linearity."""
    parts = [convert(kind, raw, vd, batch)] if kind in (*FULL_TESTS, "dac_dc") else []
    if kind in TESTS:
        parts.append(supplement(kind, raw, vd))
    return pd.concat(parts, axis=1)


def reconstruct(repo, root, ds, kind, runs, models, roots, evidence, corrections, *, details=None):
    """Reparse every accepted batch pair of one bench and convert it to physical targets."""
    pieces = []
    for key, params, rows in groups(ds, repo, kind, models):
        _, pdk, corner, temp, vd = key
        if kind in NOMINAL and temp != 25:
            continue
        version, info = runs[pdk, kind]
        size = info["batch_size"]
        staging = root / "data/sources" / version / f"{pdk}-{corner}-{temp}"
        with TemporaryDirectory() as tmp:
            staged = Path(tmp) / "cards"
            cards = model_lines(pdk, models[pdk], roots[pdk], corner, staged)
            if staged.exists():
                for path in staged.iterdir():
                    if digest(path) != digest(staging / path.name):
                        raise ValueError(f"changed model adaptation {path.name}")
                cards = cards.replace(str(staged), str(staging))
        deck = template(repo, kind, key, models[pdk], header(pdk, corner, temp, vd, cards))
        for start in range(0, len(rows), size):
            batch = rows.iloc[start:start + size]
            raw = collect(root / "runs/hspice" / version, kind, key, params, batch,
                          deck, start, False, [*info["reuse"], version], evidence=evidence, corrections=corrections)
            pieces.append(physical(kind, raw, vd, batch))
            if details is not None:
                details.append(diagnostics(kind, raw, vd))
    return pd.concat(pieces, verify_integrity=True).sort_index()


def batch_records(evidence: list[dict]) -> pd.DataFrame:
    """Express supplementary batches in the columns of the sweep register."""
    rows = [{"run_id": e["run_id"], "batch_id": e["batch_id"], "class": category(e["kind"]), "bench": e["kind"],
             "engine": "hspice", "version": e["version"], "analysis": analysis_for(e["kind"]), "status": e.get("status", "completed"),
             "rows": e["rows"], "deck_sha256": e["deck_sha256"], "rows_sha256": e["mapping_sha256"],
             "listing_sha256": e.get("listing_sha256"),
             "raw_sha256": e["raw_sha256"], "topology": e["batch_id"].split("-")[0]} for e in evidence]
    return pd.DataFrame(rows)


def correction_records(corrections, evidence):
    """Express disputed readings and their finer replacements in the columns of corrections.csv."""
    owner = {e["batch_id"]: e["run_id"] for e in evidence}
    rows = []
    for c in corrections:
        original, check, comparison, corrected = c["reads"]
        rows.append(dict(topology=c["topology"], design_id=c["design_id"], run_id=owner[f"{c['batch']}-batch"],
                         original_condition_id=c["condition_id"], original_batch=f"{c['batch']}-batch",
                         original_row_id=c["row_id"], disputed_check=f"{c['batch']}-reverse", signal=c["signal"],
                         original=original, check=check, comparison_condition_id=c["condition_id"],
                         comparison=comparison, condition_id=c["condition_id"], corrected=corrected))
    return pd.DataFrame(rows, columns=CORRECTIONS)


def measure(repo, root, phase, kind, runs, models, roots, output, tests):
    """Replace the measured columns of one category and refresh the targets derived from them."""
    dataset = Dataset(phase, root / "data/releases")
    rows = dataset.table(kind)
    imports = dataset.manifest.get("benchmarks", {}).get("topologies", {})
    imported = rows.topology.isin(imports)
    preserved, rows = rows.loc[imported], rows.loc[~imported]
    evidence, corrections, parts, details = [], [], [], []
    for test in tests:
        probes = []
        part = reconstruct(repo, root, dataset, test, runs, models, roots, evidence, corrections, details=probes)
        details.append(pd.concat(probes, verify_integrity=True))
        wanted = rows.index[rows.temperature_c.eq(25)] if test in NOMINAL else rows.index
        if not part.index.equals(wanted):
            raise ValueError(f"missing or reordered {test} records")
        parts.append(part.apply(rounded).reindex(rows.index))
        print(test, len(part), "observations verified", flush=True)
    extra = pd.concat(parts, axis=1)
    audit = pd.read_csv(dataset.file(kind, audit=True), float_precision="round_trip", low_memory=False)
    saved_audit, audit = audit.loc[imported], audit.loc[~imported].copy()
    keys = ["design_id", "condition_id"]
    if not audit[keys].equals(rows[keys]):
        raise ValueError(f"misaligned audit table for {kind}")
    probes = [c for c in extra if c in audit]
    if probes:
        audit = audit.assign(**{c: extra.pop(c) for c in probes})
    kept = rows.drop(columns=[c for c in rows if c in extra or c in DERIVED])
    names = [*IDENTITY, *dataset.variables(kind), *TARGETS[kind], "functionality"]
    table = derive(kind, kept.join(extra).join(audit.drop(columns=["design_id", "condition_id"])))
    if not extra.columns.is_unique or not {*kept, *extra} <= set(names) <= set(table):
        raise ValueError(f"unexpected {kind} columns {sorted({*kept, *extra} ^ set(names))}")
    annotate(kind, table, audit, pd.concat(details, axis=1, verify_integrity=True).reindex(rows.index))
    if dataset.manifest.get("confirmation_run"):
        if set(tests) & {"ota_static", "differential_range"}:
            audit.drop(columns=[c for c in audit if c.startswith("range_")], inplace=True)
        if "confirmation_batch" in audit and audit.confirmation_batch.dropna().str.endswith(tuple(tests)).any():
            audit.drop(columns=[c for c in audit if c.startswith("confirmation_") or c == "recovered_metrics"],
                       inplace=True)
        links = retune(kind, table, dataset.variables(kind))
        audit[links.columns] = links
    if not preserved.empty:
        table = pd.concat([table[names], preserved]).sort_index()
        audit = pd.concat([audit, saved_audit]).sort_index()
    write_table(audit, output / dataset.file(kind, audit=True).name)
    write_table(table[names], output / f"{kind}.csv.gz")
    print(kind, len(rows), f"{(output / f'{kind}.csv.gz').stat().st_size / 1e6:.1f} MB", flush=True)
    return evidence, correction_records(corrections, evidence)


def recount(folder):
    """Refresh the OTA counts in cells.csv after its functional check was measured again."""
    cells = pd.read_csv(folder / "cells.csv", float_precision="round_trip")
    columns = ["topology", "pdk", "split", "temperature_c", "gm_s", "functionality"]
    rows = pd.read_csv(folder / "ota.csv.gz", usecols=columns, float_precision="round_trip")
    ok = rows.functionality.eq("functional")
    counts = rows.assign(functional=ok, nonfunctional=~ok, negative_gm=rows.gm_s < 0,
                         nominal_train_functional=ok & rows.split.eq("train") & rows.temperature_c.eq(25)
                         ).groupby(["topology", "pdk"])[["functional", "nonfunctional", "negative_gm",
                                                         "nominal_train_functional"]].sum()
    for i, cell in cells[cells.category.eq("ota")].iterrows():
        found = counts.loc[(cell.topology, cell.pdk)]
        cells.loc[i, list(found.index)] = found.to_numpy()
        cells.loc[i, "failures"] = f"low_gm={found.nonfunctional}" if found.nonfunctional else np.nan
    cells.to_csv(folder / "cells.csv", index=False)


def pins(datasets):
    """Collections record these hashes. They do not change when metrics are added."""
    return {d.phase: d.manifest["rows_sha256"] for d in datasets}


def qualified(repo, root, versions, datasets, models, kinds=SOURCED):
    """Map each process and bench to the one complete run that measured the present designs."""
    recorded = {d.phase: {k: v for k, v in d.manifest["origin"].items() if k.startswith(d.phase)} for d in datasets}
    runs, sources = {}, {}
    selected = {str(bench(repo, k).relative_to(repo)) for k in kinds}
    categories = {category(k) for k in kinds}
    selected.update(f"circuits/{k}/{top}/dut.sp" for d in datasets for k, tops in d.manifest["topologies"].items()
                    for top in tops if k in categories)
    original = {path: h for d in datasets for path, h in d.manifest["benches"].items() if path.endswith("/dut.sp")}
    for version in versions:
        info = read(root / "runs/hspice" / version / "run.json")
        # Earlier runs recorded the source measurements behind the same designs.
        if (info["failures"] or info["pilot"] or info.get("designs") or info.get("refine")
                or not (info.get("datasets") == pins(datasets) or info.get("releases") == recorded)):
            raise ValueError(f"unqualified run {version}")
        for path, expected in info["sources"].items():
            if path not in selected:
                continue
            if digest(repo / path) != expected or original.get(path, expected) != expected:
                raise ValueError(f"changed source {path}")
            sources[path] = expected
        for kind in set(info["kinds"]) & set(kinds):
            if str(bench(repo, kind).relative_to(repo)) not in info["sources"]:
                raise ValueError(f"missing bench source for {kind}")
            for pdk in info["pdks"]:
                if (pdk, kind) in runs:
                    raise ValueError(f"duplicate {pdk} {kind}")
                runs[pdk, kind] = (version, info)
    missing = {(p, k) for p in models for k in kinds} - set(runs)
    if missing:
        raise ValueError(f"incomplete performance grid {sorted(missing)}")
    if selected - sources.keys():
        raise ValueError(f"missing sources {sorted(selected - sources.keys())}")
    return runs, sources


def update(repo, root, versions, output, jobs=1, kinds=SOURCED):
    """Write both datasets with their new metrics under output."""
    models, roots = inventory(repo, read(repo / "configs/pilot.json"), spice_only=True)
    datasets = [Dataset(phase, root / "data/releases") for phase in PHASES]
    runs, sources = qualified(repo, root, versions, datasets, models, kinds)
    categories = {category(t) for t in kinds}
    with ProcessPoolExecutor(max_workers=jobs) as pool:
        tasks = {}
        for ds in datasets:
            selected = [k for k in ds.categories if k in categories]
            tables = {ds.file(k).name for k in selected}
            shutil.copytree(ds.folder, output / ds.phase, ignore=lambda _, names, t=tables: t & set(names))
            for kind in selected:
                tests = [t for t in kinds if category(t) == kind]
                tasks[ds.phase, kind] = pool.submit(measure, repo, root, ds.phase, kind, runs, models, roots,
                                                    output / ds.phase, tests)
        for ds in datasets:
            folder = output / ds.phase
            parts = [task.result() for (phase, _), task in tasks.items() if phase == ds.phase]
            if not parts:
                continue
            evidence = [e for part, _ in parts for e in part]
            fixes = [row for _, fixed in parts for row in fixed.to_dict("records")]
            # Evidence for a bench describes its present values, so a new collection replaces the previous one.
            known = pd.read_csv(folder / "attempts.csv", low_memory=False, float_precision="round_trip")
            imported = ds.manifest.get("benchmarks", {}).get("topologies", {})
            stale = known.bench.isin(kinds) & ~known.topology.isin(imported)
            retired = set(zip(known.run_id[stale], known.batch_id[stale]))
            path = folder / "corrections.csv"
            if path.exists():
                past = pd.read_csv(path, float_precision="round_trip")
                keep = [b not in retired for b in zip(past.run_id, past.original_batch)]
                fixes = past.loc[keep].to_dict("records") + fixes
            if fixes or path.exists():
                pd.DataFrame.from_records(fixes, columns=CORRECTIONS).to_csv(path, index=False)
            register = pd.concat([known[~stale], batch_records(evidence)], ignore_index=True)
            hashes = ["deck_sha256", "rows_sha256", "raw_sha256"]
            if register.groupby(["run_id", "batch_id"])[hashes].nunique().gt(1).any().any():
                raise ValueError("conflicting evidence for one batch")
            register.drop_duplicates(["run_id", "batch_id"]).to_csv(folder / "attempts.csv", index=False)
            if (folder / "confirmations.csv").exists():
                previous = pd.read_csv(folder / "confirmations.csv")
                previous[~previous.bench.isin(kinds)].to_csv(folder / "confirmations.csv", index=False)
            if "ota" in ds.categories and "ota_dc" in kinds:
                recount(folder)
            benches = {p: h for p, h in sources.items() if p.split("/")[1] in ds.categories}
            manifest = dict(ds.manifest, benches={**ds.manifest["benches"], **benches})
            if manifest.get("dc_range_run"):
                original = "ota_static" if ds.phase == "phase1" else "differential_range"
                if original in kinds:
                    del manifest["dc_range_run"]
                    (folder / "dc_checks.csv").unlink()
                    manifest["benches"] = {k: v for k, v in manifest["benches"].items()
                                           if not k.endswith(("/tb_clamp_range.sp", "/tb_extended_range.sp"))}
            finish(folder, manifest)
