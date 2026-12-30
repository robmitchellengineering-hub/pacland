from sympy import primerange,isprime
from math import gcd
S={1:(1,0),3:(0,-1),7:(0,1),9:(-1,0),11:(-1,0),13:(0,-1),17:(0,1),19:(1,0)}
def test(n):
    if n<2:return False
    if gcd(n,10)!=1:return n in (2,5)
    inv=pow(5,-1,n);a,b=-3*inv%n,4*inv%n
    k=(n-1 if n%4==1 else n+1)//4;x,y=1,0
    while k:
        if k&1:x,y=(x*a-y*b)%n,(x*b+y*a)%n
        a,b=(a*a-b*b)%n,2*a*b%n;k//=2
    return (x,y)==tuple(v%n for v in S[n%20])
if __name__=='__main__':
    failures=[p for p in primerange(2,100000) if not test(p)]
    survivors=[n for n in range(3,100000,2) if not isprime(n) and test(n)]
    print('prime failures',failures,'composite survivors',survivors)
    assert not failures and len(survivors)==29
