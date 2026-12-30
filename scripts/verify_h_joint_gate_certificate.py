from math import gcd,lcm
from sympy import factorint,isprime
G=[(1,2),(3,2),(4,1),(5,2)]
def power(r,k,n):
 x,y=1,0;a,b=r
 while k:
  if k&1:x,y=(x*a-y*b)%n,(x*b+y*a)%n
  a,b=(a*a-b*b)%n,2*a*b%n;k//=2
 return x,y
def bound(n,a,b,M,fac):
 q=a*a+b*b
 if gcd(q,n)!=1:return 1
 inv=pow(q,-1,n);r=((a*a-b*b)*inv%n,2*a*b*inv%n)
 if power(r,M,n)!=(1,0):return 1
 F=1
 for l,e in fac.items():
  for j in range(e,0,-1):
   x,y=power(r,M//l**(e-j+1),n)
   if gcd(n,x-1,y)==1:F*=l**j;break
 return F
if __name__=='__main__':
 single=joint=primes=0;examples=[]
 for n in range(3,10000,2):
  M=n-1 if n%4==1 else n+1;fac=factorint(M)
  bs=[bound(n,a,b,M,fac) for a,b in G];s=(max(bs)-1)**2>n;j=(lcm(*bs)-1)**2>n
  p=isprime(n);primes+=p;single+=s;joint+=j
  assert not j or p
  if j and not s and len(examples)<10:examples.append((n,bs,lcm(*bs)))
 print(primes,single,joint,examples)
 assert (primes,single,joint)==(1228,1228,1228)
