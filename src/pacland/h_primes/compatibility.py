"""Exact finite projective gluing and measurement discovery on the marked shell.

The gcd of the 2x2 minors of a matrix of primitive witness columns measures
their common projective reduction. For a false triangle it is nonzero.
"""
from collections import Counter, defaultdict
from itertools import product
from math import gcd

from . import joint
from .twins import project

PAIRS = ((0, 1), (0, 2), (1, 2))


def primitive(v):
    d = gcd(*v)
    return tuple(x // d for x in v)


def cross(u, v):
    return (u[1]*v[2]-u[2]*v[1], u[2]*v[0]-u[0]*v[2],
            u[0]*v[1]-u[1]*v[0])


def minors(u, v):
    """All 2x2 minors of the 2 x n matrix with rows u, v (arbitrary dimension).

    gcd of these components equals gcd of the 3d cross-product components when
    n == 3, so this generalises the cross product without changing any gcd.
    """
    return [u[i]*v[j]-u[j]*v[i] for i in range(len(u)) for j in range(i+1, len(u))]


def minor_divisor(u, v, w):
    """Second determinantal divisor (first is 1 by primitivity)."""
    return gcd(*cross(u, v), *cross(u, w), *cross(v, w))


def obstruction_profiles(primes, n):
    """All false triangles and all their possible nonzero minor divisors.

    A set, not a single representative per pair, is essential.
    """
    genuine = set()
    fibres = [defaultdict(set) for _ in PAIRS]
    bound = 0
    for v in joint.directions(n):
        row = tuple(project(v, p) for p in primes)
        if None in row:
            continue
        genuine.add(row)
        u = primitive(v)
        bound = max(bound, sum(x*x for x in u))
        for (i, j), tab in zip(PAIRS, fibres):
            tab[row[i], row[j]].add(u)
    if not genuine:
        raise ValueError("empty admissible shell")
    profiles = {}
    for a, b, c in joint.joined(genuine) - genuine:
        divisors = set()
        for u, v, w in product(fibres[0][a, b], fibres[1][a, c], fibres[2][b, c]):
            d = minor_divisor(u, v, w)
            if not 0 < d <= bound:
                raise ArithmeticError("invalid minor divisor for false triangle")
            divisors.add(d)
        profiles[a, b, c] = divisors
    return genuine, profiles, bound


def residual(profiles, modulus):
    """False tuples with at least one compatible witness triangle."""
    return {row: ds for row, ds in profiles.items()
            if any(d % modulus == 0 for d in ds)}


def discover(primes, base_modulus=15):
    """Propose the smallest integer multiple of base_modulus that closes this shell.

    Measurement cost here is modulus size, not runtime or bits per tag. The selected
    measurement must be retained from each original lift; it cannot be inferred from
    the pair tables alone. All statements are conditional on the enumerated shell.
    """
    if type(base_modulus) is not int or not 1 <= base_modulus <= 1000000:
        raise ValueError("expected base modulus from 1 through 1000000")
    n, _ = joint.minimum(primes)
    genuine, profiles, bound = obstruction_profiles(primes, n)
    remaining = residual(profiles, base_modulus)
    blockers = {d // base_modulus for ds in remaining.values() for d in ds
                if d % base_modulus == 0}
    multiplier = 1
    while any(d % multiplier == 0 for d in blockers):
        multiplier += 1
    chosen = base_modulus * multiplier
    # All smaller extensions have an explicit obstruction.
    rejected = []
    for k in range(1, multiplier):
        m = k * base_modulus
        r = residual(remaining, m)
        if not r:
            raise ArithmeticError("nonminimal measurement")
        rejected.append({"modulus": m, "extra": len(r),
                         "example": min(r),
                         "divisor": min(d for d in r[min(r)] if d % m == 0)})
    hist = Counter(d for ds in remaining.values() for d in ds if d % base_modulus == 0)
    if residual(remaining, chosen):
        raise ArithmeticError("selected modulus did not close shell")
    return dict(primes=list(primes), squared_norm=n, primitive_norm_bound=bound,
                genuine=len(genuine), untagged_extra=len(profiles),
                base_modulus=base_modulus, base_extra=len(remaining),
                blocker_histogram=dict(sorted(hist.items())),
                selected_modulus=chosen, selected_extra=0, rejected=rejected,
                conservative_guarantee="lcm(modulus, any shared primary prime) > primitive_norm_bound",
                scope="Exhaustive finite minimum shell; not reconstruction from unlabelled pairs alone")


def projective_label(v, m):
    """Canonical CRT projective label modulo m, including non-squarefree moduli."""
    factors = []
    k = 2
    while k*k <= m:
        q = 1
        while m % k == 0:
            m //= k
            q *= k
        if q > 1:
            factors.append((k, q))
        k += 1
    if m > 1:
        factors.append((m, m))
    result = []
    for p, q in factors:
        pivot = next(x for x in v if x % p)
        inv = pow(pivot, -1, q)
        result.append(tuple(x*inv % q for x in v))
    return tuple(result)


def direct_join(primes, n, modulus):
    """Independent replay by direct modular normalization, not the minor formula."""
    groups = defaultdict(set)
    genuine = set()
    for v in joint.directions(n):
        row = tuple(project(v, p) for p in primes)
        if None in row:
            continue
        groups[projective_label(primitive(v), modulus)].add(row)
        genuine.add(row)
    accepted = set()
    for rows in groups.values():
        accepted.update(joint.joined(rows))
    if not genuine <= accepted:
        raise ArithmeticError("lost genuine rows")
    return accepted - genuine
