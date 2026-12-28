"""Unconditional joint CM certificate; False means not certified."""
from math import gcd,isqrt
from sympy import isprime
def verify(n,witnesses,cap=65536):
 if n==2:return True
 if n<3 or n%2==0:return False
 residues={0};mod=1
 for l,M,factors in witnesses:
  if l not in (7,11,19,23,31,43,47,59,67,71,79,83) or M<1:return False
  c=(l+1)//4
  if gcd(n,2*l*c)!=1:return False
  def mul(a,b):
   x,y=a;z,w=b
   return ((x*z-c*y*w)%n,(x*w+y*z-y*w)%n)
  def power(k):
   a=(n-1,-pow(c,-1,n)%n);r=(1,0)
   while k:
    if k&1:r=mul(r,a)
    a=mul(a,a);k//=2
   return r
  if power(M)!=(1,0):return False
  F=1
  for q,e in factors.items():
   # Bounded exact prime checks; larger factors need recursive proof.
   if not 2<=q<2**64 or not isprime(q) or e<1 or M%q**e:return False
   v=M
   while v%q==0:v//=q
   x,y=power(v*q**(e-1))
   if gcd(n,x-1,y)!=1:return False
   F*=q**e
  g=gcd(mod,F);m=F//g;new=set()
  for a in residues:
   for b in {1%F,-1%F}:
    if (b-a)%g:continue
    t=((b-a)//g*pow(mod//g,-1,m))%m if m>1 else 0
    new.add((a+mod*t)%(mod*m))
    if len(new)>cap:return False
  mod*=m;residues=new
 return bool(witnesses) and all(2+(a-2)%mod>isqrt(n) for a in residues)
if __name__=='__main__':
 assert verify(101,[(19,10,{5:1}),(11,102,{2:1,3:1})])
 assert not verify(101,[(19,10,{5:1})])
 assert not verify(101,[(11,102,{2:1,3:1})])
