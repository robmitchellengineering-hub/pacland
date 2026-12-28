"""Exact class-two obstruction to a noncyclic free quotient of presentation 0.

Use Python with SymPy. This computation is independent of central_lift_exact.
The printed matrices act on minors CX, CY, CZ, XY, XZ, YZ in that order.
"""
import json
from itertools import combinations, product
from pathlib import Path

from sympy import Matrix, ZZ, eye, zeros
from sympy.matrices.normalforms import smith_normal_form

source = Path(__file__).resolve().parent.parent / 'class2-quotient'
g = next(p for p in json.loads((source / 'PACLAND-recovered-presentations.json').read_text())
         if p['index'] == 0)
gen = g['generators']
words = [[a for a in w if abs(a) not in (3, 8, 23)] for w in g['words']]
assert sorted({abs(a) for w in words for a in w}) == gen
E = Matrix([[w.count(a) - w.count(-a) for a in gen] for w in words])
ix = [gen.index(a) for a in (19, 26, 27, 28)]
N = Matrix.hstack(*E.nullspace())
V = N*N[ix, :].inv()
assert E.shape == (36, 25) and V[ix, :] == eye(4)
assert E*V == zeros(36, 4) and all(a.is_Integer for a in V)
assert E[:, [i for i in range(25) if i not in ix]].rank() == 21


def heisenberg(u, v):
    """Central relator values for lifts (u_i,v_i,0), with cross term u*v'."""
    result = []
    for word in words:
        x = y = z = 0
        for a in word:
            i = gen.index(abs(a))
            p, q = u[i], v[i]
            if a < 0:
                z += p*q
                p, q = -p, -q
            z += x*q
            x += p
            y += q
        assert x == y == 0
        result.append(z)
    return Matrix(result)


pairs = list(combinations(range(4), 2))
Q = Matrix.hstack(*(heisenberg(V.col(i), V.col(j)) for i, j in pairs))
# Only reductions of the four free characters survive lifting to Z/4.
smith = smith_normal_form(E, domain=ZZ)
assert list(map(abs, smith.diagonal())) == [1]*18 + [2]*3 + [0]*4
# Six combinations with even exponent sums, indexed from zero.
sets = [[0, 1, 2, 3, 8, 9, 10, 11, 12, 13, 14, 15],
        [0, 3, 5, 7, 10, 11, 12, 15, 17, 19],
        [1, 2, 4, 6, 10, 11, 18, 19, 21, 22],
        [0, 3, 4, 6, 7, 12, 15, 16, 18, 19, 20, 21, 22, 25],
        [0, 3, 6, 8, 9, 10, 11, 13, 14, 16, 17, 19, 20, 26],
        [0, 1, 2, 3, 4, 6, 7, 10, 11, 14, 15, 16, 20, 27]]
B = Matrix([[int(i in s) for i in range(36)] for s in sets])
assert (B*E) % 2 == zeros(6, 25)
D = B*Q % 2
assert D.det() % 2 == 1
print('Parity constraints:', D.tolist())

# Cross-check every ordered pair of independent binary vectors by evaluating
# the 36 words afresh. Check alternation on all ordered basis pairs.
for i, j in product(range(4), repeat=2):
    z = heisenberg(V.col(i), V.col(j))
    sign = (i < j) - (i > j)
    expected = sign*Q.col(pairs.index(tuple(sorted((i, j))))) if i != j else zeros(36, 1)
    assert B*(z-expected) % 2 == zeros(6, 1)
vectors = list(product(range(2), repeat=4))[1:]
planes = set()
for u, v in product(vectors, repeat=2):
    if u == v:
        continue
    m = Matrix([u[i]*v[j] - u[j]*v[i] for i, j in pairs])
    direct = heisenberg(V*Matrix(u), V*Matrix(v))
    assert (B*direct-D*m) % 2 == zeros(6, 1)
    assert any(B*direct % 2)
    planes.add(tuple(m % 2))
assert len(planes) == 35
print('35/35 binary planes excluded for lifts with coordinates lifting to Z/4.')
