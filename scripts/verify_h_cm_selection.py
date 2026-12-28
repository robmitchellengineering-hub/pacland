from verify_h_cm_periods import build,power
from sympy import primerange,isprime
from time import perf_counter
def main():
 fields=[(p,d) for p in primerange(3,100) for d in (2,4,8) if (p-1)%d==0 and ((p-1)//d)%2==1 and (p-1)//d>1]
 for p,d in fields:
  T,C=build(p,d); E=[tuple(int(i==j) for j in range(d)) for i in range(d)]; shifts={x:i for i,S in enumerate(C) for x in S}
  def passes(n):return power(E[0],n,T,n)==E[shifts[n%p]]
  t=perf_counter(); train=[n for n in range(2,1000) if n%p and not isprime(n)]; bad=[n for n in train if passes(n)]; elapsed=perf_counter()-t
  hold=[n for n in range(1000,3000) if n%p and not isprime(n)]; b=[n for n in hold if passes(n)]
  assert all(passes(n) for n in primerange(2,3000) if n!=p)
  print(p,d,len(train),len(bad),len(hold),len(b),round(elapsed,3),flush=True)
  if p in (7,13,23,41,73,89):assert not bad and not b
if __name__=='__main__':main()
