"""Complexity certificates — the VP≠VNP "rank → distance" machinery.

The computable pieces of the machine proof's hub inequality (`Paper.lem_hubs`),
turned into a runnable *lower-bound* certificate on a tensor's rank across a
partition. This is the substrate of SEXTANT's `rank-lower` claim.

Math (flat case — the Euclidean metric, where a spectral point is explicit):

  - A tensor that is a product of "wires" has an exactly-known length
        L = Σ over wires of  dist(u, v) · log2(dim)
  - If the tensor had rank ≤ r across a partition (I1, I2), the hub inequality says
        L ≤ [wire-to-hub cost] + dist(hubs) · log2(r)
    for EVERY placement of the two hubs, where
        wire-to-hub cost = Σ_{p∈I1} dist(p, hub1)·size(p) + Σ_{p∈I2} dist(p, hub2)·size(p)
  - Contrapositive: if L beats the MINIMUM over hub placements of the rank-(r−1)
    bound, then the rank is ≥ r. That minimum is finite and computable.

Ranks here are enormous (a product of wires has rank 2^{ℓ·(number of crossing
wires)}), so the API works in LOG rank throughout — `log_rank = log2(r)`.
"""
from __future__ import annotations

import numpy as np
from scipy.optimize import minimize


def wire_length(points, wires) -> float:
    """Length `L = Σ dist(u,v)·log2(dim)` of a product of wires.

    `points[i]` is a vector in R^d; `wires` is a list of `(i, j, dim)`.
    """
    return float(sum(np.linalg.norm(points[i] - points[j]) * np.log2(dim) for i, j, dim in wires))


def _smooth_norm(x, eps: float = 1e-4) -> float:
    x = np.asarray(x, dtype=float)
    return float(np.sqrt(float(np.sum(x * x)) + eps))


def hub_cost(points, sizes, I1, I2, hub1, hub2, log_rank: float) -> float:
    """The hub bound for a FIXED hub placement, at log-rank `log_rank = log2(r)`."""
    c = sum(_smooth_norm(points[p] - hub1) * sizes[p] for p in I1)
    c += sum(_smooth_norm(points[p] - hub2) * sizes[p] for p in I2)
    c += _smooth_norm(hub1 - hub2) * log_rank
    return float(c)


def min_hub_bound(points, sizes, I1, I2, log_rank: float, restarts: int = 6) -> float:
    """Minimize the hub bound over hub placements (convex; multi-start BFGS)."""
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
            lambda z: hub_cost(points, sizes, I1, I2, z[:d], z[d:], log_rank),
            z0,
            method="BFGS",
            options={"gtol": 1e-8, "maxiter": 5000},
        )
        best = min(best, float(res.fun))
    return best


def certified_log_rank(points, sizes, wires, I1, I2, lo: float = 0.0, hi: float = 400.0,
                       eps: float = 1e-3) -> float:
    """Largest `s` such that `L > min_hub_bound(s)` — the certified lower bound on `log2(rank)`.

    `min_hub_bound` is monotone in `s`, so this is a binary search in log-rank.
    """
    L = wire_length(points, wires)
    if L <= min_hub_bound(points, sizes, I1, I2, lo) + eps:
        return lo
    while hi - lo > eps:
        mid = (lo + hi) / 2
        if L > min_hub_bound(points, sizes, I1, I2, mid) + eps:
            lo = mid
        else:
            hi = mid
    return lo


def actual_log_rank_crossing(wires, I1, I2) -> float:
    """True `log2(rank)` of a product of wires across (I1, I2) = Σ log2(dim) of crossing wires."""
    total = 0.0
    for i, j, dim in wires:
        if (i in I1) != (j in I1):  # exactly one end in I1
            total += np.log2(dim)
    return float(total)


# --- the paper's flat-case workhorse: the complete network f_{k,ℓ} ---


def complete_network(k: int, ell: int):
    """The flat-case complete network f_{k,ℓ} (complete graph on k nodes, ℓ bits per edge).

    Ends: for edge {a,b} (a<b), end (a,b) at +e_a/2 and end (b,a) at −e_a/2 (the paper's
    positions). Returns `(points, sizes, wires, labels)` where `labels[i] = (node, other)`.
    """
    labels, points, wires = [], [], []
    index = {}
    for a in range(k):
        for b in range(a + 1, k):
            pa = np.zeros(k); pa[a] = 0.5
            ia = len(labels); labels.append((a, b)); points.append(pa); index[(a, b)] = ia
            pb = np.zeros(k); pb[a] = -0.5
            ib = len(labels); labels.append((b, a)); points.append(pb); index[(b, a)] = ib
            wires.append((ia, ib, 2**ell))
    points = np.array(points)
    sizes = np.full(len(labels), float(ell))
    return points, sizes, wires, labels


def partition_by_nodes(labels, S) -> tuple[set, set]:
    """Partition ends by node: end `(a, b)` is in I1 iff `a ∈ S` (its first index)."""
    I1 = {i for i, (a, b) in enumerate(labels) if a in S}
    I2 = {i for i, (a, b) in enumerate(labels) if a not in S}
    return I1, I2


def triangle_demo(ell: int = 5):
    """The flat-case triangle (K3) — a small rank-lower instance (back-compat)."""
    points, sizes, wires, labels = complete_network(3, ell)
    S = {0}  # node 1
    I1, I2 = partition_by_nodes(labels, S)
    return points, sizes, wires, I1, I2
