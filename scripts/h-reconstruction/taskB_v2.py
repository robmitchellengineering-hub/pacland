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

def per_sector_domain(B,Q,W,a):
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
    # domain per XOR sector: list of (c,e,i,j) pairs and their cup vectors
    domain={}
    for c in range(16):
        for e in range(c,16):
            s_=c^e
            for i in range(mult[c]):
                for j in range(mult[e]):
                    if c==e and i>=j: continue
                    domain.setdefault(s_,[]).append((c,e,i,j, cupval(B[c][i],B[e][j],c,e)))
    # per-sector tensor (hstack of the cup vectors within the sector) and its kernel
    Ts={};Ks={}
    for s_ in range(16):
        ent=domain.get(s_,[])
        if not ent: Ts[s_]=s.Matrix([]);Ks[s_]=[];continue
        T=s.Matrix.hstack(*[e[4] for e in ent]);Ts[s_]=T;Ks[s_]=T.nullspace()
    return domain, Ts, Ks, mult

# extract all
exs=[extract(d,f) for d,f in zip(data,fox)]
doms=[per_sector_domain(B,Q,W,a) for B,Q,W,a in exs]

normals = {-1:(-1,1,-1,1), 0:(1,1,0,1), 2:(-1,1,-1,1), 8:(-1,1,0,0), 10:(1,1,1,0)}

def block0_map(n_ref, n_i):
    n_ref = s.Matrix(n_ref); n_i = s.Matrix(n_i)
    denom = (n_ref.T*n_ref)[0]
    R0 = s.eye(4) + (n_i - n_ref)*n_ref.T/denom
    return R0

def block_diag_R(idx):
    """R = diag(R_0, I, ...): block 0 from hyperplane, blocks 1-14 (2-dim) and 15 (3-dim) identity."""
    n_ref = normals[-1]; n_i = normals[idx]
    R0 = block0_map(n_ref, n_i)
    total = 35
    R = s.eye(total); R[0:4,0:4] = R0
    return R

def induced_L2_block(R, mult):
    """Λ²(R) restricted to a single (c,e) pair, acting on V_c ⊗ V_e (or Λ²V_c for c=e).
    Returns a matrix on the pair's tensor basis (i,j) indexed in lex order."""
    pass  # handled inline below

print("=== verify block-diagonal R maps the FULL kernel per sector ===")
for idx in [0,2,8,10]:
    pos = [-1,0,2,8,10].index(idx)
    R = block_diag_R(idx)
    dom_ref, Ts_ref, Ks_ref, mult = doms[0]
    dom_i, Ts_i, Ks_i, _ = doms[pos]
    # gidx: block c occupies indices [start_c, start_c+mult[c])
    starts=[];k=0
    for c in range(16): starts.append(k); k+=mult[c]
    total=k
    ok_all = True
    detail = []
    for s_ in range(16):
        ent = dom_ref.get(s_, [])
        if not ent: continue
        # Λ²(R)|_s acts on the sector-s domain: for each (c,e,i,j) basis vector, apply R_c ⊗ R_e
        n = len(ent)
        L = s.zeros(n,n)
        for a,(c,e,i,j,_) in enumerate(ent):
            # the basis vector u_c^i ⊗ u_e^j; R maps u_c^i -> sum R[p,i] u_c^p
            # Λ²(R)(u_c^i ∧ u_e^j) = Σ_{p,q} R_c[p,i] R_e[q,j] u_c^p ∧ u_e^q
            # For c<e, this is R_c ⊗ R_e. For c=e, Λ²(R_c).
            for b,(c2,e2,p,q,_) in enumerate(ent):
                if c==c2 and e==e2:
                    if c==e:
                        # Λ²(R_c): cofactor
                        L[b,a] += R[starts[c]+p, starts[c]+i]*R[starts[c]+q, starts[c]+j] - R[starts[c]+q, starts[c]+i]*R[starts[c]+p, starts[c]+j]
                    else:
                        L[b,a] += R[starts[c]+p, starts[c]+i]*R[starts[e]+q, starts[e]+j]
        # check Λ²(R)|_s K_ref,s ⊆ K_i,s
        Kref = s.Matrix.hstack(*Ks_ref[s_]) if Ks_ref[s_] else s.Matrix([])
        Ki = s.Matrix.hstack(*Ks_i[s_]) if Ks_i[s_] else s.Matrix([])
        if Kref.shape == (0,0) or Kref.cols == 0:
            continue
        img = L * Kref
        rank_Ki = Ki.rank() if Ki.shape != (0,0) and Ki.cols>0 else 0
        joint = s.Matrix.hstack(Ki, img).rank() if Ki.shape != (0,0) and Ki.cols>0 else img.rank()
        ok = (joint == rank_Ki)
        if not ok:
            ok_all = False
            detail.append((s_, rank_Ki, joint))
    print(f"  -1 -> {idx}: full kernel mapped? {ok_all}" + (f"  failing sectors {detail}" if detail else ""))
