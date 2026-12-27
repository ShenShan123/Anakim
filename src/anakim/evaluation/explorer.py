"""Package the six-width ASAP7 test results for offline exploration."""

import json
from math import isfinite

from anakim.training.endpoints import ANCHOR, WIDTHS
from anakim.training.scaling import STEPS


def explorer(template, cells, tops, categories, summary):
    models = [f"{m}{w}" for w in WIDTHS for m in ("graph", "tokens", "scratch")]
    data = {"widths": WIDTHS, "defaultWidth": ANCHOR}
    for budget in (0, 5, 10):
        columns = models + (["tabpfn0", "gp0", "trees0", "mean0"] if budget else [])

        def select(frame):
            full = frame.width.isin(WIDTHS) & (frame.steps == STEPS) & frame["transform"].eq("signed_log")
            selected = frame[(frame.split == "test") & (frame.support == budget) & (full | frame.width.eq(0))]
            return selected.assign(key=selected.method + selected.width.astype(str))

        def values(row):
            return [float(f"{x:.8g}") if isfinite(x) else None for x in row]

        def aggregates(frame, index):
            rows = select(frame)
            rows = rows[rows.targets.eq("all")]
            info = rows[rows.key.eq(f"graph{ANCHOR}")].set_index(index)
            ratios = rows.pivot(index=index, columns="key", values="relative_mae")[columns]
            return {name: dict(queries=int(r.queries), measured=int(r.measured), missing=int(r.missing),
                               included=int(r.included), metrics=int(r.metrics), values=values(ratios.loc[name]))
                    for name, r in info.sort_index().iterrows()}

        selected = select(cells)
        owners = selected.set_index("topology").category.to_dict()
        table = selected.copy()
        table.loc[table.scored.ne(table.measured), ["mae", "worst_pvt"]] = float("nan")
        scores = table.pivot(index=["topology", "metric", "unit", "measured"], columns="key",
                             values=["mae", "worst_pvt"])
        metrics = {}
        for (top, name, unit, n), row in scores.iterrows():
            metrics.setdefault(top, {})[name] = dict(unit=unit, measured=int(n), mae=values(row.mae[columns]),
                                                     worst=values(row.worst_pvt[columns]))
        data[budget] = dict(total=aggregates(summary, "report")["asap7"], categories=aggregates(categories, "category"),
                            topologies=aggregates(tops, "topology"), owners=owners, metrics=metrics)
    payload = json.dumps(data, allow_nan=False, separators=(",", ":")).replace("<", r"\u003c")
    return template.replace("__RESULTS__", payload)
