"""Reconstruct the supplemental measurements from successful paired HSPICE sweeps."""

from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
from tempfile import TemporaryDirectory

import numpy as np
import pandas as pd

from anakim.dataset import performance as perf
from anakim.dataset.endpoints import ENDPOINTS, TEST_PDKS
from anakim.dataset.phases import Dataset, SOURCES
from anakim.dataset.release import read
from anakim.pdk.catalog import digest, inventory, model_lines
from anakim.simulation.performance import TESTS, category, collect, groups, header, template
from anakim.simulation.qualification import write_json


def supplement(kind, raw, vd):
    """Convert gain and rail transfer to physical targets. Mask out-of-window edges."""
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


def reconstruct(repo, root, ds, kind, runs, models, roots, evidence):
    pieces = []
    for key, params, rows in groups(ds, repo, kind, models):
        _, pdk, corner, temp, vd = key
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
            raw = collect(root / "runs/hspice" / version, kind, key, params, rows.iloc[start:start + size],
                          deck, start, False, [*info["reuse"], version], evidence=evidence)
            pieces.append(supplement(kind, raw, vd))
    return pd.concat(pieces, verify_integrity=True).sort_index()


def coverage(kind, rows):
    labels = perf.final_labels(kind, rows)
    if rows.duplicated(["design_id", "temperature_c"]).any() or not rows.status.eq("completed").all():
        raise ValueError(f"duplicate or unsuccessful observations in {kind}")
    counts = []
    for pdk, group in rows.groupby("pdk"):
        for name, values in labels.loc[group.index].items():
            eligible = group.temperature_c.eq(25) if name in ("ref_span_v", "gm_span_s") else np.ones(len(group), dtype=bool)
            valid = values[eligible].dropna()
            if values[~eligible].notna().any():
                raise ValueError(f"invalid PVT mask {kind} {name}")
            test = (group.topology == ENDPOINTS[kind][0]) & (pdk in TEST_PDKS) & group.split.eq("test")
            counts.append(dict(category=kind, pdk=pdk, metric=name, eligible=int(eligible.sum()),
                               test_eligible=int((eligible & test).sum()), test_measured=int(values[test].count()),
                               measured=len(valid), missing=int(eligible.sum()) - len(valid)))
    return counts


def build_table(repo, root, dataset, kind, runs, models, roots, output):
    supplements, evidence = {}, []
    rows = pd.concat([pd.read_csv(p, float_precision="round_trip") for p in dataset.files(kind)],
                     ignore_index=True)
    benches = [test for test in TESTS if category(test) == kind]
    if benches:
        extra = pd.concat([reconstruct(repo, root, dataset, test, runs, models, roots, evidence)
                           for test in benches], axis=1, verify_integrity=True)
        if not extra.index.equals(rows.index):
            raise ValueError(f"missing or reordered {kind} records")
        path = output / f"{kind}.csv.gz"
        extra.to_csv(path, index=False, compression=dict(method="gzip", compresslevel=6, mtime=0))
        supplements[kind] = dict(sha256=digest(path), order_sha256=perf.order_hash(rows),
                                 rows=len(extra), columns=list(extra))
        rows = rows.join(extra)
    counts = coverage(kind, rows)
    print(kind, len(rows), flush=True)
    return supplements, evidence, counts


def export(repo, root, versions, output, jobs=1):
    models, roots = inventory(repo, read(repo / "configs/pilot.json"), spice_only=True)
    runs, sources, supplements = {}, {}, {}
    for version in versions:
        info = read(root / "runs/hspice" / version / "run.json")
        if info["failures"] or info["pilot"] or info["releases"] != SOURCES:
            raise ValueError(f"unqualified run {version}")
        for path, expected in info["sources"].items():
            if digest(repo / path) != expected:
                raise ValueError(f"changed source {path}")
            sources[path] = expected
        for kind in info["kinds"]:
            for pdk in info["pdks"]:
                if (pdk, kind) in runs:
                    raise ValueError(f"duplicate {pdk} {kind}")
                runs[pdk, kind] = (version, info)
    if set(runs) != {(p, k) for p in models for k in TESTS}:
        raise ValueError("incomplete performance grid")
    evidence, counts = [], []
    output.mkdir(parents=True)
    with ProcessPoolExecutor(max_workers=jobs) as pool:
        tasks = []
        for phase in SOURCES:
            dataset = Dataset(phase, root / "data/releases")
            for kind in dataset.categories:
                tasks.append(pool.submit(build_table, repo, root, dataset, kind, runs, models, roots, output))
        for task in tasks:
            files, batches, records = task.result()
            supplements.update(files)
            evidence.extend(batches)
            counts.extend(records)
    pd.DataFrame(counts).to_csv(output / "coverage.csv", index=False)
    pd.DataFrame(evidence).to_csv(output / "batches.csv", index=False)
    write_json(output / "manifest.json", dict(
        sources=SOURCES, targets=perf.TARGETS, supplements=supplements, inputs=sources,
        holdouts={k: v[0] for k, v in ENDPOINTS.items()}, test_pdks=TEST_PDKS,
        sweep=digest(repo / "src/anakim/simulation/performance.py"),
        reader=digest(Path(perf.__file__)), collector=digest(Path(__file__)),
        models={k: dict(revision=v["revision"], sha256=v["sha256"]) for k, v in models.items()},
        audit={f: digest(output / f) for f in ("coverage.csv", "batches.csv")}))
