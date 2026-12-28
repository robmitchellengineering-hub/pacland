#!/usr/bin/env python3
"""Exact marking-deficit audit. Run with Python 3.10+ and assertions enabled.
Reads the pinned presentation/deck inputs; no quaternion exchange table.
"""
from collections import Counter
from itertools import combinations, permutations
from pathlib import Path
import json
import math
import subprocess
import sys

BASE = Path(__file__).resolve().parent
if not __debug__:
    raise SystemExit("Run without -O")
P = (5, 13, 17, 29)
PAIRS = tuple(combinations(range(4), 2))

def legendre(a, p):
    r = pow(a % p, (p-1)//2, p)
    return -1 if r == p-1 else r

def order(r, p):
    assert r % p
    return next(n for n in range(1, p) if pow(r, n, p) == 1)

def inv(w):
    return [-x for x in reversed(w)]

def red(w):
    a = []
    for x in w:
        if a and a[-1] == -x:
            a.pop()
        else:
            a.append(x)
    return a

def reduce_presentation(g, deck):
    labels = g["generators"][:]
    W = [red(x for x in w if abs(x) in labels) for w in g["words"]]
    while True:
        choices = [(len(w), abs(x), j, k) for j,w in enumerate(W)
                   for k,x in enumerate(w) if sum(abs(y)==abs(x) for y in w)==1]
        if not choices:
            break
        _, t, j, k = min(choices)
        w = W.pop(j)
        z = w[k+1:] + w[:k]
        if w[k] > 0:
            z = inv(z)
        assert xor(deck[abs(x)] for x in z) == deck[t]
        labels.remove(t)
        def substitute(w):
            return red(y for x in w for y in (z if x==t else inv(z) if x==-t else [x]))
        W = [substitute(w) for w in W]
    return labels,W

def xor(xs):
    z = 0
    for x in xs:
        z ^= x
    return z

def basis(rows):
    pivots = {}
    for z in rows:
        while z:
            k = z.bit_length()-1
            if k not in pivots:
                pivots[k] = z
                break
            z ^= pivots[k]
    return pivots

def remainder(z, pivots):
    for k in sorted(pivots, reverse=True):
        if z & (1<<k):
            z ^= pivots[k]
    return z

def operational(g, d):
    deck = dict(zip(g["generators"],d["deck_images"],strict=True))
    labels,W = reduce_presentation(g,deck)
    n = len(labels)
    assert n == 7
    pairs = tuple(combinations(range(n),2))
    def collect(w):
        a = [0]*n
        c = [0]*len(pairs)
        for x in w:
            k = labels.index(abs(x))
            s = 1 if x>0 else -1
            for l,(i,j) in enumerate(pairs):
                if i==k:
                    c[l] += a[j]*s
            a[k] += s
        assert all(x%2==0 for x in a)
        return sum((x%2)<<k for k,x in enumerate([x//2 for x in a]+c))
    rel = basis(collect(w) for w in W)
    assert len(rel)==7
    def square(v):
        return remainder(v | sum((((v>>i)&(v>>j))&1)<<(n+k)
                         for k,(i,j) in enumerate(pairs)),rel)
    def comm(v,w):
        return remainder(sum(((((v>>i)&(w>>j))^((v>>j)&(w>>i)))&1)<<(n+k)
                         for k,(i,j) in enumerate(pairs)),rel)
    fibers = {i:[] for i in range(16)}
    for v in range(1<<n):
        fibers[xor(deck[x] for k,x in enumerate(labels) if v&(1<<k))].append(v)
    assert all(len(f)==8 for f in fibers.values())
    signatures=[]
    for i,j in PAIRS:
        A,B=fibers[1<<i],fibers[1<<j]
        values=[comm(a,b) for a in A for b in B]
        joint = [(square(a),square(b),comm(a,b)) for a in A for b in B]
        sig={"comm_distinct":len(set(values)),
             "comm_zero":values.count(0),
             "comm_rank":len(basis(values)),
             "comm_multiplicities":sorted(Counter(values).values()),
             "square_distinct":sorted([len(set(map(square,A))),len(set(map(square,B)))]),
             "joint_distinct":len(set(joint)),
             "joint_span_rank":len(basis([*map(square,A),*map(square,B),*values]))}
        signatures.append(sig)
    assert all(s==signatures[0] for s in signatures)
    return signatures[0]

def main():
    # Source pinning and free-word verification, including the 576 S4 products.
    subprocess.run([sys.executable,str(BASE/"verify.py")],check=True)
    cert = json.loads((BASE/"certificate.json").read_text())
    perms = [tuple((x.bit_length()-1) for x in p["columns"]) for p in cert["permutations"]]
    assert set(perms)==set(permutations(range(4)))
    orbit = {tuple(sorted((p[0],p[1]))) for p in perms}
    assert orbit==set(PAIRS)
    graphs = {frozenset(tuple(sorted((p[i],p[j]))) for i,j in ((0,1),(1,2),(2,3))) for p in perms}
    assert len(graphs)==12
    edges = frozenset((i,j) for i,j in PAIRS if legendre(P[i],P[j])==-1)
    stabilizer = [p for p in perms if frozenset(tuple(sorted((p[i],p[j]))) for i,j in edges)==edges]
    assert len(stabilizer)==2
    print("Legendre path:",[(P[i],P[j]) for i,j in sorted(edges)])
    print("Graph markings: 24 permutations, 12 distinct paths, 2 isomorphisms for an independently supplied path")
    print("Residual prime symmetry:",[[P[i] for i in p] for p in stabilizer])

    src=BASE.parent/"class2-quotient"
    gs=json.loads((src/"PACLAND-recovered-presentations.json").read_text())
    ds=json.loads((src/"PACLAND-group-ring-filter.json").read_text())
    profiles=[]
    for g,d in zip(gs,ds,strict=True):
        assert g["index"]==d["index"]
        sig=operational(g,d)
        profiles.append(sig)
        print("Operational index",g["index"],"all six pair signatures:",sig)
    assert all(s==profiles[0] for s in profiles)

    # Exact projective eigenvalue ratio, not just the determinant character.
    orders={}
    for p in P[1:]:
        s=next(i for i in range(p) if i*i%p==p-1)
        r=(1+2*s)*pow((1-2*s)%p,-1,p)%p
        orders[p]=order(r,p)
        print("p, sqrt(-1), eigenvalue ratio, order:",p,s,r,orders[p])
    assert orders=={13:12,17:16,29:14}
    assert legendre(5,13)==-1 and order(5,13)==4
    assert legendre(4,29)==1 and order(4,29)==14 and order(1,29)==1
    for power,p in ((112,13),(84,17),(48,29)):
        signature={q:n//math.gcd(n,power) for q,n in orders.items()}
        assert signature[p]=={13:3,17:4,29:7}[p] and all(signature[q]==1 for q in signature if q!=p)
        print("Isolation",power,signature)

    # Fourth-prime ambiguity: exact allowed residue classes, and explicit primes.
    modulus=4*5*13*17
    residues=[x for x in range(modulus) if x%4==1 and
              tuple(legendre(x,p) for p in P[:3])==(1,1,-1)]
    assert len(residues)==96 and 29 in residues
    def prime(n):
        return n>=2 and all(n%d for d in range(2,math.isqrt(n)+1))
    alternatives=[x for x in range(2,10000) if x%modulus in residues and prime(x)]
    assert alternatives[0]==29 and len(alternatives)>1
    print("Fourth-prime residues mod",modulus,":",len(residues))
    print("First ten matching prime candidates:",alternatives[:10])
    print("PASS marking obstruction, operational profiles, arithmetic controls")

if __name__=="__main__":
    main()
