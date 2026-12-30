"""Finite multi-prime projection joins and exact measurement discovery.

No external conjecture is assumed. Input is the specified marked lattice shell;
this module does not recover missing labels from unlabelled projections.
"""
from collections import defaultdict, Counter
from itertools import combinations
from math import gcd, lcm, prod
from . import joint
from .compatibility import primitive, minors, projective_label
from .twins import project, prime


def validate(primes, arity, base_modulus):
    if (not isinstance(primes, (list, tuple)) or not 3 <= len(primes) <= 6
            or any(type(p) is not int or not 3 <= p <= 100003 or not prime(p) for p in primes)
            or list(primes) != sorted(set(primes)) or prod(primes) > 2_000_000):
        raise ValueError("provide 3 to 6 increasing odd primes, product at most 2000000")
    if type(arity) is not int or not 2 <= arity < len(primes):
        raise ValueError("projection arity must be from 2 to the number of primes minus 1")
    if type(base_modulus) is not int or not 1 <= base_modulus <= 1_000_000:
        raise ValueError("base modulus must be from 1 to 1000000")


def projection(row, indices):
    return tuple(row[i] for i in indices)


def joins(rows, width, arity):
    """Yield each joined tuple once via incremental prefix constraint joins.

    At each step require every size-min(arity,prefix length) restriction
    containing the new coordinate. Smaller-prefix tests are necessary conditions.
    """
    if not rows:
        return
    levels = []
    for i in range(width):
        constraints = []
        for ind in combinations(range(i), min(i, arity-1)):
            tab = defaultdict(set)
            for row in rows:
                tab[projection(row, ind)].add(row[i])
            constraints.append((ind, tab))
        levels.append(constraints)

    def visit(prefix):
        i = len(prefix)
        if i == width:
            yield prefix
            return
        options = None
        for ind, tab in levels[i]:
            available = tab.get(projection(prefix, ind), set())
            options = available if options is None else options & available
            if not options:
                return
        for a in sorted(options):
            yield from visit(prefix+(a,))
    yield from visit(())


def lifts(primes):
    n, _ = joint.minimum(primes)
    rows = defaultdict(set)
    for v in joint.directions(n):
        obs = tuple(project(v, p) for p in primes)
        if None not in obs:
            rows[obs].add(primitive(v))
    return n, rows


def groups_of(rows, m):
    groups = defaultdict(set)
    for row, us in rows.items():
        for u in us:
            groups[projective_label(u, m)].add(row)
    return groups


def extras(rows, width, arity, modulus, limit=100000):
    """Exact extra tuples. Refuse rather than return a truncated result."""
    false = set()
    for group in groups_of(rows, modulus).values():
        for row in joins(group, width, arity):
            if row not in rows:
                false.add(row)
                if len(false) > limit:
                    raise ValueError("too many false candidates; increase base precision or arity")
    return false


def maximal(values):
    """Divisibility antichain; 0 denotes unrestricted divisibility."""
    if 0 in values:
        return {0}
    kept = set()
    for d in sorted(values, reverse=True):
        if not any(e % d == 0 for e in kept):
            kept.add(d)
    return kept


def witness_divisors(fibres, base):
    """Compress all witness matrices by their maximal determinantal divisors.

    A primitive anchor has unit pivot modulo every prime power. Hence gcd of
    cross(anchor,u) over remaining columns equals the gcd of ALL 2x2 minors.
    Dynamic gcd composition and divisibility dominance avoid the full Cartesian
    product. This preserves every possible surviving modulus, not multiplicities.
    """
    fibres = sorted(fibres, key=len)
    possible = set()
    for anchor in fibres[0]:
        ds = {0}
        for fibre in fibres[1:]:
            local = {gcd(*minors(anchor, u)) for u in fibre}
            local = {d for d in local if d % base == 0}
            if not local:
                ds = set()
                break
            ds = maximal({gcd(d, e) for d in ds for e in local})
        possible.update(ds)
    return maximal(possible)


def analyse(primes, arity=2, base_modulus=15):
    """Exact adaptive measurement for all projections of a chosen order."""
    validate(primes, arity, base_modulus)
    n, rows = lifts(primes)
    k = len(primes)
    false = extras(rows, k, arity, base_modulus)
    indices = list(combinations(range(k), arity))
    tabs = [defaultdict(set) for _ in indices]
    for row, us in rows.items():
        for ix, tab in zip(indices, tabs):
            tab[projection(row, ix)].update(us)
    profiles = {}
    for row in sorted(false):
        ds = witness_divisors([tab[projection(row, ix)] for ix, tab in zip(indices, tabs)],
                              base_modulus)
        if not ds or 0 in ds:
            raise ArithmeticError("invalid obstruction for a false tuple")
        profiles[row] = ds
    blockers = {d//base_modulus for ds in profiles.values() for d in ds}
    multiplier = 1
    while any(d % multiplier == 0 for d in blockers):
        multiplier += 1
    chosen = base_modulus*multiplier
    rejected = []
    for t in range(1, multiplier):
        m = base_modulus*t
        surviving = [row for row, ds in profiles.items() if any(d % m == 0 for d in ds)]
        if not surviving:
            raise ArithmeticError("selection not minimal")
        row = surviving[0]
        rejected.append(dict(modulus=m, extra=len(surviving), example=row,
                             divisor=min(d for d in profiles[row] if d % m == 0)))
    if extras(rows, k, arity, chosen):
        raise ArithmeticError("direct modular join contradicts obstruction selection")
    return dict(primes=list(primes), squared_norm=n, arity=arity, genuine=len(rows),
                base_modulus=base_modulus, base_extra=len(false),
                maximal_divisors=dict(sorted(Counter(d for ds in profiles.values() for d in ds).items())),
                chosen_modulus=chosen, chosen_extra=0, rejected=rejected,
                scope="Finite marked minimum-shell model; all subsets of selected arity; "
                      "additional labels must be retained from generating lifts.")


def hierarchy(primes):
    """Audit unlabelled joins at every arity, without storing huge false joins."""
    validate(primes, 2, 1)
    n, rows = lifts(primes)
    k = len(primes)
    result = []
    for a in range(2, k):
        count, first = 0, None
        for row in joins(rows, k, a):
            if row not in rows:
                count += 1
                if first is None:
                    first = row
        witness = None
        if first is not None:
            witness = []
            for ix in combinations(range(k), a):
                candidates = (u for row, us in rows.items()
                              if projection(row, ix) == projection(first, ix) for u in us)
                witness.append(dict(indices=ix, primitive_lift=min(candidates)))
        result.append(dict(arity=a, extra=count, example=first, witnesses=witness))
    return dict(primes=list(primes), squared_norm=n, genuine=len(rows), levels=result)


def overlap_certificate(primes, scopes, modulus, norm_bound):
    """Sufficient gluing guarantee from a maximum-bottleneck scope tree.

    Each edge weight is lcm(modulus, product of shared primary primes).
    Distinct primitive directions with equal labels on the edge have a
    nonzero cross product divisible by that weight and norm at most R.
    A spanning tree with every weight > R forces a single direction.
    """
    if not scopes or set().union(*(set(s) for s in scopes)) != set(range(len(primes))):
        raise ValueError("scopes must cover all primary coordinates")
    weights = []
    for i,j in combinations(range(len(scopes)),2):
        shared = set(scopes[i]) & set(scopes[j])
        weights.append((lcm(modulus,prod(primes[t] for t in shared)),i,j))
    parent = list(range(len(scopes)))

    def root(x):
        while parent[x] != x:
            parent[x] = parent[parent[x]]
            x = parent[x]
        return x

    tree = []
    for weight,i,j in sorted(weights, reverse=True):
        a,b=root(i),root(j)
        if a != b:
            parent[a]=b
            tree.append(dict(indices=[i,j], weight=weight))
    bottleneck=min((e["weight"] for e in tree),default=None)
    return dict(tree=tree,bottleneck=bottleneck,guaranteed=bottleneck is None or bottleneck>norm_bound,
                norm_bound=norm_bound,modulus=modulus)
