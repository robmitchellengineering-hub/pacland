"""Sparse exact polarization, avoiding dense exterior-square construction."""
from itertools import combinations
from collections import defaultdict
import sympy as s

def sparse_lift(mu_ref, mu_target, basis):
    n=basis[0].rows
    ps=list(combinations(range(n),2))
    assert mu_ref.cols==mu_target.cols==len(ps)
    ker=mu_ref.nullspace()
    K=s.Matrix.hstack(*ker) if ker else s.zeros(len(ps),0)
    entries=defaultdict(list)
    for t,R in enumerate(basis):
        for (i,j),v in R.todok().items():
            if v: entries[j].append((i,t,v))
    out=defaultdict(lambda:s.S.Zero)
    for k,(a,b) in enumerate(ps):
        poly=defaultdict(lambda:s.S.Zero)
        for i,t,v in entries[a]:
            for j,u,w in entries[b]:
                if i==j: continue
                p,q=sorted((i,j))
                mon=tuple(sorted((t,u)))
                poly[(p,q,mon)]+=v*w*(1 if i<j else -1)
        for (p,q,mon),v in poly.items():
            if not v: continue
            l=p*(2*n-p-1)//2+q-p-1
            for h in range(mu_target.rows):
                z=v*mu_target[h,l]
                if z:
                    for f in range(K.cols):
                        if K[k,f]: out[h*K.cols+f,mon]+=z*K[k,f]
    mons=sorted({mon for (row,mon),v in out.items() if v})
    idx={m:i for i,m in enumerate(mons)}
    L=s.SparseMatrix(mu_target.rows*K.cols,len(mons),{(row,idx[m]):v for (row,m),v in out.items() if v})
    return L,mons

if __name__=="__main__":
    mu=s.Matrix([[1,0,0]])
    E=s.zeros(3); E[1,2]=1
    L,mons=sparse_lift(mu,mu,[s.eye(3),E])
    assert L*s.Matrix([1 if i==j==0 else 0 for i,j in mons])==s.zeros(L.rows,1)
    assert L*s.ones(len(mons),1)!=s.zeros(L.rows,1)
    print("sparse lift smoke test passed")
