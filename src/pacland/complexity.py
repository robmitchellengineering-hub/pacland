"""Complexity certificates — the VP≠VNP "rank → distance" machinery.

The two computable pieces of the machine proof's hub inequality (`Paper.lem_hubs`),
turned into a runnable *lower-bound* certificate on a tensor's rank across a
partition. This is the seed of SEXTANT's `rank-lower` claim.

Math (flat case — the Euclidean metric, where a spectral point is explicit):

  - A tensor that is a product of "wires" has an exactly-known length
        L = Σ over wires of  dist(u, v) · log2(dim)
  - If the tensor had rank ≤ r across a partition (I1, I2), the hub inequality says
        L ≤ [wire-to-hub cost] + dist(hubs) · log2(r)
    for EVERY placement of the two hubs, where
        wire-to-hub cost = Σ_{p∈I1} dist(p, hub1)·size(p) + Σ_{p∈I2} dist(p, hub2)·size(p)
  - Contrapositive: if L beats the MINIMUM over hub placements of the rank-(r−1)
    bound, then the rank is ≥ r. That minimum is finite and computable.

The falsifier (the efficient object) is a rank-(r−1) decomposition: finding one
refutes the claim. The hub inequality is the *hard* direction, and it is what the
VP≠VNP proof hands us.
"""
from __future__ import annotations

import numpy as np
from scipy.optimize import minimize


def wire_length(points, wires) -> float:
    """Length `L = Σ dist(u,v)·log2(dim)` of a product of wires.

    `points[i]` is a vector in R^d; `wires` is a list of `(i, j, dim)`.
    """
    return float(sum(np.linalg.norm(points[i] - points[j]) * np.log2(dim) for i, j, dim in wires))


def _smooth_norm(x, eps: float = 1e-9) -> float:
    x = np.asarray(x, dtype=float)
    return float(np.sqrt(float(np.sum(x * x)) + eps))


def hub_cost(points, sizes, I1, I2, hub1, hub2, r) -> float:
    """The rank-`r` hub bound for a FIXED placement of the two hubs."""
    c = sum(_smooth_norm(points[p] - hub1) * sizes[p] for p in I1)
    c += sum(_smooth_norm(points[p] - hub2) * sizes[p] for p in I2)
    c += _smooth_norm(hub1 - hub2) * np.log2(r)
    return float(c)


def min_hub_bound(points, sizes, I1, I2, r, restarts: int = 8) -> float:
    """Minimize the hub bound over hub placements (convex-ish; multi-start Nelder-Mead)."""
    d = points.shape[1]

    def median(side):
        pts = points[list(side)]
        w = np.array([sizes[p] for p in side], dtype=float)
        return np.average(pts, axis=0, weights=w) if len(side) else np.zeros(d)

    m1, m2 = median(I1), median(I2)
    rng = np.random.default_rng(0)
    best = float("inf")
    for _ in range(restarts):
        z0 = np.concatenate([m1 + rng.normal(0, 0.5, d), m2 + rng.normal(0, 0.5, d)])
        res = minimize(
            lambda z: hub_cost(points, sizes, I1, I2, z[:d], z[d:], r),
            z0,
            method="Nelder-Mead",
            options={"xatol": 1e-8, "fatol": 1e-8, "maxiter": 2000},
        )
        best = min(best, float(res.fun))
    return best


def certified_rank(points, sizes, wires, I1, I2, max_r: int = 64, eps: float = 1e-6) -> int:
    """Largest `r` such that `L > min_hub_bound(r−1)` — the certified lower bound on rank.

    Because `min_hub_bound` is monotone in `r`, the scan stops at the first `r` whose
    bound the length does not beat; that `r` is the certificate (rank ≥ r).
    """
    L = wire_length(points, wires)
    r = 1
    while r < max_r:
        if L > min_hub_bound(points, sizes, I1, I2, r) + eps:
            r += 1
        else:
            break
    return r


def actual_rank_crossing(wires, I1, I2) -> int:
    """True rank of a product of wires across (I1, I2) = product of crossing-wire dims."""
    rank = 1
    for i, j, dim in wires:
        if (i in I1) != (j in I1):  # exactly one end in I1
            rank *= dim
    return rank


def triangle_demo(ell: int = 5):
    """The flat-case triangle (K3 complete network) — a concrete rank-lower instance.

    Ends (a,b) at e_a/2 and (b,a) at −e_a/2 for a < b (the paper's flat-case positions).
    Returns `(points, sizes, wires, I1, I2)`.
    """
    e1, e2 = np.array([1.0, 0, 0]), np.array([0, 1.0, 0])
    # ends: (1,2) (2,1) (1,3) (3,1) (2,3) (3,2)
    points = np.array([e1 / 2, -e1 / 2, e1 / 2, -e1 / 2, e2 / 2, -e2 / 2])
    sizes = np.array([ell] * 6)
    wires = [(0, 1, 2**ell), (2, 3, 2**ell), (4, 5, 2**ell)]
    I1 = {0, 2}  # node 1
    I2 = {1, 3, 4, 5}
    return points, sizes, wires, I1, I2
