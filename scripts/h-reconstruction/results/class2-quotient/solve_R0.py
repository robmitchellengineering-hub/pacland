"""Solve the block-0 β-plane transport (find a witness R_0 mapping K_{−1,0} -> K_{8,0})."""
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
Bn,Qn,Wn,an = extract(data[0], fox[0])
B8,Q8,W8,a8 = extract(data[[-1,0,2,8,10].index(8)], fox[[-1,0,2,8,10].index(8)])
def cup(B,Q,W,a,c,e,u,v):
    vals=[]
    for w in W:
        t=0;p=0;q=0;area=0
        for g,sg in w:
            z=t^a[g]; base=t if sg==1 else z
            x=sg*sign(c,base)*u[g]; y=sg*sign(e,base)*v[g]
            area+=p*y-q*x;p+=x;q+=y;t=z
        vals.append(area/2)
    return Q[c^e]*s.Matrix(vals)
def diag_kernel(B,Q,W,a):
    cols=[cup(B,Q,W,a,0,0,B[0][i],B[0][j]) for i in range(4) for j in range(i+1,4)]
    T=s.Matrix.hstack(*cols)
    return s.Matrix.hstack(*T.nullspace())
Kn0 = diag_kernel(Bn,Qn,Wn,an); K80 = diag_kernel(B8,Q8,W8,a8)

# R_0 with a fixed chart: set the identity-like entries and solve the quadratic system.
# The 9 constraint equations are quadratic in 16 entries. Fix 7 entries via a chart to leave 9.
# Simplest chart: require R_0 to be the hyperplane-transport plus a free linear part.
# The β-plane of -1 (normal n_{-1}=(-1,1,-1,1)) maps to the β-plane of 8 (normal n_8=(-1,1,0,0)).
# R_0 must send the hyperplane H_{-1}=ker(n_{-1}) to H_8=ker(n_8): R_0^T n_8 = λ n_{-1}.
# A specific R_0: the rank-1 + identity adjustment R_0 = I + (n_8 − n_{-1}) n_{-1}^T/(n_{-1}·n_{-1}) maps n_{-1}->n_8.
n_ref = s.Matrix([-1,1,-1,1]); n_8v = s.Matrix([-1,1,0,0])
# R_0 maps H_ref -> H_8 iff R_0^T n_8 = λ n_ref. Construct R_0^T = I + (n_ref − n_8) n_8^T/(n_8·n_8).
R0T = s.eye(4) + (n_ref - n_8v) * n_8v.T / (n_8v.T*n_8v)[0]
R0_witness = R0T.T
# verify R0 maps the hyperplane: R0^T n_8 = n_ref
assert s.simplify(R0_witness.T * n_8v) == n_ref, "hyperplane map failed"
def wedge2_4(M):
    ps4=[(0,1),(0,2),(0,3),(1,2),(1,3),(2,3)]
    W=s.zeros(6,6)
    for a,(i,j) in enumerate(ps4):
        for b,(u,v) in enumerate(ps4):
            W[a,b]=M[u,i]*M[v,j]-M[v,i]*M[u,j]
    return W
W2 = wedge2_4(R0_witness)
img = W2 * Kn0  # 6x3
joint = s.Matrix.hstack(K80, img).rank()
print("R0_witness maps Kn0 into K80?", joint == K80.rank(), "(joint rank", joint, ", target", K80.rank(), ")")
print("R0_witness det =", s.simplify(R0_witness.det()))
print("R0 =", R0_witness.tolist())
