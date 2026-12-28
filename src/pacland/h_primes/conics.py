"""Finite geometry of the PACLAND ternary conic. Python 3.10+, standard library."""
import csv, json
from collections import Counter
from itertools import combinations, permutations, product
from math import isqrt
from pathlib import Path


def require(ok):
    if not ok:
        raise ValueError('failed check')

def prime(n):
    return n >= 2 and all((n % d for d in range(2, isqrt(n) + 1)))

def conic(p):
    roots = {}
    for z in range(p):
        roots.setdefault(z * z % p, []).append(z)
    pts = {(1, y, z) for y in range(p) for z in roots.get((-1 - y * y) % p, [])}
    pts.update(((0, 1, z) for z in roots.get(p - 1, [])))
    require(len(pts) == p + 1)
    return pts

def project(v, p):
    s = pow(next((x for x in v if x % p)), -1, p)
    return tuple((x * s % p for x in v))

def rotations():
    for a in permutations(range(3)):
        sign = (-1) ** sum((a[i] > a[j] for i, j in combinations(range(3), 2)))
        for b in product([-1, 1], repeat=3):
            if b[0] * b[1] * b[2] == sign:
                yield (a, b)
R = list(rotations())
require(len(R) == 24)

def move(v, g, p):
    a, b = g
    return project(tuple((b[i] * v[a[i]] for i in range(3))), p)

def cross(x, y):
    return tuple((x[i - 2] * y[i - 1] - x[i - 1] * y[i - 2] for i in range(3)))

def axis_pairs(orb, p):
    blocks = {}
    for v in orb:
        stab = tuple((i for i, g in enumerate(R) if move(v, g, p) == v))
        blocks.setdefault(stab, []).append(v)
    require(len(blocks) == len(orb) // 2 and all((len(v) == 2 for v in blocks.values())))
    axes = sorted((project(cross(*v), p) for v in blocks.values()))
    require(len(set(axes)) == len(blocks))
    return axes

def predicted(p):
    if p == 3:
        return Counter([4])
    sizes = [s for d, s in [(1, 6), (3, 8), (2, 12)] if pow(-d, (p - 1) // 2, p) == 1]
    k, r = divmod(p + 1 - sum(sizes), 24)
    require(r == 0 and k >= 0)
    return Counter(sizes + [24] * k)

def measure(p):
    todo = conic(p)
    hist = Counter()
    axes = body = None
    while todo:
        v = next(iter(todo))
        orb = {move(v, g, p) for g in R}
        require(orb <= todo)
        todo -= orb
        hist[len(orb)] += 1
        if len(orb) == 8:
            body = axis_pairs(orb, p)
        if len(orb) == 12:
            axes = axis_pairs(orb, p)
    require(hist == predicted(p))
    return (hist, axes, body)

def rank2(cols):
    piv = {}
    for v in cols:
        while v:
            k = v.bit_length()
            if k not in piv:
                piv[k] = v
                break
            v ^= piv[k]
    return len(piv)

def linear(cols, v):
    y = 0
    while v:
        bit = v & -v
        y ^= cols[bit.bit_length() - 1]
        v -= bit
    return y

def mul(A, B):
    return [linear(A, x) for x in B]

def even_lattice(v):
    """Pack coordinates in the basis (1,-1,0), (0,1,-1), (0,0,2) mod 2."""
    x, y, z = v
    require((x + y + z) % 2 == 0)
    return x % 2 + 2 * ((x + y) % 2) + 4 * ((x + y + z) // 2 % 2)

def integral_comparison(pairs):
    """Each star determines one vector on each incident edge. Compare these
    six choices in D3/2D3 and check all labellings and all subset ranks."""

    U = [set(M) - {0} for M in pairs]
    for W in U:
        W.update((x ^ y for x, y in combinations(list(W), 2)))
        require(len(W) == 3)
    stars = []
    marks = [set() for _ in U]
    for tri in combinations(range(6), 3):
        relations = [v for v in product(*(U[i] for i in tri)) if v[0] ^ v[1] ^ v[2] == 0]
        if relations:
            require(len(relations) == 1)
            stars.append(tri)
            for i, x in zip(tri, relations[0]):
                marks[i].add(x)
    require(len(stars) == 4 and all((len(S) == 1 for S in marks)))
    lines = [next(iter(W)) for W in marks]
    require(rank2(lines) == 3)
    bodies = [(1, 1, 1), (1, 1, -1), (1, -1, 1), (1, -1, -1)]
    roots = [tuple((t // 2 for t in cross(x, y))) for x, y in combinations(bodies, 2)]
    standard = [sum((x % 2 << j for j, x in enumerate(v))) for v in roots]
    reduced = list(map(even_lattice, roots))
    require(len(set(standard)) == 3 and len(set(reduced)) == 6)

    def extend(src, dst):
        mapping = {0: 0}
        for a, b in zip(src, dst):
            for k, v in list(mapping.items()):
                t = mapping.setdefault(k ^ a, v ^ b)
                if t != v ^ b:
                    return None
        if len(mapping) != 8 or len(set(mapping.values())) != 8:
            return None
        return mapping
    M = extend(reduced, lines)
    require(M is not None)
    require(all((M[x ^ y] == M[x] ^ M[y] for x, y in product(range(8), repeat=2))))
    count = sum((extend(reduced, v) is not None for v in permutations(lines)))
    require(count == 24)
    for s in range(64):
        idx = [i for i in range(6) if s >> i & 1]
        require(rank2([v for i in idx for v in U[i]]) == len(idx) + rank2([lines[i] for i in idx]))
    return dict(stars=stars, integral_roots=roots, ordinary_mod2=standard, D3_mod2=reduced, binary_lines=lines, linear_map=M, compatible_bijections=count)

def deck_columns():
    """Read source matrices directly, with bit i for coordinate i."""
    path = Path(__file__).resolve().parents[3] / 'docs/research/H-INFINITY-DECK-INTEGRAL-ACTIONS.json'
    matrices = json.loads(path.read_text())['actions']
    require(len(matrices) == 16 and all((len(m) == 35 and all((len(row) == 35 for row in m)) for m in matrices)))
    return [[sum((int(row[j]) % 2 << i for i, row in enumerate(m))) for j in range(35)] for m in matrices]

def binary():
    A = deck_columns()
    require(len(A) == 16 and A[0] == [1 << j for j in range(35)])
    for i, j in product(range(16), repeat=2):
        require(mul(A[i], A[j]) == A[i ^ j])
    N = [[x ^ y for x, y in zip(B, A[0])] for B in A]
    require(Counter(map(rank2, N)) == {0: 1, 10: 4, 16: 11})
    low = [M for M in N if rank2(M) == 10]
    pairs = [mul(u, v) for u, v in combinations(low, 2)]
    require(all((rank2(M) == 2 for M in pairs)))
    J = sum(N, [])
    J2 = sum(pairs, [])
    require([rank2(J), rank2(J2), rank2(sum([mul(m, J2) for m in N], []))] == [25, 9, 0])
    return ([rank2([x for i, M in enumerate(pairs) if mask >> i & 1 for x in M]) for mask in range(64)], integral_comparison(pairs))

def ranks3(axes, p):
    out = []
    for mask in range(64):
        U = [a for i, a in enumerate(axes) if mask >> i & 1]
        if len(U) < 3:
            out.append(len(U))
        else:
            n = cross(U[0], U[1])
            out.append(2 + int(any((sum((x * y for x, y in zip(n, v))) % p for v in U[2:]))))
    return out

def alignments(ranks, rr):
    orders = permutations(range(6))
    tests = sorted(range(64), key=lambda m: ranks[m] - 2 * m.bit_count())
    return [order for order in orders if all((ranks[m] == m.bit_count() + rr[sum((1 << order[i] for i in range(6) if m >> i & 1))] for m in tests))]

def labels(p):
    tags = []
    if p in {3, 5, 17, 257, 65537}:
        tags.append('Fermat')
    if prime((p - 1) // 2):
        tags.append('safe')
    if p + 1 & p == 0:
        tags.append('Mersenne')
    if p in {5, 13, 17, 29}:
        tags.append('H')
    return '+'.join(tags) or 'control'

def bridge(body, axes, p, ranks):
    lines = [project(cross(u, v), p) for u, v in combinations(body, 2)]
    require(sorted(lines) == axes)
    rr = ranks3(lines, p)
    require(all((ranks[m] == m.bit_count() + rr[m] for m in range(64))))
    for g in R:
        a = [body.index(move(u, g, p)) for u in body]
        for k, (i, j) in enumerate(combinations(range(4), 2)):
            require(project(cross(body[a[i]], body[a[j]]), p) == move(lines[k], g, p))
    return dict(body=body, paired_axes=lines, matched_subsets=64, rotation_edge_checks=144)

def generate(output):
    ranks, comparison = binary()
    cases = [p for p in range(3, 2001) if prime(p)] + [8191, 65537]
    rows = []
    details = {'integral_comparison': comparison, 'binary_ranks': ranks, 'samples': {}}
    mixed = []
    for p in cases:
        hist, axes, body = measure(p)
        if body and axes:
            result = bridge(body, axes, p, ranks)
            mixed.append(p)
            if p in [19, 73]:
                details[f'bridge_{p}'] = result
        n = ''
        if axes:
            rr = ranks3(axes, p)
            matches = alignments(ranks, rr)
            n = len(matches)
            require(n == 24)
            if p in [11, 17, 19, 41, 59, 257, 65537]:
                details['samples'][p] = dict(axes=axes, axis_ranks=rr, first_match=matches[0], matches=n)
        rows.append([p, labels(p), p % 24, *[hist[k] for k in [4, 6, 8, 12, 24]], n])
    details['joint_cases'] = mixed
    with (output / 'orbits.csv').open('w', newline='') as f:
        w = csv.writer(f)
        w.writerow(['p', 'family', 'mod24', 'n4', 'n6', 'n8', 'n12', 'n24', 'rank_matches_if_12'])
        w.writerows(rows)
    (output / 'checks.json').write_text(json.dumps(details, indent=2) + '\n')
