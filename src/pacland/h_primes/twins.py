"""Enumerate common lattice observations. Python 3.10+, standard library."""
import csv, json
from collections import Counter, defaultdict
from itertools import combinations, permutations, product
from math import isqrt

def require(c):
    if not c:
        raise ValueError('check failed')

def prime(p):
    return p >= 2 and all((p % k for k in range(2, isqrt(p) + 1)))

def project(v, p):
    a = next((x for x in v if x % p), None)
    if a is None:
        return None
    k = pow(a, -1, p)
    return tuple((x * k % p for x in v))

def shapes(n):
    if n % 8 != 3:
        return
    for x in range(1, isqrt(n // 3) + 1, 2):
        m = n - x * x
        for y in range(x, isqrt(m // 2) + 1, 2):
            r = m - y * y
            z = isqrt(r)
            if z * z == r:
                yield (x, y, z)

def lines(v):
    for a, b, c in sorted(set(permutations(v))):
        for i, j in product([-1, 1], repeat=2):
            yield (a, b * i, c * j)

def shell(p, q, n):
    out = defaultdict(list)
    for v in shapes(n):
        for w in lines(v):
            a, b = (project(w, p), project(w, q))
            if a is None or b is None:
                continue
            require(sum((x * x for x in w)) == n)
            require(sum((x * x for x in a)) % p == sum((x * x for x in b)) % q == 0)
            out[a, b].append(w)
    return out

def body(v, q):
    return any(((v[0] + s * v[1] + t * v[2]) % q == 0 for s, t in product([-1, 1], repeat=2)))

def bridge(G, q):
    return {(a, b) for a, b in G if 0 in a and body(b, q)}

def cube(E):
    A = sorted({a for a, b in E})
    B = sorted({b for a, b in E})
    if (len(E), len(A), len(B)) != (24, 6, 8):
        return False
    N = {a: {b for x, b in E if a == x} for a in A}
    pairs = [(x, y) for x, y in combinations(A, 2) if N[x].isdisjoint(N[y])]
    if len(pairs) != 3 or len(set(sum(pairs, ()))) != 6:
        return False
    return {frozenset((a for a, y in E if y == b)) for b in B} == {frozenset(t) for t in product(*pairs)}

def prediction(p, q):
    h = (q - p) // 2
    s, t = (isqrt(h), isqrt(p - h))
    return (s, t) if s * s == h and t * t == p - h and s % 2 and (t % 2 == 0) else None

def record(p, q, G):
    E = bridge(G, q)
    pred = prediction(p, q)
    require(not E and pred is None or (pred and cube(E)))
    if pred:
        s, t = pred
        v = (p, s * s + s * t, s * s - s * t)
        require(sum((x * x for x in v)) == p * q)
        require((project(v, p), project(v, q)) in E)
    return len(E)

def scan_direct(p, q):
    """At norm pq and q < 2p a face coordinate must be ±p. Search the other two."""
    N = p * (q - p)
    E = set()
    for y in range(1, isqrt(N // 2) + 1, 2):
        z = isqrt(N - y * y)
        if z % 2 == 0 or y * y + z * z != N:
            continue
        for v in lines((p, y, z)):
            a, b = (project(v, p), project(v, q))
            if a is not None and b is not None and (0 in a) and body(b, q):
                E.add((a, b))
    return E

def orbit_label(p):
    if p == 3:
        return '4'
    return '+'.join((str(k) for k, d in [(6, 1), (8, 3), (12, 2)] if pow(-d, (p - 1) // 2, p) == 1)) or 'none'

def write(output, name, rows):
    with (output / name).open('w', newline='') as f:
        w = csv.DictWriter(f, fieldnames=rows[0])
        w.writeheader()
        w.writerows(rows)

def generate(output):
    twins = []
    examples = {}
    full = []
    hits = []
    for p in range(3, 100001, 2):
        q = p + 2
        if not (prime(p) and prime(q)):
            continue
        m = 1 if p % 4 == 1 else 5
        D = scan_direct(p, q)
        k = record(p, q, D)
        row = {'p': p, 'q': q, 'p_mod24': p % 24, 'p_exceptional': orbit_label(p), 'q_exceptional': orbit_label(q), 'minimum_squared_norm': m * p * q, 'norm_pq_cube_edges': k, 'shell_lines': '', 'distinct_pairs': '', 'left_coverage': '', 'right_coverage': ''}
        if p <= 2000:
            G = shell(p, q, m * p * q)
            require(G and (bridge(G, q) == D if m == 1 else not D))
            row.update(shell_lines=sum(map(len, G.values())), distinct_pairs=len(G), left_coverage=len({a for a, b in G}), right_coverage=len({b for a, b in G}))
            if p in (5, 11, 17, 29, 41, 71, 101, 197):
                examples[str(p)] = [dict(a=a, b=b, lifts=G[a, b], cube=(a, b) in D) for a, b in sorted(G)]
        twins.append(row)
    for p in range(5, 302, 2):
        if not prime(p):
            continue
        for q in range(p + 2, 2 * p, 2):
            if not prime(q):
                continue
            G = shell(p, q, p * q)
            E = bridge(G, q)
            require(E == scan_direct(p, q))
            k = record(p, q, G)
            full.append(dict(p=p, q=q, gap=q - p, norm_pq_edges=len(G), cube_edges=k))
            if k:
                hits.append((p, q))
    write(output, 'twins.csv', twins)
    write(output, 'close_pairs.csv', full)
    (output / 'examples.json').write_text(json.dumps(examples, separators=(',', ':')) + '\n')
    result = dict(twin_pairs=len(twins), lower_mod24=dict(Counter((r['p_mod24'] for r in twins))), twin_hits=[(r['p'], r['q']) for r in twins if r['norm_pq_cube_edges']], full_twin_shells=sum((bool(r['shell_lines']) for r in twins)), close_pairs=len(full), nonempty_norm_pq=sum((bool(r['norm_pq_edges']) for r in full)), close_hits=hits, mismatches=0)
    (output / 'results.json').write_text(json.dumps(result, indent=2) + '\n')
