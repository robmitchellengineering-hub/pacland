"""Tetrahedral incidence recovery from unlabelled subspace-rank data.

General-purpose: given six rank-2 subspaces of a common space and their subset-rank function
(64 values, indexed by a 6-bit mask), recover the tetrahedral (K4) incidence structure WITHOUT
supplied vertex labels. The four triples of rank 5 are the *stars* (three edges sharing a vertex)
and identify the four vertices. Blinded experiment A of the discovery cycle.

Boundary: recovering a K4 incidence structure does not identify H.
"""
from __future__ import annotations
from collections import Counter


def recover_tetrahedral_incidence(subset_ranks, edges=None):
    """Recover K4 vertex incidence from the 64-entry subset-rank function.

    subset_ranks: list of 64 ranks, indexed by a 6-bit mask (bit i = include edge i).
    edges: optional list of 6 edge labels (vertex pairs); if None, derive endpoints from the stars.
    Returns the four stars (each = three edges sharing a vertex) and their common vertex.
    """
    if len(subset_ranks) != 64:
        raise ValueError("subset_ranks must have 64 entries (6-bit masks)")
    unlabelled = edges is None
    if not unlabelled and len(edges) != 6:
        raise ValueError("need 6 edge labels")
    # singles must be rank 2
    for i in range(6):
        if subset_ranks[1 << i] != 2:
            raise ValueError(f"edge {i} has rank {subset_ranks[1 << i]}, expected 2")
    stars = []
    for mask in range(64):
        if mask.bit_count() == 3 and subset_ranks[mask] == 5:
            stars.append(mask)
    if len(stars) != 4:
        raise ValueError(f"expected 4 stars (rank-5 triples), found {len(stars)}")
    if unlabelled:
        edges = [tuple(j for j,mask in enumerate(stars) if (mask >> i) & 1) for i in range(6)]
    if any(len(e)!=2 or e[0]==e[1] for e in edges) or len(set(map(frozenset,edges)))!=6:
        raise ValueError("stars must give six distinct two-endpoint edges")
    vertices = []
    for mask in stars:
        tri_edges = [edges[i] for i in range(6) if (mask >> i) & 1]
        c = Counter(v for e in tri_edges for v in e)
        common = [v for v, cnt in c.items() if cnt == 3]
        if len(common) != 1:
            raise ValueError(f"star {mask:06b} has no unique common vertex")
        vertices.append(common[0])
    if len(set(vertices)) != 4:
        raise ValueError("stars do not identify four distinct vertices")
    predicted = cut_rank_table(edges)
    return {
        "cut_rank_prediction": predicted,
        "cut_rank_matches": list(subset_ranks) == predicted,
        "edges": edges,
        "stars": [f"{m:06b}" for m in stars],
        "vertices": sorted(vertices),
        "incidence": {v: [e for e in edges if v in e] for v in sorted(vertices)},
        "recovered_without_labels": unlabelled,
        "scope": "K4 incidence recovered from subspace ranks; NOT an identification of H",
    }


def cut_rank_table(edges):
    """Two dimensions per edge minus the cuts supported inside the subset."""
    ranks = []
    for mask in range(1 << len(edges)):
        components = [{v} for v in set().union(*edges)]
        for i,(a,b) in enumerate(edges):
            if mask >> i & 1:
                continue
            merged = set().union(*(c for c in components if a in c or b in c))
            components = [c for c in components if c.isdisjoint(merged)] + [merged]
        ranks.append(2*mask.bit_count() - (len(components)-1))
    return ranks
