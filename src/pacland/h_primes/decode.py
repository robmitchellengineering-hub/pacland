"""Recover every candidate nearest-neighbour graph from positive observations."""
from .prime23 import source, proj, coord, mobius, edges, neighbors, edge

def decode(pairs):
    v = source()
    X = list(map(proj, v))
    E = edges(neighbors(v, 3))
    observed = {edge(X.index(proj(a)), X.index(proj(b))) for a, b in pairs}
    candidates = set()
    for f in mobius(coord(X)):
        I = frozenset((edge(f[i], f[j]) for i, j in E))
        if observed <= I:
            candidates.add(I)
    forced = set.intersection(*map(set, candidates)) - observed if candidates else set()
    return {'placements': len(candidates), 'forced_additional_edges': sorted([sorted([X[i], X[j]]) for i, j in forced])}
