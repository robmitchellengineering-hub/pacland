"""Extract the transporter generators: derived N_j (6, square-zero) + centre T (5, torus)
as 35x35 matrices from the stabilizer structure constants. Verified derived square-zero."""
import json, sympy as s
st = json.load(open('scripts/h-reconstruction/audit-dec23/stabilizer--1.json'))
E = st['elementary']; B = s.Matrix.hstack(*[s.Matrix(v).applyfunc(s.Rational) for v in st['basis']]); n = 35; m = B.cols
pos = {tuple(e): i for i, e in enumerate(E)}
def to_mat(x):
    X = s.zeros(n)
    for k, (i, j) in enumerate(E): X[i, j] = x[k]
    return X
def br(x, y):
    Z = to_mat(x)*to_mat(y) - to_mat(y)*to_mat(x)
    return s.Matrix([Z[i, j] for i, j in E])
rows = list(B.T.rref()[1]); inv = B[rows, :].inv(); ad = []
for i in range(m):
    C = s.Matrix.hstack(*[br(B[:, i], B[:, j]) for j in range(m)])
    ad.append(inv * C[rows, :])
D = s.Matrix.hstack(*ad).columnspace()          # derived (6)
centre = s.Matrix.vstack(*ad).nullspace()       # centre (5)
def basis_to_mat(v): return to_mat(B * s.Matrix(v))
derived = [basis_to_mat(v) for v in D]
centres = [basis_to_mat(v) for v in centre]
assert all(s.simplify(a*b) == s.zeros(n) for a in derived for b in derived), "derived not square-zero"
# export as JSON
out = {'derived': [[str(x) for x in row] for mat in derived for row in mat.tolist()],
       'centre': [[str(x) for x in row] for mat in centres for row in mat.tolist()],
       'derived_count': len(derived), 'centre_count': len(centres)}
import pathlib
pathlib.Path('scripts/h-reconstruction/results/class2-quotient/TRANSPORTER-GENERATORS-DEC24.json').write_text(json.dumps(out))
print("extracted", len(derived), "derived +", len(centres), "centre generators; derived square-zero verified")
