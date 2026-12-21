"""Isolate transient order discrepancies while retaining both original attempts."""

from pathlib import Path

from anakim.dataset.ota import rows_for
from anakim.dataset.release import read
from anakim.design.transient import measure_names
from anakim.performance.interfaces import agrees, metrics
from anakim.simulation.qualification import write_json
from anakim.simulation.sweep import render_sweep, simulate


def recover_transient(folder: Path, label: str, template: str, designs: list[dict],
                      point: dict, kind: str) -> dict:
    """Repeat only disputed rows plus the original training control, then check each alone."""
    control = next(i for i, d in enumerate(designs, 1) if d["split"] == "train")
    attempts = [read(folder / f"{label}-{role}" / "attempt.json")
                for role in ("batch", "reverse", f"single-{control}")]
    if any(a["status"] != "completed" for a in attempts):
        raise ValueError(f"{label}: incomplete original attempts")
    primary, reverse, single = attempts
    vd = point["vdd_v"]
    rows = rows_for(designs)
    ids = {i: {"condition_id": point["condition_id"], "design_id": d["design_id"]}
           for i, d in enumerate(designs, 1)}
    bad = [i for i in rows if not agrees(kind, vd, primary["results"][str(i)], reverse["results"][str(i)])]
    if not bad or control in bad or not agrees(kind, vd, primary["results"][str(control)],
                                                single["results"][str(control)]):
        raise ValueError(f"{label}: cannot isolate discrepancies from the training control")

    def replay(role: str, indices: list[int]) -> dict:
        path = folder / f"{label}-isolated-{role}"
        params = {i: rows[i] for i in indices}
        deck = render_sweep(template, params)
        if (path / "attempt.json").exists():
            result = read(path / "attempt.json")
            if (path / "deck.sp").read_text() != deck:
                raise ValueError(f"changed replay deck at {path}")
        else:
            result = simulate(path, "hspice", deck, params, measure_names(template),
                              point["temperature_c"], "tran", ids)
            write_json(path / "attempt.json", result)
            result = read(path / "attempt.json")
        if result["status"] != "completed":
            raise RuntimeError(f"unresolved replay at {path}")
        attempts.append(result)
        return result

    subset = [control, *bad]
    isolated = replay("batch", subset)
    reversed_batch = replay("reverse", subset[::-1])
    accepted = dict.fromkeys(bad, isolated)
    paired = []
    confirmed = []

    def matches(i: int, a: dict, b: dict) -> bool:
        return agrees(kind, vd, a["results"][str(i)], b["results"][str(i)])

    for i in subset:
        independent = single if i == control else replay(f"single-{i}", [i])
        stable = all(matches(i, isolated, a) for a in (reversed_batch, independent))
        if not stable:
            if i == control:
                raise ValueError(f"{label}: unstable training control")
            # The reduced sweep can still change pivoting between rows.
            pair = replay(f"pair-{i}-batch", [control, i])
            reverse_pair = replay(f"pair-{i}-reverse", [i, control])
            stable = all(matches(i, pair, a) for a in (reverse_pair, independent))
            accepted[i] = pair
            paired.append(i)
        if i == control:
            continue
        if not stable or not any(matches(i, accepted[i], a) for a in (primary, reverse)):
            # Use the next undisputed training row and a second fresh standalone run.
            other = next((j for j in rows if j != control and j not in bad and designs[j-1]["split"] == "train"), None)
            if other is None:
                raise ValueError(f"{label}: no independent second training control")
            confirm = replay(f"confirm-{i}-batch", [other, i])
            backwards = replay(f"confirm-{i}-reverse", [i, other])
            repeat = replay(f"confirm-{i}-single-{i}", [i])
            if not all(matches(i, confirm, a) for a in (backwards, independent, repeat)):
                raise ValueError(f"{label}: unresolved independent checks at {i}")
            accepted[i] = confirm
            confirmed.append(i)
    observations = []
    for i in rows:
        source = accepted.get(i, primary)
        result = metrics(kind, source["results"][str(i)], vd)
        observations.append(dict(ids[i], row_id=i, artifact=source["artifact"], status="completed", **result))
    return dict(observations=observations, attempts=attempts, rejected_row_ids=bad, paired_row_ids=paired,
                confirmed_row_ids=confirmed)
