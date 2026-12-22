# Embedded gluing comparison

Executed exact SymPy computation on the five archived gluing JSON certificates. For each, read rational matrices B and M, form A=4 M^{-1} B, assert all entries integral, and compute column Hermite normal form H(A). The equality classes are {-1}, {0,2}, {8,10}. Here -1 denotes original. This is coordinate equality only; blockwise GL(Z) equivalence between the three forms remains open. No Lean build.

Replay:
```python
import sympy as s, json
from sympy.matrices.normalforms import hermite_normal_form
H={}
for i in [-1,0,2,8,10]:
    d=json.load(open(f'gluing-{i}.json'))
    B=s.Matrix(d['B']).applyfunc(s.Rational)
    M=s.Matrix(d['M']).applyfunc(s.Rational)
    A=4*M.inv()*B
    assert all(x.q==1 for x in A)
    H[i]=hermite_normal_form(A.applyfunc(int))
assert H[0]==H[2] and H[8]==H[10]
assert len({tuple(h) for h in H.values()})==3
```
