import json, sympy as s
from pathlib import Path
P = Path('/tmp/h-recon-inputs')
data = json.loads((P/'PACLAND-recovered-presentations.json').read_text())
fox = json.loads((P/'PACLAND-group-ring-filter.json').read_text())
def sign(c,t): return (-1)**(bin(c&t).count('1')%2)

# reuse the corrected solver's extraction + nullspace, then compute Lie brackets
def extract_and_nullspace(d,f):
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
    mult=[len(b) for b in B]; total=sum(mult)
    gidx={};k=0
    for c in range(16):
        for i in range(mult[c]): gidx[(c,i)]=k;k+=1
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
    domain={}
    for c in range(16):
        for e in range(c,16):
            s_=c^e
            for i in range(mult[c]):
                for j in range(mult[e]):
                    if c==e and i>=j: continue
                    domain.setdefault(s_,[]).append((c,e,i,j, cupval(B[c][i],B[e][j],c,e)))
    Ts={};Ks={}
    for s_ in range(16):
        ent=domain.get(s_,[])
        if not ent: Ts[s_]=s.Matrix([]);Ks[s_]=[];continue
        T=s.Matrix.hstack(*[e[4] for e in ent]);Ts[s_]=T;Ks[s_]=T.nullspace()
    elems=[]
    for c0 in range(16):
        for i0 in range(mult[c0]):
            for j0 in range(mult[c0]):
                D=s.zeros(total,total);D[gidx[(c0,i0)],gidx[(c0,j0)]]=1
                elems.append((c0,i0,j0,D))
    cols=[]
    for (c0,i0,j0,D) in elems:
        parts=[]
        for s_ in range(16):
            ent=domain.get(s_,[])
            if not ent or not Ks[s_]: continue
            n=len(ent);LD=s.zeros(n,n)
            for idx1,(c,e,i,j,_) in enumerate(ent):
                if c==c0 and i==j0:
                    if c0==e and i0>j:
                        for idx2,(c2,e2,i2,j2,_) in enumerate(ent):
                            if (c2,e2,i2,j2)==(e,c0,j,i0): LD[idx2,idx1]+=-1
                    else:
                        for idx2,(c2,e2,i2,j2,_) in enumerate(ent):
                            if (c2,e2,i2,j2)==(c0,e,i0,j): LD[idx2,idx1]+=1
                if e==c0 and j==j0:
                    if c==c0 and i>i0:
                        for idx2,(c2,e2,i2,j2,_) in enumerate(ent):
                            if (c2,e2,i2,j2)==(c0,c,i0,i): LD[idx2,idx1]+=-1
                    else:
                        for idx2,(c2,e2,i2,j2,_) in enumerate(ent):
                            if (c2,e2,i2,j2)==(c,c0,i,i0): LD[idx2,idx1]+=1
            for kv in Ks[s_]: parts.append(Ts[s_]*LD*kv)
        cols.append(s.Matrix.vstack(*parts) if parts else s.zeros(1,1))
    maxh=max(c.rows for c in cols)
    M=s.Matrix.hstack(*[s.Matrix.vstack(c,s.zeros(maxh-c.rows,1)) if c.rows<maxh else c for c in cols])
    ns = M.nullspace()
    # generators as 35x35 matrices
    gens=[]
    for v in ns:
        D=s.zeros(total,total)
        for kk,(c,i,j,Dk) in enumerate(elems): D += v[kk]*Dk
        gens.append(D)
    return gens, total

def br(A,B): return A*B - B*A

print("=== Lie algebra structure (derived series, center, solvability) ===")
for d,f in zip(data,fox):
    gens, total = extract_and_nullspace(d,f)
    n = len(gens)
    # derived algebra: span of all [g_a, g_b]
    brack = [br(gens[a], gens[b]) for a in range(n) for b in range(a+1,n)]
    flat = [s.Matrix(g).reshape(total*total,1) for g in brack]
    Bm = s.Matrix.hstack(*flat) if flat else s.Matrix.zeros(total*total,0)
    derived = Bm.rank()
    # centre: kernel of the adjoint action D -> ([D, g_b])_b  (nullity, not #central basis elems)
    adj_cols = []
    for a in range(n):
        parts = [s.Matrix(br(gens[a], gens[b])).reshape(total*total,1) for b in range(n)]
        adj_cols.append(s.Matrix.vstack(*parts))
    Adj = s.Matrix.hstack(*adj_cols) if adj_cols else s.Matrix.zeros(1,0)
    center = n - Adj.rank()  # dimension of the centre (kernel of ad)
    # nilpotent check: iterated derived series
    print(f"  index {d['index']}: dim={n}, derived_dim={derived}, center_dim={center}")
