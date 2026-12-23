"""Verify the cup naturality f* mu_0(R u_i, R u_j) = mu_{-1}(u_i, u_j) at the relator level,
using the relator transport (source -> target bijection) and tracking the cyclic-shift/inverse sign."""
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

# relator transport with sign: source relator -> (target relator, sign)
gs_src=data[0]['generators']; gs_tgt=data[1]['generators']
src_idx={g:i for i,g in enumerate(gs_src)}
rel_src=[[ (src_idx[abs(x)],1 if x>0 else -1) for x in w if abs(x) in src_idx] for w in data[0]['words']]
rel_tgt=[[ (gs_tgt.index(abs(x)),1 if x>0 else -1) for x in w if abs(x) in gs_tgt] for w in data[1]['words']]
def apply_f(word):
    return [(perm[i], s*(-1 if perm[i] in neg else 1)) for (i,s) in word]
def free_reduce(word):
    st=[]
    for (i,s) in word:
        if st and st[-1][0]==i and st[-1][1]==-s: st.pop()
        else: st.append((i,s))
    return st
def match_with_sign(word):
    w=free_reduce(word)
    if not w: return (None,1)
    n=len(w)
    for k in range(n):
        cyc=w[k:]+w[:k]
        for j,r in enumerate(rel_tgt):
            rf=free_reduce(r)
            if tuple(cyc)==tuple(rf): return (j,1)
        inv=tuple((i,-s) for (i,s) in reversed(cyc))
        for j,r in enumerate(rel_tgt):
            rf=free_reduce(r)
            if inv==tuple(rf): return (j,-1)
    return (None,0)
transport=[match_with_sign(apply_f(r)) for r in rel_src]
print("transport sign: +1 shifts", sum(1 for _,sg in transport if sg==1), ", -1 inverses", sum(1 for _,sg in transport if sg==-1))

# area of a pair (u,v) on a relator word w (list of signed indices), in a given generator-coord vector
def area_on_word(w, a, c, e, u, v):
    t=0;p=0;q=0;area=0
    for g,sg in w:
        z=t^a[g]; base=t if sg==1 else z
        x=sg*sign(c,base)*u[g]; y=sg*sign(e,base)*v[g]
        area+=p*y-q*x; p+=x; q+=y; t=z
    return area/2

# map a 35-vec to target gen coords
def to_gen(vec, B):
    out=s.zeros(25,1)
    for c in range(16):
        for k,v in enumerate(B[c]):
            out += vec[so[c]+k,0]*v
    return out
def MT_inv(c):
    for c2 in range(16):
        if MT(c2)==c: return c2
# h1n: source basis (c, v)
h1n=[]
for c in range(16):
    for v in Bn[c]: h1n.append((c,v))

# verify naturality for the FIRST sector-0 diagonal pair (i=0, j=1, both in sector 0)
c_i,_ = h1n[0]; c_j,_ = h1n[1]
u_i = R[:,0]; u_j = R[:,1]
tc_i = MT_inv(c_i); tc_j = MT_inv(c_j)
gi = to_gen(u_i, B0); gj = to_gen(u_j, B0)
# source pair: first two source basis vectors (sector 0)
src_u = Bn[0][0]; src_v = Bn[0][1]
src_areas=[area_on_word(w, an, 0, 0, src_u, src_v) for w in rel_src]
tgt_areas=[area_on_word(w, a0, tc_i, tc_j, gi, gj) for w in rel_tgt]
# naturality: src_areas[r] == sigma_r * tgt_areas[transport[r].target]
mismatches=0
for r,(tgt,sg) in enumerate(transport):
    lhs=s.simplify(src_areas[r])
    rhs=s.simplify(sg*tgt_areas[tgt])
    if lhs != rhs:
        mismatches+=1
        if mismatches<=3:
            print(f"  relator {r}: lhs={lhs}, rhs={rhs}")
print("naturality mismatches:", mismatches, "of 36")

# FULL naturality: all 595 pairs, relator-level area match under the transport.
def full_naturality():
    total_mismatch = 0
    for i in range(35):
        ci, ui = h1n[i]
        gi = to_gen(R[:,i], B0)
        tci = MT_inv(ci)
        for j in range(i+1,35):
            cj, uj = h1n[j]
            gj = to_gen(R[:,j], B0)
            tcj = MT_inv(cj)
            for r,(tgt,sg) in enumerate(transport):
                lhs = area_on_word(rel_src[r], an, ci, cj, ui, uj)
                rhs = sg * area_on_word(rel_tgt[tgt], a0, tci, tcj, gi, gj)
                if s.simplify(lhs - rhs) != 0:
                    total_mismatch += 1
                    if total_mismatch <= 3:
                        print(f"  mismatch pair ({i},{j}) relator {r}")
    print("FULL naturality mismatches:", total_mismatch, "of", 595*36, "checks")
full_naturality()
