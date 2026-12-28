from sympy import factorint

def local(p,l):
 c=(l+1)//4
 def mul(x,y):
  a,b=x;u,v=y
  return ((a*u-c*b*v)%p,(a*v+b*u-b*v)%p)
 if c%p==0:return None
 x=(1,0); eta=(0,1); conj=(p-1,p-1); k=None
 for j in range(1,p*p):
  x=mul(x,eta)
  if x==conj:k=j
  if x==(1,0):return j,None if k is None else k%j

if __name__=='__main__':
 for n in [216457,318551,552721,1615681]:
  for l in [19,43]:
   s=pow(n%l,(l-1)//2,l)==1
   print(n,l,'identity' if s else 'conjugate',[(p,local(p,l)) for p in factorint(n)])
# Executed locally: gate 43 rejects 216457 by order mismatch at p=233;
# rejects 318551,552721,1615681 by absent conjugate at p=461,13,23 respectively.
# Unit-only, square-free analysis; brute-force order enumeration for small factors.
