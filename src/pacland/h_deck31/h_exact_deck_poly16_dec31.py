#!/usr/bin/env python3
"""Complete mod16 lift classification above a fixed binary H section,
restricted to exact integral deck coordinates; affine mod8 base mode.
Weighted degree at most three, with one high bit correction appearing at
most linearly and with at most one low bit. All coefficients are checked.
"""
from .h_exact_deck_finite_lift_dec31 import *

def classify_affine16(q):
 l,f,K2,rhs,reduce,correction=make_engine(q)
 q=l(q,2);check(q is not None,'mod4')
 f0=reduce(rhs(q,4))[0];F=[reduce(rhs(q+2*b,4))[0]^f0 for b in K2];d=len(F)
 G={(i,j):reduce(rhs(q+2*(K2[i]+K2[j]),4))[0]^f0^F[i]^F[j] for i in range(d) for j in range(i)}
 if any(G.values()):return {'status':'nonlinear_mod8_base'},None
 x,ker,r=colsolve(F,f0)
 if x is None:return {'status':'mod8_obstructed'},None
 q4=q+2*combine(x,K2);V=np.array([combine(w,K2) for w in ker]);a=len(V);b=len(K2)
 def r4(z):return rhs(q4+2*combine(z,V),4)
 c0=r4(0);c1=[r4(1<<i)^c0 for i in range(a)]
 c2={(i,j):r4((1<<i)|(1<<j))^c0^c1[i]^c1[j] for i in range(a) for j in range(i)}
 def part(z):
  s,u=reduce(z);check(s==0,'affine mod8 base');return correction(u)
 C0=part(c0);C1=np.array([part(z) for z in c1]);C2={ij:part(z) for ij,z in c2.items()}
 def q8(v,w=0):
  R=q4+2*combine(v,V)+4*(C0+combine(v,C1)+combine(w,K2))
  for (i,j),c in C2.items():
   if v>>i&1 and v>>j&1:R+=4*c
  return R
 def syn(v,w=0):return reduce(rhs(q8(v,w),8))[0]
 s0=syn(0);s1=[syn(1<<i)^s0 for i in range(a)]
 s2={(i,j):syn((1<<i)|(1<<j))^s0^s1[i]^s1[j] for i in range(a) for j in range(i)}
 s3={}
 for i in range(a):
  for j in range(i):
   for k in range(j):
    s3[i,j,k]=syn((1<<i)|(1<<j)|(1<<k))^s0^s1[i]^s1[j]^s1[k]^s2[i,j]^s2[i,k]^s2[j,k]
 w0=[syn(0,1<<j)^s0 for j in range(b)]
 vw={(i,j):syn(1<<i,1<<j)^s0^s1[i]^w0[j] for i in range(a) for j in range(b)}
 print('poly',a,b,'nonzero cubic',sum(z!=0 for z in s3.values()),'mixed',sum(z!=0 for z in vw.values()),flush=True)
 # degree bound: v has valuation1, each w valuation2, C(v) monomials degree<=2 with valuation2.
 # Thus no monomial of weighted degree>=4 can survive mod16; divide by8 and linear quotient.
 def evalv(v):
  val=s0;cols=w0.copy();ids=[i for i in range(a) if v>>i&1]
  for i in ids:
   val^=s1[i]
   for j in range(b):cols[j]^=vw[i,j]
  for i,j in itertools.combinations(ids,2):val^=s2[j,i]
  for i,j,k in itertools.combinations(ids,3):val^=s3[k,j,i]
  return val,cols
 for v,w in [(0,0),((1<<a)-1,(1<<b)-1),(1234%(1<<a),4321%(1<<b))]:
  vv,cc=evalv(v)
  for j in range(b):
   if w>>j&1:vv^=cc[j]
  check(vv==syn(v,w),'polynomial control')
 # compress coefficient space into coordinates exactly; no information loss
 span={}
 def cv(z):
  v=0
  while z:
   j=z.bit_length()-1
   if j in span:p,t=span[j];z^=p;v^=t
   else:t=1<<len(span);span[j]=z,t;v^=t;break
  return v
 s0=cv(s0);s1=list(map(cv,s1));s2={k:cv(v) for k,v in s2.items()};s3={k:cv(v) for k,v in s3.items()}
 w0=list(map(cv,w0));vw={k:cv(v) for k,v in vw.items()}
 cnt=0;nv=0;first=None;hist={}
 for v in range(1<<a):
  y,cols=evalv(v);w,k,r=colsolve(cols,y);hist[(r,w is not None)]=hist.get((r,w is not None),0)+1
  if w is not None:
   nv+=1;cnt+=1<<len(k)
   if first is None:first=(v,w)
 info={'low_params':a,'high_params':b,'obstruction_span':len(span),'compatible_mod4_bases':1<<a,'mod4_bases_lifting_to16':nv,'mod8_bases_lifting_to16':str(cnt),'total_mod16_lifts':str(cnt*(1<<b)),'rank_histogram':{str(k):v for k,v in hist.items()},'status':'obstructed' if first is None else 'liftable'}
 print(info,flush=True)
 if first is None:return info,None
 R=l(q8(*first),8);check(R is not None,'poly solution');return info,R

if __name__=='__main__':
 import argparse
 p=argparse.ArgumentParser(description=__doc__)
 p.add_argument('witness',type=Path);p.add_argument('--output',type=Path)
 a=p.parse_args();W=json.loads(a.witness.read_text())
 q=exact_deck_rep(np.array(W['generators'],dtype=np.int64)%2,2)
 check(q is not None,'binary exact deck lattice')
 info,R=classify_affine16(q)
 if a.output:a.output.write_text(json.dumps({'info':info,'generators':None if R is None else (R%16).tolist(),'exact_deck_generators':None if R is None else R.tolist()}))
