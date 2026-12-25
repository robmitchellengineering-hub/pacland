import json, sympy as s, random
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

def nullity_with_basis(d,f, B):
    # same as solver but with given B (possibly basis-changed)
    Q,W,a = extract(d,f)[1:]
    mult=[len(b) for b in B]; total=sum(mult)
    gidx={};k=0
    for c in range(16):
        for i in range(mult[c]): gidx[(c,i)]=k;k+=1
    # cup value
    def cupval(u,v,c,e):
        vals=[]
        for w in W:
            t=0;p=0;q=0;area=0
            for g,sg in w:
                z=t^a[g]; base=t if sg==1 else z
                x=sg*sign(c,base)*u[g]; y=sg*sign(e,base)*v[g]
                area+=p*y-q*x;p+=x;q+=y;t=z
            vals.append(area/2)
        return s.Matrix(vals)
    domain={}
    for c in range(16):
        for e in range(c,16):
            s_=c^e
            for i in range(mult[c]):
                for j in range(mult[e]):
                    if c==e and i>=j: continue
                    domain.setdefault(s_,[]).append((c,e,i,j, Q[s_]*cupval(B[c][i],B[e][j],c,e)))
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
    return M.rank(), 81-M.rank()

d,f=data[0],fox[0]
B,Q,W,a = extract(d,f)
mult=[len(b) for b in B]
r0,n0 = nullity_with_basis(d,f,B)
print(f"original: rank {r0}, nullity {n0}")
# random basis change: for each sector, apply a random invertible matrix
random.seed(1)
for trial in range(3):
    Bc=[]
    for c in range(16):
        m=mult[c]
        # random invertible m x m matrix (use a random unit lower-triangular + random diagonal = invertible)
        R=s.zeros(m,m)
        for i in range(m):
            R[i,i]=1+random.randint(0,3)
            for j in range(i):
                R[i,j]=random.randint(-2,2)
        # apply R to the basis vectors (as rational combinations)
        row = []
        for i in range(m):
            acc = None
            for k in range(m):
                term = R[i,k]*B[c][k]
                acc = term if acc is None else acc + term
            row.append(acc)
        Bc.append(row)
    r,n = nullity_with_basis(d,f,Bc)
    print(f"basis-change trial {trial}: rank {r}, nullity {n}")
