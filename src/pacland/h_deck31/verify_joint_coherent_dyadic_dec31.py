#!/usr/bin/env python3
"""Verify joint H rank-35 mod16 coherent S4 section, cube and actual quotient."""
import itertools,json
from pathlib import Path
import numpy as np
from .verify_cubic_normalizer_bridge_dec31 import pack,rows,flat,mul,comb,check
D=Path(__file__).resolve().parents[3]/'docs'/'research'
def load(name):return json.loads((D/name).read_text())
A=np.array(load('H-INFINITY-DECK-INTEGRAL-ACTIONS.json')['actions'],dtype=np.int64)
T=np.zeros((35,35,35),dtype=np.int64);seen={}
for key,v in load('H-INFINITY-DECK-INTEGRAL-CUBIC-LIFT.json')['tensor']:
 p=tuple(map(int,key.split(',')));check(len(set(p))==3,'alternation index')
 for q in itertools.permutations(p):
  z=v*(-1)**sum(p.index(q[i])>p.index(q[j]) for i in range(3) for j in range(i+1,3))
  check(q not in seen or seen[q]==z,'alternation');seen[q]=z;T[q]=z
I=np.eye(35,dtype=np.int64)
import sys
W=json.loads(Path(sys.argv[1]).read_text())
mod=int(W['modulus'])
check(mod>=2 and mod&(mod-1)==0 and mod<=65536,'modulus')
G=np.array(W['generators'],dtype=np.int64)
check(G.shape==(3,35,35) and np.min(G)>=0 and np.max(G)<mod,'modular shape')
perms=[(1,0,2,3),(0,2,1,3),(0,1,3,2)]
def comp(p,q):return tuple(p[q[i]] for i in range(4))
def perm(x,p):return sum(((x>>i)&1)<<p[i] for i in range(4))
F={tuple(range(4)):I};queue=list(F)
for p in queue:
 for g,M in zip(perms,G):
  q=comp(p,g);N=F[p]@M%mod
  if q in F:check(np.array_equal(F[q],N),'composition')
  else:F[q]=N;queue.append(q)
check(len(F)==24,'S4 order')
for p,q in itertools.product(F,repeat=2):
 check(np.array_equal(F[p]@F[q]%mod,F[comp(p,q)]),'576 products')
if 'exact_deck_generators' in W:
 for g,R,M in zip(perms,np.array(W['exact_deck_generators'],dtype=np.int64),G):
  check(np.array_equal(R%mod,M),'exact deck reduction')
  check(all(not np.any(A[perm(y,g)]@R-R@A[y]) for y in range(16)), 'exact deck covariance')
for p,M in F.items():
 for y in range(16):
  check(not np.any((A[perm(y,p)]@M-M@A[y])%mod),'384 deck covariance')
 check(not np.any((np.einsum('ijc,ck->ijk',np.einsum('ibc,bj->ijc',np.einsum('abc,ai->ibc',T%mod,M,optimize=True)%mod,M,optimize=True)%mod,M,optimize=True)-T)%mod),'24 cube checks')
check(len({(a@M%mod).tobytes() for a in A for M in F.values()})==384,'faithful semidirect')
data=load('H-INFINITY-BINARY-OBSTRUCTION-CORRECTED-QUOTIENT.json')
S=[pack(v) for v in data['basis']]
qmask=[sum((int(v)&1)<<f for v,f in zip(row,data['free'])) for row in data['Q']]
def qvec(x):return sum(((r&x).bit_count()&1)<<i for i,r in enumerate(qmask))
actual=load('H-ACTUAL-QUOTIENT-ACTIONS-DEC30.json');Qs=[]
for M,g in zip(G,actual):
 P=list(map(pack,M));z=flat(P);found=[]
 for branch in g['branches']:
  e=branch['exhaustion'];o=int(e['affine_origin']);f=list(map(int,e['affine_basis']))
  for a in e['actions']:
   for m in a['masks']:
    if z==o^comb(f,m):found.append(a['columns'])
 check(len(found)==1,'marked recovered family');Q=found[0];Qs.append(Q)
 for s in S:
  y=flat(mul(mul(P,rows(s)),P))
  c=sum(((y>>f)&1)<<i for i,f in enumerate(data['free']))
  check(comb(S,c)==y and qvec(y)==comb(Q,qvec(s)),'630 S/Q checks')
co=load('H-DISCOVERED-COHERENT-AMBIENT-SECTION-DEC30.json')
check(Qs in co['quotient']['triples'],'archived allowed quotient triple')
print(json.dumps({'section_order':24,'composition_checks':576,'deck_covariance_checks':384,'cube_checks':24,'semidirect_order':384,'marked_S_Q_checks':630,'quotient_columns':Qs,'scope':f'mod{mod}, not integral'}))

