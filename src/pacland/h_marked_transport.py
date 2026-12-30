"""Exact marked rational representation transport; symbolic determinant may be expensive."""
import sympy as s

def transport(A,B):
    if set(A)!=set(B) or not A: raise ValueError('generator labels differ')
    n=next(iter(A.values())).rows
    if n<1 or any(M.shape!=(n,n) for M in [*A.values(),*B.values()]): raise ValueError('shape')
    if any(v.is_Rational is not True for M in [*A.values(),*B.values()] for v in M): raise ValueError('rational matrices required')
    X=s.Matrix(n,n,s.symbols('x:'+str(n*n)))
    L,_=s.linear_eq_to_matrix([v for a in A for v in B[a]*X-X*A[a]],list(X))
    basis=[s.Matrix(n,n,list(v)) for v in L.nullspace()]
    if not basis:return 'inequivalent',None
    t=s.symbols('t:'+str(len(basis)))
    Y=sum((c*M for c,M in zip(t,basis)),s.zeros(n))
    p=s.Poly(Y.det(),*t)
    if p.is_zero:return 'inequivalent',None
    for a in t:
        for j in range(n+1):
            if not s.Poly(p.as_expr().subs(a,j),*t).is_zero:
                p=s.Poly(p.as_expr().subs(a,j),*t);Y=Y.subs(a,j);break
    assert Y.det()!=0 and all(B[a]*Y==Y*A[a] for a in A)
    return 'equivalent',Y
if __name__=='__main__':
    for n in range(2,6):
        A={'a':s.diag(*range(n)), 'b':s.ones(n)}
        P=s.eye(n);P[0,1]=2
        B={a:P*M*P.inv() for a,M in A.items()}
        assert transport(A,B)[0]=='equivalent'
        B['a']+=s.eye(n)
        assert transport(A,B)[0]=='inequivalent'
        print(n,'PASS')
    A={'a':s.diag(0,0,1)};B={'a':s.diag(0,1,1)}
    assert transport(A,B)[0]=='inequivalent'
    print('PASS singular-only intertwiner control')
