# Binary character completion

The deck map factors through pi, so the common kernel target simplifies
to ker(pi) intersect ker(rho_generic) intersect ker(chi).

Exact XOR elimination on the 36 x 25 exponent matrix gives rank 18
over F2, hence H^1(G,F2) has dimension 7. Deck characters have rank 4.
The three integral first-jet columns have identical reductions mod 2.
Together with chi mod 2 and deck columns the rank is 5, not 7.

Two additional binary characters, specified by generator labels with
value one (all other labels zero):
alpha: 1,4,5,6,7,9,11,12,13,15,16,18,19
beta: 2,4,5,6,10,11,13,16,17,18,21,28

These extend the rank-five span to rank seven. Exact binary elimination
was executed on the archived presentation. This is completion of the
specified linear mod-two observables, NOT proof that alpha or beta
cannot be inferred from the full generic quaternion representation.

Replay:
```python
from discover import data, fil
from sympy import Matrix
g=data[1]
gs=g['generators']
def mask(xs): return sum(1<<i for i,x in enumerate(gs) if x in xs)
def rank(xs):
    b=[]
    for x in xs:
        for y in b: x=min(x,x^y)
        if x: b.append(x)
    return len(b)
E=[sum((sum(abs(y)==x for y in w)%2)<<i for i,x in enumerate(gs)) for w in fil(g)]
D=[sum(((v>>j)&1)<<i for i,v in enumerate(g['deck_images'])) for j in range(4)]
a=mask([1,4,5,6,7,9,11,12,13,15,16,18,19])
b=mask([2,4,5,6,10,11,13,16,17,18,21,28])
C=D+[7924447,1381120]
assert rank(E)==18 and rank(D)==4 and rank(C)==5
assert all((e&c).bit_count()%2==0 for e in E for c in C+[a,b])
assert rank(C+[a,b])==7
```

Next: compare these characters with norm-squareclass readings of the
generic quaternion family, and use the existing class-two certificate
to identify remaining central commutator directions. No Lean replay.
