"""Exact fibre sizes for calibrated cyclic unit alignment."""
from math import gcd,lcm
from sympy import totient,divisors
from collections import Counter

def score(m,L,x):
    if m<2 or L<1 or m%L: raise ValueError('invalid moduli')
    K=lcm(L,m//gcd(x,m))
    return int(totient(m)//totient(K))

def choose(m,L,allowed):
    return min(((score(m,L,x),x) for x in allowed),default=None)

if __name__=='__main__':
    count=0
    for m in range(2,65):
        units=[u for u in range(m) if gcd(u,m)==1]
        for L in divisors(m):
            for a in range(L):
                if gcd(a,L)!=1:continue
                us=[u for u in units if u%L==a]
                for x in range(m):
                    c=Counter(u*x%m for u in us)
                    assert set(c.values())=={score(m,L,x)}
                    count+=1
    print(count,'controls passed')
    print(choose(16,4,[2,4,8]))
# Actual standalone container output: 89439 controls passed; (2, 2).
# Totient evaluation may require factorization; no arbitrary-modulus polynomial-time claim.
# Assumes a nonempty calibrated alignment fibre.
