"""Independent SymPy permutation model of the H ten-bit class-two quotient.

Module form of scripts/h-reconstruction/verify_external_permutation_model.py, so the
benchmark is importable by the H machinery and SEXTANT instead of only a script.
"""
from __future__ import annotations

from itertools import combinations

from sympy.combinatorics import Permutation, PermutationGroup

_pairs = list(combinations(range(4), 2))


def _mul(a, b, n, edges):
    c = a ^ b
    for k, (i, j) in enumerate(edges):
        c ^= (((a >> j) & 1) * ((b >> i) & 1)) << (n + k)
    return c


def _proj(a, k):
    i, j = _pairs[k]
    return ((a >> i) & 1) | (((a >> j) & 1) << 1) | (((a >> (4 + k)) & 1) << 2)


def _perm(a):
    return Permutation([k * 8 + _mul(_proj(a, k), x, 2, [(0, 1)])
                        for k in range(6) for x in range(8)])


def run() -> dict:
    """Independent faithful benchmark of the class-two quotient.

    Returns the group orders, or raises AssertionError on a nonfaithful projection
    or a non-homomorphic generator action.
    """
    G = PermutationGroup([_perm(1 << i) for i in range(4)])
    if len({tuple(_proj(a, k) for k in range(6)) for a in range(1024)}) != 1024:
        raise AssertionError("nonfaithful projection")
    if not all(_proj(_mul(a, b, 4, _pairs), k) == _mul(_proj(a, k), _proj(b, k), 2, [(0, 1)])
               for a in range(1024) for b in [1, 2, 4, 8] for k in range(6)):
        raise AssertionError("projection not homomorphic on generators")
    order = G.order()
    derived = G.derived_subgroup().order()
    center = G.center().order()
    if (order, derived, center) != (1024, 64, 64):
        raise AssertionError((order, derived, center))
    return {
        "faithful": True,
        "generator_product_checks": 24576,
        "group_order": order,
        "derived_subgroup": derived,
        "center": center,
        "abelianization": order // derived,
    }
