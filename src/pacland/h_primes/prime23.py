"""Prime 23. Python 3.10 or later, standard library only."""
from collections import Counter
from itertools import combinations, permutations, product
import json, random
from .solve import automorphisms
from .conics import binary, alignments, ranks3
P = 23

def check(ok):
    if not ok:
        raise ValueError('verification failed')

def dot(x, y):
    return sum((i * j for i, j in zip(x, y)))

def proj(u):
    k = pow(next((i for i in u if i % P)), -1, P)
    return tuple((x * k % P for x in u))

def cross(x, y):
    return proj(tuple((x[i - 2] * y[i - 1] - x[i - 1] * y[i - 2] for i in range(3))))

def edges(g):
    return frozenset(((i, j) for i, row in enumerate(g) for j in row if i < j))

def edge(i, j):
    return tuple(sorted((i, j)))

def compose(a, b):
    return tuple((a[i] for i in b))

def inv(a):
    return tuple((a.index(i) for i in range(len(a))))

def source():
    """Stop at the first complete lattice ball covering every conic line."""
    points = {proj(v) for v in product(range(P), repeat=3) if any(v) and dot(v, v) % P == 0}
    for bound in range(1, P):
        S = {}
        for u in product(range(-bound, bound + 1), repeat=3):
            if not any(u) or next((x for x in u if x)) < 0:
                continue
            if len({x % 2 for x in u}) > 1 or dot(u, u) > bound ** 2 or dot(u, u) % P:
                continue
            key = proj(u)
            S.setdefault(key, []).append((dot(u, u), u))
        if set(S) == points:
            break
    check(set(S) == points)
    for row in S.values():
        row.sort()
        check(len(row) == 1 or row[0][0] < row[1][0])
    V = sorted((row[0][1] for row in S.values()))
    random.Random(2301).shuffle(V)
    return V

def neighbors(v, k):
    ans = []
    for i, u in enumerate(v):
        row = sorted(((abs(dot(u, w)), j) for j, w in enumerate(v) if j != i), reverse=True)
        check(row[k - 1][0] > row[k][0])
        ans.append({j for _, j in row[:k]})
    check(all((i in ans[j] for i, N in enumerate(ans) for j in N)))
    return ans

def generators(g):

    def signatures(i, j):

        def dfs(path):
            if len(path) > 6:
                return
            for u in g[path[-1]]:
                if u == i and len(path) >= 3:
                    yield len(path)
                elif u not in path:
                    yield from dfs(path + [u])
        return tuple(sorted(dfs([i, j])))
    out = {}
    for i, j in edges(g):
        tag = signatures(i, j)
        f = out.setdefault(tag, [-1] * len(g))
        check(f[i] == f[j] == -1)
        f[i] = j
        f[j] = i
    check(all((-1 not in a for a in out.values())))
    return {k: tuple(v) for k, v in out.items()}

def graph_only(g):
    """Recover the action on the four order-three subgroups by conjugation."""
    A = set(automorphisms(g))
    n = len(g)
    check(len(A) == n and len({a[0] for a in A}) == n)
    E = tuple(range(n))
    C = {frozenset([a, compose(a, a)]) for a in A if a != E and compose(a, compose(a, a)) == E}
    C = sorted(C, key=lambda c: sorted(c))
    on4 = {a: tuple((C.index(frozenset((compose(compose(a, h), inv(a)) for h in c))) for c in C)) for a in A}
    check(len(C) == 4 and len(set(on4.values())) == len(A))
    types = Counter()
    for a, f in on4.items():
        if a != E and compose(a, a) == E:
            types[sum((i != j for i, j in enumerate(f)))] += 1
    check(types == {2: 6, 4: 3})
    return (A, on4, generators(g))

def numeric_check(X, A, on4):
    truth = set()
    for s in permutations(range(3)):
        for t in product([-1, 1], repeat=3):
            truth.add(tuple((X.index(proj(tuple((t[i] * v[s[i]] for i in range(3))))) for v in X)))
    check(A == truth)
    coord = []
    axes = []
    for a in A:
        if a == tuple(range(len(X))) or compose(a, a) != tuple(range(len(X))):
            continue
        chords = [cross(X[i], X[j]) for i, j in enumerate(a) if i < j]
        u = cross(*chords[:2])
        check(len(chords) == 12 and all((dot(v, u) % P == 0 for v in chords)))
        (axes if any((i == j for i, j in enumerate(on4[a]))) else coord).append(u)
    body = sorted((cross(a, b) for a, b, c in combinations(sorted(axes), 3) if dot(cross(a, b), c) % P == 0))
    check(len(set(body)) == len(body) == 4)
    check({cross(a, b) for a, b in combinations(body, 2)} == set(axes))
    return dict(coordinate=sorted(coord), body=body, edge=sorted(axes))

def binary_check(axes):
    ranks, _ = binary()
    matches = alignments(ranks, ranks3(axes, P))
    check(len(matches) == 24)
    return len(matches)

def coord(X):
    _, y, z = X[0]
    check(all((x == 1 for x, _, _ in X)))
    return [proj((-z, y))] + [proj((b - y, c - z)) for _, b, c in X[1:]]

def det(u, v):
    return (u[0] * v[1] - u[1] * v[0]) % P

def mobius(t):
    ix = {v: i for i, v in enumerate(t)}
    check(len(ix) == P + 1)
    for h in range(4):
        for tail in product(range(P), repeat=3 - h):
            a, b, c, d = (0,) * h + (1,) + tail
            if (a * d - b * c) % P:
                yield tuple((ix[proj((a * u + b * v, c * u + d * v))] for u, v in t))

def audit(X, g, A):
    """Compare positive edge subsets and simple paths over the projective orbit."""
    n = len(g)
    t = coord(X)
    E = edges(g)

    def image(f):
        return frozenset((edge(f[i], f[j]) for i, j in E))
    G = set(mobius(t))
    check(len(G) == 12144 and A <= G)
    orbit = {}
    for f in sorted(G):
        I = image(f)
        if I not in orbit:
            b = inv(f)
            orbit[I] = frozenset((compose(compose(f, h), b) for h in A))
    check(len(orbit) == len(set(orbit.values())) == 506)
    masks = {e: sum((1 << i for i, I in enumerate(orbit) if e in I)) for e in E}

    def survivors(rows):
        m = (1 << len(orbit)) - 1
        for e in rows:
            m &= masks[e]
        return m.bit_count()
    by_size = {k: dict(sorted(Counter((survivors(s) for s in combinations(E, k))).items())) for k in (1, 2, 3)}
    check(min(by_size[2]) == 2 and min(by_size[3]) == 1)
    stars = Counter((survivors((edge(i, j) for j in g[i])) for i in range(n)))
    ratios = {}
    path_hist = {}
    for k in range(1, 13):

        def walk(v):
            if len(v) == k + 1:
                yield v
                return
            for j in g[v[-1]]:
                if j not in v:
                    yield from walk(v + (j,))
        hist = Counter()
        for i in range(n):
            for v in walk((i,)):
                if v[0] > v[-1]:
                    continue
                num = survivors([edge(a, b) for a, b in zip(v, v[1:])])
                hist[num] += 1
                if k == 3:
                    a, b, c, d = (t[j] for j in v)
                    r = det(a, c) * det(b, d) * pow(det(a, d) * det(b, c), -1, P) % P
                    check(ratios.setdefault(r, num) == num)
        path_hist[k] = dict(sorted(hist.items()))
    witness = [(1, 20, 6), (1, 6, 20), (1, 4, 12), (1, 15, 2)]
    ids = list(map(X.index, witness))
    probes = [edge(a, b) for a, b in zip(ids, ids[1:])]
    seq = [survivors(probes[:i]) for i in range(4)]
    check(seq == [506, 66, 6, 1])
    return dict(projective_transformations=len(G), placements=len(orbit), distinct_groups=len(set(orbit.values())), edge_subsets=by_size, stars=dict(stars), simple_paths=path_hist, cross_ratios=dict(sorted(ratios.items())), path=witness, remaining=seq)

def generate(output):
    V = source()
    X = list(map(proj, V))
    g = neighbors(V, 3)
    A, on4, tags = graph_only(g)
    geometry = numeric_check(X, A, on4)
    ans = dict(minimum_squared_norm=sorted(set((dot(v, v) for v in V))), points=len(X), edges=len(edges(g)), automorphisms=len(A), cycle_marks={str(k): len(v) // 2 for k, v in tags.items()}, directions=geometry, binary_matches=binary_check(geometry['edge']), audit=audit(X, g, A))
    (output / 'unlabelled.json').write_text(json.dumps([sorted(N) for N in g]) + '\n')
    (output / 'results.json').write_text(json.dumps(ans, indent=2) + '\n')
