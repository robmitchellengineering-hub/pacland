"""Exact polarization lift using sparse rational multiplication columns."""
import sympy as s
from itertools import combinations,combinations_with_replacement

def lift(mu_ref,mu_target,basis):
    n=basis[0].rows
    ps=list(combinations(range(n),2))
    assert mu_ref.cols==mu_target.cols==len(ps)
    K=s.Matrix.hstack(*mu_ref.nullspace()) if mu_ref.cols>mu_ref.rank() else s.zeros(len(ps),0)
    def Q(R):
        T=s.zeros(mu_target.rows,len(ps))
        for k,(a,b) in enumerate(ps):
            for j,(u,v) in enumerate(ps):
                z=R[u,a]*R[v,b]-R[v,a]*R[u,b]
                if z:T[:,k]+=z*mu_target[:,j]
        return s.Matrix(list(T*K))
    diag=[Q(R) for R in basis]
    pairs=list(combinations_with_replacement(range(len(basis)),2))
    cols=[diag[a] if a==b else Q(basis[a]+basis[b])-diag[a]-diag[b] for a,b in pairs]
    return s.Matrix.hstack(*cols),pairs

if __name__=='__main__':
    mu=s.Matrix([[1,0,0]])
    E=s.zeros(3); E[1,2]=1
    A,p=lift(mu,mu,[s.eye(3),E])
    assert A*s.Matrix([1,0,0])==s.zeros(A.rows,1)
    assert A*s.Matrix([1,1,1])!=s.zeros(A.rows,1)
    print('polarization smoke test passed')
