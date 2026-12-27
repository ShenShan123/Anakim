"""Lossless compression of repeated GNN messages and topology-free device bindings."""

from dataclasses import replace

import numpy as np

from anakim.dataset.endpoints import WIDTHS


def bindings(graph):
    return tuple((v.get("model"), v.get("size"), v.get("multiplicity")) for v in graph["instances"].values())


def compact_graph(graph, keys):
    """Factor the fixed device -> net -> device computation before batching.

    Nodes with identical inputs to the net linear layer produce identical messages
    for *any* weights. Devices can then share work if their typed neighborhoods
    and sizing bindings also match. Counts restore the original sum and divisor.
    """
    types, pins, ports = graph
    d, r, n = pins.shape
    if len(keys) != d or not (types.sum(-1) == 1).all():
        raise ValueError("misaligned device bindings")
    i, role, net = np.nonzero(pins)
    messages = np.zeros((n, r, types.shape[1]), np.float32)
    np.add.at(messages, (net, role), types[i])
    inputs = np.concatenate((messages.reshape(n, -1), ports), axis=1)
    _, first, inverse = np.unique(inputs, axis=0, return_index=True, return_inverse=True)
    edges = np.zeros((d, r, len(first)), np.float32)
    np.add.at(edges, (i, role, inverse.reshape(-1)[net]), 1.)
    groups = {}
    indices, counts = [], []
    for j, key in enumerate(keys):
        signature = (key, types[j].tobytes(), edges[j].tobytes())
        if signature not in groups:
            groups[signature] = len(indices)
            indices.append(j)
            counts.append(0)
        counts[groups[signature]] += 1
    result = (types[indices], edges[indices], np.asarray(counts, np.float32),
              messages[first], ports[first])
    return result, np.array(indices)


# Largest number of unique (polarity, width parameter, multiplicity) bindings
# in the 202 six-process topologies. The mask is the MOS flag in column 2.
BINDINGS = 7
BINDING_DIM = 8 + 2 + len(WIDTHS)


def tabular_devices(devices, keys):
    """One row per instantiated MOS binding. Keep actual drawn size and multiplicity."""
    positions = {key: i for i, key in enumerate(keys) if key[0] is not None}
    if len(positions) > BINDINGS:
        raise ValueError("too many device bindings")
    result = np.zeros((*devices.shape[:2], BINDINGS, BINDING_DIM), np.float32)
    for j, key in enumerate(sorted(positions, key=str)):
        polarity, field, _ = key
        result[:, :, j, :8] = devices[:, :, positions[key]]
        result[:, :, j, 8 + ("nmos", "pmos").index(polarity)] = 1
        result[:, :, j, 10 + WIDTHS.index(field)] = 1
    return result


def convert(cell, graph, method):
    keys = bindings(graph)
    if method in ("graph", "scalar"):
        static, indices = compact_graph(cell.graph, keys)
        return replace(cell, graph=static, devices=cell.devices[:, :, indices])
    return replace(cell, graph=(), devices=tabular_devices(cell.devices, keys))
