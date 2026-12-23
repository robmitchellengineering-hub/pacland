"""Correct block-0 β-plane constraint using the ACTUAL basis matrices (not the assumed form)."""
import json, sympy as s
from itertools import combinations

inputs = json.load(open('results/target-2/inputs.json'))
basis = [s.Matrix([[s.Rational(x) for x in row] for row in M]) for M in inputs['basis']]
mu_ref = s.Matrix([[s.Rational(x) for x in row] for row in inputs['mu_ref']])
ps = list(combinations(range(35),2))

# sector-0 columns: pairs (i,j) both in block 0 (indices 0..3)
s0_cols = [k for k,(i,j) in enumerate(ps) if i<4 and j<4]
mu0 = mu_ref[:, s0_cols]
K0mat = s.Matrix.hstack(*mu0.nullspace())  # 6x3 (the β-plane)

# R_0 = Σ x_i basis[i][0:4,0:4] for i=0..3 (the actual block-0 centralizer)
x = s.symbols('x0:4')
R0 = sum((x[i]*basis[i][0:4,0:4] for i in range(4)), s.zeros(4))

def wedge2_4x4(M):
    ps4 = [(0,1),(0,2),(0,3),(1,2),(1,3),(2,3)]
    W = s.zeros(6,6)
    for a,(i,j) in enumerate(ps4):
        for b,(u,v) in enumerate(ps4):
            W[a,b] = M[u,i]*M[v,j] - M[v,i]*M[u,j]
    return W
W2 = wedge2_4x4(R0)
img = W2 * K0mat  # 6x3
ann = K0mat.T.nullspace()
eqs = []
for y in ann:
    for c in range(3):
        e = s.expand((y.T*img[:,c])[0])
        if e != 0: eqs.append(e)
print("block-0 β-plane constraint equations (using actual basis):")
for e in eqs: print("  ", e)
# solve for x0..x3
sol = s.solve(eqs, list(x), dict=True)
print("solutions:", sol)
# also check the determinant of R0 on block 0
detR0 = s.factor(R0.det())
print("det(R0) =", detR0)
