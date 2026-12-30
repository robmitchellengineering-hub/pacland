"""Exact quadratic linear lift. Rank-one rational recovery remains separate."""
import sympy as s
from itertools import combinations_with_replacement

def lift(x,polys):
    pairs=list(combinations_with_replacement(range(len(x)),2))
    rows=[]
    for f in polys:
        q=s.Poly(f,*x,domain=s.QQ)
        assert all(sum(m)==2 for m,c in q.terms() if c)
        rows.append([q.coeff_monomial(x[i]*x[j]) for i,j in pairs])
    A=s.Matrix(rows) if rows else s.zeros(0,len(pairs))
    return A,pairs

def verify_lift(A,pairs,r):
    return A*s.Matrix([r[i]*r[j] for i,j in pairs])==s.zeros(A.rows,1)

if __name__=='__main__':
    x=s.symbols('a b c')
    A,p=lift(x,[x[0]*x[1]-x[2]**2])
    assert verify_lift(A,p,[1,4,2])
    assert not verify_lift(A,p,[1,4,3])
    print('quadratic lift smoke test passed')
