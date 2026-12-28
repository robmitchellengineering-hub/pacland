from sympy import primerange
from math import gcd
G={5:(1,2),13:(3,2),17:(4,1),29:(5,2)}
def symbol(n,q):
 a,b=G[q]; inv=pow(q,-1,n); u,v=(a*a-b*b)*inv%n,2*a*b*inv%n; x,y=1,0;k=(n-1 if n%4==1 else n+1)//4
 while k:
  if k&1:x,y=(x*u-y*v)%n,(x*v+y*u)%n
  u,v=(u*u-v*v)%n,2*u*v%n;k//=2
 return (x,y)
def main():
 P=set(primerange(2,1000000)); C=[n for n in range(3,1000000,2) if n not in P]
 for q,(a,b) in G.items():
  m=q*(4 if a%2 else 8);t={}
  for p in primerange(3,1501):
   if p==q:continue
   z=tuple(-1 if v==p-1 else v for v in symbol(p,q));assert t.setdefault(p%m,z)==z
  def passes(n):
   return gcd(n,q)==1 and symbol(n,q)==tuple(v%n for v in t[n%m])
  assert all(p==q or p==2 or passes(p) for p in P)
  C=[n for n in C if passes(n)]
  print(q,len(C),C[:30],flush=True)
  assert len(C)=={5:112,13:11,17:3,29:0}[q]
if __name__=='__main__':main()
