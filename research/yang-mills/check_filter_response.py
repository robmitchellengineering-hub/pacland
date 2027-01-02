"""Exact score derivative of a fitted Wilson filter. Synthetic dimension 1+1, S3."""
from itertools import permutations
from sympy import Matrix, Rational as Q, diag, zeros, eye

def need(ok):
    if not ok:
        raise ArithmeticError("filter response failed")

G=list(permutations(range(3)))
def mul(x,y):
    return tuple(x[i] for i in y)
def inv(x):
    return tuple(x.index(i) for i in range(3))
def tr(x):
    return sum(i==v for i,v in enumerate(x))
def cost(x,y,t):
    return tr(mul(mul(x,t), inv(mul(t,y))))-3
def solve(A,b):
    piv=list(A.rref()[1])
    x=eye(A.cols)[:,piv]*A.extract(piv,piv).inv()*b[piv,:]
    need(A*x==b)
    return x
def test(z):
    def K(x,y,n):
        return sum(Q(z)**cost(x,y,t)*cost(x,y,t)**n for t in G)/36
    T,dT=[Matrix([[K(x,y,n) for y in G] for x in G]) for n in range(2)]
    F=diag(*[tr(x) for x in G])
    need(F*T!=T*F)
    H=8
    h=2*H+1
    P=[eye(6)]
    d=[zeros(6)]
    for i in range(2*h):
        d.append(d[-1]*T+P[-1]*dT)
        P.append(P[-1]*T)
    Z=P[-1].trace()
    dz=d[-1].trace()
    def col(i):
        j=h-i
        a=P[i]*F*P[j]
        v=d[i]*F*P[j]+P[i]*F*d[j]-dz/(2*Z)*a
        return a.vec(),v.vec()
    pairs=[col(1+2*i) for i in range(H)]
    A,V=[Matrix.hstack(*vs) for vs in zip(*pairs)]
    B=A.T*A/Z
    db=(A.T*V+V.T*A)/Z
    def deriv(i):
        j=2*h-i
        raw=(F*P[i]*F*P[j]).trace()
        return (F*d[i]*F*P[j]+F*P[i]*F*d[j]).trace()/Z-raw*dz/Z**2
    ders=[deriv(2+2*i) for i in range(2*H-1)]
    need(db==Matrix(H,H,lambda i,j:ders[i+j]))
    shift=zeros(H)
    for i in range(H-1):
        shift[i+1,i]=1
    e=eye(H)[:,0]
    for c,r in [(Q(3,4),Q(1,8)),(Q(1,4),Q(1,8))]:
        for m in [1,2,3]:
            C=eye(H)[:,:H-m]
            J=(shift-c*eye(H))**m*C
            M=(-A*J).col_join(A*C*r**m)
            b=(A*e).col_join(zeros(A.rows,1))
            y=solve(M.T*M,-M.T*b)
            p=e-J*y
            u=r**m*C*y
            R=(A*p).col_join(A*u)
            W=(V*p).col_join(V*u)
            need(M.T*R==zeros(M.cols,1))
            W0=W-M*solve(M.T*M,M.T*W)
            need(R.dot(W)==R.dot(W0))
            E=R.dot(R)/Z
            slope=2*R.dot(W0)/Z
            need(slope==(p.T*db*p+u.T*db*u)[0])
            need(slope**2<=4*E*W0.dot(W0)/Z<=4*E*W.dot(W)/Z)
            absolute=sum(abs(db[i,j])*(abs(p[i]*p[j])+abs(u[i]*u[j]))
                         for i in range(H) for j in range(H))
            need(absolute>=abs(slope)>0 and W0.dot(W0)<W.dot(W))
            print(z,c,m,"cost %.5g slope %.5g absolute/signed %.4g projected/raw %.5g" %
                  (E,slope,absolute/abs(slope),W0.dot(W0)/W.dot(W)))
for z in [2,3,4]:
    test(z)
print("PASS signed Wilson response: 18 exact fits and 192 normalized derivative entries")

# Diagonalize in the three orthonormal class characters in normalized Haar.
# The physical shift is two slices. Select y of degree at most six.
def crossing(z,m):
    lam=[Q(z**3+3*z+2,6*z**3), Q(z**3-1,6*z**3), Q(z**3-3*z+2,6*z**3)]
    U=Matrix([[1,tr(x)-1,1 if tr(x)!=1 else -1] for x in G])
    K=Matrix([[sum(Q(z)**cost(x,y,t) for t in G)/36 for y in G] for x in G])
    need(U.T*U==6*eye(3) and K==U*diag(*lam)*U.T/6)
    X=U.T*diag(*[tr(x) for x in G])*U/6
    need(X[0,1]==1)
    period=4*(m+7)+2
    Z=sum(x**period for x in lam)
    mass={}
    for i,x in enumerate(lam):
        for j,y in enumerate(lam):
            node=(x/y)**2
            mass[node]=mass.get(node,0)+X[i,j]**2*x**2*y**(period-2)/Z
    need(len(mass)<=7)
    c,r=Q(3,4),Q(1,8)
    inside=sum(w for t,w in mass.items() if abs(t-c)<=r)
    value=sum(w/(1+((t-c)/r)**(2*m)) for t,w in mass.items())
    need(value*2>=inside)
    return inside,value
for m in [1,2,3,6,12,24,48]:
    low,mid,high=[crossing(z,m) for z in [2,4,12]]
    need(low[0]==high[0]==0 and mid[0]>Q(3,5))
    if m==48:
        need(low[1]<Q(1,1000) and high[1]<Q(1,1000))
        need(2*mid[1]-low[1]-high[1]>1)
        print("order 48",*[float(v[1]) for v in [low,mid,high]])
print("PASS Wilson response and exact interior crossing obstruction")
