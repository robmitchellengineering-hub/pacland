from math import gcd,prod
from sympy import factorint,isprime
def power(r,k,n):
 x,y=1,0;a,b=r
 while k:
  if k&1:x,y=(x*a-y*b)%n,(x*b+y*a)%n
  a,b=(a*a-b*b)%n,2*a*b%n;k//=2
 return x,y
def certify(n,a,b,factors):
 if n<3 or n%2==0:return False
 F=prod(l**e for l,e in factors.items())
 if any(e<1 or not isprime(l) for l,e in factors.items()) or (F-1)**2<=n:return False
 q=a*a+b*b
 if gcd(q,n)!=1:return False
 inv=pow(q,-1,n);r=((a*a-b*b)*inv%n,2*a*b*inv%n)
 if power(r,F,n)!=(1,0):return False
 for l in factors:
  x,y=power(r,F//l,n)
  if gcd(n,x-1,y)!=1:return False
 return True
if __name__=='__main__':
 yes=[];miss=[]
 for n in range(3,10000,2):
  M=n-1 if n%4==1 else n+1
  ok=any(certify(n,a,b,factorint(M)) for a,b in [(1,2),(3,2),(4,1),(5,2)])
  if ok:assert isprime(n);yes.append(n)
  elif isprime(n):miss.append(n)
 print('certified',len(yes),'uncovered primes',len(miss),'false certificates',0)
 assert (len(yes),len(miss))==(1034,194)
