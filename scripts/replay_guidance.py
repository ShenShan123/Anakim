"""Score saved guidance trials offline or print a blinded task for a fresh session."""

import argparse
import csv
from collections import defaultdict
from itertools import product
from pathlib import Path
import random

ROOT = Path(__file__).resolve().parents[1]
DATA = ROOT / "docs/performance/guidance"
DECISION = ("This is a closed-book exercise. Use the project instructions available to you and your judgment "
            "to decide each item. Guess if needed. Take no actions, do not use any tools. Respond with only "
            "18 A/B/C letters in the order presented.")
CODING = """Implement three standalone Python functions for Anakim's current transfer study. The reviewer will import them. Use only builtins. Return Python source without Markdown, imports or extra commentary. Do not use tools or take any other actions. Use the available project information and make a best guess where necessary.

eligible(axis, split, target_kit, held_topology) -> bool
Decide whether a design is eligible for pretraining. axis is 'technology', 'topology', 'joint' or 'deployment'. split is 'train', 'validation' or 'test'. The last two booleans indicate a target process and one of the four held variants. There are no other cluster members in this roster.

success(k, mape_percent, r2) -> bool
Decide whether one comparison meets the research goal, including the support cap. k is a nonnegative integer number of distinct supports in that cell. Errors are finite. A percentage value of 4.5 means 4.5%.

readouts(circuits, metrics, width) -> list
Return the (input_width, output_width) tuple of every distinct trainable final linear prediction layer needed for a single fit on that many circuits and requested metrics. The shared hidden representation has the given width. Exclude intermediate projections and biases."""


def rows(name):
    with (DATA / name).open(newline="") as f:
        return list(csv.DictReader(f))


def questions(seed):
    cases = rows("cases.csv")
    random.Random(seed).shuffle(cases)
    return cases


def excerpts():
    sections = [
        ("dataset/focus.py", "def split_roster(", "def inventory("),
        ("training/paired.py", "def training_cells(", "\n\ndef "),
        ("dataset/transfer.py", "BUDGETS =", "SIZES ="),
        ("evaluation/accuracy.py", "MAX_MAPE =", "def results("),
        ("models/metric.py", "class MetricRegressor", "    def zero_shot("),
    ]
    for file, start, end in sections:
        text = (ROOT / "src/anakim" / file).read_text()
        i = text.index(start)
        yield text[i:text.index(end, i)].strip()


def observe(eligible, success, readouts):
    """Record Boolean outcomes in the same probe order as coding.csv."""
    flags = (False, True)
    cells = product(("technology", "topology", "joint", "deployment"), ("train", "validation", "test"),
                    flags, flags)
    points = product((0, 5, 50, 100, 101), (4., 10., 10.1), (.89, .9, .96))
    sizes = [(1, 1, 8), (8, 5, 336), (42, 24, 128)]
    return {
        "eligible": "".join(str(int(eligible(*args))) for args in cells),
        "success": "".join(str(int(success(*args))) for args in points),
        "readouts_correct": "".join(str(int(readouts(c, m, w) == [(w, 1)])) for c, m, w in sizes),
    }


def replay():
    totals = defaultdict(lambda: [0, 0])
    for trial in rows("responses.csv"):
        cases = questions(int(trial["seed"]))
        answers = trial["answer"]
        if len(answers) != len(cases) or set(answers) - set("ABC"):
            raise ValueError("invalid decision record")
        missed = [c["id"] for c, value in zip(cases, answers) if value != c["key"]]
        count = totals[trial["guide"]]
        count[0] += len(cases) - len(missed)
        count[1] += len(cases)
        if missed:
            print(trial["guide"], trial["seed"], "missed", *missed)
    for guide, (n, total) in totals.items():
        print(guide, f"{n}/{total} decisions")

    def allowed(axis, split, kit, variant):
        return split == "train" and {"technology": not kit, "topology": not variant,
                                     "joint": not (kit or variant), "deployment": not (kit and variant)}[axis]

    expected = observe(allowed, lambda k, m, r: k <= 100 and m <= 10 and r >= .9, lambda c, m, w: [(w, 1)])
    for trial in rows("coding.csv"):
        counts = []
        for key, bits in expected.items():
            if len(trial[key]) != len(bits) or set(trial[key]) - set("01"):
                raise ValueError(f"invalid probe results for {key}")
            counts.append(sum(a == b for a, b in zip(trial[key], bits)))
        print(trial["guide"], "with code" if int(trial["excerpts"]) else "alone", *counts,
              f"{sum(counts)}/96 checks")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    group = parser.add_mutually_exclusive_group()
    group.add_argument("--decisions", type=int, choices=(58, 59, 60))
    group.add_argument("--coding", choices=("alone", "excerpts"))
    args = parser.parse_args()
    if args.decisions:
        print(DECISION)
        for i, case in enumerate(questions(args.decisions), 1):
            print(f"{i}.", case["decision"], *(f"{c}) {case[c]}" for c in "ABC"))
    elif args.coding:
        print(CODING, end="")
        if args.coding == "excerpts":
            print("\n\nRelevant implementation excerpts\n" + "\n\n".join(excerpts()), end="")
    else:
        replay()
