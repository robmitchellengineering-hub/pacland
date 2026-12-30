"""Efficient definitive test: does R preserve the FULL cup product? Compare the cup matrices'
kernels WITHOUT building the 595x595 Λ²(R). For each pair (i,j) compute cup0(R u_i, R u_j) and
compare the transported cup matrix T'_0 with the source T_{-1} (same nullspace <=> transport correct)."""
import json, sympy as s
from pathlib import Path
P = Path('/tmp/h-recon-inputs')
data = json.loads((P/'PACLAND-recovered-presentations.json').read_text())
fox = json.loads((P/'PACLAND-group-ring-filter.json').read_text())
def sign(c,t): return (-1)**(bin(c&t).count('1')%2)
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
blocks={}
for c in range(16):
    d=MT(c)
    Bc=s.Matrix.hstack(*B0[c]) if B0[c] else s.zeros(25,0)
    Bd=Bn[d]; cobd=cobn[d]
    if not Bd: continue
    Aug=s.Matrix.hstack(s.Matrix.hstack(*Bd), cobd)
    X,params=Aug.gauss_jordan_solve(buildPc(c)*Bc)
    if params: X=X.subs({p:0 for p in params})
    blocks[(d,c)]=X[:len(Bd),:]
sd=[len(b) for b in Bn]; td=[len(b) for b in B0]
def off(dd):
    o=[0]
    for x in dd: o.append(o[-1]+x)
    return o
so=off(sd); to=off(td)
R=s.zeros(35,35)
for (d,c),blk in blocks.items():
    if blk.shape[0]: R[so[d]:so[d]+blk.shape[0], to[c]:to[c]+blk.shape[1]]=blk

# map a 35-vector to the target generator coordinates (25-dim)
def to_gen(vec, B):
    out = s.zeros(25,1)
    for c in range(16):
        for k,v in enumerate(B[c]):
            out += vec[so[c]+k,0] * v
    return out

# cup of two 25-dim generator vectors in sectors c,e
def cup(B,Q,W,a,c,e,u,v):
    vals=[]
    for w in W:
        t=0;p=0;q=0;area=0
        for g,sg in w:
            z=t^a[g]; base=t if sg==1 else z
            x=sg*sign(c,base)*u[g]; y=sg*sign(e,base)*v[g]
            area+=p*y-q*x;p+=x;q+=y;t=z
        vals.append(area/2)
    return s.Matrix(vals)

# source basis: sector c of source vector u_i -> (c, u_i)
h1n=[]
for c in range(16):
    for v in Bn[c]:
        h1n.append((c, v))
# target basis similar (for R u_i we need the sector)
h10=[]
for c in range(16):
    for v in B0[c]:
        h10.append((c, v))

# transported cup value: R u_i is a 35-vec; map to target gen coords, get its sector (dominant)
# R u_i lives in sectors: since R is block (d,c) with d=MT(c), R maps source sector d -> target c.
# source basis vector index i is in some source sector d; its image is in target sector c=MT^{-1}(d).
def MT_inv(c):
    # find c' with MT(c') = c (M is a permutation matrix, so invertible)
    for c2 in range(16):
        if MT(c2)==c: return c2
    return None

# Build transported cup matrix columns: for each pair (i<j) in SOURCE basis,
# cup0(R u_i, R u_j) computed in the target.
def transported_cup_cols(R, B0, Q0, W0, a0):
    cols=[]
    for i in range(35):
        d_i, _ = h1n[i]
        c_i = MT_inv(d_i)
        u_i = to_gen(R[:, i], B0)  # 25-dim target vector
        for j in range(i+1,35):
            d_j, _ = h1n[j]
            c_j = MT_inv(d_j)
            u_j = to_gen(R[:, j], B0)
            area = cup(B0,Q0,W0,a0, c_i, c_j, u_i, u_j)
            cols.append(area)
    return cols

print("computing source cup matrix T_{-1} ...")
# source cup matrix: cup_n(u_i,u_j) in source H2 coords
def cup_matrix(B,Q,W,a):
    h1=[]
    for c in range(16):
        for v in B[c]: h1.append((c,v))
    h2dims=[Q[c].shape[0] for c in range(16)]
    h2off=off(h2dims); H2tot=h2off[-1]
    cols=[]
    for i in range(35):
        c,u=h1[i]
        for j in range(i+1,35):
            e,v=h1[j]
            area=cup(B,Q,W,a,c,e,u,v)
            val=Q[c^e]*area
            col=s.zeros(H2tot,1); col[h2off[c^e]:h2off[c^e]+val.shape[0],0]=val
            cols.append(col)
    return s.Matrix.hstack(*cols), h1
Tn, _ = cup_matrix(Bn,Qn,Wn,an)
print("T_{-1} shape:", Tn.shape, "rank:", Tn.rank())

# transported: build T'_0 columns (in target H2 coords)
print("computing transported cup matrix T'_0 ...")
def transported_cup_matrix(R, B0, Q0, W0, a0):
    h2dims=[Q0[c].shape[0] for c in range(16)]
    h2off=off(h2dims); H2tot=h2off[-1]
    cols=[]
    for i in range(35):
        d_i,_=h1n[i]; c_i=MT_inv(d_i)
        u_i=to_gen(R[:,i],B0)
        for j in range(i+1,35):
            d_j,_=h1n[j]; c_j=MT_inv(d_j)
            u_j=to_gen(R[:,j],B0)
            area=cup(B0,Q0,W0,a0,c_i,c_j,u_i,u_j)
            val=Q0[c_i^c_j]*area
            col=s.zeros(H2tot,1); col[h2off[c_i^c_j]:h2off[c_i^c_j]+val.shape[0],0]=val
            cols.append(col)
    return s.Matrix.hstack(*cols)
Tt = transported_cup_matrix(R, B0, Q0, W0, a0)
print("T'_0 shape:", Tt.shape, "rank:", Tt.rank())
# compare kernels: nullspace dims should match and the row spaces should be GL-related.
Kn = s.Matrix.hstack(*Tn.nullspace())
Kt = s.Matrix.hstack(*Tt.nullspace())
print("kernel dims: source", Kn.shape[1], "transported", Kt.shape[1], "(expect both 560)")

# DEFINITIVE: do T_{-1} and T'_0 share the same nullspace? (joint rank == 560 iff transport correct)
joint = s.Matrix.hstack(Kn, Kt)
jr = joint.rank()
print("DEFINITIVE: nullspace(T_{-1}) == nullspace(T'_0)?", jr == Kn.shape[1], f"(joint rank {jr} vs 560)")
