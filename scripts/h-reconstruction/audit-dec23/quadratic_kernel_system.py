"""Construct exact quadratic kernel-preservation equations for a linear family R.
Inputs: full rational multiplication matrices and candidate basis matrices.
No claim of rational solvability is made by equation construction.
"""
import sympy as s
from itertools import combinations

def equations(mu_ref,mu_target,basis):
    n=basis[0].rows
    pairs=list(combinations(range(n),2))
    assert mu_ref.cols==mu_target.cols==len(pairs)
    assert mu_ref.rank()==mu_target.rank()
    x=s.symbols('r:'+str(len(basis)))
    R=sum((a*M for a,M in zip(x,basis)),s.zeros(n))
    K=mu_ref.nullspace()
    # Sparse columns of exterior square, evaluated only where needed.
    nz=[[(i,R[i,j]) for i in range(n) if R[i,j]!=0] for j in range(n)]
    pos={p:k for k,p in enumerate(pairs)}
    cols=[]
    for a,b in pairs:
        v=s.zeros(mu_target.rows,1)
        for i,u in nz[a]:
            for j,w in nz[b]:
                if i!=j:
                    k=pos[min(i,j),max(i,j)]
                    v+=mu_target[:,k]*u*w*(1 if i<j else -1)
        cols.append(v)
    T=s.Matrix.hstack(*cols)
    polys=set()
    for v in K:
        for f in T*v:
            if f!=0:
                q=s.Poly(f,x,domain=s.QQ)
                if not q.is_zero:polys.add(q.monic().as_expr())
    return x,R,sorted(polys,key=str)

if __name__=='__main__':
    mu=s.Matrix([[1,0,0]])
    x,R,eq=equations(mu,mu,[s.eye(3)])
    assert not eq
    print('identity family smoke test passed')
