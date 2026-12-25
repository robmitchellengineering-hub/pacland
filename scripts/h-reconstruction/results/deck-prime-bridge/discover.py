"""Run in this directory with Python 3.10+ to regenerate the certificate on stdout."""
import json
import collections
from pathlib import Path

if not __debug__:
    raise SystemExit("Run without -O to check all assertions.")
inputs = Path(__file__).resolve().parent.parent / "class2-quotient"
data = json.load((inputs / 'PACLAND-recovered-presentations.json').open())

def links(g):
    """Corner (-i,j) identifies the initial vertices of those two directed edges."""
    d = {i: {i} for i in range(-28, 29) if i}
    for w in g['words']:
        for i, j in zip(w, w[1:] + w[:1]):
            v = d[-i] | d[j]
            for x in v:
                d[x] = v
    return sorted(set(map(frozenset, d.values())), key=lambda x: (len(x), min(x)))

def inv(w):
    return [-x for x in w[::-1]]

def rot(w):
    for v in (w, inv(w)):
        for i in range(len(v)):
            yield tuple(v[i:] + v[:i])

def canon(w):
    return min(rot(w))

def incid(W):
    d = collections.defaultdict(list)
    for w in W:
        for x, *r in rot(w):
            d[x].append(r)
    return d

def iso(A, B):
    """Refine colors of signed edges by inverse and cyclic face incidences, then branch."""
    X, Y = (incid(A), incid(B))

    def rec(C, D):
        while True:
            ids = {}

            def color(x, w):
                a = (w[x], w[-x], tuple(sorted((tuple((w[y] for y in r)) for r in (X if w is C else Y)[x]))))
                return ids.setdefault(a, len(ids))
            E = {x: color(x, C) for x in C}
            F = {x: color(x, D) for x in D}
            p = collections.Counter(E.values())
            if p != collections.Counter(F.values()):
                return
            prev = len(set(C.values()))
            C, D = (E, F)
            if len(p) == prev:
                break
        if len(p) == len(C):
            t = {v: k for k, v in D.items()}
            m = {k: t[v] for k, v in C.items()}
            assert all((m[-x] == -m[x] for x in m))
            assert sorted((canon([m[x] for x in w]) for w in A)) == sorted(map(canon, B))
            yield m
            return
        v = min(((n, v) for v, n in p.items() if n > 1))[1]
        x = next((x for x in C if C[x] == v))
        for y in D:
            if D[y] == v:
                yield from rec({**C, x: -1}, {**D, y: -1})
    yield from rec(dict.fromkeys(X, 0), dict.fromkeys(Y, 0))

def fil(g):
    return [[i for i in w if abs(i) in g['generators']] for w in g['words']]
deck = json.load((inputs / 'PACLAND-group-ring-filter.json').open())

def extend(d):
    return {x if s == 1 else -x: w if s == 1 else inv(w) for x, w in d.items() for s in [1, -1]}

def reduce(w):
    t = []
    for i in w:
        if t and t[-1] == -i:
            t.pop()
        else:
            t.append(i)
    return t

def sub(d, w):
    return reduce([v for i in w for v in d[i]])

def comp(a, b):
    return {i: sub(b, w) for i, w in a.items()}

def tree(g):
    """Recover based loops from the tree paths to the endpoints of each generator."""
    vert = links(g)
    u = {x: i for i, v in enumerate(vert) for x in v}
    assert list(map(len, vert)) == [10, 10, 10, 26]
    T = {3: []}
    for i in range(3):
        for x in (3, 8, 23, -3, -8, -23):
            if u[x] in T and u[-x] not in T:
                T[u[-x]] = T[u[x]] + [x]
    return extend({x: T[u[x]] + [x] + inv(T[u[-x]]) for x in g['generators']})

def lift(a, b, m):
    return comp(tree(a), {x: [y] if abs(y) in b['generators'] else [] for x, y in m.items()})

def check(a, b, m):

    def cyclic(w):
        while w and w[0] == -w[-1]:
            w = w[1:-1]
        return canon(w)
    assert sorted((cyclic(sub(m, w)) for w in fil(a))) == sorted(map(canon, fil(b)))

def dc(i, j, m):
    """Extend deck images linearly and test bijectivity."""
    a, b = (data[i], data[j])
    d = dict(zip(b['generators'], deck[j]['deck_images']))
    e = {0: 0}
    for x, s in zip(a['generators'], deck[i]['deck_images']):
        t = 0
        for k in m[x]:
            t ^= d[abs(k)]
        for z, y in list(e.items()):
            if e.setdefault(z ^ s, y ^ t) != y ^ t:
                return None
    if len(set(e.values())) == len(e) == 16:
        return [e[k] for k in [1, 2, 4, 8]]

def run(i, j):
    a, b = (data[i], data[j])
    for m in iso(*(fil(g) if i == 0 else g['words'] for g in (a, b))):
        n = {y: x for x, y in m.items()}
        f, h = (lift(a, b, m), lift(b, a, n)) if i else ({x: [y] for x, y in m.items()}, {x: [y] for x, y in n.items()})
        check(a, b, f)
        check(b, a, h)
        assert all((w == [x] for x, w in comp(f, h).items()))
        assert all((w == [x] for x, w in comp(h, f).items()))
        yield (dc(i, j, f), f, h, m)
basis = [1, 2, 4, 8]

def encode(m):
    return [m[x] for x in data[1]['generators']]

def pack(f, h):
    return dict(forward=encode(f), backward=encode(h))

def build():
    actions = list(run(1, 1))
    assert len(actions) == 24
    maps = {}
    for j in range(5):
        if j:
            [(f, h)] = [(f, h) for d, f, h, m in run(1, j) if d == basis]
        else:
            _, a, b, _ = next(run(0, 1))
            [(f, h)] = [(comp(u, b), comp(a, v)) for d, u, v, m in actions if dc(1, 0, comp(u, b)) == basis]
        maps[str(data[j]['index'])] = pack(f, h)
    result = dict(source=0, generators=data[1]['generators'], maps=maps, permutations=[dict(columns=d, **pack(f, h)) for d, f, h, m in sorted(actions, key=lambda item: item[0])])
    print(json.dumps(result, indent=1))
if __name__ == '__main__':
    build()
