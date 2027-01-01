"""Continuous SU(2) Haar test of the local replica contraction.
Q8 is an exact cubature here, not a substitute gauge group: each of the
eight quaternion variables has polynomial degree at most two.
"""
import numpy as np
from fractions import Fraction as Q
from itertools import product

def need(b,msg):
    if not b: raise ArithmeticError(msg)

def qm(a,b):
    s=1 if a*b>0 else -1
    x,y=abs(a),abs(b)
    if x==1:return s*y
    if y==1:return s*x
    if x==y:return -s
    return s*(9-x-y) if (x,y) in ((2,3),(3,4),(4,2)) else -s*(9-x-y)
G=(1,-1,2,-2,3,-3,4,-4)
M=np.array([[G.index(qm(a,b)) for b in G] for a in G],dtype=np.int8)
# Function 2+real(quaternion), cutoff K=1 at beta=1, omit common exp(-2).
W=np.array([3,1,2,2,2,2,2,2],dtype=np.int64)
# Orientation inversion on any edge preserves Haar, so all four positive.
X=np.array(list(product(range(8),repeat=4)),dtype=np.int8)
def hol(A):
    return M[M[M[A[...,0],A[...,1]],A[...,2]],A[...,3]]
base=W[hol(X)]
def overlap(mask):
    total=0
    for lo in range(0,len(X),128):
        a=X[lo:lo+128,None,:]
        b=X[None,:,:]
        z=[b[...,j] if mask>>j&1 else a[...,j] for j in range(4)]
        v=[a[...,j] if mask>>j&1 else b[...,j] for j in range(4)]
        h=M[M[M[z[0],z[1]],z[2]],z[3]]
        k=M[M[M[v[0],v[1]],v[2]],v[3]]
        total+=int(np.sum(base[lo:lo+128,None]*base[None,:]*W[h]*W[k],dtype=np.int64))
    return Q(total,8**8)
def transitions(s):
    return sum(((s>>i)&1)!=((s>>((i+1)%4))&1) for i in range(4))
def main():
    # Verify first and second moments of the quaternion cubature.
    q=[tuple((1 if a>0 else -1) if i==abs(a)-1 else 0 for i in range(4)) for a in G]
    for i in range(4):
        need(sum(v[i] for v in q)==0,"cubature first moment")
        for j in range(4):
            need(Q(sum(v[i]*v[j] for v in q),8)==(Q(1,4) if i==j else 0),"cubature second moment")
    # 2+real(q)=2 chi_0+(1/2) chi_1, d=(1,2).
    J=Q(17,4)
    K2=Q(1025,64);K4=Q(4097,256)
    expected={0:J*J,2:K2,4:K4}
    C=[]
    for s in range(16):
        c=overlap(s);need(c==expected[transitions(s)],f"Schur contraction {s}")
        C.append(c)
    norms={}
    for S in range(16):
        n=sum(((-1)**((S&s).bit_count()))*C[s] for s in range(16))/16
        if S.bit_count()%2: need(n==0,"odd norm nonzero")
        else:
            formula=(J*J+6*K2+K4)/8 if S==0 else ((J*J-K4)/8 if S in (3,6,9,12) else (J*J-2*K2+K4)/8)
            need(n==formula,"Walsh norm mismatch")
        norms[S]=n
    need(sum(norms.values())==J*J,"Parseval")
    print("SU2 exact Haar K=1: 16 masks × 8^8 cubature evaluations PASS")
    print("C0",J*J,"C2",K2,"C4",K4)
    print("norm² empty",norms[0],"adjacent",norms[3],"opposite",norms[5],"all four",norms[15])
    print("All 16 Walsh norms, odd vanishing, Parseval PASS")
def free_edge():
    # Full (not only nonempty-labelled) centered face factors have zero
    # conditional marginal over either replica-pair link.
    from random import Random
    rng=Random(41)
    checks=0
    for _ in range(24):
        U=[rng.randrange(8) for _ in range(4)]
        V=[rng.randrange(8) for _ in range(4)]
        for e in range(4):
            vals=[]
            for s in range(16):
                tot=0
                for u,v in product(range(8),repeat=2):
                    U[e],V[e]=u,v
                    a=[V[i] if s>>i&1 else U[i] for i in range(4)]
                    b=[U[i] if s>>i&1 else V[i] for i in range(4)]
                    tot+=int(W[hol(np.array(a))]*W[hol(np.array(b))])
                vals.append(Q(tot,64))
            for S in range(16):
                coeff=sum(((-1)**((S&s).bit_count()))*vals[s] for s in range(16))/16
                need(coeff==(4 if S==0 else 0),"free edge marginal")
                checks+=1
    print("Conditional Haar marginal: ",checks,"label/link checks PASS")
if __name__=="__main__":
    main()
    free_edge()
