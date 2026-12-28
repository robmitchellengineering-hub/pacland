from verify_h_quadratic_cm_pseudoprimes import test
from sympy import isprime
if __name__=='__main__':
 for p in (19,43,47):
  bad=[n for n in range(10001,100000,2) if not isprime(n) and test(n,p)]
  print(p,bad)
 bad=[n for n in range(100001,1000000,2) if not isprime(n) and test(n,19)]
 assert bad==[216457,318551,552721]
 assert all(not test(n,43) for n in bad)
 print(bad,[(n,test(n,43),test(n,47)) for n in bad])
# Equivalent local implementation with Euler criterion in place of legendre_symbol
# executed: 381094 odd composites in second interval, three survivors.
# This repository replay imports the original implementation; not run from checkout.
