"""ERH-dependent Miller test; prime-generator optimization for N=3 mod 4."""
from sympy import primerange,isprime

def test(n):
 if n<2:return False
 if n%2==0:return n==2
 d=n-1;s=0
 while d%2==0:d//=2;s+=1
 B=min(n-1,2*n.bit_length()**2)
 if s!=1:
  for a in range(2,B+1):
   x=pow(a,d,n)
   if x in (1,n-1):continue
   for j in range(s-1):
    x=x*x%n
    if x==n-1:break
   else:return False
  return True
 return all(pow(int(a),d,n) in (1,n-1) for a in primerange(2,B+1))
if __name__=='__main__':
 assert all(test(n)==isprime(n) for n in range(2,10000))
 print('9998 controls passed')
# Executed in container, output: 9998 controls passed.
# Soundness for s=1: the preimage of {1,-1} under the unit-group
# homomorphism x -> x^d is a subgroup. Passing prime generators
# implies all bases through B pass. Positive result uses ERH.
# General s uses complete baseline, not an unproved closure claim.
