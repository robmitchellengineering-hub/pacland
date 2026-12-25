"""Rational S4 representation and two-step bracket from presentation 0."""
from verify import actions, basis, deck, indices, labels, words, xor_sum
from sympy import Matrix, ZZ, eye, zeros
from sympy.matrices.normalforms import smith_normal_decomp
from itertools import combinations

def sums(relators):
    return Matrix([[w.count(x)-w.count(-x) for x in labels] for w in relators])

for i in indices:
    R = sums(words[i])
    D, U, V = smith_normal_decomp(R, domain=ZZ)
    assert D == U*R*V and abs(V.det()) == abs(U.det()) == 1
    assert list(D.diagonal()) == [1]*18 + [2]*3 + [0]*4
    W = V.inv()
    values = [xor_sum(deck[i][x] for x,k in zip(labels,W.row(r)) if k%2) for r in range(18,21)]
    span = {0}
    for v in values:
        span |= {y ^ v for y in span}
    assert span == {x for x in range(16) if x.bit_count()%2==0}
    if i == 0:
        projection, section, relations = V[:,21:], W[21:,:], U[21:,:]
print("PASS torsion maps onto the even-parity deck subspace of dimension three")

# Row vectors. Solve for an intertwiner with sign times the permutation representation.
pairs = list(combinations(range(4),2))
coordinates = {}
equations = []
for p, f in actions.items():
    P = Matrix([[int(x==y) for y in basis] for x in p])
    S = P.det()*P
    M = sums([f[x] for x in labels])
    F = section * M * projection
    assert M*projection == projection*F
    coordinates[p] = (F,S)
    if p in ((2,1,4,8), (2,4,8,1)):
        equations.append(Matrix.hstack(*[(F*E-E*S).reshape(16,1) for E in
                          [eye(16).row(k).reshape(4,4) for k in range(16)]]))
sol = Matrix.vstack(*equations).nullspace()
assert len(sol)==2
A,B = [v.reshape(4,4) for v in sol]
T = next(A+k*B for k in range(5) if (A+k*B).det())
H = Matrix([[1,1,1,1],[1,1,-1,-1],[1,-1,1,-1],[1,-1,-1,1]])
assert H*H.T == 4*eye(4)
constraints = []
for F,S in coordinates.values():
    assert F*T == T*S
    R = (H*S*H.inv())[1:,1:]
    assert R.T*R == eye(3) and R.det()==1
    constraints.append(Matrix.hstack(*[(R*E*R.T-E).reshape(9,1)
                       for E in [eye(9).row(k).reshape(3,3) for k in range(9)]]))
assert Matrix.vstack(*constraints).rank() == 8
print("PASS 24 actions on rational H1 are sign times permutation")
print("PASS rotation block has unique invariant bilinear form up to scale")
print("Intertwiner in Smith coordinates", T)
X = projection*T*H.inv()
area = []
for w in words[0]:
    prefix = zeros(1,4)
    row = zeros(1,6)
    for x in w:
        v = X.row(labels.index(abs(x))) * (1 if x>0 else -1)
        row += Matrix([[prefix[a]*v[b]-prefix[b]*v[a] for a,b in pairs]])
        prefix += v
    assert prefix.is_zero_matrix
    area.append(row)
C = relations*Matrix.vstack(*area)
print("Relation ranks in exterior square, mixed, rotational", C.rank(), C[:,:3].rank(), C[:,3:].rank())
assert C.rank() == C[:,:3].rank() == 3 and C[:,3:] == zeros(C.rows,3)
from sympy.matrices.normalforms import hermite_normal_form
from sympy import ilcm, igcd
L = (T*H.inv())[:,1:]
den = ilcm(*(x.q for x in L))
lattice = hermite_normal_form(Matrix((den*L).T.tolist())).T
gram = lattice*lattice.T
content = igcd(*[int(gram[i,j]*(1 if i==j else 2)) for i in range(3) for j in range(i,3)])
print("Projected lattice after clearing denominator", lattice)
print("Primitive Gram matrix",gram/content,"det", (gram/content).det())

# Divide out the common scalar of the projected lattice in orthogonal coordinates.
from itertools import product
scale = igcd(*map(int,lattice))
J = lattice/scale
assert J == Matrix([[2,0,0],[0,2,0],[1,1,1]])
assert J*J.T == gram/content
shell = sorted(v for v in product(range(-2,3), repeat=3)
               if sum(x*x for x in v)==4 and len({x%2 for x in v})==1)
assert len(shell)==6
print("Primitive norm-4 shell", shell)

def quat(a,b):
    x, y = Matrix(a[1:]), Matrix(b[1:])
    return (a[0]*b[0]-x.dot(y), *(a[0]*y+b[0]*x+x.cross(y)))

def hnf(rows):
    return hermite_normal_form(Matrix(rows).T).T

unit = (1,0,0,0)
axes = [(1,*x) for x in shell]
assert all(sum(t*t for t in q)==5 for q in axes)
pure = [(0,*J.row(i)) for i in range(3)]
# e_i^2 = -q(e_i). The four even monomials map to these quaternions.
even = [unit]+[quat(pure[i],pure[j]) for i,j in combinations(range(3),2)]
B0 = hnf([unit]+axes)
E = hnf(even)
assert B0 == Matrix.diag(1,2,2,2)
assert E == hnf([unit]+[quat(x,y) for x,y in product(axes,repeat=2)])
assert E.det() == 16 and E.det()/B0.det() == 2
for order in (B0,E):
    rows = order.tolist()
    assert hnf(rows + [quat(a,b) for a,b in product(rows,repeat=2)]) == order
assert all(sum(row[k] for k in (1,2,3))%4==0 for row in E.tolist())
print("PASS unit plus shell order", B0)
print("PASS even Clifford = unital span of two-letter products", E)
print("PASS index 2 and closure of both orders")
