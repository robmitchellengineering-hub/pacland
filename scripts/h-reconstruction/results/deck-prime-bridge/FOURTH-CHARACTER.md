# Explicit fourth rational character

Continuation of JET-ABELIANIZATION-OBSTRUCTION.md.
In the presentation-0 generator order
1,2,4,5,6,7,9,10,11,12,13,14,15,16,17,18,19,20,21,22,24,25,26,27,28
take chi =
-2,0,2,0,2,0,2,0,-1,-1,0,-2,1,2,4,0,1,0,1,-2,1,0,0,0,0.

All 36 exponent-row dot products were checked exactly and equal zero.
The combined first-jet/chi minor on generators 24,26,27,28 is
[[1,-1,-1,1],[1,1,1,0],[-2,2,0,0],[-2,0,0,0]]
with determinant -4 (absolute value 4). Thus the combined map has rank
four and recovers rational H_1, using the existing rank-four certificate.
chi is surjective since chi(24)=1.

The free-product map pi erases generator 1, whereas chi(1)=-2, so chi
does not factor through pi. This does not prove independence from the
combined full generic quaternion representation and pi.

Stronger separation target: let K=ker(delta) intersect ker(pi) intersect
ker(generic quaternion) intersect ker(chi). Compute its image in the
existing finite 2-group quotients. A nontrivial finite image of an
explicit word in K proves that those quotients add independent
information. Do not infer K trivial from rank four.

Replay in Python with SymPy:
from discover import data, fil
from sympy import Matrix
g=data[1]
c=Matrix([-2,0,2,0,2,0,2,0,-1,-1,0,-2,1,2,4,0,1,0,1,-2,1,0,0,0,0])
E=Matrix([[w.count(x)-w.count(-x) for x in g['generators']] for w in fil(g)])
assert E*c==Matrix.zeros(36,1)
assert Matrix([[1,-1,-1,1],[1,1,1,0],[-2,2,0,0],[-2,0,0,0]]).det()!=0

Status: integer dot products and jet relator identities executed via
exact small-integer arithmetic. Character found by numerical elimination
then rounded and independently verified exactly; no Lean replay.
