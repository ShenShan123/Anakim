"""Small reference sweeps. Each subprocess gets a fresh artifact directory."""

import csv
from contextlib import contextmanager
import hashlib
import math
import os
from pathlib import Path
import re
import shutil
import signal
import subprocess
from threading import Lock
import time

Row = dict[str, float]

# Reuse only libraries compiled by this runner during the current invocation.
_compiled: dict[str, Path] = {}
_compile_lock = Lock()


@contextmanager
def exclusive(path):
    """Release an interprocess file lock on close, including when the worker exits unexpectedly."""
    with path.open("a") as lock:
        if os.name == "nt":
            import msvcrt
            lock.seek(0)
            msvcrt.locking(lock.fileno(), msvcrt.LK_LOCK, 1)
        else:
            import fcntl
            fcntl.flock(lock, fcntl.LOCK_EX)
        yield


def run_simulator(command, *, cwd, stdout, timeout):
    """Apply the time limit to the launcher and its simulator workers together."""
    if os.name != "posix":
        subprocess.run(command, cwd=cwd, stdout=stdout, stderr=subprocess.STDOUT, timeout=timeout, check=True)
        return
    with subprocess.Popen(command, cwd=cwd, stdout=stdout, stderr=subprocess.STDOUT, start_new_session=True) as job:
        try:
            code = job.wait(timeout=timeout)
        except subprocess.TimeoutExpired:
            # HSPICE's launcher starts a separate process that can keep the license after its parent exits.
            try:
                os.killpg(job.pid, signal.SIGKILL)
            except ProcessLookupError:
                pass
            raise
        if code:
            raise subprocess.CalledProcessError(code, command)


def invoke(command: list[str], directory: Path, deck: str, timeout: float = 600) -> None:
    def run() -> None:
        with (directory / "console.log").open("w") as console:
            run_simulator(command, cwd=directory, stdout=console, timeout=timeout)

    hdl = re.search(r"^\.hdl .+$", deck, re.MULTILINE)
    if command[0] == "hspice" and hdl:
        target = directory / "result.pvadir"
        with _compile_lock:
            previous = _compiled.get(hdl[0])
            if previous is None:
                run()
                if target.is_dir():
                    _compiled[hdl[0]] = target
                return
            shutil.copytree(previous, target)
    run()


def variants(rows: dict[int, Row]) -> dict[str, dict[int, Row]]:
    return {
        **{f"single-{rid}": {rid: row} for rid, row in rows.items()},
        "batch": rows,
        "reverse": dict(reversed(rows.items())),
    }


def render_sweep(template: str, rows: dict[int, Row]) -> str:
    """Replace a candidates table, or remove the sweep entirely for one row."""
    start, body = template.split(".DATA candidates rid ")
    header, tail = body.split("\n", 1)
    _, end = tail.split(".ENDDATA")
    fields = header.split()
    if len(rows) == 1:
        rid, row = next(iter(rows.items()))
        values = " ".join(f"{key}={row[key]}" for key in fields)
        return start + f".PARAM rid={rid} {values}" + end.replace(" SWEEP DATA=candidates", "")
    table = [f".DATA candidates rid {header}"]
    for rid, row in rows.items():
        table.append(" ".join([str(rid), *(str(row[key]) for key in fields)]))
    return start + "\n".join(table) + "\n.ENDDATA" + end


def measurements(raw: str, expected: dict[int, Row], metrics: list[str], temp: int | None,
                 optional: tuple[str, ...] = ()) -> dict[int, Row]:
    """HSPICE wraps a logical row across lines. FineSim emits one line per row.

    Pass temp=None for a bench that sweeps temperature, which leaves no temper column."""
    tokens = " ".join(raw.lower().splitlines()[2:]).split()
    width = tokens.index("alter#") + 1
    header = tokens[:width]
    if len(set(header)) != width or not {"row_id", *metrics} <= set(header) or ("temper" in header) != (temp is not None):
        raise ValueError(f"invalid measurement header {header}")
    if len(tokens) % width:
        raise ValueError("truncated measurement file")
    results = {}
    for offset in range(width, len(tokens), width):
        # Only explicit failed threshold measurements can be absent. Never relax row checks.
        record = {key: float(value) for key, value in zip(header, tokens[offset:offset + width])
                  if not (value == "failed" and key in optional and key in metrics)}
        if not all(map(math.isfinite, record.values())):
            raise ValueError(f"non-finite output {record}")
        rid = int(record["row_id"])
        if rid not in expected or rid in results or record["row_id"] != rid:
            raise ValueError(f"unexpected or duplicate row {record['row_id']}")
        if temp is not None and record["temper"] != temp:
            raise ValueError(f"wrong temperature for row {rid}")
        if len(expected) > 1:
            for key, value in {"rid": rid, **expected[rid]}.items():
                if not math.isclose(record[key], value, rel_tol=1e-8):
                    raise ValueError(f"wrong {key} for row {rid}")
        results[rid] = {key: record[key] for key in metrics if key in record}
    if results.keys() != expected.keys():
        raise ValueError(f"missing rows {expected.keys() - results.keys()}")
    return results


def simulate(directory: Path, engine: str, deck: str, rows: dict[int, Row],
             metrics: list[str], temp: int | None, analysis: str, identities: dict[int, dict],
             optional: tuple[str, ...] = (), *, timeout: float | None = None) -> dict:
    """Retain raw evidence even if the simulator fails or the row map is invalid."""
    directory.mkdir(parents=True, exist_ok=False)
    (directory / "deck.sp").write_text(deck)
    with (directory / "rows.csv").open("w", newline="") as stream:
        writer = csv.writer(stream)
        fields = list(next(iter(rows.values())))
        writer.writerow(["run_id", "batch_id", "row_id", "design_id", "condition_id", *fields])
        for rid, row in rows.items():
            ids = identities.get(rid, {})
            writer.writerow([directory.parent.name, directory.name, rid, ids.get("design_id"),
                             ids.get("condition_id"), *(row[key] for key in fields)])
    commands = {
        "hspice": ["hspice", "-i", "deck.sp", "-o", "result"],
        "finesim": ["finesim", "-spice", "-out", "result", "deck.sp"],
        "ngspice": ["ngspice", "-n", "-b", "deck.sp"],
    }
    attempt = {"engine": engine, "command": commands[engine], "analysis": analysis,
               "row_ids": list(rows), "deck_sha256": hashlib.sha256(deck.encode()).hexdigest(),
               "artifact": "/".join(directory.parts[-4:]), "status": "failed"}
    start = time.monotonic()
    try:
        # Oscillating designs can need tens of seconds each at the tightest error control.
        invoke(commands[engine], directory, deck, timeout if timeout is not None else 600 + 30 * len(rows))
        if engine == "ngspice":
            raw = (directory / "console.log").read_text()
            version = subprocess.check_output(["ngspice", "--version"], text=True, timeout=10)
            build = re.search(r"ngspice-[\w.]+", version)
            actual = re.search(r"Doing analysis at TEMP = (\S+)", raw)
            if not build or not actual or float(actual[1]) != temp:
                raise ValueError("missing ngspice build or wrong temperature")
            attempt["version"] = build[0]
            values = {}
            for key in ["row_id", *metrics]:
                value, = re.findall(rf"^{key}\s*=\s*(\S+)", raw, re.MULTILINE)
                values[key] = float(value)
            if values.pop("row_id") != 1 or not all(map(math.isfinite, values.values())):
                raise ValueError("invalid ngspice probe")
            attempt["results"] = {1: values}
        else:
            is_hspice = engine == "hspice"
            log = (directory / ("result.lis" if is_hspice else "result.log")).read_text(errors="replace")
            attempt["warnings"] = [line.strip() for line in log.splitlines() if "warning" in line.lower()]
            if is_hspice and ("job concluded" not in log or "**error**" in log):
                raise ValueError("HSPICE did not conclude cleanly")
            if not is_hspice and ("FineSim Successfully Completed" not in log or
                                  not re.search(r'finesim_mode\s*=\s*"spice"', log)):
                raise ValueError("FineSim did not complete in SPICE mode")
            suffix = {"ac": "ma0", "tran": "mt0", "dc": "ms0" if is_hspice else "md0"}[analysis]
            raw = (directory / f"result.{suffix}").read_text()
            build = re.search(r"VERSION='([^']+)'", raw)
            if not build:
                raise ValueError("missing simulator version")
            attempt["version"] = build[1]
            attempt["results"] = measurements(raw, rows, metrics, temp, optional)
        attempt["status"] = "completed"
    except subprocess.TimeoutExpired:
        attempt["status"] = "timeout"
    except (OSError, subprocess.CalledProcessError, ValueError, KeyError) as exc:
        attempt["error"] = str(exc)
    attempt["elapsed_s"] = round(time.monotonic() - start, 3)
    return attempt
