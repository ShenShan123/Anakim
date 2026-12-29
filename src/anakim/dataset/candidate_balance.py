"""Select measured candidates across four size bands without consulting performance."""

from collections import Counter

from anakim.dataset.ota import key
from anakim.design.scale import check_modules, size_band, transistor_count

SCALES = ("small", "medium", "large", "extra_large")
BASE = {"train": 8, "validation": 2, "test": 2}
FIELDS = ["topology", "pdk", "split", "design_id"]


def held_clusters(graphs, holdouts, historical):
    """Exclude both the original endpoint families and the historical scale holdouts."""
    excluded = {graphs[t]["cluster"] for t in holdouts.values()}
    excluded.update(s["cluster"] for s in historical.values() if s["holdout"])
    return excluded


def roster(graphs, cells, models, holdouts, historical, additions):
    """Use each phase's extra-large population to set the same sizing budget at every scale."""
    excluded = held_clusters(graphs, holdouts, historical)
    pools = {s: {} for s in SCALES}
    for top, cell in cells.groupby("topology"):
        g = graphs[top]
        count = transistor_count(g)
        if count == 20 or g["cluster"] in excluded or set(cell.pdk) != set(models) or cell.pdk.duplicated().any():
            continue
        scale = size_band(count)
        if scale == "extra_large":
            check_modules(g)
        capacity = min(int(cell[k].min()) // n for k, n in BASE.items())
        if capacity:
            pools[scale][top] = (capacity, dict(category=g["class"], cluster=g["cluster"], transistors=count))

    # Six original systems and two deeper candidate grids per phase. Match the complete
    # distribution of per-topology split budgets, including the two newly sampled sizes.
    depths = sorted((cap for cap, _ in pools["extra_large"].values()), reverse=True)
    if not depths:
        raise ValueError("no eligible extra-large topologies")
    result = {}
    for scale, available in pools.items():
        families, categories = Counter(), Counter()
        for depth in depths:
            choices = [t for t, (capacity, _) in available.items() if t not in result and capacity >= depth]
            if not choices:
                raise ValueError(f"insufficient measured {scale} candidates at depth {depth}")
            def priority(t):
                spec = available[t][1]
                return (t not in additions, categories[spec["category"]], families[spec["cluster"]], key(t))
            top = min(choices, key=priority)
            info = available[top][1]
            families[info["cluster"]] += 1
            categories[info["category"]] += 1
            result[top] = dict(info, scale=scale, per_split={k: n * depth for k, n in BASE.items()})
    return result


def select(rows, quotas, models):
    designs = rows[FIELDS].drop_duplicates().sort_values("design_id")
    if not designs.design_id.is_unique:
        raise ValueError("inconsistent design assignments")
    groups = designs.groupby(FIELDS[:3]).indices
    chosen = []
    for top, limits in quotas.items():
        for kit in models:
            for split, n in limits.items():
                indices = groups.get((top, kit, split), ())[:n]
                if len(indices) != n:
                    raise ValueError(f"short {split} partition in {top}/{kit}")
                chosen.extend(indices)
    return designs.iloc[chosen]


def design_index(folder, roster, models, *, original_counts=None):
    """Freeze the measured design IDs once. This index contains only keys and split assignments."""
    import pandas as pd

    parts = []
    for kind in sorted({s["category"] for s in roster.values()}):
        quotas = {t: s["per_split"] for t, s in roster.items() if s["category"] == kind}
        nrows = None if original_counts is None else int(3 * original_counts[kind])
        rows = pd.read_csv(folder / f"{kind}.csv.gz", usecols=FIELDS, nrows=nrows)
        part = select(rows[rows.topology.isin(quotas)], quotas, models)
        parts.append(part.assign(category=kind, scale=part.topology.map(lambda t: roster[t]["scale"])))
    index = pd.concat(parts, ignore_index=True).sort_values(["scale", *FIELDS])
    return index[["category", "scale", *FIELDS]].reset_index(drop=True)
