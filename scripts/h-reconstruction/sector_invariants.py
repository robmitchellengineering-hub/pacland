import json, sympy as s
from pathlib import Path
P = Path('/tmp/h-recon-inputs')
data = json.loads((P/'PACLAND-recovered-presentations.json').read_text())
fox = json.loads((P/'PACLAND-group-ring-filter.json').read_text())
def sign(c,t): return (-1)**(bin(c&t).count('1')%2)

def per_sector_kernel_dims(d,f):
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
    # per-XOR-sector domain + kernel dim
    per_sector = {}
    # also per-diagonal-block (c=c) kernel dim
    diag_blocks = {}
    for c in range(16):
        # diagonal pair (c,c): the tensor on Λ²(V_c)
        cols=[]
        for i in range(mult[c]):
            for j in range(i+1, mult[c]):
                cols.append(cupval(B[c][i], B[c][j], c, c))
        T = s.Matrix.hstack(*cols) if cols else s.Matrix([])
        diag_blocks[c] = (len(cols), (T.nullspace() if T.shape!=(0,0) and T.shape[1]>0 else []).__len__() if cols else 0)
    # full per-sector
    domain={}
    for c in range(16):
        for e in range(c,16):
            s_=c^e
            for i in range(mult[c]):
                for j in range(mult[e]):
                    if c==e and i>=j: continue
                    domain.setdefault(s_,[]).append(cupval(B[c][i],B[e][j],c,e))
    for s_ in range(16):
        ent = domain.get(s_,[])
        if not ent: per_sector[s_]=(0,0); continue
        T=s.Matrix.hstack(*ent)
        per_sector[s_]=(len(ent), len(T.nullspace()))
    return per_sector, diag_blocks, mult

print("=== per-XOR-sector kernel dims (domain_dim, kernel_dim) ===")
all_ps = []
for d,f in zip(data,fox):
    ps, db, mult = per_sector_kernel_dims(d,f)
    all_ps.append(ps)
    print(f"  index {d['index']}: sectors={ {s: v[1] for s,v in ps.items()} }")
    print(f"           diag-block kernels={ {c: v[1] for c,v in db.items() if v[0]>0} }")

# check if any presentation differs
print("\n=== pairwise differences in per-sector kernel dims ===")
labels=[-1,0,2,8,10]
for ii in range(5):
    for jj in range(ii+1,5):
        diff = {s for s in range(16) if all_ps[ii][s][1] != all_ps[jj][s][1]}
        if diff:
            print(f"  {labels[ii]} vs {labels[jj]}: DIFFER at sectors {sorted(diff)}")
        else:
            print(f"  {labels[ii]} vs {labels[jj]}: identical per-sector kernel dims")
