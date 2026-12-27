"""Exact real projective extensions of the six norm-five directions.
Python 3.10+, SymPy. Run verify.py first. No arithmetic table as input.
"""
from collections import Counter
from itertools import permutations, product
import json
from math import isqrt, lcm
import sys

from sympy import Matrix, eye

from deck_origin import basis
from discover import links, sub, tree
from flat_holonomy import G, conjugate, multiply, norm, projective, word

if not __debug__:
    raise SystemExit("Run with assertions enabled")

H = (11, -15, 19, 21, -12, -24)  # outward at the centre
A = set(map(abs, H))
C = {1,4,8,10,13,14,17,18,23,28}
B = [(2,20,26), (6,16,27), (5,7,25), (3,9,22)]
S = [(1,*v) for v in product((-2,0,2), repeat=3) if sum(x*x for x in v)==4]
loops = [[11,15], [19,-21], [-12,24]]
reversal = [10,12,14,-10,-12,-14]


def action(f):
    return Matrix.hstack(*(Matrix(f(tuple(int(i==j) for i in range(4))))
                            for j in range(4)))


J = action(conjugate)
I = eye(4)


def orient(x):
    return I if x>0 else J


def get(m, x):
    return m[abs(x)] if x>0 else conjugate(m[abs(x)])


def extend(m, unknown):
    """Return every projective solution subspace for one opposite-edge class."""
    relations = []
    for w in G["words"]:
        if not any(abs(i) in unknown for i in w):
            continue
        if not all(abs(i) in m or abs(i) in unknown for i in w):
            continue
        if abs(w[0]) in m:
            w = w[1:] + w[:1]
        x,a,y,b = w
        assert abs(x) in unknown and abs(y) in unknown
        # x a y b = 1 gives y ~ conjugate(a) conjugate(x) conjugate(b).
        u,v = get(m,-a), get(m,-b)
        t = orient(y)*action(lambda z: multiply(multiply(u,conjugate(z)),v))*orient(x)
        d = norm(u)*norm(v)
        assert t.T*t == d*I
        relations.append((abs(x),abs(y),t,d))
    assert len(relations) == (12 if unknown==C else 6)
    paths = {min(unknown):(I,1)}
    while True:
        for i,(x,y,t,d) in enumerate(relations):
            if (x in paths) != (y in paths):
                if x not in paths:
                    x,y,t = y,x,t.T
                paths[y] = (t*paths[x][0],d*paths[x][1])
                relations.pop(i)
                break
        else:
            break
    assert set(paths) == set(unknown)
    spaces = [I]
    for x,y,t,d in relations:
        p,q = paths[x]
        r,s = paths[y]
        h = isqrt(d*q*s)
        assert h*h == d*q*s
        new = []
        for e in (s*t*p-h*r, s*t*p+h*r):
            for V in spaces:
                ns = (e*V).nullspace()
                if ns:
                    new.append(V*Matrix.hstack(*ns))
        spaces = new
        if not spaces:
            break
    result = []
    for v in spaces:
        assert v.cols == 1
        v = v*lcm(*(int(x.q) for x in v))
        assert all(x.is_Integer for x in v)
        result.append({k:projective(tuple(map(int,mat*v))) for k,(mat,_) in paths.items()})
    return result


def liftable(m):
    # Augment the 28 sign columns by the sign defect in bit zero.
    rows = []
    for w in G["words"]:
        p = word(m,w)
        assert p[1:] == (0,0,0) and p[0]
        r = int(p[0]<0)
        for i in w:
            r ^= 1<<abs(i)
        rows.append(r)
    pivots = basis(rows)
    assert len(pivots.keys()-{0})==18
    return 0 not in pivots


def representatives():
    for w in permutations(S):
        # Fix the first axis and the first perpendicular axis, including signs.
        if w[0]==S[0] and next(v for v in w[1:] if v!=conjugate(w[0]))==S[1]:
            yield w


def rotations():
    for p in permutations(range(3)):
        parity = (-1)**sum(p[i]>p[j] for i in range(3) for j in range(i+1,3))
        for a,b in product((-1,1), repeat=2):
            signs = (a,b,parity*a*b)
            yield lambda v,p=p,s=signs: (v[0],*(s[i]*v[1+p[i]] for i in range(3)))


def run():
    assert G["index"]==0 and len(G["words"])==36 and set(H)<=links(G)[-1]
    paths = tree(G)
    assert all(sub(paths,w)==w for w in loops)
    raw = sub(paths,reversal)
    assert raw==[10,-3,12,14,-10,-12,3,-14]
    reps = list(representatives())
    assert len(reps)==30
    assert {tuple(r(v) for v in w) for r in rotations() for w in reps}==set(permutations(S))
    counts, data, winners = Counter(), [], []
    for w in reps:
        m = {abs(i):v if i>0 else conjugate(v) for i,v in zip(H,w,strict=True)}
        core = extend(m,C)
        assert len(core)<=1
        if not core:
            continue
        counts["cores"] += 1
        f = {**m,**core[0]}
        choices = [extend(f,set(b)) for b in B]
        assert all(len(o)==2 for o in choices)
        good = []
        for pieces in product(*choices):
            g = f.copy()
            for part in pieces:
                g.update(part)
            assert set(g)==set(range(1,29))
            counts["projective"] += 1
            passes = word(g,raw)[1:]==(0,0,0)
            counts["reversal"] += int(passes)
            if not liftable(g):
                continue
            counts["liftable"] += 1
            good.append(g)
            if passes:
                counts["both"] += 1
                winners.append(g)
            # Independently test the arithmetic filter, with no prime bound.
            from sympy import isprime
            arithmetic = all(isprime(norm(g[i])) and norm(g[i])%4==1 for b in B for i in b)
            assert arithmetic == passes
            data.append(dict(seed=[S.index(x) for x in w], reversal=passes,
                             prime_filter=arithmetic, edges=[g[i] for i in range(1,29)]))
        assert len(good)==2
    assert counts==dict(cores=18, projective=288, reversal=8, liftable=36, both=1)
    winner, = winners
    assert {norm(winner[i]) for i in C}=={13}
    assert {norm(winner[i]) for b in B for i in b}=={17}
    # Only now identify the result with the previously constructed family.
    from flat_holonomy import family, reconstruct
    q = family(reconstruct()[0],2)
    assert sum(all(projective(r(q[i]))==winner[i] for i in winner)
               for r in rotations())==1
    assert all(word(q,w)[0]>0 and word(q,w)[1:]==(0,0,0) for w in G["words"])
    return dict(counts=dict(counts), outward=H, alphabet=S, liftable=data)


if __name__=="__main__":
    result = run()
    if "--export" in sys.argv:
        print(json.dumps(result, separators=(",",":")))
    else:
        print("PASS",result["counts"])
        print("Unique liftable reversal winner agrees with t=2 up to rotation")
