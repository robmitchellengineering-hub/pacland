from math import gcd
from sympy import primerange,isprime
from pacland.h_cm_joint_certificate import verify
L=(7,11,19,23,31,43,47,59,67,71,79,83)
def power(n,l,k):
 c=(l+1)//4
 def mul(a,b):
  x,y=a;z,w=b
  return ((x*z-c*y*w)%n,(x*w+y*z-y*w)%n)
 a=(-1%n,-pow(c,-1,n)%n);r=(1,0)
 while k:
  if k&1:r=mul(r,a)
  a=mul(a,a);k//=2
 return r
def generate(n,bound=13):
 if n<3 or n%2==0:return []
 ws=[]
 for l in L:
  if gcd(n,2*l*((l+1)//4))!=1:continue
  M=n-(1 if pow(n%l,(l-1)//2,l)==1 else -1)
  if power(n,l,M)!=(1,0):continue
  fs={}
  for q in primerange(2,bound+1):
   v=M;e=0
   while v%q==0:v//=q;e+=1
   for j in range(e,0,-1):
    x,y=power(n,l,v*q**(j-1))
    if gcd(n,x-1,y)==1:fs[q]=j;break
  if fs:ws.append((l,M,fs))
 return ws
if __name__=='__main__':
 counts=[0,0,0]
 for n in range(3,3000,2):
  ws=generate(n);s=any(verify(n,[w]) for w in ws);j=verify(n,ws)
  assert not j or isprime(n)
  counts[0]+=isprime(n);counts[1]+=s;counts[2]+=j
 print(counts)
 assert counts==[429,314,324]
# Local standalone equivalent executed, output [429,314,324].
# Repository import replay not executed. Run with PYTHONPATH=src.
