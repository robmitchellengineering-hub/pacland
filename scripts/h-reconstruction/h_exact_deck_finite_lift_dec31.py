#!/usr/bin/env python3
"""Differential H solver in 243 exact integral deck-intertwiner coordinates.
One-step lift, complete fixed-previous-level fibre, and exact finite counts.
"""
import sys,json,numpy as np
from pathlib import Path
sys.path.insert(0,'scripts/h-reconstruction')
from h_exact_finite_mod8_dec31 import *
from h_integral_deck_lattice_dec31 import L
Lcols=[[packv(m) for m in M] for M in L]
def exact_deck_rep(q,m):
 out=[]
 for j,p in enumerate(q):
  R=np.zeros_like(p)
  for k in range(m.bit_length()-1):
   z=(p-R)//(1<<k);x,_,r=colsolve(Lcols[j],packv(z))
   if x is None:return None
   R+=(1<<k)*combine(x,L[j])
  check(not np.any((R-p)%m),'coordinate reconstruction');out.append(R)
 return np.array(out)
def make_engine(q):
 p=q%2;N=3*81
 # absolute coordinate derivative via relative X=p*Delta for cube (p inverse=p)
 blocks=[]
 for j in range(3):
  M=(p[j]@L[j])%2;mp=[packv(z) for z in M]
  V=np.array([[(row&v).bit_count()&1 for row in eq[4900:]] for v in mp],dtype=np.uint8)
  C=np.zeros((N,V.shape[1]),dtype=np.uint8);C[j*81:(j+1)*81]=V;blocks.append(C)
 for w in words:
  pre=[I.copy()]
  for a in w:pre.append(pre[-1]@p[a]%2)
  post=[I.copy() for a in range(len(w)+1)]
  for i in reversed(range(len(w))):post[i]=p[w[i]]@post[i+1]%2
  V=np.zeros((3,81,35,35),dtype=np.int64)
  for i,a in enumerate(w):V[a]^=pre[i]@L[a]@post[i+1]%2
  blocks.append(V.reshape(N,-1))
 cols=[packv(x) for x in np.concatenate(blocks,axis=1)]
 _,ker,r=colsolve(cols)
 print('exact deck lattice joint tangent',r,N-r,flush=True)
 def correction(v):
  return np.array([combine((v>>(j*81))&((1<<81)-1),L[j]) for j in range(3)])
 K2=np.array([correction(v) for v in ker])
 # compute image/cokernel elimination fixed
 piv2={}
 for i,z in enumerate(cols):
  v=1<<i
  while z:
   j=z.bit_length()-1
   if j in piv2:a,b=piv2[j];z^=a;v^=b
   else:piv2[j]=z,v;break
 ordered=sorted(piv2.items(),reverse=True)
 def rhs(q,m):
  v=[]
  for a in q:
   mod=2*m
   c=np.einsum('abc,ai->ibc',T%mod,a%mod,optimize=True)%mod
   c=np.einsum('ibc,bj->ijc',c,a%mod,optimize=True)%mod
   c=np.einsum('ijc,ck->ijk',c,a%mod,optimize=True)%mod
   z=(T-c)[tuple(tr)];check(not np.any(z%m),'cube base');v.extend(z//m%2)
  for w in words:
   z=word(q,w,2*m)-I;check(not np.any(z%m),'group base');v.extend((z//m%2).ravel())
  return packv(v)
 def reduce(z):
  v=0
  for j,(a,b) in ordered:
   if z>>j&1:z^=a;v^=b
  return z,v
 def lift(q,m):
  z,v=reduce(rhs(q,m))
  if z:return None
  R=q+m*correction(v)
  # keep exact deck, reduce only when checking finite
  verify(R%(2*m),2*m)
  check(all(not np.any(A[perm(y,g)]@a-a@A[y]) for a,g in zip(R,perms) for y in [1,2,4,8]),'deck exact')
  return R
 def full(q,m):
  # vary all exact deck mod m lifts of q mod m/2.
  h=m//2;f0=reduce(rhs(q,m))[0]
  F=[reduce(rhs(q+h*b,m))[0]^f0 for b in K2]
  d=len(F)
  if m==4:
   G={(i,j):reduce(rhs(q+h*(K2[i]+K2[j]),m))[0]^f0^F[i]^F[j] for i in range(d) for j in range(i)}
  else:G={(i,j):0 for i in range(d) for j in range(i)}
  x,count,r2,quad=solve_poly(f0,F,G)
  info={'from':m,'to':2*m,'fixed_modulus':h,'dim':d,'rank':r2,'quadratic':quad,'base_count':count,'lift_count':str(count*(1<<d))}
  if x is None:return None,info
  R=lift(q+h*combine(x,K2),m);check(R is not None,'full positive')
  return R,info
 return lift,full,K2,rhs,reduce,correction
