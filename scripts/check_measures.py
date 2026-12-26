"""Check HSPICE measurements of loop margins, impedance, noise and settling against analytic values."""

import argparse
import math
import os
from pathlib import Path
import re
import sys

import numpy as np

REPO = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(REPO / "src"))

from anakim.simulation.performance import optional
from anakim.simulation.sweep import simulate

KT = 1.380649e-23 * 300.15


def pole_margin(gain: float, poles: int) -> float:
    return 180 - poles * math.degrees(math.atan(math.sqrt(gain ** (2 / poles) - 1)))


def peak_loop() -> tuple[float, float, float]:
    """Phase margins at the first and last unity crossing and gain in dB at 180 degrees, for loop_peak.sp."""
    x = np.geomspace(1e4, 1e6, 2_000_001)
    loop = 100 / (1 + 1j * x / 1e3) / (1 + 1j * x / 5e6 - (x / 5e5) ** 2)
    phase = 180 + np.degrees(np.unwrap(np.angle(loop)))
    unity = np.flatnonzero(np.diff(np.abs(loop) > 1))
    return phase[unity[0]], phase[unity[-1]], 20 * math.log10(abs(loop[np.argmax(phase < 0)]))


FIRST, LAST, CROSS = peak_loop()
PORT_CHECKS = []
for label, frequency in (("1k", 1e3), ("1meg", 1e6)):
    attenuation = math.hypot(1., 2 * math.pi * frequency * 5000 * 200e-12)
    PORT_CHECKS.extend([("z" + label, 5000 / attenuation, 1e-4),
                        ("noise" + label, math.sqrt(4 * KT * 5000) / attenuation, 1e-3)])
# Fixture, analysis, temperature, then (field, expected value, relative tolerance).
FIXTURES = (
    ("loaded_port", "ac", 27, PORT_CHECKS),
    ("loop_margin", "ac", 25, (("phase", pole_margin(100, 1), 1e-3), ("unity", 1e3 * math.sqrt(1e4 - 1), 2e-3),
                               ("dc_db", 40., 1e-4))),
    ("loop_wrap", "ac", 25, (("phase", pole_margin(20, 4), 2e-3), ("cross_db", 20 * math.log10(5), 5e-3))),
    ("loop_six", "ac", 25, (("phase", pole_margin(1e5, 6), 2e-3), ("cross_db", 20 * math.log10(1e5 * 0.75 ** 3), 5e-3))),
    # At 48 points per decade the sharp peak reads 1 dB low.
    ("loop_peak", "ac", 25, (("first", FIRST, 1e-3), ("phase", LAST, 5e-3), ("cross_db", CROSS, .2))),
    ("noise_rc", "ac", 27, (("spot", math.sqrt(4 * KT * 1e4), 1e-3), ("power", KT / 1e-12, 2e-2))),
    ("settle_rc", "tran", 25, (("below", 10.0005e-9 + 10e-9 * math.log(100), 1e-2),
                               ("sample", 1 - math.exp(-0.99995), 2e-3))),
)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--run-id", required=True)
    args = parser.parse_args()
    folder = Path(os.getenv("ANAKIM_WORKDIR") or REPO).resolve() / "runs/hspice" / args.run_id
    failures = 0
    for name, analysis, temp, checks in FIXTURES:
        title, body = (REPO / f"circuits/smoke/{name}.sp").read_text().split("\n", 1)
        deck = f"{title}\n.option measdgt=10 measfail=1\n{body}"
        fields = re.findall(r"^\.measure \w+ (\w+)", body, re.MULTILINE)[1:]
        attempt = simulate(folder / name, "hspice", deck, {1: {}}, fields, temp, analysis, {}, optional(deck))
        for field, expected, tolerance in checks:
            value = attempt.get("results", {}).get(1, {}).get(field, math.nan)
            ok = math.isclose(value, expected, rel_tol=tolerance)
            failures += not ok
            print(f"{name:12s} {field:7s} measured {value:.6g} expected {expected:.6g} {'pass' if ok else 'FAIL'}")
    if failures:
        raise SystemExit(f"{failures} fixture checks failed")


if __name__ == "__main__":
    main()
