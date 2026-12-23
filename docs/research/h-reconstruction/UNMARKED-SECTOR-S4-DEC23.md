# Unmarked sector S4 — Dec 23
Input from derived normalizer: active character labels 3,5,6,9,10,12 in F2^4, pairs (3,12),(5,10),(6,9), distinguished inactive 3D label 15 (verify against raw basis before promotion). Enumerated all ordered four nonzero columns in F2^4, retained invertible maps fixing 15, preserving active set and pair partition. Exactly 192 maps, 24 distinct induced active permutations. Reproduce:
```python
from itertools import product
S={3,5,6,9,10,12}
P={frozenset((3,12)),frozenset((5,10)),frozenset((6,9))}
out=[]
for cols in product(range(1,16),repeat=4):
    f=[0]*16
    for x in range(16):
        for i,c in enumerate(cols):
            if x>>i&1: f[x]^=c
    if len(set(f))==16 and f[15]==15 and {f[x] for x in S}==S and {frozenset(f[x] for x in p) for p in P}==P: out.append(f)
assert len(out)==192
assert len({tuple(f[x] for x in sorted(S)) for f in out})==24
```
Proof: S is even-weight hyperplane E minus 0 and 15. GL(E) fixing 15 has order 168/7=24; action on S faithful, isomorphic AGL(2,2)=S4 (dual affine plane of linear functionals taking 15 to 1). Each extends to F2^4 by choosing image of an odd vector in its 8-element coset. Kernel of restriction has order 8. Pair partition automatic from addition of 15. This yields exact S4 on active sectors for the combinatorial filter, not proof that these relabellings preserve full cup tensor or lift integrally. Compare with existing independent cubical S4 action on four exceptional characters via explicit equivariant map, not merely group order. No Lean replay. H open.
