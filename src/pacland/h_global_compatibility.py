"""General exact global-compatibility measurement discovery.

The prime-conic selector in ``h_primes.compatibility`` /
``h_primes.higher_compatibility`` is the special case where the per-coordinate
moduli are distinct primes and the lifts come from the marked minimum shell.
This module exposes the same exact Smith / second-determinantal-divisor
criterion for ANY finite set of primitive integer direction vectors, ANY
per-coordinate modulus, and ANY scope family, so the H constraint compiler can
close false joins in arbitrary integral observations — not only the conic model.

Exact fact (COMPATIBILITY.md): a false tuple survives an auxiliary modulus ``m``
exactly when some witness column matrix has second determinantal divisor ``D``
divisible by ``m``. The least multiple of a base modulus dividing none of the
surviving maximal ``D`` is therefore the exact minimal closure measurement.
"""
from collections import defaultdict
from itertools import combinations
from math import gcd, lcm, prod

from .h_primes.compatibility import primitive, projective_label
from .h_primes.higher_compatibility import maximal, witness_divisors


def joined_rows(fibres, scopes, width, limit=200000):
    """Full rows realisable by every scope's fibre (general prefix-pruned join).

    ``fibres`` maps each scope to a dict from its projection to the set of
    witness vectors realising that projection. A full row is realisable exactly
    when every scope's projection is a fibre key. Scopes are checked as soon as
    their last coordinate is placed, pruning the search without a full product.
    """
    values = [set() for _ in range(width)]
    for scope, tab in fibres.items():
        for key in tab:
            for pos, idx in enumerate(scope):
                values[idx].add(key[pos])
    out = set()
    row = []

    def visit(i):
        if len(out) >= limit:
            raise ValueError("join too large; raise base modulus or refine scopes")
        if i == width:
            out.add(tuple(row))
            return
        for x in sorted(values[i]):
            row.append(x)
            ok = True
            for scope in scopes:
                if scope[-1] == i:
                    key = tuple(row[j] for j in scope)
                    if key not in fibres[scope]:
                        ok = False
                        break
            if ok:
                visit(i + 1)
            row.pop()

    visit(0)
    return out


def overlap_certificate(coordinate_moduli, scopes, modulus, norm_bound):
    """Sufficient gluing guarantee from a maximum-bottleneck scope tree.

    Each edge weight is ``lcm(modulus, product of shared coordinates' moduli)``.
    Distinct primitive directions with equal labels on the edge have a nonzero
    cross product divisible by that weight and norm at most ``norm_bound``, so a
    spanning tree with bottleneck exceeding ``norm_bound`` forces a single
    direction (a genuine reconstruction).
    """
    weights = []
    for i, j in combinations(range(len(scopes)), 2):
        shared = set(scopes[i]) & set(scopes[j])
        w = lcm(modulus, prod(coordinate_moduli[t] for t in shared))
        weights.append((w, i, j))
    parent = list(range(len(scopes)))

    def root(x):
        while parent[x] != x:
            parent[x] = parent[parent[x]]
            x = parent[x]
        return x

    tree = []
    for w, i, j in sorted(weights, reverse=True):
        a, b = root(i), root(j)
        if a != b:
            parent[a] = b
            tree.append(dict(indices=[i, j], weight=w))
    bottleneck = min((e["weight"] for e in tree), default=None)
    return dict(tree=tree, bottleneck=bottleneck,
                guaranteed=bottleneck is None or bottleneck > norm_bound,
                norm_bound=norm_bound, modulus=modulus)


def discover_measurement(lifts, coordinate_moduli, scopes, base_modulus=1,
                         norm_bound=None):
    """Exact minimal closure measurement for an arbitrary integral observation.

    ``lifts``: iterable of integer vectors (the actual generating lifts; each is
    reduced to primitive form). ``coordinate_moduli``: one positive modulus >= 2
    per coordinate; the observation at coordinate ``i`` is the canonical CRT
    projective label of the lift modulo that modulus. ``scopes``: a list of
    coordinate-index tuples that together cover all coordinates. The selector
    returns the least multiple of ``base_modulus`` that eliminates every false
    tuple, with the rejected smaller moduli and their explicit obstructions.

    Measurement cost is modulus size; the tags must be retained from the actual
    generating lifts and cannot be inferred from unlabelled projections.
    """
    if not isinstance(coordinate_moduli, (list, tuple)) or len(coordinate_moduli) < 2:
        raise ValueError("need at least two coordinate moduli")
    width = len(coordinate_moduli)
    if any(type(m) is not int or m < 2 for m in coordinate_moduli):
        raise ValueError("coordinate moduli must be integers >= 2")
    if type(base_modulus) is not int or base_modulus < 1:
        raise ValueError("base modulus must be a positive integer")
    scopes = [tuple(sorted(set(s))) for s in scopes]
    if not scopes or any(not s or min(s) < 0 or max(s) >= width or len(s) < 2
                         for s in scopes):
        raise ValueError("scopes must be distinct coordinate tuples of size >= 2")
    if set().union(*(set(s) for s in scopes)) != set(range(width)):
        raise ValueError("scopes must cover all coordinates")

    genuine = {}
    fibres = {s: defaultdict(set) for s in scopes}
    bound = 0
    for v in lifts:
        v = primitive(v)
        if len(v) != width:
            raise ValueError("lift dimension mismatch")
        row = tuple(projective_label(v, m) for m in coordinate_moduli)
        genuine.setdefault(row, set()).add(v)
        bound = max(bound, sum(x * x for x in v))
        for s in scopes:
            fibres[s][tuple(row[i] for i in s)].add(v)
    if not genuine:
        raise ValueError("no admissible lifts")
    if norm_bound is None:
        norm_bound = bound

    realisable = joined_rows(fibres, scopes, width)
    false = {r for r in realisable if r not in genuine}

    profiles = {}
    for r in sorted(false):
        ds = witness_divisors([fibres[s][tuple(r[i] for i in s)] for s in scopes],
                              base_modulus)
        if not ds or 0 in ds:
            raise ArithmeticError("invalid obstruction for a false tuple")
        profiles[r] = ds

    blockers = {d // base_modulus
                for ds in profiles.values() for d in ds if d % base_modulus == 0}
    multiplier = 1
    while any(d % multiplier == 0 for d in blockers):
        multiplier += 1
    chosen = base_modulus * multiplier

    rejected = []
    for t in range(1, multiplier):
        m = base_modulus * t
        surviving = [r for r, ds in profiles.items() if any(d % m == 0 for d in ds)]
        if not surviving:
            raise ArithmeticError("selection not minimal")
        rejected.append(dict(modulus=m, extra=len(surviving), example=surviving[0],
                             divisor=min(d for d in profiles[surviving[0]] if d % m == 0)))

    certificate = overlap_certificate(coordinate_moduli, scopes, chosen, norm_bound)

    return dict(width=width, genuine=len(genuine), untagged_extra=len(false),
                base_modulus=base_modulus,
                base_extra=len([r for r in false
                                if any(d % base_modulus == 0 for d in profiles[r])]),
                primitive_norm_bound=norm_bound, chosen_modulus=chosen,
                chosen_extra=0, rejected=rejected,
                overlap_certificate=certificate,
                scope="arbitrary finite integral observation; tags must be "
                      "retained from generating lifts")
