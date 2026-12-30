"""Miller baseline. Passing is conditional on the classical ERH witness theorem."""
def test(n):
 if n<2:return False
 if n%2==0:return n==2
 d=n-1;s=0
 while d%2==0:d//=2;s+=1
 # Conservative integer upper bound for Bach's 2(log n)^2 bound.
 for a in range(2,min(n,2*n.bit_length()**2+1)):
  x=pow(a,d,n)
  if x in (1,n-1):continue
  for _ in range(s-1):
   x=x*x%n
   if x==n-1:break
  else:return False
 return True

if __name__=='__main__':
 from sympy import isprime
 assert all(test(n)==isprime(n) for n in range(2,3000))
 print('2998 controls passed')
# Exact equivalent executed locally. A failed witness is unconditional;
# a passing result relies on the relevant ERH theorem, not a new Lean proof.
# No claim of Qin-Sun implementation or large-input performance.
