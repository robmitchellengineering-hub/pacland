from itertools import combinations
from math import isqrt,prod
from sympy import primerange
from verify_h_cm_partial_generator import generate

def cert(n,ws):
 return bool(ws) and not any(all(p%f in (1%f,-1%f) for _,f in ws) for p in range(2,isqrt(n)+1))

def minimal(n,ws):
 ws=[(l,prod(q**e for q,e in fs.items())) for l,M,fs in ws]
 if not cert(n,ws):return None
 reduced=[w for w in ws if not any(v[1]%w[1]==0 and (v[1]>w[1] or v[0]<w[0]) for v in ws)]
 for k in range(1,len(reduced)+1):
  for s in combinations(reduced,k):
   if cert(n,s):return s
 raise AssertionError('redundancy removal failed')

if __name__=='__main__':
 sizes={};examples={}
 for n in primerange(3,3000):
  s=minimal(n,generate(n))
  if s:
   sizes[len(s)]=sizes.get(len(s),0)+1
   if len(s)>1:examples[n]=s
 print(sizes,examples)
 assert sizes=={1:314,2:9,3:1}
 assert examples[1129]==((23,12),(43,8),(67,10))
 assert examples[743]==((19,24),(59,14))
# Standalone equivalent actually executed in container, counts reproduced.
# Direct divisor scan is a small-instance oracle, not a scalable verifier.
# Repository import replay remains pending.
