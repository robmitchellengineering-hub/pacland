"""Exact replay of derived symmetry reconstruction; run from any directory."""
import json
from pathlib import Path
from itertools import combinations
import sympy as s

d=json.loads(Path(__file__).with_name("group-extract.json").read_text())
N=[s.Matrix(m).applyfunc(s.Rational) for m in d["derived_mats"]]
n=d["total"]
assert len(N)==6 and n==35
assert all(A*B==s.zeros(n) for A in N for B in N)
assert s.Matrix.hstack(*[A.reshape(n*n,1) for A in N]).rank()==6
I=s.Matrix.hstack(*N)
F=s.Matrix.vstack(*N)
assert I.rank()==9 and n-F.rank()==28
blocks={}
offset=0
for c,k in enumerate(d["mult"]):
    blocks[c]=s.Matrix.hstack(*[A[offset:offset+k,offset:offset+k].reshape(k*k,1) for A in N])
    offset+=k
active=[c for c,B in blocks.items() if B.rank()]
assert active==[0,3,5,6,9,10,12]
assert [blocks[c].rank() for c in active]==[3,1,1,1,1,1,1]
sets=[]
for k in range(1,8):
    sets=[list(C) for C in combinations(active,k) if s.Matrix.vstack(*[blocks[c] for c in C]).rank()==6]
    if sets: break
assert k==4 and len(sets)==8
t=s.Matrix(s.symbols("t1:7"))
A=sum((v*M for v,M in zip(t,N)),s.zeros(n))
a=t[0]+t[1]+t[4]+t[5]
b=t[2]+t[3]
c=t[1]+t[4]
assert s.expand(A[0,0]+(a-b)/2)==0
assert s.expand(A[1,0]+(a+b)/2)==0
assert s.expand(A[3,0]-c)==0
offset=0
for chi,k in enumerate(d["mult"]):
    if chi in active[1:]:
        assert A[offset,offset+1]==t[active.index(chi)-1]
    offset+=k
print(json.dumps({"pair_products_zero":36,"generator_rank":6,"image_rank":9,"fixed_dimension":28,"active_sectors":active,"minimal_sets":sets},indent=2))
