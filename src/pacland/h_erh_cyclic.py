"""Generator-only Miller under ERH, with exact cyclic membership."""
from sympy import primerange

def member(x,g,k,n):
    # Strip binary digits of the discrete logarithm, low to high.
    h=g
    for j in range(k):
        t=pow(x,1<<(k-j-1),n)
        if t==n-1: x=x*pow(h,-1,n)%n
        elif t!=1:return False
        h=h*h%n
    return x==1

def test(n):
    if n<2:return False
    if n%2==0:return n==2
    d=n-1;s=0
    while d%2==0:d//=2;s+=1
    g=1;k=0
    for a in primerange(2,min(n,2*n.bit_length()**2+1)):
        x=pow(int(a),d,n);y=x;r=0
        if y!=1:
            while r<s and y!=n-1:y=y*y%n;r+=1
            if y!=n-1:return False
            r+=1
        if r>k:
            if not member(g,x,r,n):return False
            g,k=x,r
        elif not member(x,g,k,n):return False
    return True

if __name__=='__main__':
    from sympy import isprime
    from time import perf_counter
    t=perf_counter();assert all(test(n)==isprime(n) for n in range(2,10000));print('9998 controls passed',perf_counter()-t)
