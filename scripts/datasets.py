"""Verify the Phase 1 and Phase 5 datasets offline, or add metrics from completed HSPICE collections."""

import argparse
from collections import Counter
from concurrent.futures import ProcessPoolExecutor
import os
from pathlib import Path
import sys
from tempfile import TemporaryDirectory

import pandas as pd

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.consolidate import build, compare
from anakim.dataset.confirmation import complete
from anakim.dataset.dc_range import extend_dc
from anakim.dataset.files import original_models
from anakim.dataset.performance import BALANCED, schema_targets
from anakim.dataset.optimization import publish
from anakim.dataset.phases import PHASES, Dataset
from anakim.dataset.updates import check_sweeps, summarize, update
from anakim.pdk.catalog import digest, verify_simulation_pins
from anakim.simulation.performance import SOURCED
from anakim.simulation.sweep import exclusive


def verify(root, jobs, *, archive=False):
    """Recount every table and compare it with the stored manifest and coverage."""
    datasets = [Dataset(phase, root) for phase in PHASES]
    if not archive and any("scale" in ds.manifest for ds in datasets):
        if any("extension" in ds.manifest for ds in datasets):
            from anakim.dataset.extension import verify_extension
            verify_extension(REPO, datasets)
        from anakim.dataset.quality import distinct_wiring
        graphs = [ds.load("graphs") for ds in datasets]
        if (any(datasets[0].manifest["sha256"][f] != datasets[1].manifest["sha256"][f]
                for f in ("models.json", "device_curves.csv"))
                or set(datasets[0].categories).intersection(datasets[1].categories)
                or graphs[0].keys() & graphs[1].keys()):
            raise ValueError("inconsistent device inputs or ambiguous category/topology across releases")
        required = set(BALANCED)
        for ds in datasets:
            required.update(s["category"] for s in ds.manifest.get("benchmarks", {}).get("topologies", {}).values())
        if (datasets[0].manifest.get("array_ports") != datasets[1].manifest.get("array_ports")
                or datasets[0].manifest.get("benchmarks", {}).get("campaigns") !=
                datasets[1].manifest.get("benchmarks", {}).get("campaigns")
                or any("scale" not in ds.manifest for ds in datasets)
                or {k for ds in datasets for k in ds.categories} != required
                or not distinct_wiring(g for phase in graphs for g in phase.values())):
            raise ValueError("incomplete scale expansion or duplicate circuit connectivity")
    frozen = {}
    with ProcessPoolExecutor(max_workers=jobs) as pool:
        # Benchmark replay is independent of the category recounts and reads the same sealed files.
        background = []
        if not archive and jobs > 1 and all("extension" in ds.manifest for ds in datasets):
            from anakim.dataset.benchmarks import verify_benchmarks
            background = [pool.submit(verify_benchmarks, REPO, ds) for ds in datasets]
        for ds in datasets:
            kinds = ds.categories
            if not archive:
                if any(ds.targets(k) != schema_targets(k, array_ports="array_ports" in ds.manifest) for k in kinds):
                    raise ValueError(f"incomplete performance metrics in {ds.phase}")
                for path, expected in ds.manifest["benches"].items():
                    if digest(REPO / path) != expected:
                        raise ValueError(f"changed source {path}")
                check_sweeps(ds)
                if "timing_review" in ds.manifest:
                    verify_simulation_pins(ds.manifest["timing_review"]["models"],
                                           original_models(ds.manifest, ds.load("models")))
                if "array_ports" in ds.manifest:
                    from anakim.dataset.array_ports import verify_ports
                    verify_ports(ds)
                if "benchmarks" in ds.manifest and not background:
                    from anakim.dataset.benchmarks import verify_benchmarks
                    for space, draws in verify_benchmarks(REPO, ds).items():
                        frozen.setdefault(space, {}).update(draws)
                if "scale" in ds.manifest:
                    from anakim.dataset.scale import verify_scale
                    verify_scale(REPO, ds)
                    scales = Counter(s["scale"] for s in ds.roster.values())
                    print(f"{ds.phase} balanced topologies: " + ", ".join(f"{n} {s}" for s, n in scales.items()),
                          flush=True)
            parts = list(pool.map(summarize, [ds.folder] * len(kinds), [ds.manifest] * len(kinds), kinds))
            splits = {s: sum(p[1].get(s, 0) for p in parts) for s in ds.splits}
            if ({k: p[0] for k, p in zip(kinds, parts)} != ds.manifest["targets"] or splits != ds.splits
                    or sum(p[2] for p in parts) != ds.observation_count or sum(splits.values()) != ds.designs):
                raise ValueError(f"manifest disagrees with the {ds.phase} tables")
            stored = pd.read_csv(ds.folder / "coverage.csv")
            pd.testing.assert_frame_equal(stored, pd.DataFrame([r for p in parts for r in p[3]]))
            if "design_checks" in ds.manifest:
                checks = pd.concat([p[5] for p in parts], ignore_index=True)
                pd.testing.assert_frame_equal(pd.read_csv(ds.folder / "design_checks.csv"), checks)
            if ds.manifest.get("confirmation_run"):
                reasons = pd.read_csv(ds.folder / "outcomes.csv")
                pd.testing.assert_frame_equal(reasons, pd.DataFrame([r for p in parts for r in p[4]]))
                if reasons.missing.sum() != stored.missing.sum():
                    raise ValueError(f"unexplained missing measurements in {ds.phase}")
            print(f"{ds.phase}: {ds.designs:,} designs, {ds.observation_count:,} observations, "
                  f"{sum(map(len, ds.manifest['targets'].values()))} metrics, {stored.measured.sum():,} of "
                  f"{stored.eligible.sum():,} values, {stored.test_measured.sum():,} held-out test values", flush=True)
        for job in background:
            for space, draws in job.result().items():
                frozen.setdefault(space, {}).update(draws)
    if frozen:
        from anakim.dataset.ota import key
        for space, campaign in datasets[0].manifest["benchmarks"]["campaigns"].items():
            if key(frozen.get(space)) != campaign["candidates"]:
                raise ValueError(f"changed pre-simulation design draw in {space}")
    if any("design_checks" in ds.manifest for ds in datasets):
        from anakim.dataset.operation import require_quality, study_counts
        categories, _ = study_counts(datasets)
        require_quality(categories)
        print("Lowest category fractions passing all three points by population")
        print(categories.groupby("axis")[["working_fraction", "strict_fraction", "full_fraction"]].min().to_string())


def replace(staged, releases, backup):
    """Swap complete folders. Keep the previous datasets outside the release tree."""
    if any(not (staged / phase).is_dir() for phase in PHASES):
        raise ValueError("incomplete staged releases")
    moved, installed = [], []
    try:
        for phase in PHASES:
            if (releases / phase).exists():
                backup.mkdir(parents=True, exist_ok=True)
                (releases / phase).rename(backup / phase)
                moved.append(phase)
            (staged / phase).rename(releases / phase)
            installed.append(phase)
    except OSError:
        for phase in reversed(installed):
            (releases / phase).rename(staged / phase)
        for phase in reversed(moved):
            (backup / phase).rename(releases / phase)
        if backup.is_dir() and not any(backup.iterdir()):
            backup.rmdir()
        raise


def release_pins(releases):
    return {phase: digest(path) for phase in PHASES if (path := releases / phase / "manifest.json").is_file()}


def verify_and_audit(root, jobs):
    """Both checks finish on the same read-only staging tree before installation."""
    from anakim.dataset.trainability import audit_training
    if jobs == 1:
        verify(root, jobs)
        return audit_training(root, jobs)
    with ProcessPoolExecutor(max_workers=1) as pool:
        audit = pool.submit(audit_training, root, jobs)
        verify(root, jobs)
        return audit.result()


def save_report(report, path):
    path.parent.mkdir(parents=True, exist_ok=True)
    report.to_csv(path, index=False)
    print(f"Checked {report.observations.sum():,} observations, "
          f"{report.train_values.sum():,} measured targets in the train partitions")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--quality", nargs=5, metavar=("GRID", "PILOT", "WAVES", "WIDTHS", "PARALLEL"),
                      help="Append new measurements on intermediate widths together with --references")
    parser.add_argument("--references", nargs=4, metavar=("GRID", "PILOT", "WAVES", "RAMPS"),
                        help="With --quality, include seven-process bandgap variants")
    mode.add_argument("--balance55", nargs=2, metavar=("GRID", "PILOT"),
                      help="Append verified ICsprout55 training designs and check all three quality thresholds")
    mode.add_argument("--strict-switches", nargs=2, metavar=("GRID", "PILOT"),
                      help="Append verified sampler and multiplexer training cells")
    mode.add_argument("--reliability", nargs=4, metavar=("GRID", "PILOT", "WIDTHS", "PARALLEL"),
                      help="Append verified training-only geometries and count designs working at all three points")
    mode.add_argument("--functional", nargs=3, metavar=("GRID", "PILOT", "STARTUP"),
                      help="Append verified training designs without changing the transfer holdouts")
    mode.add_argument("--extension", nargs=2, metavar=("GRID", "PILOT"),
                      help="Append the icsprout55 campaign together with --analog")
    parser.add_argument("--analog", nargs=2, metavar=("GRID", "PILOT"),
                        help="With --extension, append PMOS and bandgap measurements on the six original kits")
    mode.add_argument("--benchmarks", nargs=2, metavar=("GRID", "PILOT"),
                      help="Replay imported circuits and append observations to the two datasets")
    mode.add_argument("--scale", nargs=2, metavar=("GRID", "PILOT"),
                      help="Replay and append transistor arrays to both releases")
    mode.add_argument("--array-ports", nargs=2, metavar=("GRID", "PILOT"),
                      help="Add output impedance, noise and the measured DC power curves to all array categories")
    mode.add_argument("--runs", nargs="+", help="Collection IDs whose metrics to add. Omit to verify offline")
    mode.add_argument("--confirm", help="Replay a targeted confirmation run and retune on the measured training grid")
    mode.add_argument("--extend-dc", help="Verify rail-limited clamp and compression measurements from this run")
    mode.add_argument("--optimize", help="Replay training optimization and extended timing diagnostics")
    mode.add_argument("--repair", help="Replay a confirmed operating-point run and the pinned supply sweeps")
    mode.add_argument("--recover", metavar="RUN",
                      help="Replay source-only OTA offset checks and derive final errors from saved voltage windows")
    parser.add_argument("--audit-training", type=Path, metavar="CSV",
                        help="Audit training readiness on both releases or on the staged --extension")
    mode.add_argument("--from-archive", action="store_true",
                      help="Rebuild and check the original measurements. Install only in an empty workspace")
    parser.add_argument("--followers", help="With --benchmarks, replay isolated op-amp DC confirmations")
    parser.add_argument("--timing-review", help="Replay refined measurements of disputed transients at original PVTs")
    parser.add_argument("--kinds", choices=SOURCED, nargs="+",
                        help="With --runs, refresh just these benches on all processes")
    parser.add_argument("--jobs", type=int, default=5, help="Parallel categories")
    args = parser.parse_args()
    if bool(args.quality) != bool(args.references):
        parser.error("--quality and --references must be staged together")
    if bool(args.analog) != bool(args.extension):
        parser.error("--extension and --analog must be staged together")
    if args.followers and (not args.benchmarks or Path(args.followers).name != args.followers or args.followers == ".."):
        parser.error("use --followers with --benchmarks and a plain collection ID")
    if args.kinds and (not args.runs or len(set(args.kinds)) != len(args.kinds)):
        parser.error("--kinds requires --runs and distinct bench names")
    special = next((s for s in (args.confirm, args.extend_dc, args.optimize, args.repair, args.recover)
                    if s is not None), None)
    ids = [special] if special is not None else args.benchmarks or args.scale or args.array_ports or args.runs or []
    growing = args.quality or args.extension or args.functional or args.reliability or args.strict_switches or args.balance55
    if growing:
        ids = ([*args.quality, *args.references] if args.quality else
               args.balance55 or args.strict_switches or args.reliability or args.functional or [*args.extension, *args.analog])
        if len(set(ids)) != len(ids):
            parser.error("use separate pilot and grid run IDs for each campaign")
    if args.timing_review:
        if any((special, growing, args.benchmarks, args.scale, args.runs,
                args.from_archive, args.audit_training)):
            parser.error("--timing-review can run separately or together with --array-ports")
        ids = [*ids, args.timing_review]
    if args.jobs < 1 or any(not s or Path(s).name != s or s == ".." for s in ids):
        parser.error("use a positive job count and plain collection IDs")
    if args.audit_training and (args.from_archive or ids and not growing):
        parser.error("use --audit-training alone or when appending a verified campaign")
    work = Path(os.getenv("ANAKIM_WORKDIR") or REPO).resolve()
    releases = work / "data/releases"
    if growing and args.audit_training and any(
            args.audit_training.resolve().is_relative_to(releases / phase) for phase in PHASES):
        parser.error("write the training report outside the release directories")
    if ids or args.from_archive:
        name = "-".join(ids or ["archive"])
        backup = work / "runs/replaced" / name
        original = release_pins(releases)
        if ids and backup.exists():
            parser.error(f"{backup} already holds a previous dataset")
        with TemporaryDirectory(dir=releases) as tmp:
            staged = Path(tmp)
            if args.quality:
                from anakim.dataset.extension import publish_quality
                publish_quality(REPO, work, args.quality, args.references, staged, args.jobs)
            elif args.balance55 or args.strict_switches:
                from anakim.dataset.extension import publish_55_training
                from anakim.simulation import balance55
                from anakim.simulation.benchmarks import STRICT_SWITCHES
                publish_55_training(REPO, work, *ids, staged, args.jobs,
                                    space=balance55.SPACE if args.balance55 else STRICT_SWITCHES)
            elif args.reliability:
                from anakim.dataset.extension import publish_reliability
                publish_reliability(REPO, work, *args.reliability, staged, args.jobs)
            elif args.functional:
                from anakim.dataset.extension import publish_functional
                publish_functional(REPO, work, *args.functional, staged, args.jobs)
            elif args.extension:
                from anakim.dataset.extension import publish as publish_extension
                publish_extension(REPO, work, args.extension, args.analog, staged, args.jobs)
            elif args.benchmarks:
                from anakim.dataset.benchmarks import publish as publish_benchmarks
                publish_benchmarks(REPO, work, *args.benchmarks, staged, args.jobs, args.followers)
            elif args.array_ports:
                from anakim.dataset.array_ports import publish as publish_ports
                publish_ports(REPO, work, *args.array_ports, staged, args.jobs, args.timing_review)
            elif args.timing_review:
                from anakim.dataset.timing_review import publish as publish_timing
                publish_timing(REPO, work, args.timing_review, staged, args.jobs)
            elif args.scale:
                from anakim.dataset.scale import publish as publish_scale
                publish_scale(REPO, work, *args.scale, staged, args.jobs)
            elif args.recover:
                from anakim.dataset.recovery import publish as recover
                recover(REPO, work, args.recover, staged, args.jobs)
            elif args.repair:
                from anakim.dataset.repair import repair
                repair(REPO, work, releases, args.repair, staged, args.jobs)
            elif args.optimize:
                publish(REPO, work, releases, args.optimize, staged, args.jobs)
            elif args.extend_dc:
                extend_dc(REPO, work, releases, args.extend_dc, staged, args.jobs)
            elif args.confirm:
                complete(REPO, work, releases, args.confirm, staged, args.jobs)
            elif args.runs:
                update(REPO, work, args.runs, staged, args.jobs, args.kinds or SOURCED)
            else:
                for phase in PHASES:
                    build(releases, phase, staged / phase, args.jobs)
                pairs = [(phase, k) for phase in PHASES for k in Dataset(phase, staged).categories]
                with ProcessPoolExecutor(max_workers=args.jobs) as pool:
                    counts = pool.map(compare, *zip(*((releases, p, k, staged / p) for p, k in pairs)))
                    print(f"{sum(counts):,} archived values unchanged")
            if args.audit_training:
                report = verify_and_audit(staged, args.jobs)
            else:
                verify(staged, args.jobs, archive=args.from_archive)
            if args.from_archive and any((releases / phase).exists() for phase in PHASES):
                print("Archived source audit passed. Existing datasets retained.")
                return
            (work / "runs").mkdir(exist_ok=True)
            with exclusive(work / "runs/.dataset-publish.lock"):
                if release_pins(releases) != original:
                    raise ValueError("the release changed during verification; replay against the current tables")
                if args.audit_training:
                    save_report(report, args.audit_training)
                replace(staged, releases, backup)
    else:
        verify(releases, args.jobs)
        if args.audit_training:
            from anakim.dataset.trainability import audit_training
            save_report(audit_training(releases, args.jobs), args.audit_training)


if __name__ == "__main__":
    main()
