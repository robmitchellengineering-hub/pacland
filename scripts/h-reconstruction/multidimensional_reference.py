"""Research reference, SymPy 1.14; not production API. Run with assertions."""
from sympy import Matrix, eye, zeros, kronecker_product, ZZ
from sympy.matrices.normalforms import smith_normal_decomp
from itertools import product

def align(pairs, moduli=(2,3,5), budget=100000):
    pairs=[(Matrix(a),Matrix(b)) for a,b in pairs]
    n=pairs[0][0].rows
    assert n>0 and all(a.shape==b.shape==(n,n) and all(x.is_Integer for x in list(a)+list(b)) for a,b in pairs)
    K=Matrix.vstack(*(kronecker_product(a.T,eye(n))-kronecker_product(eye(n),b) for a,b in pairs))
    D,U,V=smith_normal_decomp(K,domain=ZZ)
    assert U*K*V==D and abs(U.det())==abs(V.det())==1
    assert all(D[i,j]==0 for i in range(D.rows) for j in range(D.cols) if i!=j)
    r=sum(D[i,i]!=0 for i in range(min(D.shape)))
    basis=[Matrix(n,n,lambda i,j:V[i+n*j,k]) for k in range(n*n) if D[:,k]==zeros(D.rows,1)]
    assert len(basis)==n*n-r and all(p*a==b*p for p in basis for a,b in pairs)
    d=len(basis)
    out={'rank':d,'basis':[p.tolist() for p in basis]}
    if d<=1:
        out['status']='isomorphic' if d and abs(basis[0].det())==1 else 'obstructed'
        return out
    for m in moduli:
        if m**d>budget: continue
        residues={int(sum((t*p for t,p in zip(ts,basis)),zeros(n)).det())%m for ts in product(range(m),repeat=d)}
        if not residues.intersection({1%m,-1%m}):
            return dict(out,status='obstructed',modulus=m,residues=sorted(residues))
    for ts in product((-1,0,1),repeat=d) if 3**d<=budget else []:
        p=sum((t*b for t,b in zip(ts,basis)),zeros(n))
        if abs(p.det())==1:return dict(out,status='isomorphic',witness=p.tolist())
    return dict(out,status='unknown')

if __name__=='__main__':
    A=Matrix.diag(1,0); S=Matrix([[0,1],[1,0]])
    assert align([(A,A),(S,S)])['status']=='isomorphic'
    assert align([(A,A),(Matrix([[0,1],[2,0]]),Matrix([[0,2],[1,0]]))])['status']=='obstructed'
    assert align([(A,A)])['status']=='isomorphic'
    assert align([(eye(2),zeros(2))])['status']=='obstructed'
    print('4 controls passed')
