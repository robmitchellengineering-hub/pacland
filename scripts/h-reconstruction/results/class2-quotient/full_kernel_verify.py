"""Definitive Level C test: verify Λ²(R) maps the full cup kernel K_{-1} to K_0."""
import json, sympy as s
from pathlib import Path
P = Path('/tmp/h-recon-inputs')
data = json.loads((P/'PACLAND-recovered-presentations.json').read_text())
fox = json.loads((P/'PACLAND-group-ring-filter.json').read_text())
def sign(c,t): return (-1)**(bin(c&t).count('1')%2)

# signed map -1 -> 0, map A
perm=[0,6,14,19,22,17,1,15,16,20,24,11,18,21,2,7,8,5,12,3,9,13,4,23,10]
neg={1,2,4,5,6,7,10,12,13,14,15,17,18,21,22,24}
deck_A=[1,4,2,8]
def cv(c): return [(c>>b)&1 for b in range(4)]
M_cols=[cv(c) for c in deck_A]
def MT(c): return sum((sum(cv(c)[b]*M_cols[j][b] for b in range(4))%2)<<j for j in range(4))

def extract(d,f):
    a=d['deck_images']; gs=d['generators']
    W=[[(gs.index(abs(x)),1 if x>0 else -1) for x in w if abs(x) in gs] for w in d['words']]
    B=[];Q=[];cobs=[]
    for c in range(16):
        A=s.Matrix([[sum(v*sign(c,t) for t,v in enumerate(z)) for z in row] for row in f['fox']])
        cob=s.Matrix([sign(c,t)-1 for t in a])
        ns=A.nullspace(); basis=[] if c==0 else [cob]; keep=[]
        for v in ns:
            if s.Matrix.hstack(*(basis+[v])).rank()>len(basis): basis.append(v); keep.append(v)
        B.append(keep); Q.append(s.Matrix.hstack(*A.T.nullspace()).T); cobs.append(cob)
    return B,Q,W,a,cobs
Bn,Qn,Wn,an,cobn = extract(data[0],fox[0])
B0,Q0,W0,a0,cob0 = extract(data[1],fox[1])
def buildPc(c):
    Pc=s.zeros(25,25)
    for i in range(25):
        j=perm[i]
        Pc[i,j]= -((-1)**(bin(c & a0[j]).count('1')%2)) if j in neg else 1
    return Pc
# assemble R
blocks={}
for c in range(16):
    d=MT(c)
    Bc=s.Matrix.hstack(*B0[c]) if B0[c] else s.zeros(25,0)
    Bd=Bn[d]; cobd=cobn[d]
    if not Bd: continue
    Aug=s.Matrix.hstack(s.Matrix.hstack(*Bd), cobd)
    X,params=Aug.gauss_jordan_solve(buildPc(c)*Bc)
    if params: X=X.subs({p:0 for p in params})
    blocks[(d,c)]=s.simplify(X[:len(Bd),:])
sd=[len(b) for b in Bn]; td=[len(b) for b in B0]
def off(dd):
    o=[0]
    for x in dd: o.append(o[-1]+x)
    return o
so=off(sd); to=off(td)
R=s.zeros(35,35)
for (d,c),blk in blocks.items():
    if blk.shape[0]: R[so[d]:so[d]+blk.shape[0], to[c]:to[c]+blk.shape[1]]=blk
R=s.simplify(R)

# flattened H1 basis: list of (sector c, vector v)
def h1_flat(B):
    out=[]
    for c in range(16):
        for v in B[c]:
            out.append((c, v))
    return out
h1n = h1_flat(Bn); h10 = h1_flat(B0)
assert len(h1n)==35 and len(h10)==35

# cup of two H1 vectors
def cup(B,Q,W,a,c,e,u,v):
    vals=[]
    for w in W:
        t=0;p=0;q=0;area=0
        for g,sg in w:
            z=t^a[g]; base=t if sg==1 else z
            x=sg*sign(c,base)*u[g]; y=sg*sign(e,base)*v[g]
            area+=p*y-q*x;p+=x;q+=y;t=z
        vals.append(area/2)
    return s.Matrix(vals), Q[c^e]

# Build the cup matrix T (H2-dim x 595) and the kernel for a given side.
def cup_kernel(B,Q,W,a):
    h1 = h1_flat(B)
    # total H2 dim
    h2dims = [Q[c].shape[0] for c in range(16)]
    h2off = off(h2dims)
    H2tot = h2off[-1]
    cols = []
    for i in range(35):
        c,u = h1[i]
        for j in range(i+1,35):
            e,v = h1[j]
            area, Qce = cup(B,Q,W,a,c,e,u,v)
            val = Qce * area  # H2_{c^e} coordinates
            col = s.zeros(H2tot,1)
            col[h2off[c^e]:h2off[c^e]+val.shape[0], 0] = val
            cols.append(col)
    T = s.Matrix.hstack(*cols)  # H2tot x 595
    K = s.Matrix.hstack(*T.nullspace())  # 595 x kernel-dim
    return T, K, h1, h2dims

Tn, Kn, _, h2dn = cup_kernel(Bn,Qn,Wn,an)
T0, K0, _, h2d0 = cup_kernel(B0,Q0,W0,a0)
print("kernel dims: -1 =", Kn.shape[1], ", 0 =", K0.shape[1], "(expect 560 each)")

# Λ²(R): 595 x 595, maps pairs (i<j) to (a<b) with entry det R[[a,b],[i,j]]
pairs = [(i,j) for i in range(35) for j in range(i+1,35)]
L2 = s.zeros(595,595)
for a,(p,q) in enumerate(pairs):
    for b,(i,j) in enumerate(pairs):
        L2[a,b] = R[p,i]*R[q,j] - R[p,j]*R[q,i]
L2 = s.simplify(L2)

# verify Λ²(R) K_{-1} ⊆ K_0: for each kernel column, Λ²(R)*v is in span(K_0)
img = L2 * Kn  # 595 x 560
# check img columns are in span(K0): joint rank of [K0, img] == K0 rank
joint = s.Matrix.hstack(K0, img)
rk0 = K0.rank(); rkj = joint.rank()
print("Λ²(R)K_{-1} ⊆ K_0?", rkj == rk0, f"(joint rank {rkj} vs kernel rank {rk0})")
