"""Exact fixed-complement unipotent transporter test.
Requires SymPy with smith_normal_decomp. Inputs C0,Cj in integral lattice coordinates.
Does not enumerate complementary group elements.
"""
import sympy as s
from sympy.polys.matrices import DomainMatrix
from sympy.polys.matrices.normalforms import smith_normal_decomp

def solve(C0, Cs):
    n=C0.rows
    assert C0.cols==n and all(C.shape==(n,n) for C in Cs)
    if abs(C0.det()) != 1:
        return {"status":"determinant_obstruction"}
    A=s.Matrix.hstack(*[s.Matrix(list(C)) for C in Cs])
    b=s.Matrix(list(C0))
    # An integer vector z lies in b+im_Q(A) iff Qz=Qb.
    Q=s.Matrix.hstack(*A.T.nullspace()).T
    rows=[]
    rhs=[]
    for i in range(Q.rows):
        d=s.ilcm(*[v.q for v in Q[i,:]]) if Q.cols>1 else Q[i,0].q
        rows.append([int(d*v) for v in Q[i,:]])
        rhs.append(d*(Q*b)[i])
    if any(v.q!=1 for v in rhs):
        return {"status":"integrality_obstruction"}
    M=s.Matrix(rows)
    D,U,V=smith_normal_decomp(DomainMatrix.from_Matrix(M).convert_to(s.ZZ))
    D,U,V=[x.to_Matrix() for x in (D,U,V)]
    assert U*M*V==D
    y=U*s.Matrix(rhs)
    w=s.zeros(M.cols,1)
    for i in range(M.rows):
        d=D[i,i] if i<M.cols else 0
        if d==0:
            if y[i]!=0:return {"status":"smith_obstruction","row":i}
        else:
            if y[i]%d:return {"status":"smith_obstruction","row":i,"divisor":str(d),"rhs":str(y[i])}
            w[i]=y[i]/d
    z=V*w
    u,params=A.gauss_jordan_solve(z-b)
    u=u.subs({v:0 for v in params})
    P=C0+sum((v*C for v,C in zip(u,Cs)),s.zeros(n))
    assert all(v.q==1 for v in P) and abs(P.det())==1
    return {"status":"witness","parameters":[str(v) for v in u],"matrix":[[str(v) for v in row] for row in P.tolist()]}
