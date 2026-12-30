import sympy as s
from math import gcd

def solve(n, constraints):
    a=s.zeros(n,1); B=s.eye(n)
    for m,c,d in constraints:
        assert d>0
        m=s.Matrix(1,n,m); w=m*B; r=int(c-(m*a)[0]); U=s.eye(n)
        for j in range(1,n):
            x,y=int(w[0]),int(w[j]); g=gcd(x,y)
            if not g: continue
            p,q,_=s.gcdex(x,y)
            E=s.eye(n); E[0,0]=p; E[j,0]=q; E[0,j]=-y//g; E[j,j]=x//g
            w=w*E; U=U*E
        h=int(w[0]); g=gcd(h,d)
        if r%g: return {'status':'obstruction','gcd':g,'rhs':r}
        D=d//g; k=0 if D==1 else (r//g)*pow(h//g,-1,D)%D
        a=a+B*U[:,0]*k
        U[:,0]=U[:,0]*D; B=B*U
    return {'status':'witness','a':a,'B':B}

if __name__=='__main__':
    from itertools import product
    import random
    random.seed(23)
    for _ in range(100):
        cs=[([random.randint(-4,4) for j in range(2)],random.randrange(5),random.choice([2,3,4,5])) for i in range(3)]
        expected=any(all((sum(x*y for x,y in zip(m,t))-c)%d==0 for m,c,d in cs) for t in product(range(60),repeat=2))
        z=solve(2,cs); assert (z['status']=='witness')==expected
        if expected:
            for m,c,d in cs:
                M=s.Matrix(1,2,m); assert (M*z['a'])[0]%d==c%d; assert all(x%d==0 for x in M*z['B'])
    print('100 seeded exhaustive modular comparison tests passed')
