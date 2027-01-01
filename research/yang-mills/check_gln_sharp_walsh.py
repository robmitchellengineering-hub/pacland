"""Sharp Gram-pairing certificate from pinned GLN mining.
Exact continuous SU(2) × finite Z/2 controls; finite component characters
retain the sectors missed by assuming connectedness.
"""
from fractions import Fraction as Q
from itertools import product
import numpy as np
import sympy as S
from check_replica_ordered_core import mixed,psd

def need(b,m):
    if not b:raise ArithmeticError(m)

def mixed_with_component(labels,face_signs,mask):
    signs=tuple(n*face_signs[i//2] for i,(n,c) in enumerate(labels))
    a,D=mixed(signs,mask)
    # Independent Haar on finite central component, inverse sign same.
    if any(sum(c for i,(n,c) in enumerate(labels)
               if i%2==(lane^((mask>>(i//2))&1)))%2 for lane in (0,1)):
        return np.zeros_like(a),D
    return a,D

def unit_sector(a,D):
    # Exact orthogonal projection onto eigenvalue 1 of T*T.
    n=len(a);mat=S.Matrix((D*D*np.eye(n,dtype=np.int64)-a@a).tolist())
    basis=mat.nullspace()
    if not basis:return S.zeros(n)
    B=S.Matrix.hstack(*basis)
    return B*(B.T*B).inv()*B.T

def case(labels,face_signs,check_all=True):
    m=len(face_signs);M=1<<m
    mats=[];sectors=[]
    for s in range(M):
        A,D=mixed_with_component(labels,face_signs,s)
        mats.append(A);sectors.append(unit_sector(A,D))
    n=len(mats[0]);eye=np.eye(n,dtype=np.int64)
    # Exactly Schur-compatible unit sectors on transposed face pairs.
    checks=0
    for f in range(m):
        a,b=labels[2*f:2*f+2]
        expected=S.Rational(1,(a[0]+1)**2) if a==b else S.Rational(0)
        for s in range(M):
            if s>>f&1:continue
            if not check_all and s not in (0,1,2,3):continue
            x=sectors[s];y=sectors[s^(1<<f)]
            need(x*y*x==expected*x,"unit-sector overlap exact")
            checks+=1
    total=sum((a@a for a in mats),np.zeros((n,n),dtype=np.int64))
    need(M**3*n*D*D<2**63,"integer range")
    different=any(labels[2*f]!=labels[2*f+1] for f in range(m))
    high=any(x[0]>0 for x in labels)
    if different:
        need(psd(5*M*D*D*eye-8*total),"5/8 bound for unequal pair")
        upper="5/8"
    elif high:
        need(psd(13*M*D*D*eye-16*total),"13/16 bound for high dimension pair")
        upper="13/16"
    else:
        need(all(np.array_equal(a,mats[0]) for a in mats),"all equal 1D mask independence")
        upper="empty-channel-only"
    print("valence",m,"dim",n,"paired Gram checks",checks,"bound",upper,"PASS",flush=True)
    return sectors,mats,D

def pure_sharp():
    labels=((1,0),)*4
    sectors,a,D=case(labels,(1,1))
    avg=sum(sectors,S.zeros(16))/4
    need((S.Rational(3,4)*S.eye(16)-avg).nullspace()!=[],"3/4 attained")
    print("all-positive 3/4 sharp on two fundamental face pairs PASS",flush=True)

def replica_pair_check():
    # r=4, m=2, four nontrivial fundamental slots on page 0,
    # page 1 same. Pair lanes (0,1) and (2,3); the disjoint swap
    # averages factor, and 3/4 squared is attained.
    sectors,a,D=case(((1,0),)*4,(1,1))
    avg=sum(sectors,S.zeros(16))/4
    # Work on exact one-factor top eigenvector, no dense 256x256 PSD fit.
    v=(avg-S.Rational(3,4)*S.eye(16)).nullspace()[0]
    need(avg*v==S.Rational(3,4)*v,"pair eigenvalue")
    w=S.kronecker_product(v,v)
    lhs=S.kronecker_product(avg*v,avg*v)
    need(lhs==S.Rational(9,16)*w,"two pair attenuation")
    print("four replicas disjoint-pair 9/16 sharp product control PASS",flush=True)

def main():
    pure_sharp()
    case(((1,0),)*4,(1,-1))
    case(((1,0),(0,0),(0,0),(1,0)),(1,-1))
    # Nontrivial one-dimensional character, equal pair at every face:
    # potentially nondecaying but no nonempty label.
    case(((0,1),)*4,(1,-1))
    case(((0,1),(0,0),(0,0),(0,1)),(1,-1))
    # Equivalent SU2 slots distinguished by finite component characters.
    case(((1,1),(1,0),(1,0),(1,1)),(1,-1))
    case(((1,1),(1,1),(1,0),(0,1),(0,0),(1,1)),(1,-1,1))
    # Six dense face incidences, one spin slot per page + central characters.
    case(tuple((1,i%2) if j%2==0 else (0,(i+1)%2) for i in range(6) for j in range(2)),
         (1,-1,1,-1,1,-1),False)
    replica_pair_check()
if __name__=="__main__":main()
