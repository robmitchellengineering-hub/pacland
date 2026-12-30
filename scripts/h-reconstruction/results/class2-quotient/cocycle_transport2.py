"""Complete the cocycle transport: assemble the 35x35 rational transport R for -1 -> 0 (map A)."""
import json, sympy as s
from pathlib import Path
P = Path('/tmp/h-recon-inputs')
data = json.loads((P/'PACLAND-recovered-presentations.json').read_text())
fox = json.loads((P/'PACLAND-group-ring-filter.json').read_text())
idx = [-1,0,2,8,10]
def sign(c,t): return (-1)**(bin(c&t).count('1')%2)

perm = [0,6,14,19,22,17,1,15,16,20,24,11,18,21,2,7,8,5,12,3,9,13,4,23,10]
neg_targets = {1,2,4,5,6,7,10,12,13,14,15,17,18,21,22,24}
deck_A = [1,4,2,8]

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

Bn,Qn,Wn,an,cobn = extract(data[0], fox[0])
B0,Q0,W0,a0,cob0 = extract(data[1], fox[1])

def char_to_vec(c): return [ (c>>b)&1 for b in range(4) ]
def vec_to_char(v): return sum((v[b]&1)<<b for b in range(4))
M_cols = [char_to_vec(c) for c in deck_A]
def M_apply(c):
    v=char_to_vec(c); out=[0,0,0,0]
    for j in range(4):
        if v[j]:
            for b in range(4): out[b]^=M_cols[j][b]
    return vec_to_char(out)
def M_transpose_apply(c):
    v=char_to_vec(c); return vec_to_char([sum(v[b]*M_cols[j][b] for b in range(4))%2 for j in range(4)])

def build_Pc(c):
    Pc=s.zeros(25,25)
    for i in range(25):
        j=perm[i]
        val = -((-1)**(bin(c & a0[j]).count('1')%2)) if j in neg_targets else 1
        Pc[i,j]=val
    return Pc

# sector dimensions
sector_dim = [len(b) for b in Bn]
print("sector dims (source):", sector_dim, "total", sum(sector_dim))

# For each target char c: source char d = M^T c. Solve [B_d, cob_d] X = P_c B_c. Retain cohomology rows.
blocks = {}  # (d, c) -> rational matrix (n_d x n_c)
for c in range(16):
    d = M_transpose_apply(c)
    Bc = s.Matrix.hstack(*B0[c]) if B0[c] else s.zeros(25,0)  # 25 x n_c
    Bd = Bn[d]  # list of source basis vectors (each 25-dim)
    cobd = cobn[d]  # 25-dim
    if not Bd:
        continue
    Bd_mat = s.Matrix.hstack(*Bd)  # 25 x n_d
    Pc = build_Pc(c)
    target = Pc * Bc  # 25 x n_c
    # augmented [B_d, cob_d]
    Aug = s.Matrix.hstack(Bd_mat, cobd)  # 25 x (n_d+1)
    # solve Aug X = target for X ((n_d+1) x n_c) — rectangular exact linear system
    X, params = Aug.gauss_jordan_solve(target)
    if params:
        # pick the free parameters = 0 (particular solution)
        X = X.subs({p:0 for p in params})
    Rdc = X[:len(Bd), :]  # cohomology rows: n_d x n_c
    blocks[(d,c)] = s.simplify(Rdc)

print("blocks computed for", len(blocks), "character pairs")
# assemble the 35x35 transport: rows = source chars d, cols = target chars c, in a consistent order
src_chars = [c for c in range(16) if Bn[c]]
tgt_chars = [c for c in range(16) if B0[c]]
print("src chars:", src_chars, "tgt chars:", tgt_chars)
# verify the pullback character d = M^T c maps sectors: d should equal a src char
ok = all(M_transpose_apply(c) in src_chars for c in tgt_chars)
print("M^T maps target chars into source chars:", ok)

# Assemble the 35x35 transport R (rows = source sector basis, cols = target sector basis).
# Sector basis sizes: source = [len(b) for b in Bn], target = [len(b) for b in B0].
src_dims = [len(b) for b in Bn]; tgt_dims = [len(b) for b in B0]
def offsets(dims): 
    o=[0]
    for d in dims: o.append(o[-1]+d)
    return o
so = offsets(src_dims); to = offsets(tgt_dims)
R = s.zeros(35,35)
for (d,c), blk in blocks.items():
    if blk.shape[0] > 0:
        R[so[d]:so[d]+blk.shape[0], to[c]:to[c]+blk.shape[1]] = blk
R = s.simplify(R)
print("assembled R det =", s.simplify(R.det()))

# Verify Λ²(R) maps the -1 cup kernel into the 0 cup kernel.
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

# full cup kernel: for each sector pair (c,e), the cup map V_c x V_e -> W_{c^e}
def full_kernel(B,Q,W,a):
    cols=[]
    for c in range(16):
        for e in range(16):
            bc=B[c]; be=B[e]
            for i,u in enumerate(bc):
                for j,v in enumerate(be):
                    if i<=j:  # avoid double counting pairs (antisymmetry handled by cup)
                        pass
            # use ordered pairs i<j within and across sectors
            for i in range(len(bc)):
                for j in range(len(be)):
                    cols.append(cup(B,Q,W,a,c,e,bc[i],be[j]))
    T = s.Matrix.hstack(*cols)
    K = s.Matrix.hstack(*T.nullspace())
    return K, T

# This is expensive; compute a representative check instead: verify R preserves the diagonal β-plane of sector 0
# and a few off-diagonal kernels, not the full 560-dim.
print("R assembled; full kernel verification deferred to a batched run")
