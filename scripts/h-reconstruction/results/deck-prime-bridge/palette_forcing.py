"""Recover a prime colouring and projective edge values from an unordered palette.
Python 3.10+, SymPy. No stored exchange table or holonomy values used in search.
"""
from collections import Counter
from itertools import combinations, permutations, product
from math import isqrt, prod

from flat_holonomy import G, conjugate, multiply, norm, projective, word
from six_directions import A, B, C, rotations

if not __debug__:
    raise SystemExit("Run with assertions enabled")

palette = (5,13,17,29)


def classes():
    sets = {x:{x} for x in range(1,29)}
    for w in G["words"]:
        x,y,z,v = map(abs,w)
        for i,j in [(x,z),(y,v)]:
            union = sets[i]|sets[j]
            for k in union:
                sets[k] = union
    assert set(map(frozenset,sets.values()))==set(map(frozenset,[A,C,*B]))
    pairs = {frozenset((min(sets[abs(w[0])]),min(sets[abs(w[1])]))) for w in G["words"]}
    assert pairs=={frozenset((min(x),min(y))) for x,y in combinations([A,C,*B],2)
                   if x in (A,C) or y in (A,C)}


def shell(p):
    d = isqrt(p)
    return [q for q in product(range(1,d+1,2),*([range(-2*(d//2),d+1,2)]*3))
            if norm(q)==p]


def exchange(X,Y):
    def table(S,T):
        D = {projective(multiply(x,y)):(x,y) for x,y in product(S,T)}
        assert len(D)==len(S)*len(T)
        return D
    L,R = table(X,Y),table(Y,X)
    assert L.keys()==R.keys()
    return {pair:R[k] for k,pair in L.items()}


def close(m,primes,swaps,faces):
    def put(x,v):
        return m.setdefault(x,v)==v and m.setdefault(-x,conjugate(v))==conjugate(v)
    while True:
        before = len(m)
        for i,j,k,l in faces:
            if i in m and j in m:
                u,v = swaps[primes[abs(i)],primes[abs(j)]][m[i],m[j]]
                if not (put(-l,u) and put(-k,v)):
                    return None
        if len(m)==before:
            return m


def search():
    classes()
    shells = {p:shell(p) for p in palette}
    assert all(len(s)==p+1 for p,s in shells.items())
    swaps = {(p,r):exchange(shells[p],shells[r]) for p,r in permutations(palette,2)}
    faces = [w[i:]+w[:i] for w in G["words"] for i in range(4)]
    core = A|C
    initial = [w for w in faces if all(abs(x) in core for x in w)]
    assert len(initial)==48
    stats, winners = Counter(), set()
    for a,c in permutations(palette,2):
        primes = {i:a if i in A else c for i in core}
        options = set(palette)-{a,c}
        stats["colourings"] += len(options)**4
        for u,v,z in product(shells[c],shells[a],shells[a]):
            stats["seeds"] += 1
            m = close({1:u,-1:conjugate(u),11:v,-11:conjugate(v),15:z,-15:conjugate(z)},
                      primes,swaps,initial)
            if m is None:
                continue
            assert set(m)==core|{-i for i in core}
            stats[a,c] += 1
            pieces = []
            for triple in B:
                part = []
                i = triple[0]
                subset = [w for w in faces if any(abs(x) in triple for x in w)]
                assert len(subset)==24
                for p in options:
                    colours = {**primes,**dict.fromkeys(triple,p)}
                    for q in shells[p]:
                        g = close({**m,i:q,-i:conjugate(q)},colours,swaps,subset)
                        if g is not None:
                            assert set(g)==set(m)|set(triple)|{-x for x in triple}
                            part.append({x:g[x] for x in triple})
                pieces.append(part)
            stats["full"] += prod(map(len,pieces))
            for parts in product(*pieces):
                g = {i:m[i] for i in core}
                for piece in parts:
                    g.update(piece)
                assert all(word(g,w)[1:]==(0,0,0) for w in G["words"])
                assert {norm(g[i]) for b in B for i in b}=={17} and (a,c)==(5,13)
                winners.add(tuple(g[i] for i in range(1,29)))
    assert stats["colourings"]==192 and len(winners)==stats["full"]==24
    # Only compare against the family after the unrestricted search.
    from flat_holonomy import family, reconstruct
    q = family(reconstruct()[0],2)
    rot = {tuple(projective(r(q[i])) for i in range(1,29)) for r in rotations()}
    assert winners==rot
    print("PASS",stats["colourings"],"colourings,",stats["seeds"],"three-edge seeds")
    print("Core counts",[(a,c,stats[a,c]) for a,c in permutations(palette,2)])
    print("PASS 24 assignments in one rotation orbit, A=5 C=13 B=(17,17,17,17)")


if __name__=="__main__":
    search()
