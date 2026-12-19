"""HSPICE DC batches with independent checks and bounded recovery."""

from pathlib import Path

from anakim.dataset.ota import device_template, rows_for
from anakim.design.transient import measure_names
from anakim.performance import transient
from anakim.performance.ota import compare_ota, ota_metrics
from anakim.simulation.qualification import write_json
from anakim.simulation.sweep import Row, render_sweep, simulate


def curves(directory: Path, pdk: dict, sizes: list[int], point: dict,
           header: str, probe: str) -> dict:
    """Characterize every legal pilot size independently of circuit outcomes."""
    template = device_template(dict(pdk, probe_size="sz"), probe)
    template = template.replace(".param rid=1", ".DATA candidates rid sz\n.ENDDATA")
    template = template.replace(".dc Vstep 0 1 0.25", ".dc Vstep 0 1 0.25 SWEEP DATA=candidates")
    rows = {i: {"sz": size} for i, size in enumerate(sizes, 1)}
    keys = [f"{kind}{i}" for kind in "np" for i in range(5)]
    deck = header + render_sweep(template, rows)
    attempt = simulate(directory, "hspice", deck, rows, keys, point["temperature_c"], "dc", {})
    write_json(directory / "attempt.json", attempt)
    if attempt["status"] != "completed":
        raise RuntimeError(f"device check failed in {directory}")
    vdd = point["vdd_v"]
    table = []
    for rid, values in attempt["results"].items():
        for kind, model in pdk["models"].items():
            currents = [values[f"{kind[0]}{i}"] for i in range(5)]
            if currents[-1] <= 0 or any(a >= b for a, b in zip(currents, currents[1:])):
                raise ValueError(f"invalid {kind} curve for {rows[rid]} in {directory}: {currents}")
            table.append({"row_id": rid, "model": model, "size": rows[rid]["sz"], "id_a": currents})
    return {"condition_id": point["condition_id"], "size_unit": pdk["size_unit"],
            "length_nm": pdk["length_nm"], "abs_vds_v": vdd / 2, "vbs_v": 0,
            "abs_vgs_v": [vdd * i / 4 for i in range(5)], "curves": table, "attempt": attempt}


def measure(directory: Path, label: str, template: str, designs: list[dict], point: dict,
            kind: str = "ota") -> dict:
    """Accept one primary row after reversal and a representative independent replay."""
    is_dc = kind == "ota"
    analysis = "dc" if is_dc else "tran"
    fields = ["i_lo", "i_hi", "i_vdd"] if is_dc else measure_names(template)
    vd = point["vdd_v"]
    rows = rows_for(designs)
    ids = {i: {"condition_id": point["condition_id"], "design_id": d["design_id"]}
           for i, d in enumerate(designs, 1)}
    attempts = []

    def run(batch: str, subset: dict[int, Row]) -> dict:
        path = directory / f"{label}-{batch}"
        attempt = simulate(path, "hspice", render_sweep(template, subset), subset,
                           fields, point["temperature_c"], analysis, ids)
        write_json(path / "attempt.json", attempt)
        attempts.append(attempt)
        return attempt

    def recover(batch: str, subset: dict[int, Row]) -> dict[int, dict]:
        attempt = run(batch, subset)
        if attempt["status"] == "completed":
            return dict.fromkeys(subset, attempt)
        if len(subset) == 1 or len(attempts) >= 20:
            raise RuntimeError(f"unresolved rows in {attempt['artifact']}")
        items = list(subset.items())
        mid = len(items) // 2
        return (recover(batch + "-a", dict(items[:mid]))
                | recover(batch + "-b", dict(items[mid:])))

    primary = recover("batch", rows)
    reverse = recover("reverse", dict(reversed(rows.items())))
    # For DC use the closest training margin, for transients a fixed training row.
    train = [i for i, d in enumerate(designs, 1) if d["split"] == "train"]
    audit = train[0]
    if is_dc:
        audit = min(train, key=lambda i: abs(ota_metrics(primary[i]["results"][i], vd)["gm_s"] - 1e-6))
    single = recover(f"single-{audit}", {audit: rows[audit]})
    observations = []
    for rid, attempt in primary.items():
        values = attempt["results"][rid]
        checks = [reverse[rid]]
        if rid == audit:
            checks.append(single[rid])
        for other in checks:
            replay = other["results"][rid]
            if not (compare_ota(values, replay) if is_dc else transient.agrees(kind, vd, values, replay)):
                raise ValueError(f"measurement disagreement {attempt['artifact']} {other['artifact']} row {rid}")
        result = ota_metrics(values, vd) if is_dc else transient.metrics(kind, values, vd)
        observations.append(dict(ids[rid], row_id=rid, artifact=attempt["artifact"], status="completed",
                                 **result))
    return {"attempts": attempts, "observations": observations}
