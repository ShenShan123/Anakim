"""Isolate transient order discrepancies while retaining both original attempts."""

from pathlib import Path

from anakim.dataset.ota import rows_for
from anakim.dataset.release import read
from anakim.design.transient import measure_names
from anakim.performance.transient import agrees, metrics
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
    for i in subset:
        independent = single if i == control else replay(f"single-{i}", [i])
        if not all(agrees(kind, vd, isolated["results"][str(i)], a["results"][str(i)])
                   for a in (reversed_batch, independent)):
            raise ValueError(f"{label}: isolated sweep disagrees at {i}")
    observations = []
    for i in rows:
        accepted = isolated if i in bad else primary
        result = metrics(kind, accepted["results"][str(i)], vd)
        observations.append(dict(ids[i], row_id=i, artifact=accepted["artifact"], status="completed", **result))
    return dict(observations=observations, attempts=attempts, rejected_row_ids=bad)
