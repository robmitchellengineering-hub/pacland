"""Finite cyclic active measurement; enumeration intended for small moduli."""
from math import gcd
from collections import Counter
from .h_cyclic_alignment import align

def candidates(m,r):
    return [] if r is None else [u for u in range(r[0],m,r[1]) if gcd(u,m)==1]

def choose(m,r,allowed):
    us=candidates(m,r)
    if len(us)<2:return None
    return min(((max(Counter(u*x%m for u in us).values()),x) for x in allowed),default=None)

def regression():
    count=0
    for m in range(2,18):
      for x in range(m):
       for y in range(m):
        for z in range(m):
         for w in range(m):
          p=[(x,y),(z,w)];r=align(m,p)
          assert candidates(m,r)==[u for u in range(m) if gcd(u,m)==1 and all((u*i-j)%m==0 for i,j in p)]
          count+=1
    r=align(16,[(4,12),(8,8)])
    assert candidates(16,r)==[3,7,11,15]
    assert choose(16,r,[2,4,8])==(2,2)
    assert choose(16,r,range(1,16))==(1,1)
    return count

if __name__=='__main__':print(regression(),'unanchored controls passed')
# Equivalent standalone implementation executed in container:
# 327368 unanchored controls passed; [3,7,11,15] (2,2) (1,1).
# Package import and CLI integration not replayed.
