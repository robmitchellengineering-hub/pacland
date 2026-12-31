"""Exact 2-saturation of the integral deck-intertwiner lattice.
Run at PACLAND root: python scripts/h-reconstruction/integral_lift_cut.py
Requires sympy and numpy. No search over odd-prime data is presumed.
"""
import json
from pathlib import Path
from itertools import accumulate
from random import Random
import sympy as sp
import numpy as np

ROOT=Path(__file__).resolve().parents[3]/"docs"/"research"
def read(p): return json.loads((ROOT/p).read_text())
def pack(v): return sum((int(x)&1)<<i for i,x in enumerate(v))
def parity(x): return x.bit_count()&1
def span(vs):
    p={}
    for x in vs:
        while x:
            i=x.bit_length()-1
            if i in p:x^=p[i]
            else:p[i]=x;break
    return p
def residual(x,p):
    for i in sorted(p,reverse=True):
        if x>>i&1:x^=p[i]
    return x
def rels(vs):
    p={};out=[]
    for j,x in enumerate(vs):
        c=1<<j
        while x:
            i=x.bit_length()-1
            if i in p:
                y,d=p[i];x^=y;c^=d
            else:p[i]=(x,c);break
        if not x:out.append(c)
    return out
def combine(vs,c):
    x=0
    while c:
        t=c&-c;x^=vs[t.bit_length()-1];c^=t
    return x
def mv(rows,v):return sum(parity(r&v)<<i for i,r in enumerate(rows))
def rows(x):return [(x>>(35*i))&((1<<35)-1) for i in range(35)]
def mul(a,b):return [combine(b,x) for x in a]
def inverse(a):
    r=[x|(1<<(35+i)) for i,x in enumerate(a)]
    for i in range(35):
        j=next((j for j in range(i,35) if r[j]>>i&1),None)
        if j is None:return None
        r[i],r[j]=r[j],r[i]
        for j in range(35):
            if j!=i and r[j]>>i&1:r[j]^=r[i]
    return [x>>35 for x in r]
def flat(a):return sum(x<<(35*i) for i,x in enumerate(a))
def pm(p,h):return sum(((h>>i)&1)<<p[i] for i in range(4))

q=read("H-INFINITY-BINARY-OBSTRUCTION-CORRECTED-QUOTIENT.json")
s=[pack(v) for v in q["basis"]]
K=[combine(s,c) for c in rels([pack([r[i] for r in q["Q"]]) for i in range(210)])]
assert len(K)==198
f=read("H-RESTRICTED-SQUARE-AMBIENT-FILTRATION-DEC30.json")
e=read("H-NILPOTENT-ENVELOPE-INTERTWINER-DEC30.json")
U=list(map(int,next(x["v"] for x in f["ambientSpaces"] if x["name"]=="R-image-2")))
W=list(span(mv(rows(k),v) for k in K for v in U).values())
assert len(W)==17
flags=[list(map(int,x["v"])) for x in f["ambientSpaces"]+e["envelope"]["flags"] if 0<len(x["v"])<35]+[W]
flagp=[span(v) for v in flags]

def signature(x):
    sig=0;off=0;r=rows(x)
    for v,piv in zip(flags,flagp):
        for w in v:
            sig|=residual(mv(r,w),piv)<<off;off+=35
    return sig

data=read("prime-observations/marking-glue.json")["integral"]
R=sp.Matrix(data["character_basis"]); ds=data["character_dimensions"]
st=list(accumulate([0]+ds));T=4*R.inv()
assert all(x.is_Integer for x in T)
assert abs(R.det())==2**34  # character embedding has pure dyadic index
A=[sp.Matrix([[int(x) for x in r] for r in a]) for a in read("H-INFINITY-DECK-INTEGRAL-ACTIONS.json")["actions"]]
for c in range(16):
    E=R[:,st[c]:st[c+1]]
    assert all(A[h]*E==(-1)**parity(h&c)*E for h in range(16))
R=R.tolist();T=T.tolist()
def saturated(p):
    # Integral 4P generators span the rational block-intertwiner space.
    B=[]
    for c in range(16):
        pc=pm(p,c);assert ds[c]==ds[pc]
        for i in range(st[pc],st[pc+1]):
            for j in range(st[c],st[c+1]):
                B.append([int(R[r][i]*T[j][k]) for r in range(35) for k in range(35)])
    assert len(B)==81
    steps=0
    while True:
        bits=[pack(v) for v in B]; rr=rels(bits)
        if not rr:break
        # The dependent column is replaced by half its integral relation.
        # This enlarges the generated lattice by exact index 2.
        c=rr[0];j=c.bit_length()-1;idx=[i for i in range(81) if c>>i&1]
        z=[sum(B[i][k] for i in idx) for k in range(1225)]
        assert all(x%2==0 for x in z)
        B[j]=[x//2 for x in z];steps+=1
        assert steps<=1000
    assert len(span(bits))==81
    # Mod-2 independent rational basis spans the reduction of every integral
    # point in the same rational space, even if odd index remains.
    return B,bits,steps

def audit(P):
    a=rows(P);b=inverse(a)
    if b is None:return None
    res=[flat(mul(mul(a,rows(x)),b)) for x in s]
    def rem(x):
        coord=sum(((x>>f)&1)<<i for i,f in enumerate(q["free"]))
        return x^combine(s,coord)
    z=[rem(x) for x in res]
    return {"fail":sum(bool(x) for x in z),"intersection":210-len(span(z))}

def odd_prime_rank(B,p):
    a=np.array(B,dtype=np.int64)%p
    k=0
    for j in range(a.shape[1]):
        ix=np.flatnonzero(a[k:,j])
        if not len(ix):continue
        i=k+int(ix[0]);a[[k,i]]=a[[i,k]]
        a[k]=(a[k]*pow(int(a[k,j]),-1,p))%p
        a[k+1:]=(a[k+1:]-a[k+1:,j,None]*a[k])%p
        k+=1
        if k==len(B):break
    return k

def block_patterns(p,B,H):
    # The character-lattice restrictions of integral maps are integral.
    # For invertible ambient reduction the character blocks must all be invertible,
    # and conversely, since the rational conjugation preserves determinant.
    rn=np.array(R,dtype=np.int64);tn=np.array(T,dtype=np.int64)
    maxB=max(abs(x) for b in B for x in b)
    assert 35**2*maxB*max(abs(int(x)) for x in rn.flat)*max(abs(int(x)) for x in tn.flat)<2**63
    cols=[]
    for b in B:
        y=tn@np.array(b,dtype=np.int64).reshape(35,35)@rn
        assert np.all(y%4==0)
        y=y//4
        cols.append(pack([y[i,j] for c in range(16) for i in range(st[pm(p,c)],st[pm(p,c)+1]) for j in range(st[c],st[c+1])]))
    rb=[combine(cols,h) for h in H]
    rr=list(span(rb).values())
    pats=[combine(rr,k) for k in range(1<<len(rr))]
    def blocks(x):
        out=[];off=0
        for d in ds:
            out.append([(x>>(off+d*i))&((1<<d)-1) for i in range(d)])
            off+=d*d
        return out
    valid=[];invol=[]
    for x in pats:
        bs=blocks(x)
        if all(len(span(b))==d for b,d in zip(bs,ds)):
            valid.append(x)
            if all(mul(bs[pm(p,c)],bs[c])==[1<<i for i in range(ds[c])] for c in range(16)):
                invol.append(x)
    return {"block_image_dim":len(rr),"invertible_patterns":len(valid),"involution_compatible_patterns":len(invol),"fiber_dim":len(H)-len(rr),"invertible_binary_count":str(len(valid)*2**(len(H)-len(rr))),"involution_pattern_upper_bound":str(len(invol)*2**(len(H)-len(rr)))}

def run(p):
    B,bits,steps=saturated(p)
    piv=span(bits)
    odd={p0:odd_prime_rank(B,p0) for p0 in [3,5,17,19,23]}
    assert all(r==81 for r in odd.values())
    known=next(t for t in data["transports"] if tuple(t["permutation"])==tuple(p))
    assert residual(pack([x for r in known["matrix"] for x in r]),piv)==0
    # Actual integral transports reduce into this lattice, but need not obey flags.
    H=rels([signature(x) for x in bits]); reduced=[combine(bits,c) for c in H]
    assert len(span(reduced))==len(reduced)
    rng=Random(20261230)
    hist={};best=None
    for t in range(256):
        x=combine(reduced,rng.getrandbits(len(reduced)))
        r=len(span(rows(x)));hist[r]=hist.get(r,0)+1
        if r!=35:continue
        a=audit(x)
        if best is None or a["intersection"]>best["intersection"]:
            best={"matrix_rows":rows(x),**a}
    return {"p":p,"saturation_steps":steps,"integral_reduction_dim":81,"odd_prime_ranks":odd,"flag_intersection_dim":len(H),"block_patterns":block_patterns(p,B,H),"sample_histogram":hist,"best_normalizer_sample":best}
if __name__=="__main__":
    out=[run(p) for p in [(1,0,2,3),(0,2,1,3),(0,1,3,2)]]
    print(json.dumps(out,indent=2))
