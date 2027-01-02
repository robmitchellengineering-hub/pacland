"""Exact S3 Wilson cylinder, one periodic spatial link per slice.
Finite control only. Site and edge integrals use normalized counting Haar.
"""
from itertools import permutations
from sympy import Matrix, Rational as Q, diag, zeros, eye

def need(p):
    if not p:
        raise ArithmeticError("failed wrap control")

G=list(permutations(range(3)))
def mul(x,y):
    return tuple(x[i] for i in y)
def inv(x):
    return tuple(x.index(i) for i in range(3))
def tr(x):
    return sum(i==v for i,v in enumerate(x))
def K(x,y):
    return sum(Q(2)**(tr(mul(mul(x,t),inv(mul(t,y))))-3) for t in G)/36
T=Matrix([[K(x,y) for y in G] for x in G])
need(T==T.T and T.is_positive_semidefinite)
F=diag(*[tr(x) for x in G])
need(F*T!=T*F)
def check(P,H):
    Z=(T**P).trace()
    R=[(F*(T**(2*i))*F*(T**(P-2*i))).trace()/Z for i in range(2*H+1)]
    hank=lambda n,b:Matrix(n,n,lambda i,j:R[i+j+b])
    M=hank(H+1,0)
    B=hank(H,1)
    need(M.is_positive_semidefinite and B.is_positive_semidefinite)
    idx=list(hank(H,0).rref()[1])
    A=hank(H,0).extract(idx,idx)
    C=A.inv()*B.extract(idx,idx)
    e=eye(len(idx))[:,0]
    need(all((e.T*A*C**j*e)[0]==R[j] for j in range(2*H)))
    need((e.T*A*C**(2*H)*e)[0]<=R[-1])
    D,U=C.diagonalize()
    coeff=D.inv()*e
    atoms=[(U[i,i],coeff[i]**2*(D[:,i].T*A*D[:,i])[0]) for i in range(len(idx))]
    need(all(x>=0 and w>=0 for x,w in atoms))
    need(any(x>1 and w>0 for x,w in atoms))
    need(any(0<x<1 and w>0 for x,w in atoms))
    for j in range(2*H):
        need(sum(w*x**j for x,w in atoms)==R[j])
    def a(n):
        return R[2*n]-2*R[2*n+1]+R[2*n+2]
    for n in range(H-2):
        k=H-n-1
        for q in [Q(1,20),Q(1,4),Q(9,10)]:
            defect=a(n+1)-q*a(n)
            cost=lambda x,w:w*x**(2*n)*(1-x)**2*(x**2-q)
            need(defect==sum(cost(x,w) for x,w in atoms))
            soft=sum(cost(x,w) for x,w in atoms if x<=1 and x*x>q)
            rev=sum(cost(x,w) for x,w in atoms if x>1)
            need(defect<=soft+rev and k*k*rev<=R[-1])
    # Real polynomial filters evaluated only by Hankel forms, even with null rows.
    for c,r in [(Q(3,4),Q(1,8)),(Q(1,4),Q(1,8)),(Q(1,2),Q(1,2))]:
        mass=sum(w for x,w in atoms if abs(x-c)<=r)
        for m in [1,2,3]:
            dim=H-m
            basis=eye(H)[:,:dim]
            shift=zeros(H)
            for i in range(H-1):
                shift[i+1,i]=1
            J=(shift-c*eye(H))**m*basis
            B0=hank(H,0)
            start=eye(H)[:,0]
            normal=J.T*B0*J+r**(2*m)*basis.T*B0*basis
            rhs=J.T*B0*start
            piv=list(normal.rref()[1])
            v=eye(dim)[:,piv]*normal.extract(piv,piv).inv()*rhs[piv,:]
            need(normal*v==rhs)
            resid=start-J*v
            val=(resid.T*B0*resid+r**(2*m)*v.T*basis.T*B0*basis*v)[0]
            need(mass<=2*val)
            need(val==sum(w*r**(2*m)/(r**(2*m)+(x-c)**(2*m)) for x,w in atoms))
            if m==3:
                print("center",c,"radius",r,"band",float(mass),"bound",float(2*val))
    print("period",P,"rank",len(idx),"kernel",H-len(idx),"tests",3*(H-2))
for H in (8,10,12):
    check(4*H+2,H)
print("PASS S3 Wilson cylinder: 72 signed splits, reverse bounds and 27 Hankel filters")
