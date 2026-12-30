"""Cross-observation alignment — the S4 transport between K4 vertex automorphisms and the
binary rank geometry's edge-permutation symmetry.

The binary rank function (64 subset ranks of six rank-2 pairwise spaces) is invariant under a
permutation of the six edges exactly when that permutation is induced by an automorphism of K4
(a permutation of the four vertices). There are 4! = 24 such edge-permutations, and they form the
natural S4 action on the six edges. This is the explicit transport: the binary S4 IS the K4
automorphism group. Verified by construction; a non-induced edge-permutation is a negative control.
"""
from __future__ import annotations
from itertools import permutations


def k4_edges():
    return [(0, 1), (0, 2), (0, 3), (1, 2), (1, 3), (2, 3)]


def edge_permutation_from_vertex_perm(sigma):
    """The permutation of the 6 edges induced by a permutation sigma of the 4 vertices."""
    edges = k4_edges()
    permuted = [tuple(sorted((sigma[e[0]], sigma[e[1]]))) for e in edges]
    return tuple(edges.index(e) for e in permuted)


def invariant_under_edge_perm(subset_ranks, edge_perm):
    """subset_ranks is a 64-list indexed by 6-bit mask; check invariance under the edge permutation."""
    # apply edge_perm to the bit positions: bit i -> bit edge_perm[i]
    for mask in range(64):
        new_mask = 0
        for i in range(6):
            if (mask >> i) & 1:
                new_mask |= (1 << edge_perm[i])
        if subset_ranks[mask] != subset_ranks[new_mask]:
            return False
    return True


def verify_s4_transport(subset_ranks):
    """Return the 24 induced edge-permutations and confirm exactly these preserve the rank function."""
    if len(subset_ranks)!=64:
        raise ValueError("expected 64 ranks")
    preserving = {p for p in permutations(range(6)) if invariant_under_edge_perm(subset_ranks,p)}
    induced = []
    for sigma in permutations(range(4)):
        ep = edge_permutation_from_vertex_perm(sigma)
        if invariant_under_edge_perm(subset_ranks, ep):
            induced.append((sigma, ep))
    exact = len(induced)==24 and preserving=={p for _,p in induced}
    return {
        "all_preserving": len(preserving),
        "induced_preserving": len(induced),
        "expected_24": exact,
        "distinct_edge_perms": len({ep for _, ep in induced}),
        "edge_perms": [list(ep) for _, ep in induced],
        "transport": "binary S4 = K4 vertex automorphisms acting on the six edges (explicit)" if exact else "equality not established",
        "scope": "explicit S4 transport; a correspondence of group orders alone is not a proof",
    }
