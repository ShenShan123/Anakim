"""Load the unified circuit dataset or replay a frozen source export."""

from anakim.dataset.phases import Samples
from anakim.dataset.unified import Dataset

__all__ = ["Dataset", "Samples", "load_samples", "observations"]


def load_samples(category, *, root=None, split=None, joint_source=False, **filters):
    """Use the unified catalog by default. Explicit historical filters replay their original export."""
    if split is not None or joint_source:
        from anakim.dataset.phases import load_samples as historical
        return historical(category, root=root, split=split, joint_source=joint_source, **filters)
    return Dataset(root=root).samples(category, **filters)


def observations(phase, category=None, root=None):
    """Stream a unified category or, with an explicit phase, its frozen source rows."""
    if category is None:
        return Dataset(root=root).rows(phase)
    return Dataset(phase, root).rows(category)
