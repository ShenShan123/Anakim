"""Rebuild the pilot in isolation, leaving the released tables and evidence untouched."""

from collections import defaultdict
import csv
import math
import re
from pathlib import Path
from tempfile import TemporaryDirectory

from anakim.dataset.ota import key, ota_template
from anakim.dataset.phase1 import check_files, publish, verify
from anakim.dataset.release import read, release
from anakim.design.transient import load_circuit, render_dut
from anakim.pdk.catalog import digest
from anakim.simulation.sweep import measurements, render_sweep


def audit_pilot(work: Path, version: str) -> dict:
    folder = work / "data/releases" / version
    manifest = verify(folder)
    ota, tran = manifest["ota_run"], manifest["transient_run"]
    with TemporaryDirectory() as tmp:
        scratch = Path(tmp)
        (scratch / "data/releases").mkdir(parents=True)
        for source in ("runs", "data/sources", "data/design", "data/pdk", "data/topology", "data/performance"):
            (scratch / source).symlink_to(work / source, target_is_directory=True)
        for run in (ota, "ota-dc-v1"):
            original = folder.parent / run
            if run != ota and not original.exists():
                continue
            check_files(work, read(original / "manifest.json"))
            rebuilt = release(scratch, run)
            check_pilot_evidence(work, run, ["ota"])
            for filename in ("observations.csv", "device_curves.csv", "splits.json"):
                # The four-process export used CRLF.
                if (original / filename).read_text() != (rebuilt / filename).read_text():
                    raise ValueError(f"raw replay mismatch in {run}/{filename}")
        rebuilt = publish(scratch, ota, tran, version)
        check_pilot_evidence(work, tran, [k for k in manifest["classes"] if k != "ota"])
        if read(rebuilt / "manifest.json") != manifest:
            raise ValueError("published manifest or table hashes disagree with HSPICE evidence")
    return manifest


def audit_rc(work: Path, run: str) -> list[dict]:
    """Reconcile all three analytic RC cases in both sweep orders and as singles."""
    attempts = read(work / "runs/experiments" / run / "rc.json")
    values = {1: (1000, 1e-12), 2: (2000, 1e-12), 3: (2000, 2e-12)}
    if [a["row_ids"] for a in attempts] != [[1], [2], [3], [1, 2, 3], [3, 2, 1]]:
        raise ValueError(f"{run}: incomplete RC checks")
    for a in attempts:
        path = work / a["artifact"]
        rows = {i: dict(zip(("rval", "cval"), values[i])) for i in a["row_ids"]}
        raw = measurements((path / "result.ma0").read_text(), rows, ["mag100"], 25)
        if (a["status"] != "completed" or path.parent != work / "runs/hspice" / run
                or read(path / "attempt.json") != a or digest(path / "deck.sp") != a["deck_sha256"]):
            raise ValueError(f"invalid RC evidence at {path}")
        for i, result in raw.items():
            r, c = values[i]
            exact = 1 / math.hypot(1, 2*math.pi*1e8*r*c)
            if result != a["results"][str(i)] or abs(result["mag100"] - exact) > 1e-6:
                raise ValueError(f"RC check failed at {path}")
    return attempts


def check_replays(work: Path, payload: dict, designs: dict, point: dict, template: str,
                  discard: int | None = None) -> None:
    """Require a real reversed sweep and an independent training row for each batch."""
    groups = defaultdict(lambda: defaultdict(list))
    for attempt in payload["attempts"]:
        path = work / attempt["artifact"]
        match = re.fullmatch(r"(.+)-(batch|reverse|single-\d+)(?:-[ab])*", path.name)
        if not match:
            raise ValueError(f"unknown sweep role {path}")
        if attempt["status"] != "completed":
            continue
        with (path / "rows.csv").open(newline="") as stream:
            rows = list(csv.DictReader(stream))
        expected = {int(r["row_id"]): designs[r["design_id"]]["parameters"] for r in rows}
        text = (path / "deck.sp").read_text()
        if (not text.endswith(render_sweep(template, expected))
                or f"\n.temp {point['temperature_c']}\n.param vd={point['vdd_v']}\n" not in text):
            raise ValueError(f"wrong circuit, sweep or PVT in {path}")
        log = (path / "result.lis").read_text(errors="replace")
        if ("job concluded" not in log or "**error**" in log
                or [s.strip() for s in log.splitlines() if "warning" in s.lower()] != attempt["warnings"]):
            raise ValueError(f"changed solver log in {path}")
        role = match[2].split("-")[0]
        groups[match[1]][role].extend((int(r["row_id"]), r["design_id"]) for r in rows)
    accepted = {o["design_id"]: o for o in payload["observations"]}
    rejected = payload.get("rejected_row_ids", [])
    paired = set(payload.get("paired_row_ids", []))
    confirmed = set(payload.get("confirmed_row_ids", []))
    if not (paired | confirmed).issubset(rejected):
        raise ValueError("paired replay must follow a disputed row")
    for name, variants in groups.items():
        order = variants["batch"]
        training = [(i, did) for i, did in order if designs[did]["split"] == "train"]
        if not training or variants["reverse"] != order[::-1]:
            raise ValueError(f"missing or misordered reversal at {name}")
        reference = training[0]
        if "gm_s" in accepted[reference[1]]:
            reference = min(training, key=lambda r: abs(accepted[r[1]]["gm_s"] - 1e-6))
        pair = re.fullmatch(r"(.+)-isolated-(pair|confirm)-(\d+)", name)
        isolated = name.endswith("-isolated")
        if pair:
            rid = int(pair[3])
            original = groups[pair[1]]
            alternate = pair[2] == "confirm"
            controls = [r for r in original["batch"] if r[0] not in rejected and designs[r[1]]["split"] == "train"]
            index = int(alternate)
            if (rid not in (confirmed if alternate else paired) or len(order) != 2 or order[1][0] != rid
                    or order[:1] != controls[index:index+1] or variants["single"] != (order[1:] if alternate else [])):
                raise ValueError(f"incorrect paired control or row at {name}")
        if isolated and ([i for i, _ in order[1:]] != rejected or variants["single"] != order[1:]):
            raise ValueError(f"incomplete independent recovery at {name}")
        references = [reference]
        if reference[0] == discard:
            if len(training) < 2:
                raise ValueError("missing alternate training control")
            references.append(training[1])
        if not pair and not isolated and variants["single"] != references:
            raise ValueError(f"wrong independent check at {name}")
        for i, did in order:
            obs = accepted[did]
            primary = pair[1] if pair else name.removesuffix("-isolated")
            if i in confirmed:
                primary += f"-isolated-confirm-{i}"
            elif i in rejected:
                primary += f"-isolated-pair-{i}" if i in paired else "-isolated"
            if obs["row_id"] != i or not Path(obs["artifact"]).name.startswith(primary + "-batch"):
                raise ValueError(f"incorrect accepted batch at {name}")


def check_pilot_evidence(work: Path, run: str, kinds: list[str]) -> None:
    src = work / "data/sources" / run
    perf = work / "data/performance" / run
    models = read(work / "data/pdk" / run / "catalog.json")
    designs = {d["design_id"]: d for d in read(work / "data/design" / run / "designs.json")}
    audit_rc(work, run)
    if kinds == ["ota"]:
        dut, bench = [(src / "circuits/ota/ota_5t" / name).read_text() for name in ("dut.sp", "tb_dc.sp")]
        templates = {p: ota_template(model, dut, bench) for p, model in models.items() if "geometry" in model}
    else:
        config = read(src / "configs/spaces/transient.json")
        templates = {}
        for kind in kinds:
            graph, dut, bench = load_circuit(src, kind, config)
            for p, model in models.items():
                templates[p, key(bench)] = render_dut(dut, graph, model) + bench
    for point in read(perf / "conditions.json"):
        p = point["pdk"]
        template = templates[p] if kinds == ["ota"] else templates[p, point["testbench_rev"]]
        check_replays(work, read(perf / f"{point['condition_id']}.json"), designs, point, template)
