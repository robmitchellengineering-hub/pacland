"""Constraint selection only; supplied orders must be independently certified."""
from math import gcd,isqrt
from random import Random

def combine(mod,res,f):
 g=gcd(mod,f); m=f//g
 return mod*m,{(a+mod*(((b-a)//g*pow(mod//g,-1,m))%m if m>1 else 0))%(mod*m) for a in res for b in {1%f,-1%f} if (b-a)%g==0}
def count(mod,res,B):
 return sum(max(0,1+(B-(2+(a-2)%mod))//mod) for a in res)
def select(n,fs):
 B=isqrt(n);mod=1;res={0};chosen=[]
 while fs and count(mod,res,B):
  options=[(count(m,r,B),len(r),f,m,r) for f in fs for m,r in [combine(mod,res,f)]]
  k,_,f,m,r=min(options,key=lambda x:x[:3])
  if k==count(mod,res,B):break
  chosen.append(f);fs=[x for x in fs if x!=f];mod,res=m,r
 return chosen,count(mod,res,B)
if __name__=='__main__':
 rng=Random(42)
 for _ in range(10000):
  B=rng.randrange(2,500);fs=[rng.randrange(2,40) for _ in range(rng.randrange(1,6))];m=1;r={0}
  for f in fs:m,r=combine(m,r,f)
  assert count(m,r,B)==sum(all(p%f in (1%f,-1%f) for f in fs) for p in range(2,B+1))
 for n,fs in [(101,[5,6]),(743,[24,14]),(1129,[12,8,10])]:print(n,select(n,fs))
 print('10000 checks passed')
# Executed exact code locally: all 10000 checks passed.
# Greedy information selection, not global minimum or measured cost optimisation.
# Residue growth remains unbounded; use capped independent verifier for certification.
