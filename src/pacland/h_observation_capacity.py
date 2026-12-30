"""General observation-capacity engine.

For an observation family O = {O_i : W -> Image_i} and a target T : W -> Target, compute the
joint kernel K = ∩ ker(O_i) and its target image T(K). This is the residual target subgroup: the
target readings that are consistent with every observation but not pinned down by them. Exact
finite-image computation; no universal-H claim.

The concrete H instance (A, rho, UT4(F2), all S3 maps -> B dihedral translation) reproduces
B(K) = 12Z, i.e. residual m/gcd(m,12) readings.
"""
from __future__ import annotations
from math import gcd
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "scripts" / "h-reconstruction"))
from .h_finite_bank import readings, joint_kernel_witness, residual_ambiguity


def kernel_target_image(observations, target, words):
    """observations: list of (name, word->image) with image==None meaning 'identity'.
    target: word->image. words: iterable of words to test.
    Returns the set of target images of words killed by every observation."""
    out = set()
    for w in words:
        if all((f(w) is None or f(w) == 0) or f(w) == (0, 0) for _, f in observations):
            out.add(tuple(target(w)) if isinstance(target(w), (list, tuple)) else target(w))
    return out


def h_joint_kernel_b_image():
    """The H instance: B(K) over the full bank (A, rho, UT4, S3) equals 12Z."""
    W = joint_kernel_witness()
    rW = readings(W)
    return {
        "witness": list(W),
        "witness_readings": rW,
        "target_image": "12Z (the multiples of 12 in the dihedral translation subgroup)",
        "residual": "m / gcd(m, 12) readings; 2^(r-2) at powers of 2 for r>=2",
        "example": {m: residual_ambiguity(m) for m in (4, 8, 16, 32, 64, 128, 256)},
        "scope": "operational reconstruction of the index-0 presentation; NOT a universal-H identification",
    }
