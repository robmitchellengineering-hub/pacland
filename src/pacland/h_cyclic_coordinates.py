"""Exact coordinates in a cyclic 2-group with involution -1."""
from math import gcd

def coordinates(x,g,k,n):
    if n<3 or k<0 or gcd(g,n)!=1 or pow(g,1<<k,n)!=1 or (k and pow(g,1<<(k-1),n)!=n-1): raise ValueError('invalid generator')
    x%=n; original=x; h=g; e=0
    for j in range(k):
        t=pow(x,1<<(k-j-1),n)
        if t==n-1:
            e|=1<<j; x=x*pow(h,-1,n)%n
        elif t!=1:return None
        h=h*h%n
    return e if x==1 and pow(g,e,n)==original else None

if __name__=='__main__':
    count=0
    for n in range(3,150,2):
        for g in range(1,n):
            for k in range(n.bit_length()):
                if pow(g,1<<k,n)!=1 or (k and pow(g,1<<(k-1),n)!=n-1):continue
                expected={pow(g,e,n):e for e in range(1<<k)}
                for x in range(n):
                    assert coordinates(x,g,k,n)==expected.get(x),(n,g,k,x)
                    count+=1
    print(count,'exhaustive membership controls passed')
