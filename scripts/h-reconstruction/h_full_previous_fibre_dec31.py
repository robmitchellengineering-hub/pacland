#!/usr/bin/env python3
"""Exact affine two-level lift over a fixed previous dyadic reduction.
For m>=8, corrections of size m/2 have squared valuation >=2m.
"""
import sys,json
from pathlib import Path
sys.path.insert(0,'scripts/h-reconstruction')
from h_exact_finite_mod8_dec31 import *
def syndrome_factory(q,m):
 gc=group_columns(q);GP={}
 for z in gc:
  while z:
   j=z.bit_length()-1
   if j in GP:z^=GP[j]
   else:GP[j]=z;break
 GP=list(sorted(GP.items(),reverse=True))
 def syndrome(q):
  vals=[];q0=[]
  for p,g in zip(q,perms):
   b=derivative_rhs(p,g,m);vals.extend((w&b).bit_count()&1 for w in deps)
   q0.append((p@(I+m*vecmat(linpart(b))))%(2*m))
  c=packv(np.concatenate([((word(q0,w,2*m)-I)//m%2).ravel() for w in words]))
  for j,a in GP:
   if c>>j&1:c^=a
  return packv(vals)|(c<<len(vals))
 return gc,syndrome
def deck_syndrome(q,m):
 out=[]
 for p,g in zip(q,perms):
  rr=[]
  for y in [1,2,4,8]:
   d=A[perm(y,g)]@p-p@A[y];check(not np.any(d%m),'deck lower precision')
   rr.extend(((p%2)@(d//m)).ravel()%2)
  b=packv(rr);out.extend((w&b).bit_count()&1 for w in depsD)
 return packv(out)
def lift_full_previous_fibre(q,m):
 # q is a valid mod m witness, vary all lifts of q mod m/2, then solve at 2m.
 # for m>=8 the size-m/2 variations have squares divisible by 2m.
 check(m>=8 and m&(m-1)==0,'power-of-two range')
 verify(q,m)
 gc,syndrome=syndrome_factory(q,m);_,ker,r=colsolve(gc);B=np.array([q@cor(v) for v in ker]);dim=len(ker);h=m//2
 base=deck_syndrome(q,m);F=[deck_syndrome(q+h*b,m)^base for b in B]
 x,k2,r2=colsolve(F,base)
 info={'modulus':2*m,'fixed_modulus':h,'previous_fibre_dimension':dim,'deck_rank':r2,'remaining':len(k2)}
 if x is None:return {**info,'status':'obstructed_deck','lift_count':'0'},None
 q0=q+h*combine(x,B);B2=np.array([combine(w,B) for w in k2]);d=len(B2)
 f0=syndrome(q0);F=[syndrome(q0+h*b)^f0 for b in B2]
 x,ker2,r3=colsolve(F,f0)
 info.update({'obstruction_linear_rank':r3,'augmented_rank':r3+(x is None),'base_count':0 if x is None else 1<<len(ker2),'lift_count':str(0 if x is None else 1<<(len(ker2)+dim))})
 # verify few general affine sums using exact syndrome evaluation
 for mask in [0,1,(1<<d)-1]:
  if mask>=1<<d:continue
  v=f0
  for i in range(d):
   if mask>>i&1:v^=F[i]
  check(v==syndrome(q0+h*combine(mask,B2)),'affine control')
 if x is None:return {**info,'status':'obstructed'},None
 candidate=(q0+h*combine(x,B2))%m
 R,li=lift(candidate,m);check(R is not None,'zero obstruction did not lift')
 verify(R,2*m);check(np.array_equal(R%h,q%h),'fixed base')
 return {**info,'status':'liftable'},R

if __name__=='__main__':
 import argparse
 p=argparse.ArgumentParser(description=__doc__)
 p.add_argument('witness',type=Path);p.add_argument('modulus',type=int);p.add_argument('--output',type=Path)
 a=p.parse_args();q=np.array(json.loads(a.witness.read_text())['generators'],dtype=np.int64)
 info,R=lift_full_previous_fibre(q,a.modulus);print(json.dumps(info))
 if a.output and R is not None:a.output.write_text(json.dumps({'modulus':2*a.modulus,'generators':R.tolist(),'info':info}))
