#!/usr/bin/env python3
"""Analytic, exact differential lifting in saturated H deck coordinates.

Choose a 234-by-234 minor mod16, freeze nine coordinates, solve Newton
corrections with a two-bit denominator loss. Every full residual is checked.
Targets are finite; this discovery procedure makes no convergence claim for
the overdetermined system. The separate quadratic witness proves the limit.
"""
import sys,json,numpy as np
from pathlib import Path
sys.path.insert(0,'scripts/h-reconstruction')
from h_exact_dyadic_jump_dec31 import *
def select_pivots(M,r):
 M=M.copy()%r;R,C=M.shape;rows=list(range(R));cols=list(range(C));pivs=[];k=0
 while k<min(R,C):
  sub=M[k:,k:];p=1
  while p<r:
   test=(sub&p)!=0
   if np.any(test):break
   p*=2
  if p==r:break
  i,j=np.unravel_index(np.argmax(test),test.shape);i+=k;j+=k
  if i!=k:M[[k,i]]=M[[i,k]];rows[k],rows[i]=rows[i],rows[k]
  if j!=k:M[:,[k,j]]=M[:,[j,k]];cols[k],cols[j]=cols[j],cols[k]
  inv=pow(int(M[k,k])//p,-1,r);M[k,k:]=M[k,k:]*inv%r
  f=M[k+1:,k]//p
  for z in range(k+1,R,2048):
   e=min(z+2048,R);M[z:e,k:]=(M[z:e,k:]-f[z-k-1:e-k-1,None]*M[k,k:])%r
  M[k,k+1:]=0;pivs.append(p);k+=1
 return rows[:k],cols[:k],cols[k:],pivs
if __name__=='__main__':
 import argparse
 p=argparse.ArgumentParser(description=__doc__)
 p.add_argument('--base',type=Path,default=Path('docs/research/H-JOINT-EXACT-DECK-MOD65536-DEC31.json'))
 p.add_argument('--output',type=Path,required=True)
 p.add_argument('--bits',type=int,default=514)
 args=p.parse_args()
 check(args.bits>=16,'minimum target precision')
 W=json.loads(args.base.read_text());check(W['modulus']==65536,'base modulus')
 q=np.array(W['exact_deck_generators'],dtype=np.int64)
 M=analytic(q,16)
 for j in range(3):
  for h in [0,80]:
   z=q.copy();z[j]+=16*L[j,h]
   check(np.array_equal((raw(z,256)-raw(q,256))//16%16,M[:,j*81+h]),'analytic finite difference')
 rs,cs,fs,piv=select_pivots(M,16)
 check({p:piv.count(p) for p in set(piv)}=={1:225,2:5,4:4},'minor certificate')
 rs,cs,fs=map(np.array,(rs,cs,fs))
 c=coords(q,65536)
 check(np.array_equal(c[fs],(c[fs]+128)%256-128),'base gauge already small')
 q=assemble(c);M=analytic(q,256);rhs=-raw(q,65536)//256%256
 x,info=solve_ring(M[np.ix_(rs,cs)],rhs[rs],256)
 check(x is not None,'base minor')
 c[cs]+=256*x;q=assemble(c.astype(object));c=c.astype(object)
 check(not np.any(raw_big(q,65536)),'base full residual')
 k=16
 targets=[x for x in [28,52] if x<args.bits]
 while (targets[-1] if targets else 16)<args.bits:
  targets.append(min(args.bits,(targets[-1] if targets else 16)+22))
 for target in targets:
  check(target<=2*k-4,'Taylor bound')
  m=1<<(k-2);r=1<<(target-k+2);t=1<<target
  check(r<=1<<26,'safe int64 ring')
  z=raw_big(q,t);check(not np.any(z%(1<<k)),'base')
  b=np.asarray((-z//m)%r,dtype=np.int64);M=analytic(q,r)
  x,info=solve_ring(M[np.ix_(rs,cs)],b[rs],r)
  check(x is not None,'square Newton')
  check(not np.any((M[rs][:,cs]@x-b[rs])%r),'linear check')
  c[cs]+=m*x.astype(object);q=assemble(c)
  check(not np.any(raw_big(q,t)),'full residual')
  k=target;print('full residual zero',k,info,flush=True)
 args.output.write_text(json.dumps({'coefficients':c.tolist(),'modulus':1<<k,'selected_rows':rs.tolist(),'selected_columns':cs.tolist(),'free_columns':fs.tolist(),'exact_deck_generators':q.tolist()}))
