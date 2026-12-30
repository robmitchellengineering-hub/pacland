from sympy import primerange,isprime
from math import gcd
from time import perf_counter
def test(n,a=1,b=2):
    if n==2:return True
    if n<2 or n%2==0:return False
    q=a*a+b*b
    if gcd(n,q)!=1:return n==q and isprime(q)
    inv=pow(q,-1,n);u,v=(a*a-b*b)*inv%n,2*a*b*inv%n
    k=n-1 if n%4==1 else n+1;x,y=1,0
    while k:
        if k&1:x,y=(x*u-y*v)%n,(x*v+y*u)%n
        u,v=(u*u-v*v)%n,2*u*v%n;k//=2
    return (x,y)==(1,0)
if __name__=='__main__':
    for d in (20,100,1000):
        N=10**(d-1);ps=list(primerange(2,1000))
        candidates=[N+i for i in range(1000) if all((N+i)%p for p in ps)]
        t=perf_counter();truth=[n for n in candidates if isprime(n)];base=perf_counter()-t
        t=perf_counter();survivors=[n for n in candidates if test(n)];elapsed=perf_counter()-t
        assert set(truth)<=set(survivors)
        print(d,len(candidates),len(truth),len(survivors),base,elapsed,flush=True)
