"""Count values and production failures by category and PDK for one import campaign."""

import argparse
from concurrent.futures import ProcessPoolExecutor
from pathlib import Path
import sys

import pandas as pd

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.dataset.performance import ONCE
from anakim.dataset.phases import Dataset, PHASES
from anakim.design.blocks import SPACE as BLOCK_SPACE
from anakim.design.source_audit import audit_spaces
from anakim.design.git_circuits import SPACE
from anakim.design.modules import SPACE as MODULE_SPACE, CANDIDATE_SPACE


def report(ds, kind, names, failures, paired=False):
    targets = ds.targets(kind)
    rows = ds.table(kind, ["topology", "pdk", "temperature_c", "design_id", "functionality", *targets])
    extension = rows.topology.isin(ds.manifest.get("paired_holdouts", {}).values()) & rows.pdk.isin(ds.manifest["test_pdks"])
    imported = rows[rows.topology.isin(names) & extension.eq(paired)]
    if set(imported.topology) != names or not imported[list(targets)].notna().any(axis=1).all():
        raise ValueError(f"incomplete import in {kind}")
    result = []
    for pdk, part in imported.groupby("pdk"):
        eligible = len(targets)*len(part) - len(set(targets) & set(ONCE))*part.temperature_c.ne(25).sum()
        measured = part[list(targets)].count().sum()
        result.append(dict(phase=ds.phase, category=kind, pdk=pdk, designs=part.design_id.nunique(),
                           observations=len(part), topologies=part.topology.nunique(), eligible=eligible,
                           measured=measured, missing=eligible-measured,
                           nonfunctional=part.functionality.eq("nonfunctional").sum(),
                           rejected_attempts=failures.loc[(kind, pdk)]))
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    source = parser.add_mutually_exclusive_group()
    source.add_argument("--paired-targets", action="store_true", help="Added ASAP7 and FreePDK3 measurements")
    source.add_argument("--source-audit", action="store_true", help="Select the final seven-source audit")
    source.add_argument("--blocks", dest="space", action="store_const", const=BLOCK_SPACE,
                        help="Select the small and medium building blocks")
    source.add_argument("--git", dest="space", action="store_const", const=SPACE, help="Select the Git adaptations")
    source.add_argument("--modules", dest="space", action="store_const", const=MODULE_SPACE,
                        help="Select the hierarchical designs")
    source.add_argument("--module-candidates", dest="space", action="store_const", const=CANDIDATE_SPACE,
                        help="Select the additional large and extra-large schematics")
    parser.add_argument("--jobs", type=int, default=5)
    args = parser.parse_args()
    with ProcessPoolExecutor(args.jobs) as pool:
        jobs = []
        for ds in map(Dataset, PHASES):
            if args.paired_targets:
                if not ds.manifest.get("paired_holdouts"):
                    raise ValueError("missing paired measurements")
                spaces = {s["space"] for s in ds.imported.values()}
            elif args.source_audit:
                spaces = set(audit_spaces())
                if spaces - ds.manifest["benchmarks"]["campaigns"].keys():
                    raise ValueError("incomplete final source audit")
            elif args.space:
                spaces = {args.space}
            else:
                spaces = {"configs/spaces/benchmarks.json", "configs/spaces/sky_circuits.json"}
            selected = {t: s for t, s in ds.imported.items() if s["space"] in spaces}
            if args.paired_targets:
                selected = {t: selected[t] for t in ds.manifest["paired_holdouts"].values()}
            cells = pd.read_csv(ds.folder / "cells.csv")
            failures = cells[cells.topology.isin(selected)].groupby(["category", "pdk"]).failed_attempts.sum()
            for kind in ds.categories:
                names = {t for t, s in selected.items() if s["category"] == kind}
                if names:
                    jobs.append(pool.submit(report, ds, kind, names, failures, args.paired_targets))
        pd.DataFrame([row for job in jobs for row in job.result()]).to_csv(sys.stdout, index=False)


if __name__ == "__main__":
    main()
