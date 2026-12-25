"""Fixed-complement transporter using small affine congruence systems."""
import sympy as s
from affine_congruence import solve

def transporter(C0,Cs):
    n=C0.rows
    assert C0.cols==n and all(C.shape==(n,n) for C in Cs)
    if abs(C0.det())!=1:
        return {"status":"fixed_complement_determinant_obstruction"}
    b=s.Matrix(list(C0))
    A=s.Matrix.hstack(*[s.Matrix(list(C)) for C in Cs]) if Cs else s.zeros(n*n,0)
    cols=list(A.rref()[1])
    if not cols:
        if any(x.q!=1 for x in b): return {"status":"fixed_complement_integrality_obstruction"}
        return {"status":"witness","matrix":C0,"parameters":s.zeros(len(Cs),1)}
    F=A[:,cols]
    rows=list(F.T.rref()[1])
    inv=F[rows,:].inv()
    M=F*inv
    c=b-M*b[rows,:]
    constraints=[]
    for i in range(n*n):
        d=s.ilcm(*[x.q for x in list(M[i,:])+[c[i]]])
        if d>1:
            constraints.append(([int(d*x) for x in M[i,:]],-int(d*c[i]),int(d)))
    z=solve(len(cols),constraints)
    if z["status"]!="witness":
        return {"status":"fixed_complement_congruence_obstruction","detail":z}
    u0=inv*(z["a"]-b[rows,:])
    u=s.zeros(len(Cs),1)
    for j,k in enumerate(cols):u[k]=u0[j]
    P=C0+sum((x*C for x,C in zip(u,Cs)),s.zeros(n))
    assert all(x.q==1 for x in P) and abs(P.det())==1
    return {"status":"witness","matrix":P,"parameters":u,"pivot_lattice":z}

if __name__=="__main__":
    Q=s.Rational
    N=s.Matrix([[0,1],[0,0]])
    a=transporter(s.eye(2)+Q(1,2)*N,[N])
    assert a["status"]=="witness" and a["matrix"]==s.eye(2)
    assert transporter(s.diag(2,Q(1,2)),[N])["status"]=="fixed_complement_congruence_obstruction"
    assert transporter(s.eye(2),[])["status"]=="witness"
    assert transporter(2*s.eye(2),[N])["status"]=="fixed_complement_determinant_obstruction"
    print("four smoke tests passed")
