"""Exact finite checks for SUN-REPLICA-GAP.md. Standard library only.

The finite models verify identities and conventions. They do not approximate
Haar measure or numerically estimate a continuum gap.
"""
from collections import defaultdict
from fractions import Fraction as Q
from itertools import combinations, product
from math import prod
from random import Random

# Signed quaternion basis 1,i,j,k embedded as SU(2) and padded by identity.
TABLE = ((1, 2, 3, 4), (2, -1, 4, -3), (3, -4, -1, 2), (4, 3, -2, -1))


def mul(a, b):
    return (1 if a*b > 0 else -1)*TABLE[abs(a)-1][abs(b)-1]


def inv(a):
    return a if abs(a) == 1 else -a


def cost(n, a, b, c, d):
    h = mul(mul(a, b), mul(inv(c), inv(d)))
    return 1 - (n-2 + (2*h if abs(h) == 1 else 0))


def shift(s, i, shape):
    return tuple((x+(j == i)) % shape[j] for j, x in enumerate(s))


def test_lattice(n, shape, seed):
    rng = Random(seed)
    sites = list(product(*(range(d) for d in shape)))
    configs = {(s, i): rng.choice((-4, -3, -2, -1, 1, 2, 3, 4))
               for s in sites for i in range(4)}
    by_link = defaultdict(set)
    boundaries = []
    total = 0
    for s in sites:
        for i, j in combinations(range(4), 2):
            edges = [(s, i), (shift(s, i, shape), j), (shift(s, j, shape), i), (s, j)]
            total += cost(n, *(configs[e] for e in edges))
            for e in edges:
                by_link[e].add(len(boundaries))
            boundaries.append(set(edges))
    assert max(map(len, by_link.values())) <= 6
    max_next = 0
    for p, edges in enumerate(boundaries):
        for entry in edges:
            nbr = set().union(*(by_link[e] for e in edges if e != entry)) - {p}
            max_next = max(max_next, len(nbr))
    assert max_next <= 15

    space = list(product(*(range(d) for d in shape[1:])))
    R = [sum(cost(n, configs[(t,)+s, i+1], configs[(t,)+shift(s, i, shape[1:]), j+1],
                  configs[(t,)+shift(s, j, shape[1:]), i+1], configs[(t,)+s, j+1])
             for s in space for i, j in combinations(range(3), 2)) for t in range(shape[0])]
    doubled = kinetic = 0
    for t in range(shape[0]):
        t1 = (t+1) % shape[0]
        for s in space:
            for i in range(3):
                w = configs[(t,)+s, 0]
                v = configs[(t1,)+s, i+1]
                b = configs[(t,)+shift(s, i, shape[1:]), 0]
                u = configs[(t,)+s, i+1]
                h = cost(n, w, v, b, u)
                assert h == cost(n, inv(w), u, inv(b), v)
                kinetic += h
        doubled += R[t] + R[t1]
    assert 2*total == doubled + 2*kinetic
    print('N, shape, full, kinetic, spatial, next:', n, shape, total, kinetic, sum(R), max_next)
    return total != kinetic


def test_swap():
    # Four binary link variables with a positive, coupled nearest-neighbour weight.
    states = list(product((-1, 1), repeat=4))
    def weights(x):
        return [Q(1001 if a == b else 1000, 1000) for a, b in zip(x, x[1:])]
    w = {x: prod(weights(x)) for x in states}
    Z = sum(w.values())
    cov = (sum(x[0]*x[-1]*w[x] for x in states)/Z -
           sum(x[0]*w[x] for x in states)*sum(x[-1]*w[x] for x in states)/Z**2)
    assert cov != 0
    mass, difference = defaultdict(Q), defaultdict(Q)
    p = 1-Q(1000, 1001)**2
    for x, y in product(states, repeat=2):
        values = [a*b for a, b in zip(weights(x), weights(y))]
        assert all(0 <= 1-1/h <= p for h in values)
        for mask in product((0, 1), repeat=3):
            term = prod(h-1 if m else 1 for h, m in zip(values, mask))
            mass[mask] += term
            difference[mask] += term*(x[0]-y[0])*(x[-1]-y[-1])
            if 0 in mask:
                k = mask.index(0)+1
                a, b = y[:k]+x[k:], x[:k]+y[k:]
                assert term == prod(i*j-1 if m else 1 for i, j, m in zip(weights(a), weights(b), mask))
    assert sum(mass.values()) == Z**2
    assert all(difference[m] == 0 for m in difference if 0 in m)
    assert sum(difference.values()) == 2*cov*Z**2
    assert abs(cov) <= 2*mass[1, 1, 1]/Z**2 <= 2*p**3
    print('Coupled binary check, covariance =', cov, 'all 7 disconnected masks cancel')


if __name__ == '__main__':
    assert all([test_lattice(n, shape, seed) for n, shape, seed in [
        (2, (4, 3, 3, 3), 17), (3, (3, 2, 2, 2), 31), (5, (5, 1, 2, 3), 61)]])
    test_swap()
