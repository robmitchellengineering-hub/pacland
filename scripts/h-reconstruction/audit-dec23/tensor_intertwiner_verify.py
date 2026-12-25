"""Exact rational tensor intertwiner verifier, with quotient coordinate recovery."""
import sympy as s
from itertools import combinations

def lattice_coordinates(C,E,D=None):
    """Columns C,E represent cohomology classes; D spans coboundaries."""
    D=s.zeros(C.rows,0) if D is None else D
    assert C.rows==E.rows==D.rows
    A=C.row_join(D)
    assert A.rank()==C.cols+D.rank()
    X,params=A.gauss_jordan_solve(E)
    X=X.subs({v:0 for v in params})
    B=X[:C.cols,:]
    assert B.rows==B.cols and B.det()!=0
    residual=E-C*B
    assert D.row_join(residual).rank()==D.rank()
    return B

def wedge(R):
    n=R.rows
    assert R.cols==n
    ps=list(combinations(range(n),2))
    return s.Matrix(len(ps),len(ps),lambda a,b:
        R[ps[a][0],ps[b][0]]*R[ps[a][1],ps[b][1]]
        -R[ps[a][0],ps[b][1]]*R[ps[a][1],ps[b][0]])

def verify(R,mu_ref,mu_target,actions_ref=(),actions_target=()):
    assert R.rows==R.cols and R.det()!=0
    assert len(actions_ref)==len(actions_target)
    assert all(R*A==B*R for A,B in zip(actions_ref,actions_target))
    assert mu_ref.rows==mu_target.rows==mu_ref.rank()==mu_target.rank()
    piv=list(mu_ref.rref()[1])
    # Evaluate target multiplication after wedge action without computing a kernel.
    T=mu_target*wedge(R)
    S=T[:,piv]*mu_ref[:,piv].inv()
    assert S.det()!=0 and S*mu_ref==T
    return S

if __name__=="__main__":
    C=s.Matrix([[1,0],[0,2],[0,0]])
    E=s.Matrix([[2,0],[0,1],[3,4]])
    assert lattice_coordinates(C,E,s.Matrix([0,0,1]))==s.diag(2,s.Rational(1,2))
    R=s.diag(2,3,5)
    mu=s.Matrix([[1,0,0],[0,1,0]])
    assert verify(R,mu,mu)==s.diag(6,10)
    print("coordinate and tensor verifier smoke tests passed")
