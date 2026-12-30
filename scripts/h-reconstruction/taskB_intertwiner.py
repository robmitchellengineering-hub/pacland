import json, sympy as s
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

def full_kernel(B,Q,W,a):
    mult=[len(b) for b in B]
    def cupval(u,v,c,e):
        vals=[]
        for w in W:
            t=0;p=0;q=0;area=0
            for g,sg in w:
                z=t^a[g]; base=t if sg==1 else z
                x=sg*sign(c,base)*u[g]; y=sg*sign(e,base)*v[g]
                area+=p*y-q*x;p+=x;q+=y;t=z
            vals.append(area/2)
        return Q[c^e]*s.Matrix(vals)
    # full tensor: all pairs (c<=e, i<j)
    cols=[]
    for c in range(16):
        for e in range(c,16):
            for i in range(mult[c]):
                for j in range(mult[e]):
                    if c==e and i>=j: continue
                    cols.append(cupval(B[c][i],B[e][j],c,e))
    T = s.Matrix.hstack(*cols)  # 595 columns? no, image is 35-dim
    return T.nullspace(), mult

# extract all
ex = [extract(d,f) for d,f in zip(data,fox)]
kers = []
for (B,Q,W,a) in ex:
    K, mult = full_kernel(B,Q,W,a)
    kers.append(K)

# block-0 hyperplane normals (diagonal β-plane)
normals = {-1:(-1,1,-1,1), 0:(1,1,0,1), 2:(-1,1,-1,1), 8:(-1,1,0,0), 10:(1,1,1,0)}

def block0_map(n_ref, n_i):
    """GL(4) map R_0 with R_0^T n_i = n_ref (maps hyperplane ker(n_ref) -> ker(n_i))."""
    n_ref = s.Matrix(n_ref); n_i = s.Matrix(n_i)
    # find a unimodular-ish rational map: simplest is a permutation+sign that maps n_ref -> n_i
    # actually any GL(4) with R_0^T n_i = λ n_ref; choose λ=1 and complete.
    # Use the primitive-vector extension: find T with T e0 = n_ref, U with U e0 = n_i, then R_0 = T U^-1... 
    # We want R_0 n_ref = n_i (covariant) OR R_0^T n_i = n_ref. Use the simpler: R_0 maps the LINE n_ref to n_i.
    # Build R_0 = identity + rank-1 adjustment: R_0 = I - (n_ref n_i^T)/(n_i·n_i) + (n_i n_ref^T)/(n_ref·n_i) ... 
    # Simpler: R_0 = I + (n_i - n_ref) n_ref^T / (n_ref·n_ref)  maps n_ref -> n_i?  Check: R_0 n_ref = n_ref + (n_i-n_ref) = n_i. YES.
    denom = (n_ref.T * n_ref)[0]
    R0 = s.eye(4) + (n_i - n_ref) * n_ref.T / denom
    assert s.simplify(R0 * n_ref) == n_i, "block0 map fails"
    return R0

def block_diag_intertwiner(pos, idx):
    """R_i = diag(R_0, I, ..., I): block 0 from hyperplane, other blocks identity."""
    n_ref = normals[-1]; n_i = normals[idx]
    R0 = block0_map(n_ref, n_i)
    total = 35
    R = s.eye(total)
    R[0:4, 0:4] = R0
    return R

def wedge2(R, total=35):
    """Λ²(R) as a matrix on Λ²(V) (595-dim, exterior basis i<j)."""
    idxs = [(i,j) for i in range(total) for j in range(i+1, total)]
    n = len(idxs)
    M = s.zeros(n,n)
    for a,(i,j) in enumerate(idxs):
        Ri = R[i,:]; Rj = R[j,:]
        for b,(p,q) in enumerate(idxs):
            M[a,b] = Ri[p]*Rj[q] - Ri[q]*Rj[p]
    return M

print("=== TASK B: block-diagonal rational intertwiners (block 0 + identity) ===")
for idx in [0,2,8,10]:
    pos = [-1,0,2,8,10].index(idx)
    R = block_diag_intertwiner(pos, idx)
    L2 = wedge2(R)
    K_ref = kers[0]  # list of kernel vectors of -1
    K_i = kers[pos]
    # check Λ²(R) K_ref ⊆ K_i: each Λ²(R) k in span(K_i)
    Kref_mat = s.Matrix.hstack(*K_ref)
    Ki_mat = s.Matrix.hstack(*K_i)
    # Λ²(R) Kref_mat should be in the column space of Ki_mat
    img = L2 * Kref_mat  # 595 x 560
    # check: rank of [Ki_mat | img] == rank(Ki_mat)
    rank_Ki = Ki_mat.rank()
    rank_joint = s.Matrix.hstack(Ki_mat, img).rank()
    ok = (rank_joint == rank_Ki)
    print(f"  -1 -> {idx}: Λ²(R)K_ref ⊆ K_i ? {ok} (rank_Ki={rank_Ki}, rank_joint={rank_joint})")
