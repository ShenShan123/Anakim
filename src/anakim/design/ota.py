"""Deterministic, geometry-disjoint samples for the four-parameter OTA pilot."""

from collections.abc import Iterator

from anakim.dataset.ota import designs, key


def geometry(parameters: dict) -> tuple[int, int, int]:
    return parameters["inp"], parameters["mir"], parameters["tail"]


def budget(pilot: dict) -> dict[str, int]:
    total = pilot["pilot"]["designs_per_topology_pdk"]
    counts = {stage: round(f * total) for stage, f in pilot["sampling_fractions"].items()}
    if sum(counts.values()) != total or min(counts.values()) <= 0:
        raise ValueError("sampling fractions must round to the pilot budget")
    return counts


def candidates(space: dict, seed: int) -> Iterator[tuple[dict, float]]:
    """Discard whole geometry groups after rounding, including qualification fixtures."""
    from scipy.stats import qmc

    sizes = space["pilot_sizes"]
    if any(type(x) is not int or x <= 0 for x in sizes) or sizes != sorted(set(sizes)):
        raise ValueError("sizes must be increasing positive integers")
    if any(a > 0.9 * b for a, b in zip(sizes, sizes[1:])):
        raise ValueError("adjacent sizes must be separated by at least 10%")
    seen = {geometry(f) for f in space["fixtures"]}
    for x, y, z, bias in qmc.Sobol(4, scramble=True, seed=seed).random_base2(12):
        triple = tuple(sizes[int(u * len(sizes))] for u in (x, y, z))
        if triple not in seen:
            seen.add(triple)
            yield dict(zip(("inp", "mir", "tail"), triple)), float(bias)
    raise ValueError("insufficient distinct geometry groups")


def transition(training: list[tuple[float, bool]]) -> float:
    """Fit a one-dimensional bias threshold by minimum nominal classification error."""
    if {label for _, label in training} != {False, True}:
        raise ValueError("need both functional classes in nominal training data")
    biases = sorted({vb for vb, _ in training})
    cuts = [(a + b) / 2 for a, b in zip(biases, biases[1:])]
    return min(cuts, key=lambda t: sum((vb >= t) != label for vb, label in training))


def sample(name: str, pdk: dict, graph: dict, space: dict, pilot: dict,
           nominal: dict[str, str] | None = None) -> tuple[list[dict], dict]:
    """Freeze the first wave without labels. Add training rows only on the second call."""
    settings = pilot["ota_dc"]
    seed = settings["seed"] + pilot["ota_dc"]["pdks"].index(name)
    stream = candidates(space, seed)
    counts = budget(pilot)
    lo, hi = space["bias_range"]
    low, high = space["broad_bias_range"]
    if not 0 <= lo <= low < high <= hi <= 1:
        raise ValueError("invalid tail gate bias range")
    nt, nv = settings["test_per_pdk"], settings["validation_per_pdk"]
    if min(nt, nv) < 1 or nt + nv >= counts["scrambled_sobol"]:
        raise ValueError("holdouts must leave room for broad training samples")
    records = []

    def add(stage: str, intervals: list[tuple[float, float]]) -> None:
        params = []
        for a, b in intervals:
            sizes, u = next(stream)
            params.append(dict(sizes, vb=round(a + u * (b - a), 5)))
        batch = designs(name, pdk, dict(space, fixtures=params), graph)
        for d in batch:
            index = len(records)
            split = "test" if index < nt else "validation" if index < nt + nv else "train"
            group = key([name, graph["cluster"], geometry(d["parameters"])])
            records.append(dict(d, seed=seed, space_id=key(space), stage=stage,
                                split=split, group_id=group))

    add("scrambled_sobol", [(low, high)] * counts["scrambled_sobol"])
    add("full_range", [(lo, hi)] * counts["full_range"])
    if nominal is None:
        return records, {}

    training = [(d["parameters"]["vb"], nominal[d["design_id"]] == "functional")
                for d in records if d["split"] == "train"
                and nominal.get(d["design_id"]) in ("functional", "nonfunctional")]
    cut = transition(training)
    # Reserve half the boundary probes for each side, then target the minority class.
    n, m = counts["adaptive"], counts["boundary"]
    positives = sum(label for _, label in training)
    above = max(0, min(n, (len(training) + n) // 2 - positives))
    add("adaptive", [(lo, cut)] * (n - above) + [(cut, hi)] * above)
    width = settings["boundary_half_width"]
    add("boundary", [(max(lo, cut - width), cut)] * (m // 2)
        + [(cut, min(hi, cut + width))] * (m - m // 2))
    return records, {"threshold_vdd_ratio": cut, "training_count": len(training),
                     "functional_count": positives, "adaptive_above": above}
