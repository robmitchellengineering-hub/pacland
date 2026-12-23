"""Recover projective rational witnesses from a one-dimensional full lift.
Missing monomial columns are free coordinates, not zeros.
"""
import sympy as s
from itertools import combinations_with_replacement

def recover(L,mons,basis):
    n=len(basis)
    full=list(combinations_with_replacement(range(n),2))
    assert len(set(mons))==len(mons) and set(mons)<=set(full)
    lookup={m:i for i,m in enumerate(mons)}
    A=s.SparseMatrix(L.rows,len(full),{(i,j):v for j,m in enumerate(full) if m in lookup for i in range(L.rows) if (v:=L[i,lookup[m]])})
    K=A.nullspace()
    if not K:return {"status":"no_nonzero_lift"}
    if len(K)!=1:return {"status":"higher_dimensional_lift","nullity":len(K)}
    Z=s.zeros(n)
    for (i,j),v in zip(full,K[0]):Z[i,j]=Z[j,i]=v
    if Z.rank()!=1:return {"status":"no_rank_one_in_line"}
    p=next(i for i in range(n) if Z[i,i]!=0)
    x=Z[:,p]/Z[p,p]
    assert Z==Z[p,p]*x*x.T
    assert L*s.Matrix([x[i]*x[j] for i,j in mons])==s.zeros(L.rows,1)
    R=sum((a*M for a,M in zip(x,basis)),s.zeros(basis[0].rows))
    if R.det()==0:return {"status":"only_projective_witness_singular"}
    return {"status":"invertible_lift_witness","x":x,"R":R}
# Always verify R against original tensors and marked actions.
# All negative outcomes apply only to the supplied linear family.
if __name__=="__main__":
    B=[s.eye(2),s.diag(1,-1)]
    assert recover(s.Matrix([[0,1,0],[0,0,1]]),[(0,0),(0,1),(1,1)],B)["status"]=="invertible_lift_witness"
    assert recover(s.Matrix([[1,0],[0,1]]),[(0,0),(1,1)],B)["status"]=="no_rank_one_in_line"
    print("rank-one smoke tests passed")
