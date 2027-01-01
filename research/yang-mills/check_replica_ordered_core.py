"""Periodic cyclic face order, exact mixed-orientation SU2 Haar controls.
48-node spherical rule verified through degree seven. All matrix sums
below are Gaussian integer arithmetic within exact IEEE integer range;
real integer arrays handle the rational scaled projectors.
"""
from functools import lru_cache
from fractions import Fraction as Q
from itertools import combinations,product
from math import comb
import numpy as np
import sympy as S
from check_replica_walsh_gap import pd

def need(b,m):
    if not b:raise ArithmeticError(m)

def add(x,i,L):
    a=list(x);a[i]=(a[i]+1)%L;return tuple(a)
def key(e,L):
    x,i=e
    return sum(x),0 if x[i]==L-1 else 1,i,x
def face(x,i,j,L):
    return [((x,i),1),((add(x,i,L),j),1),((add(x,j,L),i),-1),((x,j),-1)]
def ordered_face(x,i,j,L):
    cyc=face(x,i,j,L)
    wanted=sorted((e for e,sg in cyc),key=lambda e:key(e,L))
    for cs in (cyc,[(e,-sg) for e,sg in cyc[::-1]]):
        for k in range(4):
            r=cs[k:]+cs[:k]
            if [e for e,sg in r]==wanted:return r
    raise ArithmeticError("no cyclic ordering")
def order_checks():
    n=0;types=set()
    for L in (2,3,4,5,7,9):
        for x in product(range(L),repeat=4):
            for i,j in combinations(range(4),2):
                r=ordered_face(x,i,j,L)
                need(len({e for e,_ in r})==4,"distinct links")
                types.add((x[i]==L-1,x[j]==L-1))
                n+=1
    need(len(types)==4,"wrap coverage")
    print(n,"periodic plaquettes, all four wrap types PASS",flush=True)

# 48 signed coordinate orbit points, integer coordinates before /sqrt(k).
POINTS=[]
for k in (1,2,4):
    for js in combinations(range(4),k):
        for signs in product((-1,1),repeat=k):
            q=[0]*4
            for j,s in zip(js,signs):q[j]=s
            POINTS.append((tuple(q),k))
def prod_int(xs):
    n=1
    for x in xs:n*=x
    return n
def moment_checks():
    checks=0
    for aa in product(range(8),repeat=4):
        if sum(aa)>7:continue
        if sum(aa)%2:
            # Odd total degree vanishes by central symmetry.
            need(all(sum(prod_int(q[j]**aa[j] for j in range(4)) for q,k in POINTS if k==h)==0 for h in (1,2,4)),"odd orbit")
            continue
        got=sum((Q(prod_int(q[j]**aa[j] for j in range(4)),k**(sum(aa)//2)) for q,k in POINTS),Q(0))/48
        if any(a%2 for a in aa):ans=0
        else:
            b=[a//2 for a in aa];ans=Q(prod_int(prod_int(range(1,2*x,2)) for x in b),prod_int(4+2*j for j in range(sum(b))))
        need(got==ans,"sphere moment")
        checks+=1
    print(checks,"exact even-total S^3 moment checks through degree six; odd via symmetry PASS",flush=True)

@lru_cache(None)
def lane(signs):
    n=len(signs);d=1<<n
    if n%2:return np.zeros((d,d),dtype=np.int64),1
    h=4**(n//2);total=np.zeros((d,d),dtype=np.complex128)
    for q,k in POINTS:
        a,b,c,e=q
        u=np.array([[a+1j*b,c+1j*e],[-c+1j*e,a-1j*b]],dtype=np.complex128)
        v=np.ones((1,1),dtype=np.complex128)
        for s in signs:v=np.kron(v,u if s==1 else u.conj().T)
        total+=(h//k**(n//2))*v
    need(np.max(np.abs(total.imag))==0,"real Haar output")
    need(np.array_equal(total.real,total.real.astype(np.int64)),"exact Gaussian integer range")
    return total.real.astype(np.int64),48*h

def permutation(active,left,right):
    pos={v:i for i,v in enumerate(active)}
    idx=[]
    for bits in product((0,1),repeat=len(active)):
        code=0
        for v in left+right:code=2*code+bits[pos[v]]
        idx.append(code)
    return idx

@lru_cache(None)
def mixed(slot_signs,mask):
    # 0 = trivial irrep; ±1 = defining with traversal sign.
    active=tuple(i for i,s in enumerate(slot_signs) if s)
    n=len(active);D=48**2*4**(n//2)
    left=tuple(i for i in active if (i%2)==((mask>>(i//2))&1))
    right=tuple(i for i in active if i not in left)
    if len(left)%2 or len(right)%2:return np.zeros((1<<n,1<<n),dtype=np.int64),D
    A,da=lane(tuple(slot_signs[i] for i in left));B,db=lane(tuple(slot_signs[i] for i in right))
    need(da*db==D,"common scale")
    R=np.kron(A,B);idx=permutation(active,left,right)
    return R[np.ix_(idx,idx)],D

def psd(a):
    # Exact rational LDL, allowing zero pivots only with zero residual rows.
    need(np.array_equal(a,a.T),"PSD nonsymmetric")
    n=len(a);v=[[Q(int(x)) for x in row] for row in a]
    for k in range(n):
        p=v[k][k]
        if p<0:return False
        if not p:
            if any(v[i][k] for i in range(k+1,n)):return False
            continue
        for i in range(k+1,n):
            if not v[i][k]:continue
            for j in range(i,n):
                t=v[j][i]-v[j][k]*v[i][k]/p
                v[i][j]=v[j][i]=t
    return True

def bank_case(signs):
    m=len(signs)//2;M=1<<m
    ns=bin(sum((x!=0)<<i for i,x in enumerate(signs))).count("1")
    n=1<<ns
    P=[];T=[]
    for s in range(M):
        a,D=mixed(signs,s)
        p,d=mixed(tuple(abs(x) for x in signs),s)
        need(D==d and np.array_equal(a,a.T),"mixed selfadjoint")
        need(np.array_equal(p@p,D*p),"ordinary projector")
        P.append(p);T.append(a)
    need(M*M*M*n*D*D < 2**63,"integer sum safety")
    B=sum((a@a for a in T),np.zeros((n,n),dtype=np.int64))
    AP=sum(P,np.zeros((n,n),dtype=np.int64));eye=np.eye(n,dtype=np.int64)
    # 4 * average T² <= 1 + 3 * average P
    need(psd(M*D*D*eye+3*D*AP-4*B),"mixed/positive operator comparison")
    w=list(T);k=1
    while k<M:
        for j in range(0,M,2*k):
            for i in range(j,j+k):
                a,b=w[i],w[i+k];w[i],w[i+k]=a+b,a-b
        k*=2
    # Bound verified using explicit safe upper bound on all integer operations.
    need(np.array_equal(sum((a@a for a in w),np.zeros((n,n),dtype=np.int64)),M*B),"integer Parseval")
    if ns:
        # exact certified sample constant only
        need(pd(S.Matrix((15*M*D*D*eye-16*B).tolist())),"strict mixed bank sample")
    print("mixed Haar bank valence",m,"slots",ns,"dim",n,"PASS",flush=True)

def embed(mat,slots,n):
    # Embed a local ordered operator in fixed global face-slot order.
    out=S.zeros(1<<n)
    comp=[i for i in range(n) if i not in slots]
    for a,b in product(range(1<<n),repeat=2):
        aa=[(a>>(n-1-i))&1 for i in range(n)];bb=[(b>>(n-1-i))&1 for i in range(n)]
        if any(aa[i]!=bb[i] for i in comp):continue
        ra=rb=0
        for i in slots:ra=2*ra+aa[i];rb=2*rb+bb[i]
        out[a,b]=mat[ra,rb]
    return out
def cube_trace():
    # Closed 6-face cube, one nontrivial defining slot on each face.
    # Orientation of each face is chosen according to the periodic order.
    fs=[];L=4
    for i,j in combinations(range(3),2):
        k=({0,1,2}-{i,j}).pop()
        for z in (0,1):
            x=[0]*4;x[k]=z;fs.append(ordered_face(tuple(x),i,j,L))
    es=sorted({e for f in fs for e,s in f},key=lambda e:key(e,L))
    U=S.eye(64)
    for e in es:
        ids=[i for i,f in enumerate(fs) if e in dict(f)]
        signs=tuple(dict(fs[i])[e] for i in ids)
        a,d=lane(signs)
        U=U*embed(S.Matrix(a.tolist())/d,ids,6)
    need(len(es)==12 and S.trace(U)==S.Rational(1,16),"global ordered cube trace")
    print("global face-slot dimension 64 vs incidence dimension 2^24, exact cube Schur trace 1/16 PASS",flush=True)

def conditional_obstruction():
    # Six physical staples: three +identity and three -identity per lane.
    # In the K=1 cutoff w=2+u, flipping one mismatched staple swaps
    # lane counts from (3,3) to (4,2) and (2,4).
    from math import comb
    def u_moment(a):
        return Q(0) if a%2 else Q(prod_int(range(1,a,2)),prod_int(4+2*j for j in range(a//2)))
    def val(p,q):
        return sum(comb(p,i)*comb(q,j)*2**(p+q-i-j)*(-1)**j*u_moment(i+j)
                   for i in range(p+1) for j in range(q+1))
    z0=val(3,3)**2; zs=val(4,2)*val(2,4)
    need(zs>z0,"conditional exterior ratio")
    print("six-staple K1 conditional twist/untwisted ratio",zs/z0,"PASS")

def main():
    order_checks();moment_checks()
    bank_case((1,1,-1,-1))
    bank_case((1,0,-1,0,1,1,-1,-1))
    bank_case((1,0,-1,0,1,0,-1,0,1,0,-1,0))
    # Local relative comparison to fixed untwisted edge fails.
    a,d=mixed((1,0,0,-1),0);b,e=mixed((1,0,0,-1),2)
    need(not np.any(a) and np.any(b),"untwisted local kernel obstruction")
    print("nonzero mixed twist with zero untwisted operator PASS",flush=True)
    cube_trace();conditional_obstruction()
if __name__=="__main__":main()
