from sympy import primerange,legendre_symbol,isprime
P=[7,11,19,23,31,43,47,59,67,71,79,83]
def test(n,p):
 if n%p==0:return n==p
 c=(p+1)//4
 def mul(x,y):
  a,b=x;u,v=y
  return ((a*u-c*b*v)%n,(a*v+b*u-b*v)%n)
 r=(1,0);a=(0,1);k=n
 while k:
  if k&1:r=mul(r,a)
  a=mul(a,a);k//=2
 return r==((0,1) if legendre_symbol(n%p,p)==1 else (n-1,n-1))
S=[341,561,645,1105,1387,1729,1905,2047,2465,2821,3277,4033,4681,6601,8321,15841,29341,42799,49141,52633,65281,74665,80581,85489,88357,90751,3215031751,2152302898747,3474749660383,341550071728321,3825123056546413051]
if __name__=='__main__':
 assert all(not isprime(n) for n in S)
 for p in P:
  assert all(test(n,p) for n in primerange(2,10000))
  print(p,[n for n in S if test(n,p)])
