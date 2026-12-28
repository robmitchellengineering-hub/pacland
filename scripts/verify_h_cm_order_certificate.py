from math import gcd
from sympy import factorint,isprime

def power(a,k,n,c):
 def mul(x,y):
  u,v=x;s,t=y;return ((u*s-c*v*t)%n,(u*t+v*s-v*t)%n)
 r=(1,0)
 while k:
  if k&1:r=mul(r,a)
  a=mul(a,a);k//=2
 return r

def gate(n,l,fac):
 c=(l+1)//4
 if gcd(n,2*l*c)!=1:return 1
 u=(-1%n,-pow(c,-1,n)%n)
 M=n-(1 if pow(n%l,(l-1)//2,l)==1 else -1)
 if power(u,M,n,c)!=(1,0):return 1
 F=1
 for q,e in fac.items():
  if not isprime(q) or M%q**e:raise ValueError('invalid factor')
  for j in range(e,0,-1):
   x,y=power(u,M//q**(e-j+1),n,c)
   if gcd(n,x-1,y)==1:F*=q**j;break
 return F
if __name__=='__main__':
 counts=[0,0,0]
 for n in range(3,10000,2):
  bs=[gate(n,l,factorint(n-(1 if pow(n%l,(l-1)//2,l)==1 else -1))) for l in (19,43,47)]
  ok=(max(bs)-1)**2>n
  assert not ok or isprime(n)
  counts[0]+=isprime(n);counts[1]+=ok;counts[2]+=(bs[0]-1)**2>n
 print(counts)
 assert counts==[1228,1228,1212]
# Executed equivalent locally, output [1228,1228,1212].
# Fixed prime conductors only. Small factor controls exact; large factors need recursive certificates.
# Cross-field lcm is unsafe without splitting constraints. No GRH needed for certificate soundness.
