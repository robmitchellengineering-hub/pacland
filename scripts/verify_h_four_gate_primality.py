from verify_h_gate_blind import symbol,G
from sympy import primerange
from math import gcd
def main():
 P=set(primerange(2,100000))
 C=[n for n in range(3,100000,2) if n not in P]
 for q in (5,13,17,29):
  a,b=G[q];m=q*(4 if a%2 else 8);t={}
  for p in sorted(P):
   if p in (2,q):continue
   z=symbol(p,q);assert t.setdefault(p%m,z)==z
  def passes(n):
   if gcd(n,q)!=1:return n==q
   try:return symbol(n,q)==t[n%m]
   except KeyError:return False
  C=[n for n in C if passes(n)]
  print(q,len(C),C)
  assert len(C)=={5:29,13:4,17:1,29:0}[q]
if __name__=='__main__':main()
