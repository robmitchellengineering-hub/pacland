"""Generalized CRT for calibrated common coordinates; not arbitrary shadow alignment."""
from math import gcd

def merge(a,m,b,n):
    if m<=0 or n<=0: raise ValueError('positive moduli required')
    g=gcd(m,n)
    if (b-a)%g:return None
    t=((b-a)//g*pow(m//g,-1,n//g))%(n//g) if n//g>1 else 0
    l=m*(n//g)
    return (a+m*t)%l,l

def reconstruct(rows):
    a,m=0,1
    for b,n in rows:
        r=merge(a,m,b,n)
        if r is None:return {'status':'incompatible','left':(a,m),'right':(b,n),'gcd':gcd(m,n)}
        a,m=r
    return {'status':'compatible','residue':a,'modulus':m}

if __name__=='__main__':
    from math import lcm
    count=0
    for m in range(1,21):
      for n in range(1,21):
       for a in range(m):
        for b in range(n):
         L=lcm(m,n); expected=next((x for x in range(L) if x%m==a and x%n==b),None)
         assert merge(a,m,b,n)==(None if expected is None else (expected,L))
         count+=1
    print(count,'controls passed')
    print(reconstruct([(3,8),(11,16),(27,32)]))
    print(reconstruct([(3,8),(12,16)]))
