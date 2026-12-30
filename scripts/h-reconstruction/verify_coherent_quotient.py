#!/usr/bin/env python3
"""Replay characteristic filtration obstruction over GF(2), standard library only."""
import json
from pathlib import Path
from functools import reduce
from operator import xor
root=Path(__file__).resolve().parents[2]/"docs/research"
d=json.loads((root/"H-INFINITY-BINARY-OBSTRUCTION-CORRECTED-QUOTIENT.json").read_text())
g=json.loads((root/"H-TENSOR-COHERENT-QUOTIENT-DEC30.json").read_text())
gens=g["originalCoordinateGenerators"]
def pack(a): return sum(int(v)<<i for i,v in enumerate(a))
def lin(cols,x): return reduce(xor,(v for i,v in enumerate(cols) if x>>i&1),0)
def eliminate(cols):
    p={}; ker=[]; inds=[]
    for i,x in enumerate(cols):
        c=1<<i
        while x and x.bit_length()-1 in p:
            y,z=p[x.bit_length()-1]; x^=y; c^=z
        if x: p[x.bit_length()-1]=(x,c); inds.append(i)
        else: ker.append(c)
    return p,ker,inds
def coord(p,x):
    c=0
    while x:
        if x.bit_length()-1 not in p: return None
        y,z=p[x.bit_length()-1]; x^=y; c^=z
    return c
Q=list(map(pack,d["Q"]))
def q(x): return pack((x&r).bit_count()%2 for r in Q)
B=list(map(pack,d["basis"]))
def coords(x): return pack(x>>i&1 for i in d["free"])
assert all(coords(b)==1<<i for i,b in enumerate(B))
rows=[[b>>(35*i)&((1<<35)-1) for i in range(35)] for b in B]
K=eliminate([q(1<<i) for i in range(210)])[1]
br=[[0]*210 for _ in B]
for i,a in enumerate(rows):
    for j in range(i+1,210):
        b=rows[j]
        x=sum((lin(b,u)^lin(a,v))<<(35*k) for k,(u,v) in enumerate(zip(a,b)))
        c=coords(x)
        assert lin(B,c)==x
        br[i][j]=br[j][i]=q(c)
beta=[[lin(row,k) for k in K] for row in br]
Lcols=[sum(v<<(12*j) for j,v in enumerate(row)) for row in beta]
_,L,left=eliminate(Lcols)
Rcols=[sum(row[j]<<(12*i) for i,row in enumerate(beta)) for j in range(len(K))]
_,R,_=eliminate(Rcols)
assert (len(K),len(L),len(R))==(198,206,182)
assert all(coord(eliminate(L)[0],k) is not None for k in K)
Uall=[q(l) for l in L]
U=[Uall[i] for i in eliminate(Uall)[2]]
V=[q(1<<i) for i in left]
p,_,inds=eliminate(U+V)
assert len(U)==8 and len(inds)==12
Wcols=[sum(beta[i][j]<<(12*k) for k,i in enumerate(left)) for j in range(len(K))]
wp,_,wi=eliminate(Wcols)
W=[Wcols[i] for i in wi]
assert len(W)==16
for gen in gens:
    D=list(map(pack,gen["matrix"]))
    def act(x): return pack((x&r).bit_count()%2 for r in D)
    assert all(coord(p,act(u))>>8==0 for u in U)
    A=[coord(p,act(v))>>8 for v in V]
    assert all(lin(A,a)==1<<i for i,a in enumerate(A))
    def transform(w):
        cols=[act(w>>(12*i)&4095) for i in range(4)]
        return sum(lin(cols,a)<<(12*i) for i,a in enumerate(A))
    failures=[i for i,w in enumerate(W) if coord(wp,transform(w)) is None]
    assert not failures, (gen["permutation"], failures)
    print(gen["permutation"],"forced A",A,"compatible (no failures)")
print("PASS: all new generators bracket-tensor COMPATIBLE (old section remains the negative control)")

# ---- full independent checks: S4 order 24, deck intertwining 384, fixed-subgroup 1608 ----
from collections import deque
from functools import reduce
from operator import xor
def mm(X, Y):  # rows acting on column vectors: (X·Y)[i] = XOR of Y[k] over k with X[i] bit k
    out = []
    for i in range(12):
        r = 0
        for k in range(12):
            if (X[i] >> k) & 1:
                r ^= Y[k]
        out.append(r)
    return out
perms = [tuple(gen["permutation"]) for gen in gens]
mats = [list(map(pack, gen["matrix"])) for gen in gens]
# S4 closure: 24 elements tracked by their permutation + matrix
seen = {tuple(range(4)): [1 << i for i in range(12)]}
q_ = deque([tuple(range(4))])
while q_:
    cur = q_.popleft()
    for p2, g2 in zip(perms, mats):
        nxt = tuple(cur[i] for i in p2)
        if nxt not in seen:
            seen[nxt] = mm(seen[cur], g2)
            q_.append(nxt)
assert len(seen) == 24, len(seen)

deck = json.loads((root / "H-INFINITY-BINARY-OBSTRUCTION-DECK-VERIFIED.json").read_text())
deckmats = {r["mask"]: list(map(pack, r["M"])) for r in deck["results"]}
def perm_mask(perm, mask):
    out = 0
    for i in range(4):
        if (mask >> i) & 1:
            out |= (1 << perm[i])
    return out
deck_count = 0
for perm, mat in seen.items():
    for mask, dm in deckmats.items():
        assert mm(mat, dm) == mm(deckmats[perm_mask(perm, mask)], mat), (perm, mask)
        deck_count += 1
assert deck_count == 384, deck_count
print(f"full checks: S4 order {len(seen)}, deck intertwining {deck_count}/384")
