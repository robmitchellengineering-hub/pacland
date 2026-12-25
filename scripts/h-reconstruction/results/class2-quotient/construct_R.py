"""Construct the rational intertwiner R_i for -1 -> 8 (same deck action) blockwise:
block 0 = hyperplane map (β-plane), blocks 1-15 = off-diagonal cascade (linear given R_0)."""
import json, sympy as s
from itertools import combinations
from pathlib import Path
P = Path('/tmp/h-recon-inputs')
data = json.loads((P/'PACLAND-recovered-presentations.json').read_text())
fox = json.loads((P/'PACLAND-group-ring-filter.json').read_text())
def sign(c,t): return (-1)**(bin(c&t).count('1')%2)

def extract(d,f):
    a=d['deck_images']; gs=d['generators']
    W=[[(gs.index(abs(x)),1 if x>0 else -1) for x in w if abs(x) in gs] for w in d['words']]
    B=[];Q=[]
    for c in range(16):
        A=s.Matrix([[sum(v*sign(c,t) for t,v in enumerate(z)) for z in row] for row in f['fox']])
        cob=s.Matrix([sign(c,t)-1 for t in a])
        ns=A.nullspace(); basis=[] if c==0 else [cob]; keep=[]
        for v in ns:
            if s.Matrix.hstack(*(basis+[v])).rank()>len(basis): basis.append(v); keep.append(v)
        B.append(keep); Q.append(s.Matrix.hstack(*A.T.nullspace()).T)
    return B,Q,W,a

Bn,Qn,Wn,an = extract(data[0], fox[0])        # -1
B8,Q8,W8,a8 = extract(data[[-1,0,2,8,10].index(8)], fox[[-1,0,2,8,10].index(8)])  # 8
mult=[len(b) for b in Bn]

def cup(B,Q,W,a, c,e,u,v):
    vals=[]
    for w in W:
        t=0;p=0;q=0;area=0
        for g,sg in w:
            z=t^a[g]; base=t if sg==1 else z
            x=sg*sign(c,base)*u[g]; y=sg*sign(e,base)*v[g]
            area+=p*y-q*x;p+=x;q+=y;t=z
        vals.append(area/2)
    return Q[c^e]*s.Matrix(vals)

# block-0 diagonal kernel (β-plane) for -1 and 8
def diag_kernel(B,Q,W,a):
    cols=[]
    for i in range(4):
        for j in range(i+1,4):
            cols.append(cup(B,Q,W,a,0,0,B[0][i],B[0][j]))
    T=s.Matrix.hstack(*cols)
    return s.Matrix.hstack(*T.nullspace())  # 6 x 3 (β-plane)

Kn0 = diag_kernel(Bn,Qn,Wn,an)  # 6x3
K80 = diag_kernel(B8,Q8,W8,a8)  # 6x3

# R_0 = Σ x_i basis_0[i], where basis_0 = the 4 block-0 basis matrices.
# The block-0 centralizer (from the derived centralizer) is 4-dim. But for the FULL intertwiner,
# R_0 is a general GL(4) map (16 params), NOT restricted to the centralizer.
# The β-plane constraint Λ²(R_0) K_{−1,0} = K_{8,0} determines R_0 up to the β-plane stabilizer.
# Solve: Λ²(R_0) Kn0 = K80  (map the −1 β-plane to the 8 β-plane).
x = s.symbols('r0:16')
R0 = s.Matrix(4,4,list(x))
def wedge2_4(M):
    ps4=[(0,1),(0,2),(0,3),(1,2),(1,3),(2,3)]
    W=s.zeros(6,6)
    for a,(i,j) in enumerate(ps4):
        for b,(u,v) in enumerate(ps4):
            W[a,b]=M[u,i]*M[v,j]-M[v,i]*M[u,j]
    return W
W2 = wedge2_4(R0)
img = W2 * Kn0  # 6x3, should be in span(K80)
ann = K80.T.nullspace()  # y with y^T K80 = 0
eqs=[]
for y in ann:
    for c in range(3):
        e=s.expand((y.T*img[:,c])[0])
        if e!=0: eqs.append(e)
print("block-0 β-plane constraint equations:", len(eqs), "(nonlinear, maps Kn0 -> K80)")
# This is a nonlinear (quadratic) system in 16 unknowns; the β-plane maps determine R_0 up to the
# stabilizer of the target β-plane. Solve a single chart (fix one entry) to get a witness.
# Fix r0=1 (chart), solve.
sol = s.solve([e for e in eqs[:6]], list(x[1:8]), dict=True) if len(eqs)>=6 else None
print("partial solve (first 6 eqs, 7 vars):", "has solutions" if sol else "underdetermined/none")
print("(full nonlinear solve of the 16-variable β-plane transport is the remaining step)")
