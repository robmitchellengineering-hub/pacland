"""Exact boundary resummation and three-page higher-valence SU(2) seam.
General seam formula uses invariant projectors, NOT pairwise Schur matching.
"""
from fractions import Fraction as Q
from itertools import product
from functools import lru_cache
from math import comb
from collections import defaultdict
import numpy as np

def need(ok,msg):
    if not ok: raise ArithmeticError(msg)

def prod(xs):
    out=Q(1)
    for x in xs: out*=x
    return out

@lru_cache(None)
def invariant(ns):
    """SU2 Sym^n model with monomial metric diag(1/binomial(n,k))."""
    n,m,l=ns
    ps=(n+m-l,n+l-m,m+l-n)
    if any(p<0 or p%2 for p in ps): return {}
    a,b,c=(p//2 for p in ps)
    v=defaultdict(int)
    # [12]^a [13]^b [23]^c, where [ij]=x_i y_j-y_i x_j.
    for i,j,k in product(range(a+1),range(b+1),range(c+1)):
        v[(i+j,a-i+k,b-j+c-k)]+=(-1)**(i+j+k)*comb(a,i)*comb(b,j)*comb(c,k)
    return {k:x for k,x in v.items() if x}

@lru_cache(None)
def seam_vec(ns,s):
    # Global basis order is (page0 lane0,page0 lane1,...).
    l0=tuple(2*f+((s>>f)&1) for f in range(3)); l1=tuple(i^1 for i in l0)
    a=invariant(tuple(ns[i] for i in l0)); b=invariant(tuple(ns[i] for i in l1))
    v={}
    for ka,x in a.items():
        for kb,y in b.items():
            key=[0]*6
            for i,k in zip(l0,ka):key[i]=k
            for i,k in zip(l1,kb):key[i]=k
            v[tuple(key)]=x*y
    return v

@lru_cache(None)
def inner(ns,s,t):
    a=seam_vec(ns,s);b=seam_vec(ns,t)
    return sum((Q(x*b[k],prod(comb(n,j) for n,j in zip(ns,k))) for k,x in a.items() if k in b),Q(0))

def seam_overlap(ns,masks):
    # Tensor-product Haar projector on each pair-link. Rank one or zero.
    den=[inner(ns,s,s) for s in masks]
    if not all(den):return Q(0)
    return prod(inner(ns,s,t) for s,t in zip(masks,masks[1:]+masks[:1]))/prod(den)

def surface_kernel(dims, face_coeffs, chi, boundary_chars):
    """Exact kernel for any connected orientable manifold patch.
    boundary_chars: list of per-irrep character values, one per boundary
    component. All boundary holonomies are kept, not integrated.
    """
    return sum(Q(d)**chi*prod(c[k]/Q(d) for c in face_coeffs)*
               prod(chars[k] for chars in boundary_chars)
               for k,d in enumerate(dims))

def disk_coeff(a,n,mark=None):
    return tuple((x if mark is None else mark[k])*(x/Q(k+1))**(n-1) for k,x in enumerate(a))

def seam_value(weights,marks,masks):
    # w and A are disk character coefficients (not normalized expectations).
    total=Q(0); nonzero=0; pos=neg=0
    for ns in product(*(range(len(w)) for w in weights for _ in (0,1))):
        c=Q(1)
        for f,w in enumerate(weights):
            i,j=ns[2*f:2*f+2]
            if f in marks:
                a=marks[f]; c*=a[i]*w[j]-w[i]*a[j]
            else:c*=w[i]*w[j]
        if not c:continue
        z=c*seam_overlap(ns,masks)
        if z:
            nonzero+=1;pos+=z>0;neg+=z<0;total+=z
    return total,nonzero,pos,neg

def check_invariants():
    checks=0
    for ns in product(range(4),repeat=3):
        v=invariant(ns)
        if not v:continue
        # Independent infinitesimal raising/lowering on monomials.
        for sign in (-1,1):
            out=defaultdict(int)
            for k,x in v.items():
                for j,n in enumerate(ns):
                    mult=k[j] if sign==-1 else n-k[j]
                    if mult:
                        idx=list(k);idx[j]+=sign;out[tuple(idx)]+=x*mult
            need(not any(out.values()),"invariant derivative")
            checks+=1
        need(all(sum(k)==sum(ns)//2 for k in v),"torus weight")
    print(checks,"independent SU2 invariant derivative checks PASS")

def cap_checks():
    from check_replica_haar import G,M,hol
    tr=np.array([1,-1,0,0,0,0,0,0],dtype=np.int64)
    X=np.array(list(product(range(8),repeat=4)),dtype=np.int8)
    inv=np.array([G.index(a if abs(a)==1 else -a) for a in G],dtype=np.int8)
    # Conditional on the four bottom boundary links B, fix the four
    # independent vertical links to identity. Integrate the top rim X.
    # Each X occurs in two factors at most and Q8 cubature is exact.
    def rows(q):
        B=[0,0,0,q]
        return [tr[M[X[:,j],inv[B[j]]]] for j in range(4)]+[tr[hol(X)]]
    bank={};src={}
    for g in range(8):
        r=rows(g)
        for mask in range(32):
            y=np.ones(len(X),dtype=np.int64)
            for j in range(5):
                if mask>>j&1:y*=2+r[j]
            bank[g,mask]=Q(int(y.sum()),len(X))
            if mask!=31:need(bank[g,mask]==2**bin(mask).count("1"),"proper cap subset scalar")
            if mask&16:
                y=np.ones(len(X),dtype=np.int64)*r[4]
                for j in range(4):
                    if mask>>j&1:y*=2+r[j]
                src[g,mask]=Q(int(y.sum()),len(X))
                if mask!=31:need(src[g,mask]==0,"proper marked cap subset zero")
        need(bank[g,31]==32+Q(int(tr[g]),256),"cap disk")
        need(bank[g,31]==surface_kernel([1,2],[(Q(2),Q(1,2))]*5,1,[(Q(1),Q(2*int(tr[g])))]),"general patch formula")
        need(src[g,31]==Q(int(tr[g]),256),"marked cap disk")
    for g,h in product(range(8),repeat=2):
        # Entire centered degree-two cap resummed at fixed boundary.
        z=sum((-4)**(5-bin(mask).count("1"))*bank[g,mask]*bank[h,mask] for mask in range(32))
        need(z==bank[g,31]*bank[h,31]-4**5,"centered cap")
        y=sum((-4)**(5-bin(mask).count("1"))*(src[g,mask]*bank[h,mask]-bank[g,mask]*src[h,mask])
              for mask in range(16,32))
        need(y==src[g,31]*bank[h,31]-bank[g,31]*src[h,31],"odd cap")
    # Actual three-sheet Wilson book: seam degree three; two caps with
    # top marked and the original square unmarked. Q8 seam cubature exact
    # since only 3 polynomial factors in each link.
    z=sum((2+int(tr[g]))*bank[g,31]**2 for g in range(8))/8
    a=sum((2+int(tr[g]))*src[g,31]*bank[g,31] for g in range(8))/8
    b=sum((2+int(tr[g]))*src[g,31]**2 for g in range(8))/8
    w=(Q(2),Q(1,2)); aa=(Q(0),Q(1,2))
    weights=[disk_coeff(w,5),disk_coeff(w,5),w]
    marks={0:disk_coeff(w,5,aa),1:disk_coeff(w,5,aa)}
    untw,_,_,_=seam_value(weights,marks,(0,0,0,0))
    need(untw==2*(z*b-a*a),"three-page independent Haar check")
    print("8×32 cap subsets, 64 centered and 64 odd boundary pairs PASS")
    print("degree-three actual square+two caps: Z",z,"doubled numerator",untw,"PASS")

def four_page_cubature():
    # Actual 4D square plus three transverse cube caps (16 plaquettes).
    # On its four-edge seam flip one segment in pages 0 and 2 only.
    # Group the other three edges into one Haar variable per replica.
    # Each of the four Haar quaternions has degree <=4. The 24-cell
    # cubature (coordinates scaled by two) has exact spherical moments
    # through degree 4, checked independently.
    pts=np.array([tuple(2*s if j==i else 0 for j in range(4))
                  for i in range(4) for s in (-1,1)]+
                 list(product((-1,1),repeat=4)),dtype=np.int64)
    from math import factorial
    for powers in product(range(5),repeat=4):
        if sum(powers)>4:continue
        got=Q(sum(prod(int(x)**n for x,n in zip(v,powers)) for v in pts),24*2**sum(powers))
        if any(n%2 for n in powers):expected=Q(0)
        else:
            # Haar S^3 even moment: product (2k-1)!! / (4*6*...)
            ks=[n//2 for n in powers]; K=sum(ks)
            expected=prod(prod(range(1,2*k,2)) for k in ks)/prod(4+2*j for j in range(K))
        need(got==expected,"24-cell spherical moment")
    # u(xy) numerator in units 1/4.
    real=(pts*np.array([1,-1,-1,-1]))@pts.T
    # Broadcast X0,X1,Y0,Y1. Four possible holonomy numerators.
    a=real[:,None,:,None]; b=real[None,:,None,:]
    c=real[None,:,:,None]; d=real[:,None,None,:]
    # On caps K=32+u/256, A=u/256. In units 1/1024:
    # K=32768+h, A=h. On square K=2+u units 1/4: K=8+h.
    def odd(x,y):return 32768*(x-y)
    def even(x,y):return (32768+x)*(32768+y)
    # Product may exceed int64 by a few bits, use exact Python integers.
    # Separate chunks by X0 to keep small.
    total0=0; total5=0
    for i in range(24):
        x=a[i:i+1]; y=b; z=c; w=d[i:i+1]
        e=(8+x)*(8+y)
        total0+=int(np.sum(odd(x,y).astype(object)**2 * even(x,y).astype(object)*e,dtype=object))
        total5+=int(np.sum(odd(z,w).astype(object)*odd(x,y).astype(object)*even(z,w).astype(object)*e,dtype=object))
    denom=24**4*1024**6*4**2
    c0=Q(total0,denom); c5=Q(total5,denom)
    need(c0==Q(2013298681,67108864) and c5==0,"four-page untwisted and one-cut")
    print("four-page seam independent continuous SU2 exact cubature: C0",c0,"C5",c5)
    # Three different segment twist profiles (5,6,0,0) in the four-page
    # seam. Group last two edges into one Haar quaternion. Direct
    # independent 24-cell cubature: 24^6 evaluations, degree<=4 each.
    q=pts
    ar=q[:,None,0]*q[None,:,0]-np.sum(q[:,None,1:]*q[None,:,1:],axis=2)
    av=q[:,None,0,None]*q[None,:,1:]+q[None,:,0,None]*q[:,None,1:]+np.cross(q[:,None,1:],q[None,:,1:])
    triple=ar[:,:,None]*q[None,None,:,0]-np.sum(av[:,:,None,:]*q[None,None,:,1:],axis=3)
    total=0
    for i,j in product(range(24),repeat=2):
        # y0, y1, z0, z1
        p00=triple[j,:,None,:,None]; p01=triple[i,None,:,None,:]
        p10=triple[i,None,:,:,None]; p11=triple[j,:,None,None,:]
        p20=triple[j,None,:,:,None]; p21=triple[i,:,None,None,:]
        p30=triple[i,:,None,:,None]; p31=triple[j,None,:,None,:]
        arr=(p00-p01)*(p10-p11)*(65536+p20)*(65536+p21)*(16+p30)*(16+p31)
        # Sum at most 24^2 entries at once (bounded by 2^59).
        total+=sum(int(v) for v in np.sum(arr,axis=(2,3),dtype=np.int64).flat)
    c56=Q(total*65536**2,24**6*2048**6*8**2)
    need(c56==Q(-3,16384),"four-page surviving signed twist independent check")
    print("four-page (5,6,0,0) exact 24^6 cubature: ",c56,"PASS")
    return c0,c5,c56


def main():
    check_invariants()
    cap_checks()
    four_page_cubature()
    # K=2 positive Wilson Taylor at beta=1, omit common exp(-2).
    # w=5/2+2u+u²/2; A= d_beta Taylor = 2+3u+u².
    w=(Q(21,8),Q(1),Q(1,8)); a=(Q(9,4),Q(3,2),Q(1,4))
    weights=[disk_coeff(w,5),disk_coeff(w,5),w]
    marks={0:disk_coeff(w,5,a),1:disk_coeff(w,5,a)}
    for masks in ((0,0,0,0),(2,0,0,0),(2,4,0,0),(2,4,6,0),(2,4,2,4),(2,4,6,2),(4,0,0,0)):
        val,n,p,m=seam_value(weights,marks,masks)
        if masks in ((2,0,0,0),(2,4,0,0),(2,4,6,0),(2,4,2,4),(2,4,6,2)):
            need(val==0 and n==0,"three-page exceptional marked flip")
        elif masks==(4,0,0,0):
            need(val==Q(88571364069958224237623,265933054396600418304),"vacuum-page twist survives")
        else:need(val==Q(393221651568705868647431,1260719665287587168256),"three-page untwisted")
        print("seam",masks,"=",val,"surviving",n,"positive",p,"negative",m)
if __name__=="__main__": main()
