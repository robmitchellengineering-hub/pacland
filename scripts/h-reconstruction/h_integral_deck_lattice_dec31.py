#!/usr/bin/env python3
"""Actual rank-35 H integral deck intertwiner lattice (2-saturated).
The basis spans the rational deck intertwiner space and has independent mod2
reductions, hence gives its entire image modulo every 2-power. Odd-index
saturation is not claimed. Every returned matrix intertwines exactly over Z.
"""
import sys,json,numpy as np,sympy as s,itertools
from pathlib import Path
sys.path.insert(0,'scripts/h-reconstruction')
from h_exact_finite_mod8_dec31 import *
# Build rational eigenspace basis directly (do not depend on previous prime script).
projectors=[sum((-1)**((x&y).bit_count())*A[y] for y in range(16)) for x in range(16)]
B=[];chars=[]
for x,P in enumerate(projectors):
 c=s.Matrix(P.tolist()).rref()[1]
 B.extend(P[:,j] for j in c);chars.extend([x]*len(c))
B=np.array(B).T;BM=s.Matrix(B.tolist());BI=BM.inv()
def saturation2(mats):
 mats=[np.array(m,dtype=np.int64) for m in mats]
 steps=0
 while True:
  cols=[packv(m) for m in mats];_,ker,r=colsolve(cols)
  if not ker:break
  w=ker[0];i=w.bit_length()-1;z=combine(w,mats)
  check(not np.any(z%2),'saturation parity');mats[i]=z//2;steps+=1
 check(len(mats)==81 and r==81,'saturated basis')
 return np.array(mats),steps
def lattice(g):
 mats=[]
 for a,b in itertools.product(range(35),repeat=2):
  if chars[a]!=perm(chars[b],g):continue
  X=BM[:,a]*BI[b,:];d=s.ilcm(*[z.q for z in X]);X=d*X;X=X/s.igcd(*list(X))
  mats.append(np.array(X.tolist(),dtype=np.int64))
 L,steps=saturation2(mats)
 check(all(not np.any(A[perm(y,g)]@L-L@A[y]) for y in [1,2,4,8]),'exact integral intertwiners')
 print('basis',g,'saturation steps',steps,'max',np.max(np.abs(L)),flush=True)
 return L

L=np.array([lattice(g) for g in perms])
if __name__=='__main__':
 import argparse
 p=argparse.ArgumentParser(description=__doc__);p.add_argument('--output',type=Path)
 a=p.parse_args()
 if a.output:np.save(a.output,L)
