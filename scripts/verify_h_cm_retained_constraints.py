from math import gcd,isqrt,prod
from sympy import isprime
from verify_h_cm_order_certificate import power
from pacland.h_cm_active_constraints import combine,count
from pacland.h_cm_joint_certificate import verify
L=(7,11,19,23,31,43,47,59,67,71,79,83)
def generate(n):
 mod=1;res={0};ws=[];calls=0
 for l in L:
  c=(l+1)//4
  if gcd(n,2*l*c)!=1:continue
  M=n-(1 if pow(n%l,(l-1)//2,l)==1 else -1);calls+=1
  u=(-1%n,-pow(c,-1,n)%n)
  if power(u,M,n,c)!=(1,0):continue
  f={}
  for q in (2,3,5,7,11,13):
   v=M;e=0
   while v%q==0:v//=q;e+=1
   for j in range(e,0,-1):
    x,y=power(u,v*q**(j-1),n,c)
    if gcd(n,x-1,y)==1:f[q]=j;break
  if f:
   ws.append((l,M,f));mod,res=combine(mod,res,prod(q**e for q,e in f.items()))
  if not count(mod,res,isqrt(n)):
   assert verify(n,ws)
   return ws,calls
 return [],calls
if __name__=='__main__':
 p=k=c=0
 for n in range(3,3000,2):
  w,j=generate(n);assert not w or isprime(n)
  p+=isprime(n);k+=bool(w);c+=j
 print(p,k,c)
 assert (p,k,c)==(429,324,10067)
# Standalone equivalent executed in container: 429 324 10067.
# This import-based replay adds independent verification; not yet executed.
