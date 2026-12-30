"""ERH-dependent Miller test with multiplicative reconstruction."""
from math import isqrt
def test(n,optimized=True):
 if n<2:return False
 if n%2==0:return n==2
 d=n-1;s=0
 while d%2==0:d//=2;s+=1
 B=min(n-1,2*n.bit_length()**2)
 spf=list(range(B+1)) if optimized else []
 if optimized:
  for p in range(2,isqrt(B)+1):
   if spf[p]==p:
    for j in range(p*p,B+1,p):
     if spf[j]==j:spf[j]=p
 cache={}
 for a in range(2,B+1):
  if optimized:
   p=spf[a]
   if p==a:x=pow(a,d,n);cache[a]=x
   else:
    x=1;k=a
    while k>1:
     p=spf[k];x=x*cache[p]%n;k//=p
  else:x=pow(a,d,n)
  if x in (1,n-1):continue
  for _ in range(s-1):
   x=x*x%n
   if x==n-1:break
  else:return False
 return True
if __name__=='__main__':
 from time import perf_counter
 from sympy import isprime
 assert all(test(n)==isprime(n) for n in range(2,3000))
 for n in (1000000007,2305843009213693951):
  for opt in (False,True):
   t=perf_counter();assert test(n,opt);print(n,opt,perf_counter()-t)
# Container replay: 0.0020202 / 0.0012608 and 0.0782832 / 0.0141288 seconds.
# SPF table still O(B); prime residue cache O(pi(B)) entries.
# Passing depends on ERH; no Qin-Sun complexity claim.
