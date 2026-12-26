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
from anakim.dataset.performance import BALANCED, TARGETS
from anakim.dataset.optimization import publish
from anakim.dataset.phases import PHASES, Dataset
from anakim.dataset.updates import check_sweeps, summarize, update
from anakim.pdk.catalog import digest
from anakim.simulation.performance import SOURCED


def verify(root, jobs, *, archive=False):
    """Recount every table and compare it with the stored manifest and coverage."""
    datasets = [Dataset(phase, root) for phase in PHASES]
    if not archive and any("scale" in ds.manifest for ds in datasets):
        from anakim.dataset.quality import connectivity
        graphs = [graph for ds in datasets for graph in ds.load("graphs").values()]
        required = set(BALANCED)
        for ds in datasets:
            required.update(s["category"] for s in ds.manifest.get("benchmarks", {}).get("topologies", {}).values())
        if (datasets[0].manifest.get("benchmarks", {}).get("campaigns") !=
                datasets[1].manifest.get("benchmarks", {}).get("campaigns")
                or any("scale" not in ds.manifest for ds in datasets)
                or {k for ds in datasets for k in ds.categories} != required
                or len({connectivity(g) for g in graphs}) != len(graphs)):
            raise ValueError("incomplete scale expansion or duplicate circuit connectivity")
    with ProcessPoolExecutor(max_workers=jobs) as pool:
        for ds in datasets:
            kinds = ds.categories
            if not archive:
                if any(ds.targets(k) != TARGETS[k] for k in kinds):
                    raise ValueError(f"incomplete performance metrics in {ds.phase}")
                for path, expected in ds.manifest["benches"].items():
                    if digest(REPO / path) != expected:
                        raise ValueError(f"changed source {path}")
                check_sweeps(ds)
                if "benchmarks" in ds.manifest:
                    from anakim.dataset.benchmarks import verify_benchmarks
                    verify_benchmarks(REPO, ds)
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
            if ds.manifest.get("confirmation_run"):
                reasons = pd.read_csv(ds.folder / "outcomes.csv")
                pd.testing.assert_frame_equal(reasons, pd.DataFrame([r for p in parts for r in p[4]]))
                if reasons.missing.sum() != stored.missing.sum():
                    raise ValueError(f"unexplained missing measurements in {ds.phase}")
            print(f"{ds.phase}: {ds.designs:,} designs, {ds.observation_count:,} observations, "
                  f"{sum(map(len, ds.manifest['targets'].values()))} metrics, {stored.measured.sum():,} of "
                  f"{stored.eligible.sum():,} values, {stored.test_measured.sum():,} held-out test values", flush=True)


def replace(staged, releases, backup):
    """Swap complete folders. Keep the previous datasets outside the release tree."""
    for phase in PHASES:
        if (releases / phase).exists():
            backup.mkdir(parents=True, exist_ok=True)
            (releases / phase).rename(backup / phase)
        (staged / phase).rename(releases / phase)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--benchmarks", nargs=2, metavar=("GRID", "PILOT"),
                      help="Replay imported circuits and append observations to the two datasets")
    mode.add_argument("--scale", nargs=2, metavar=("GRID", "PILOT"),
                      help="Replay and append transistor arrays to both releases")
    mode.add_argument("--runs", nargs="+", help="Collection IDs whose metrics to add. Omit to verify offline")
    mode.add_argument("--confirm", help="Replay a targeted confirmation run and retune on the measured training grid")
    mode.add_argument("--extend-dc", help="Verify rail-limited clamp and compression measurements from this run")
    mode.add_argument("--optimize", help="Replay training optimization and extended timing diagnostics")
    mode.add_argument("--repair", help="Replay a confirmed operating-point run and the pinned supply sweeps")
    mode.add_argument("--audit-training", type=Path, metavar="CSV",
                      help="Verify both datasets and report training readiness by category and process")
    mode.add_argument("--from-archive", action="store_true",
                      help="Rebuild and check the original measurements. Install only in an empty workspace")
    parser.add_argument("--followers", help="With --benchmarks, replay isolated op-amp DC confirmations")
    parser.add_argument("--kinds", choices=SOURCED, nargs="+",
                        help="With --runs, refresh just these benches on all processes")
    parser.add_argument("--jobs", type=int, default=5, help="Parallel categories")
    args = parser.parse_args()
    if args.followers and (not args.benchmarks or Path(args.followers).name != args.followers or args.followers == ".."):
        parser.error("use --followers with --benchmarks and a plain collection ID")
    if args.kinds and (not args.runs or len(set(args.kinds)) != len(args.kinds)):
        parser.error("--kinds requires --runs and distinct bench names")
    special = next((s for s in (args.confirm, args.extend_dc, args.optimize, args.repair) if s is not None), None)
    ids = [special] if special is not None else args.benchmarks or args.scale or args.runs or []
    if args.jobs < 1 or any(not s or Path(s).name != s or s == ".." for s in ids):
        parser.error("use a positive job count and plain collection IDs")
    work = Path(os.getenv("ANAKIM_WORKDIR") or REPO).resolve()
    releases = work / "data/releases"
    if ids or args.from_archive:
        name = "-".join(ids or ["archive"])
        backup = work / "runs/replaced" / name
        if ids and backup.exists():
            parser.error(f"{backup} already holds a previous dataset")
        with TemporaryDirectory(dir=releases) as tmp:
            staged = Path(tmp)
            if args.benchmarks:
                from anakim.dataset.benchmarks import publish as publish_benchmarks
                publish_benchmarks(REPO, work, *args.benchmarks, staged, args.jobs, args.followers)
            elif args.scale:
                from anakim.dataset.scale import publish as publish_scale
                publish_scale(REPO, work, *args.scale, staged, args.jobs)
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
            verify(staged, args.jobs, archive=args.from_archive)
            if args.from_archive and any((releases / phase).exists() for phase in PHASES):
                print("Archived source audit passed. Existing datasets retained.")
                return
            replace(staged, releases, backup)
    else:
        verify(releases, args.jobs)
        if args.audit_training:
            from anakim.dataset.trainability import audit_training
            report = audit_training(releases, args.jobs)
            report.to_csv(args.audit_training, index=False)
            print(f"Checked {report.observations.sum():,} observations, "
                  f"{report.train_values.sum():,} measured targets in the train partitions")


if __name__ == "__main__":
    main()
