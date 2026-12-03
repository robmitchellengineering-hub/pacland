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


def min_hub_bound(points, sizes, I1, I2, log_rank: float, restarts: int = 2) -> float:
    """Minimize the hub bound over hub placements (convex; multi-start BFGS).

    A fast, coarse minimum is the SAFE direction: any value ≥ the true minimum gives a
    conservative (weaker, never over-claiming) certificate, so a loose tolerance is fine.
    """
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
            options={"gtol": 1e-5, "maxiter": 1000},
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


def complexity_deficit(points, sizes, wires, I1, I2, lo=0.0, hi=400.0):
    """The complexity deficit: the uncertified gap between the actual rank and the certified
    lower bound, in log-rank bits.

    The computational twin of pacland's verification deficit: the hub inequality certifies a
    NECESSARY lower bound (rank ≥ 2^cert), the network's own structure gives the SUFFICIENT
    upper bound (rank ≤ 2^actual), and the gap `actual − cert` is how much of the resource the
    certificate does not pin down. Small = tightly known; large = loosely known.
    Returns `(certified_log_rank, actual_log_rank, deficit_bits)`.
    """
    cert = certified_log_rank(points, sizes, wires, I1, I2, lo, hi)
    actual = actual_log_rank_crossing(wires, I1, I2)
    return cert, actual, actual - cert


def resource_report(points, sizes, wires, I1, I2) -> dict:
    """The full complexity-deficit picture for a tensor network across a cut.

    Returns a dict: `lower_log_rank` (certified, necessary), `upper_log_rank` (actual,
    sufficient), `deficit_bits` (the uncertified gap), `certified_fraction`, and `case`
    ('flat' — the Euclidean metric, the computable case; 'contracting' would be the hard one).
    """
    lower, upper, deficit = complexity_deficit(points, sizes, wires, I1, I2)
    return {
        "lower_log_rank": lower,
        "upper_log_rank": upper,
        "deficit_bits": deficit,
        "certified_fraction": lower / upper,
        "case": "flat",
    }


def mps_bond_dimension(n_qubits: int = 8, depth: int = 2) -> int:
    """The SUFFICIENT side from the real MPS engine.

    Runs a GHZ entangling circuit (H on qubit 0, then CNOTs along the chain, `depth` rounds)
    through `tn_backend.TNQuantumCircuit` and returns the max bond dimension the engine actually
    needs. The area law says entanglement ≤ log D, so this is the sufficient upper bound — the
    half that pairs against `certified_log_rank`'s necessary lower bound.
    """
    from pacland.tn_backend import TNQuantumCircuit

    c = TNQuantumCircuit(n_qubits)
    for _ in range(depth):
        c.apply_gate("H", 0)
        for q in range(n_qubits - 1):
            c.apply_cnot(q, q + 1)
    return int(c.report()["max_bond_dim"])


def price_dichotomy_demo(mu: int = 2):
    """The flat/contracting dichotomy on the rank metric of Mat_μ(F₂) (the flat boundary).

    The rank metric `|a, a+W|² = rk(W)` has `D(r)² = r`, so `D(μ)² = μ = μ·D(1)²` — the
    subadditivity is an EQUALITY, so there is no `s` with `s² < μ` and `D(μ) ≤ s·D(1)`. It is
    therefore NOT contracting; by the dichotomy (thm_alt) it is the flat (Euclidean-adjacent) case.
    Returns `(D1_sq, Dmu_sq, mu, contracting)`.
    """
    D1_sq = 1.0          # rank metric: squared distance of a rank-1 difference is 1
    Dmu_sq = float(mu)   # rank metric: squared distance of a rank-μ difference is μ
    # contracting iff D(mu)² < mu · D(1)² strictly
    contracting = Dmu_sq < mu * D1_sq
    return D1_sq, Dmu_sq, mu, contracting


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


# --- past the wire: the rank → circuit-size bridge ---------------------------
#
# The hub bound above depends only on RANK, never on whether the tensor is a product
# of wires. The wire case merely makes the left-hand side (`φ(t) = length`) exact. The
# power that reaches the permanent (a non-wire polynomial) is the bridge:
#
#   lem_balanced (Paper.lem_balanced): a circuit of L gates for a polynomial that is
#     linear in k blocks has, across every BALANCED set S (k/3 ≤ |S| ≤ 2k/3), a
#     coefficient tensor of rank ≤ L.  ("rank ≤ circuit size" — depth reduction.)
#
#   lem_fkl_perm (Valiant completeness): the permanent (and the Hamiltonian-cycle
#     polynomial) is a CLAUSE SUM, so a circuit for it gives, by substitution, a
#     circuit of about the same size for the complete-network polynomial f_{k,ℓ}.
#
# Combined:  certified_rank(f_{k,ℓ} across S)  ≤  circuit_size(f_{k,ℓ})  ≤
#            O(circuit_size(PERM)).  So the rank certificate is a CIRCUIT-SIZE
#            certificate for the permanent — that is the part past the wire.


def certified_circuit_size(points, sizes, wires, I1, I2, lo=0.0, hi=400.0) -> float:
    """A lower bound on the circuit size (number of gates) of the network polynomial.

    A circuit of L gates has rank ≤ L across any balanced cut (lem_balanced), so the
    certified rank lower bound is also a circuit-size lower bound. Returns 2^{certified_log_rank}.
    """
    return float(2.0 ** certified_log_rank(points, sizes, wires, I1, I2, lo, hi))


def multilinear_rank_across(terms, S) -> int:
    """Rank of the coefficient matrix of a multi-linear polynomial across the split (S, not S).

    `terms` is a dict {frozenset((block, var)) -> coefficient}: each monomial is a set of
    (block, variable) pairs. `S` is the set of blocks on one side. Rows = the variable
    assignment on the S-blocks; columns = the assignment on the complement. This is the
    tensor rank across the partition, for a polynomial that is linear in each block.
    """
    rows, cols = {}, {}
    for mono in terms:
        r = frozenset((b, v) for (b, v) in mono if b in S)
        c = frozenset((b, v) for (b, v) in mono if b not in S)
        rows.setdefault(r, len(rows))
        cols.setdefault(c, len(cols))
    M = np.zeros((len(rows), len(cols)))
    for mono, coeff in terms.items():
        r = frozenset((b, v) for (b, v) in mono if b in S)
        c = frozenset((b, v) for (b, v) in mono if b not in S)
        M[rows[r], cols[c]] = coeff
    return int(np.linalg.matrix_rank(M))


def triangle_polynomial_terms():
    """The triangle network polynomial f_{3,1} as 8 distinct multi-linear monomials.

    f_{3,1} = Σ_{e12,e13,e23 ∈ {0,1}} x_{1,(e12,e13)} x_{2,(e12,e23)} x_{3,(e13,e23)}.
    Each monomial is a frozenset of (block, variable) pairs.
    """
    from itertools import product

    terms = {}
    for e12, e13, e23 in product((0, 1), repeat=3):
        mono = frozenset({(0, (e12, e13)), (1, (e12, e23)), (2, (e13, e23))})
        terms[mono] = terms.get(mono, 0) + 1
    return terms


def demo_gate_elimination():
    """Verify the bridge's core fact on the triangle: rank across a balanced set ≤ gate count.

    The triangle polynomial f_{3,1} has rank 4 across S = {node 1} (the 2 crossing wires,
    each of dimension 2^1), and a small explicit circuit (8 monomials × 3 inputs → ≤ 31 gates).
    The point: rank (4) ≤ circuit size — the rank bound is a circuit-size bound.
    """
    terms = triangle_polynomial_terms()
    rank = multilinear_rank_across(terms, {0})  # balanced set S = {node 1}
    gates = 8 * 3 + 7  # 8 monomials × (3 inputs via 2 products) + 7 sums, upper-bounded
    return rank, gates, rank <= gates
