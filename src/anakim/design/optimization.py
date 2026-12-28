"""Focused schematic searches for the gaps left after measured-grid retuning."""

from random import Random

import numpy as np
import pandas as pd

from anakim.dataset.ota import key
from anakim.dataset.performance import sizing_targets
from anakim.dataset.release import read

PHASE = {"ldo": "phase1", "ota": "phase1", "opamp": "phase1", "comparator": "phase5"}
EXTRA = {"ota": ("linp", "lmir", "ltail"), "ldo": ("ldrive", "mdrive"),
         "comparator": ("lch",), "opamp": ()}


def finalists(repo, kind, top, kit):
    """Pinned follow-up settings. Channel lengths are in nm and pass multiplicity is a count."""
    return read(repo / "configs/spaces/finalists.json")[kind].get(top, {}).get(kit, [])


def extend(repo, kind, top, kit, cell, variables, base):
    """Append the screened designs without changing the original sweep order or parameterization."""
    model = read(repo / "configs/pdks" / f"{kit}.json")
    extra = EXTRA[kind]
    defaults = {k: 8 if k == "mdrive" else model["length_nm"] for k in extra}
    base = base.assign(**defaults)
    additions = finalists(repo, kind, top, kit)
    if not additions:
        return base
    if len(additions) < 2:
        raise ValueError("at least two settings required to check sweep order")
    held = cell[~cell.split.eq("train")].drop_duplicates("design_id")
    blocked = {geometry(kind, r) for r in held[list(variables)].to_dict("records")}
    vectors = []
    for p in additions:
        if set(p) != set(variables) | set(extra) or geometry(kind, {k: p[k] for k in variables}) in blocked:
            raise ValueError(f"invalid parameters or held-out geometry in {top}/{kit}")
        for name, value in p.items():
            if name == "vb":
                valid = 0 <= value <= 1
            elif name in ("rtk", "rlk", "cff", "ccpf"):
                valid = np.isfinite(value) and value > 0
            else:
                valid = type(value) is int and value > 0
                if name.startswith("l"):
                    lo, hi = {"sky130": (150, 100000), "gf180mcu": (280, 10000)}.get(
                        kit, (model["length_nm"], 32 * model["length_nm"]))
                    valid &= lo <= value <= hi
            if not valid:
                raise ValueError(f"invalid {name} in {top}/{kit}")
        vectors.append(dict(design_id=key([top, kit, p]), **p))
    points = base.iloc[:3][["topology", "pdk", "split", "corner", "temperature_c", "vdd_v", "condition_id"]]
    new = pd.DataFrame(vectors).merge(points, how="cross")
    result = pd.concat([base, new], ignore_index=True)
    if result.duplicated(["design_id", "condition_id"]).any():
        raise ValueError("duplicate follow-up design")
    return result


def geometry(kind, params):
    if kind == "ota":
        return tuple(params[k] * params["m" + k] for k in ("inp", "mir", "tail"))
    return tuple(params[k] for k in sorted(params) if k != "vb")


def parents(kind, train, variables):
    """Rank sampled settings by coverage at all PVTs, breaking ties by functionality and ID."""
    if not train.split.eq("train").all():
        raise ValueError("evaluation designs cannot seed optimization")
    measured = train[list(sizing_targets(kind))].notna().sum(axis=1)
    scores = train.assign(measured=measured, good=train.functionality.eq("functional"))
    scores = scores.groupby("design_id")[["measured", "good"]].sum().sort_values(
        ["measured", "good", "design_id"], ascending=[False, False, True])
    return train.drop_duplicates("design_id").set_index("design_id").loc[
        scores.index[:32], list(variables)].to_dict("records")


def propose(repo, kind, top, pdk, cell, variables):
    """Search bias around strong training parents and explore the limiting device ratios."""
    spaces = repo / "configs/spaces"
    config = read(spaces / "optimization.json")
    spec = config[kind]
    sizes = read(spaces / "ota_5t" / f"{pdk}.json")["pilot_sizes"]
    transient = read(spaces / "transient.json")
    train = cell[cell.split.eq("train")]
    seeds = parents(kind, train, variables)
    rng = Random(key([config["seed"], top, pdk]))
    choose = rng.choice
    # Keep geometry groups intact even when only the bias changes.
    existing = cell.drop_duplicates("design_id")
    occupied = {geometry(kind, row) for row in existing[list(variables)].to_dict("records")}
    if kind == "ota":
        occupied.update(geometry(kind, dict(r, minp=1, mmir=1, mtail=1))
                        for r in read(spaces / "ota_5t" / f"{pdk}.json")["fixtures"])
    taken = set()
    vectors = []
    for _ in range(100 * spec["budget"]):
        local = kind in ("ota", "opamp") and len(vectors) % 2 == 0
        if local:
            p = choose(seeds).copy()
            lo, hi = (0, 1) if kind == "ota" else transient["bias_vdd"][pdk]
            p["vb"] = round(rng.uniform(max(lo, p["vb"] - .04), min(hi, p["vb"] + .04)), 5)
        elif kind == "ota":
            p = dict(vb=round(rng.uniform(0, .38 if top == "folded_cascode" else .85), 5))
            large = spec["extra_parallel"]
            for k in ("inp", "mir", "tail"):
                count = choose([1, 1, 2, 4, 8, 14, *large])
                p[k] = sizes[-1] if count > 1 else choose(sizes)
                p["m" + k] = count
        elif kind == "comparator":
            p = dict(width=choose(sizes), **{f: choose(spec[f]) for f in ("rtk", "rlk", "cff")})
        elif kind == "ldo":
            extra = spec["extra_width_nm"][pdk]
            high = extra or sizes[-3:]
            p = dict(inp=choose(sizes + high), tail=choose(sizes + high), mir=choose(sizes[:4]),
                     drive=choose(high), vb=round(rng.uniform(*transient["bias_vdd"][pdk]), 5),
                     ccpf=choose(transient["classes"][kind]["grid"]["ccpf"]))
        else:
            p = choose(seeds).copy()
            for k in rng.sample(["inp", "mir", "tail", "drive", "sink", "ccpf"], 2):
                p[k] = choose(sizes if k != "ccpf" else transient["classes"][kind]["grid"]["ccpf"])
        group = geometry(kind, p)
        if local:
            group = (group, p["vb"])
        if group in taken or (not local and group in occupied) or p in seeds:
            continue
        taken.add(group)
        vectors.append(dict(design_id=key([top, pdk, p]), **p))
        if len(vectors) == spec["budget"]:
            break
    else:
        raise ValueError(f"exhausted search for {top}/{pdk}")
    # Follow up the first pass with more pass-device drive, lower latch RC and
    # higher input-to-mirror ratios. Keep the first pass and its row numbers fixed.
    if kind != "opamp" and pdk != "freepdk45" and top != "folded_cascode":
        budget = spec["budget"] + spec["refinement"]
        for _ in range(100 * spec["refinement"]):
            if kind == "ldo":
                high = spec["drive_fins"] if pdk == "asap7" else spec["extra_width_nm"][pdk]
                lo, hi = transient["bias_vdd"][pdk]
                p = dict(inp=choose(sizes + high[:2]), mir=choose(sizes[:4]), tail=choose(sizes),
                         drive=choose(high[-4:]), vb=round(rng.uniform((lo + hi) / 2, hi), 5),
                         ccpf=choose(transient["classes"][kind]["grid"]["ccpf"]))
            elif kind == "comparator":
                p = dict(width=choose(config["ldo"]["extra_width_nm"][pdk]), rtk=choose(spec["rtk"][:3]),
                         rlk=choose(spec["rlk"]), cff=choose(spec["cff"]))
            else:
                p = dict(inp=sizes[-1], minp=choose(spec["extra_parallel"]), mir=choose(sizes),
                         mmir=1, tail=sizes[-1], mtail=choose([1, 2, 3, 4, 6, 8, 12, 20, 32, 48, 64, 96, 128]),
                         vb=round(rng.uniform(.2, .65), 5))
            group = geometry(kind, p)
            if group in taken or group in occupied:
                continue
            taken.add(group)
            vectors.append(dict(design_id=key([top, pdk, p]), **p))
            if len(vectors) == budget:
                break
        else:
            raise ValueError(f"exhausted refinement for {top}/{pdk}")
    pvts = train[["topology", "pdk", "corner", "temperature_c", "vdd_v", "condition_id"]].drop_duplicates()
    # Archived and expanded designs can use different original condition IDs for the same PVT.
    pvts = pvts.sort_values("condition_id").drop_duplicates("temperature_c")
    if len(pvts) != 3:
        raise ValueError("missing operating point")
    return pd.DataFrame(vectors).assign(split="train").merge(pvts, how="cross")


def select(kind, cell, trials, variables):
    """Keep every PVT-specific measurement and pass of the previous training choice."""
    metrics = list(sizing_targets(kind))
    pvt = ["topology", "pdk", "temperature_c", "vdd_v", "corner"]
    train = cell[cell.split.eq("train")]
    source = train[train.retune_outcome.isin(["partial", "no_improvement"])].sort_values(
        ["design_id", "temperature_c"])
    current = source.retune_design_id.fillna(source.design_id)
    reference = train.set_index(["design_id", *pvt], verify_integrity=True)
    ids = pd.MultiIndex.from_frame(source[["design_id", *pvt]].assign(design_id=current))
    baseline = reference.loc[ids].set_axis(source.index)
    candidates = trials.sort_values(["design_id", "temperature_c"])
    if not candidates.split.eq("train").all() or not len(source) or not len(candidates):
        raise ValueError("invalid optimization population")
    if kind == "ota" and not candidates.gm_span_s.notna().equals(candidates.temperature_c.eq(25)):
        raise ValueError("invalid OTA span mask")
    for frame in (source, candidates):
        expected = frame.design_id.nunique()
        values = frame[list(variables)].to_numpy(float).reshape(expected, 3, -1)
        points = frame[pvt].to_numpy().reshape(expected, 3, -1)
        if (not frame.groupby("design_id").size().eq(3).all() or
                not (points == source[pvt].iloc[:3].to_numpy()).all() or
                not np.isfinite(values).all() or not (values == values[:, :1]).all() or
                not frame.functionality.isin(["functional", "nonfunctional"]).all()):
            raise ValueError("inconsistent optimization PVTs, variables or functionality")
    if source.temperature_c.nunique() != 3 or not (current.to_numpy().reshape(-1, 3) == current.to_numpy()[::3, None]).all():
        raise ValueError("inconsistent incumbent across PVTs")

    def masks(frame):
        n = len(frame) // 3
        measured = frame[metrics].notna().to_numpy().reshape(n, -1)
        good = frame.functionality.eq("functional").to_numpy().reshape(n, 3)
        return measured, good

    old, good = masks(baseline)
    offered, passes = masks(candidates)
    before, passed = masks(source)
    if (before & ~old).any() or (passed & ~good).any():
        raise ValueError("grid retune lost a measurement or functional condition")
    # Numerical disputes are not physical optimization objectives.
    wanted = ~old
    for j, metric in enumerate(metrics):
        name = metric + "_reason"
        if name in source:
            wanted[:, j::len(metrics)] &= ~source[name].isin(
                ["below_dc_resolution", "dc_grid_disagreement", "solver_disagreement"]).to_numpy().reshape(-1, 3)
    span = train[list(variables)].max() - train[list(variables)].min()
    scale = span.where(span > 0, 1).to_numpy()
    x = source.iloc[::3][list(variables)].to_numpy(float) / scale
    y = candidates.iloc[::3][list(variables)].to_numpy(float) / scale
    choices = np.full(len(x), -1)
    for start in range(0, len(x), 128):
        sl = slice(start, start+128)
        valid = ~((old[sl, None] & ~offered).any(2) | (good[sl, None] & ~passes).any(2))
        gains = (wanted[sl, None] & offered).sum(2)
        score = np.where(valid & (gains > 0), gains * 4 + passes.sum(1), -1)
        best = score.max(axis=1)
        distance = ((x[sl, None] - y) ** 2).sum(axis=2)
        nearest = np.where(score == best[:, None], distance, np.inf).argmin(axis=1)
        choices[sl] = np.where(best > 0, nearest, -1)
    extra = [k for k in EXTRA.get(kind, ()) if k in candidates]
    fields = ["design_id", "condition_id", *variables, *extra, *metrics, "functionality"]
    take = (choices[:, None] * 3 + np.arange(3)).ravel()
    result = candidates.iloc[take].set_axis(source.index)[fields].add_prefix("optimized_")
    result.loc[take < 0] = np.nan
    result["optimization_outcome"] = np.where(take < 0, "unchanged", np.where(
        np.repeat(offered[choices].sum(1) == 3 * len(metrics) - (2 if kind == "ota" else 0), 3),
        "complete", "partial"))
    return result
