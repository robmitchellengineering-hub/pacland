"""Exact SU(2) higher-valence seam trace by invariant Gram overlaps.
General finite tensor method: construct all invariant vectors, use their
nonorthogonal metric, and multiply crossed projection overlaps.
"""
from fractions import Fraction as Q
from itertools import product
from functools import lru_cache
from math import comb
import sympy as S
from collections import defaultdict

@lru_cache(None)
def inv(ns):
    if sum(ns)%2:return ()
    z=[k for k in product(*(range(n+1) for n in ns)) if sum(k)==sum(ns)//2]
    targets=[k for k in product(*(range(n+1) for n in ns)) if sum(k)==sum(ns)//2-1]
    idx={k:i for i,k in enumerate(targets)}
    mat=S.zeros(len(targets),len(z))
    for col,k in enumerate(z):
        for j,n in enumerate(ns):
            if k[j]:
                kk=list(k);kk[j]-=1;mat[idx[tuple(kk)],col]+=k[j]
    return tuple({k:Q(a) for k,a in zip(z,v) if a} for v in mat.nullspace())

@lru_cache(None)
def basis(ns,s):
    m=len(ns)//2
    l0=tuple(2*f+((s>>f)&1) for f in range(m));l1=tuple(i^1 for i in l0)
    a=inv(tuple(ns[i] for i in l0));b=inv(tuple(ns[i] for i in l1))
    out=[]
    for v,w in product(a,b):
        d={}
        for ka,x in v.items():
            for kb,y in w.items():
                k=[0]*len(ns)
                for i,j in zip(l0,ka):k[i]=j
                for i,j in zip(l1,kb):k[i]=j
                d[tuple(k)]=x*y
        out.append(d)
    return tuple(out)

@lru_cache(None)
def metric(ns,k):
    p=1
    for n,j in zip(ns,k):p*=comb(n,j)
    return Q(1,p)
@lru_cache(None)
def cross(ns,s,t):
    a=basis(ns,s);b=basis(ns,t)
    return S.Matrix(len(a),len(b),lambda i,j:sum((x*b[j][k]*metric(ns,k) for k,x in a[i].items() if k in b[j]),Q(0)))
@lru_cache(None)
def gram_inv(ns,s):
    return cross(ns,s,s).inv()
def overlap(ns,masks):
    if not all(basis(ns,s) for s in masks):return Q(0)
    p=S.eye(len(basis(ns,masks[0])))
    for a,b in zip(masks,masks[1:]+masks[:1]):
        p=p*gram_inv(ns,a)*cross(ns,a,b)
    return Q(S.trace(p))

def seam(weights,marks,masks):
    ans=Q(0);n=0
    for ns in product(*(range(len(w)) for w in weights for _ in (0,1))):
        c=Q(1)
        for f,w in enumerate(weights):
            i,j=ns[2*f:2*f+2]
            if f in marks:
                a=marks[f];c*=a[i]*w[j]-w[i]*a[j]
            else:c*=w[i]*w[j]
        if not c:continue
        z=c*overlap(ns,masks)
        if z:ans+=z;n+=1
    return ans,n
def disk(w,n,a=None):return tuple((x if a is None else a[k])*(x/Q(k+1))**(n-1) for k,x in enumerate(w))
def need(ok,msg):
    if not ok:raise ArithmeticError(msg)

if __name__=='__main__':
    w=(Q(2),Q(1,2));a=(Q(0),Q(1,2));weights=[disk(w,5)]*3+[w];marks={0:disk(w,5,a),1:disk(w,5,a)}
    cases={
       (0,0,0,0):(Q(2013298681,67108864),16),
       (5,0,0,0):(Q(0),8),
       (5,6,0,0):(Q(-3,16384),8),
       (5,6,3,0):(Q(0),8),
       (5,6,5,6):(Q(-522255,16384),16),
       (5,6,9,10):(Q(-4227956733,134217728),16),
       (3,5,0,0):(Q(3,16384),8)}
    for m,expected in cases.items():
        result=seam(weights,marks,m)
        need(result==expected,"K1 fusion contraction")
        print("K1",m,result)
    w=(Q(21,8),Q(1),Q(1,8));a=(Q(9,4),Q(3,2),Q(1,4));weights=[disk(w,5)]*3+[w];marks={0:disk(w,5,a),1:disk(w,5,a)}
    cases={
       (5,6,0,0):(Q(-6723087409225663050917030706622121489,17763086495282268024161967871623168),124),
       (5,6,3,0):(Q(0),112)}
    for m,expected in cases.items():
        result=seam(weights,marks,m)
        need(result==expected,"K2 fusion contraction")
        print("K2",m,result)
    print("All nine exact mixed-valence fusion contractions PASS")
