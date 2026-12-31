#!/usr/bin/env python3
"""Exact multi-bit H lifting in 243 deck-integral coordinates.
For fixed modulus m and target t dividing m*m, nonlinear Taylor remainder
vanishes modulo t. Solve the entire linear congruence over Z/(t/m) by
invertible row/column operations. Return exact lift count or obstruction.
Bounded arithmetic contract: target <=65536, power of two.
"""
from .h_exact_deck_finite_lift_dec31 import *

def raw(q,mod):
 v=[]
 for a in q:
  a=a%mod
  c=np.einsum('abc,ai->ibc',T%mod,a,optimize=True)%mod
  c=np.einsum('ibc,bj->ijc',c,a,optimize=True)%mod
  c=np.einsum('ijc,ck->ijk',c,a,optimize=True)%mod
  v.append((c-T)[tuple(tr)]%mod)
 for w in words:v.append((word(q%mod,w,mod)-I).ravel()%mod)
 return np.concatenate(v)
def solve_ring(M,b,r):
 # exact diagonal reduction over Z/(2^k); operations are invertible.
 mask=r-1;dtype=np.int64 if r>256 else np.int16
 M=np.array(M,dtype=dtype)%r;b=np.array(b,dtype=dtype)%r
 R,C=M.shape;V=np.eye(C,dtype=np.int64);k=0;pivots=[]
 while k<min(R,C):
  sub=M[k:,k:];p=1
  while p<r:
   test=(sub&p)!=0
   if np.any(test):break
   p*=2
  if p==r:break
  # p minimal valuation of any remaining entry
  i,j=np.unravel_index(np.argmax(test),test.shape);i+=k;j+=k
  if i!=k:M[[k,i]]=M[[i,k]];b[[k,i]]=b[[i,k]]
  if j!=k:M[:,[k,j]]=M[:,[j,k]];V[:,[k,j]]=V[:,[j,k]]
  u=int(M[k,k])//p;inv=pow(u,-1,r)
  M[k,k:]=(M[k,k:].astype(np.int64)*inv)&mask;b[k]=int(b[k])*inv&mask
  check(M[k,k]==p and not np.any(M[k:,k:]%p),'minimal pivot')
  f=M[k+1:,k]//p
  # chunk updates bound memory and intermediate arithmetic
  for z in range(k+1,R,2048):
   e=min(z+2048,R);ff=f[z-k-1:e-k-1].astype(np.int64)
   M[z:e,k:]=(M[z:e,k:].astype(np.int64)-ff[:,None]*M[k,k:])&mask
   b[z:e]=(b[z:e].astype(np.int64)-ff*int(b[k]))&mask
  g=M[k,k+1:].astype(np.int64)//p
  V[:,k+1:]=(V[:,k+1:]-V[:,k,None]*g)&mask;M[k,k+1:]=0
  pivots.append(p);k+=1
 hist={str(p):pivots.count(p) for p in sorted(set(pivots))}
 if np.any(b[k:]) or any(int(b[j])%p for j,p in enumerate(pivots)):
  return None,{'pivots':hist,'free':C-k,'status':'obstructed','count':'0'}
 y=np.zeros(C,dtype=np.int64)
 for j,p in enumerate(pivots):y[j]=int(b[j])//p
 count=r**(C-k)
 for p in pivots:count*=p
 return V@y%r,{'pivots':hist,'free':C-k,'status':'liftable','count':str(count)}
def jump(q,m,target):
 check(target%m==0 and m*m%target==0 and target&(target-1)==0,'quadratic truncation')
 verify(q%m,m);r=target//m
 z=raw(q,target);check(not np.any(z%m),'base raw')
 cols=[]
 for j in range(3):
  for b in L[j]:
   a=q.copy();a[j]+=m*b
   diff=raw(a,target)-z;check(not np.any(diff%m),'Taylor valuation');cols.append(diff//m%r)
 M=np.array(cols).T;rhs=-z//m%r
 x,info=solve_ring(M,rhs,r)
 info.update({'fixed_modulus':m,'target':target,'variables':len(cols),'rows':len(rhs)})
 if x is None:return info,None
 check(not np.any((M@x-rhs)%r),'linear ring solution')
 R=q+m*np.array([np.einsum('i,ijk->jk',x[j*81:(j+1)*81],L[j]) for j in range(3)])
 verify(R%target,target)
 check(all(not np.any(A[perm(y,g)]@p-p@A[y]) for p,g in zip(R,perms) for y in [1,2,4,8]),'exact deck')
 return info,R

if __name__=='__main__':
 import argparse
 p=argparse.ArgumentParser(description=__doc__)
 p.add_argument('witness',type=Path);p.add_argument('fixed_modulus',type=int);p.add_argument('target',type=int);p.add_argument('--output',type=Path)
 a=p.parse_args();W=json.loads(a.witness.read_text())
 check(2<=a.fixed_modulus<=a.target<=65536,'bounded exact arithmetic')
 q=np.array(W['exact_deck_generators'],dtype=np.int64)
 check(np.max(np.abs(q))<10**10,'bounded exact integer representatives')
 check(all(not np.any(A[perm(y,g)]@p-p@A[y]) for p,g in zip(q,perms) for y in [1,2,4,8]),'input exact deck')
 info,R=jump(q,a.fixed_modulus,a.target);print(json.dumps(info),flush=True)
 if a.output and R is not None:a.output.write_text(json.dumps({'modulus':a.target,'generators':(R%a.target).tolist(),'exact_deck_generators':R.tolist(),'info':info}))
