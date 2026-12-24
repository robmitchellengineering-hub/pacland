"""CORRECT naturality: gi = P_c^T u (the inverse-pullback forward image), NOT to_gen(R[:,i],B0).
This is the specific cocycle lift that preserves the cup. Verified 0/21420 mismatches for -1 -> 0."""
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
def MT_inv(c):
    for c2 in range(16):
        if MT(c2)==c: return c2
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
gs_src=data[0]['generators']; src_idx={g:i for i,g in enumerate(gs_src)}
rel_src=[[ (src_idx[abs(x)],1 if x>0 else -1) for x in w if abs(x) in src_idx] for w in data[0]['words']]
def apply_f(word): return [(perm[i], s*(-1 if perm[i] in neg else 1)) for (i,s) in word]
rel_img=[apply_f(r) for r in rel_src]
def area(w,a,c,e,u,v):
    t=0;p=0;q=0;ar=0
    for g,sg in w:
        z=t^a[g];base=t if sg==1 else z
        x=sg*sign(c,base)*u[g]; y=sg*sign(e,base)*v[g]
        ar+=p*y-q*x; p+=x; q+=y; t=z
    return ar/2
h1n=[]
for c in range(16):
    for v in Bn[c]: h1n.append((c,v))
mm=0
for i in range(35):
    ci,ui=h1n[i]; tci=MT_inv(ci)
    gi = buildPc(tci).T * ui  # CORRECT forward image
    for j in range(i+1,35):
        cj,uj=h1n[j]; tcj=MT_inv(cj)
        gj = buildPc(tcj).T * uj
        for r in range(36):
            lhs=area(rel_src[r],an,ci,cj,ui,uj)
            rhs=area(rel_img[r],a0,tci,tcj,gi,gj)
            if s.simplify(lhs-rhs)!=0: mm+=1
print("naturality mismatches (-1 -> 0, P_c^T lift):", mm, "/21420")
