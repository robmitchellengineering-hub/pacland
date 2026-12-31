#!/usr/bin/env python3
"""Build exact integral symmetry certificates and partition the recovered
mod4-involutory binary H candidate bank. Use prior mod4 replay with output
h_mod4_survivors.json in work directory (default /tmp).
No arbitrary H or integral lift inference: conjugation transfers *finite*
lift existence/obstructions, and orbit exhaustiveness is relative to bank.
Float32 products below are exact for binary matrices: all partial sums <=35.
"""
import sys,collections
import itertools,json
from collections import Counter
from pathlib import Path
import numpy as np
import sympy as s
from sympy.matrices.normalforms import smith_normal_form
D=Path(__file__).resolve().parents[3]/'docs'/'research'
def check(b,m):
    if not b:raise ValueError(m)
def load(name):return json.loads((D/name).read_text())
A=np.array(load('H-INFINITY-DECK-INTEGRAL-ACTIONS.json')['actions'],dtype=np.int64)
T=np.zeros((35,35,35),dtype=np.int64)
seen={}
for key,v in load('H-INFINITY-DECK-INTEGRAL-CUBIC-LIFT.json')['tensor']:
    p=tuple(map(int,key.split(',')))
    check(len(set(p))==3,'repeated index')
    for q in itertools.permutations(p):
        z=v*(-1)**sum(p.index(q[i])>p.index(q[j]) for i in range(3) for j in range(i+1,3))
        check(q not in seen or seen[q]==z,'alternation')
        seen[q]=z;T[q]=z
check(np.max(np.abs(A))<=11 and np.max(np.abs(T))<=24,'arithmetic bounds')
I=np.eye(35,dtype=np.int64)
check(np.array_equal(A[0],I),'identity')
check(all(np.array_equal(A[x]@A[y],A[x^y]) for x,y in itertools.product(range(16),repeat=2)),'deck group')
check(all(np.array_equal(np.einsum('abc,ai,bj,ck->ijk',T,a,a,a,optimize=True),(-1)**y.bit_count()*T) for y,a in enumerate(A)),'twisted cube')
projectors=[sum((-1)**((x&y).bit_count())*A[y] for y in range(16)) for x in range(16)]
def pivots(M,p):
    M=M.copy()%p;r=0;cs=[]
    for j in range(M.shape[1]):
        z=np.flatnonzero(M[r:,j])
        if len(z)==0:continue
        k=r+z[0];M[[r,k]]=M[[k,r]];M[r]=M[r]*pow(int(M[r,j]),-1,p)%p
        M[r+1:]=(M[r+1:]-M[r+1:,j,None]*M[r])%p
        cs.append(j);r+=1
        if r==M.shape[0]:break
    return cs
def derivative(p=None):
    B=[];chars=[]
    for x,P in enumerate(projectors):
        c=pivots(P,p) if p else s.Matrix(P.tolist()).rref()[1]
        B.extend(P[:,j]%p if p else P[:,j] for j in c);chars.extend([x]*len(c))
    B=np.array(B).T
    check(B.shape==(35,35),'character basis')
    if p:check(len(pivots(B,p))==35,'modular basis')
    else:check(np.max(np.abs(B))<=40,'integral bound')
    C=np.einsum('abc,ai,bj,ck->ijk',T,B,B,B,optimize=True)
    if p:C%=p
    check(all(C[i,j,k]==0 for i,j,k in itertools.product(range(35),repeat=3) if chars[i]^chars[j]^chars[k]!=15),'character support')
    pairs=[(a,b) for a,b in itertools.product(range(35),repeat=2) if chars[a]==chars[b]]
    triples=[(i,j,k) for i,j,k in itertools.combinations(range(35),3) if chars[i]^chars[j]^chars[k]==15]
    M=np.array([[int(C[a,j,k])*(b==i)+int(C[i,a,k])*(b==j)+int(C[i,j,a])*(b==k) for a,b in pairs] for i,j,k in triples],dtype=np.int64)
    check(M.shape==(397,81),'dimension')
    return B,chars,M

work=Path(sys.argv[1]) if len(sys.argv)>1 else Path('/tmp')
B,chars,M=derivative();pairs=[(a,b) for a,b in itertools.product(range(35),repeat=2) if chars[a]==chars[b]]
BM=s.Matrix(B.tolist());BI=BM.inv()
K=[]
for v in s.Matrix(M.tolist()).nullspace():
 X=s.zeros(35)
 for e,(a,b) in zip(v,pairs):X[a,b]=e
 X=BM*X*BI
 d=s.ilcm(*[z.q for z in X]);X=d*X
 g=s.igcd(*list(X));X=X/g
 K.append(X)
 print('rank',X.rank(),'squarezero',X*X==s.zeros(35),'max',max(map(abs,X)), 'nonzero mod2',sum(int(x)%2 for x in X),flush=True)
def saturate2(K):
 while True:
  piv={};rel=0
  for i,X in enumerate(K):
   b=sum((int(z)&1)<<j for j,z in enumerate(X));w=1<<i
   while b:
    k=b.bit_length()-1
    if k in piv:a,v=piv[k];b^=a;w^=v
    else:piv[k]=b,w;break
   if not b:rel=w;break
  if not rel:return K
  k=rel.bit_length()-1
  X=sum((K[i] for i in range(len(K)) if rel>>i&1),s.zeros(35))/2
  check(all(z.q==1 for z in X),'sat integer');K[k]=X
L=saturate2([X for X in K if X*X==s.zeros(35)])
print('sat nilpotent dimension',len(L))
syms={}
for mask in range(1,1<<len(L)):
 X=sum((L[i] for i in range(len(L)) if mask>>i&1),s.zeros(35))
 # exponentiate finite nilpotent series
 Y=s.eye(35);Z=s.eye(35)
 for j in range(1,12):
  Z=Z*X/j;Y+=Z
  if Z==s.zeros(35):break
 else:continue
 if not all(z.q==1 for z in Y):continue
 check(Y.det()==1,'unimodular exponential')
 Y=np.array(Y.tolist(),dtype=np.int64)
 check(all(np.array_equal(Y@a,a@Y) for a in A),'commute')
 check(np.array_equal(np.einsum('abc,ai,bj,ck->ijk',T,Y,Y,Y,optimize=True),T),'exp cubic')
 syms[(Y%2).tobytes()]=Y
print('symmetries distinct mod2',len(syms),flush=True)

from .verify_cubic_normalizer_bridge_dec31 import pack,rows,flat,mul,comb,check
D=Path(__file__).resolve().parents[3]/'docs'/'research'
def load(name):return json.loads((D/name).read_text())
def mat(a):return tuple(map(pack,a))
I=tuple(1<<i for i in range(35))
def inv(p):
 rr=[x|(1<<(35+i)) for i,x in enumerate(p)]
 for j in range(35):
  k=next(i for i in range(j,35) if rr[i]>>j&1)
  rr[k],rr[j]=rr[j],rr[k]
  for i in range(35):
   if i!=j and rr[i]>>j&1:rr[i]^=rr[j]
 return tuple(x>>35 for x in rr)
def prod(a,b):return tuple(mul(a,b))
Y=np.array(list(syms.values()))
G=[mat(y) for y in Y];G.extend(map(mat,A))
# derive generated group from a small generator set
group={I};gens=[]
for g in G:
 if g in group:continue
 gens.append(g);queue=list(group)
 for a in queue:
  for b in gens:
   c=prod(a,b)
   if c not in group:group.add(c);queue.append(c)
 print('group order',len(group),'gens',len(gens),flush=True)
 if len(group)>65536:raise ValueError('group unexpectedly large')
print('symmetry group mod2',len(group),flush=True)
# Candidate banks include exact action labels.
banks=[]
for j,g in enumerate(load('H-ACTUAL-QUOTIENT-ACTIONS-DEC30.json')):
 bank={}
 for branch in g['branches']:
  e=branch['exhaustion'];o=int(e['affine_origin']);f=list(map(int,e['affine_basis']))
  for a in e['actions']:
   for m in a['masks']:
    z=o^comb(f,m);p=tuple(rows(z));check(p not in bank,'duplicate')
    bank[p]=tuple(a['columns'])
 banks.append(bank)
W=load('H-JOINT-COHERENT-MOD4-DEC31.json');P=tuple(mat(a) for a in W['generators'])
Qallowed={tuple(tuple(a) for a in t) for t in load('H-DISCOVERED-COHERENT-AMBIENT-SECTION-DEC30.json')['quotient']['triples']}

S=json.loads((work/'h_mod4_survivors.json').read_text())
Pbank=[[tuple(rows(int(x['binary']))) for x in S if x['generator']==j] for j in range(3)]
Qbank=[np.array([x['particular'] for x in S if x['generator']==j],dtype=np.int64) for j in range(3)]
B=[(q%2).astype(np.float32) for q in Qbank]
def ps(A,B,commute=False):
 out=[]
 for a in A:
  ab=(a@B).astype(np.uint8)&1;ba=(B@a).astype(np.uint8)&1
  good=np.all(ab==ba,axis=(1,2)) if commute else np.all(((ab.astype(np.float32)@a).astype(np.uint8)&1)==((ba.astype(np.float32)@B).astype(np.uint8)&1),axis=(1,2))
  out.append(good)
 return np.array(out)
R=ps(B[0],B[1]);S=ps(B[1],B[2]);T=ps(B[0],B[2],True)
triples=[tuple(map(int,t)) for t in np.argwhere((R[:,:,None]&S[None,:,:])&T[:,None,:])]
check(len(triples)==16384,'binary coherent triples')
check(all(tuple(banks[j][Pbank[j][t[j]]] for j in range(3)) in Qallowed for t in triples),'allowed quotient triples')
print('coherent triple count',len(triples),flush=True)
lookup=[{p:i for i,p in enumerate(bank)} for bank in Pbank]
actions=[]
for g in gens:
 h=inv(g);act=[]
 for bank,look in zip(Pbank,lookup):
  act.append([look[prod(prod(g,p),h)] for p in bank])
 actions.append(act)
remaining=set(triples);orbits=[]
while remaining:
 a=min(remaining);seen={a};todo=[a]
 for t in todo:
  for action in actions:
   u=tuple(action[j][t[j]] for j in range(3))
   if u not in seen:seen.add(u);todo.append(u)
 check(seen<=remaining,'orbit partition')
 remaining-=seen;orbits.append(sorted(seen))
print('orbit sizes',collections.Counter(map(len,orbits)),'representatives',len(orbits),flush=True)

check(len(group)==1024 and len(orbits)==128 and all(len(x)==128 for x in orbits),'joint orbit certificate')
np.savez(work/'h_orbit_partition.npz',reps=np.array([x[0] for x in orbits]),sizes=np.array(list(map(len,orbits))),Q=np.array(Qbank))
for j,bank in enumerate(Pbank):
 look={p:i for i,p in enumerate(bank)};act=[]
 for g in gens:
  h=inv(g);act.append([look[prod(prod(g,p),h)] for p in bank])
 remaining=set(range(len(bank)));orbits=[]
 while remaining:
  a=min(remaining);seen={a};todo=[a]
  for t in todo:
   for action in act:
    u=action[t]
    if u not in seen:seen.add(u);todo.append(u)
  remaining-=seen;orbits.append(sorted(seen))
 print(j,[(x[0],len(x)) for x in orbits],flush=True)
 np.save(work/('h_ind_reps'+str(j)+'.npy'),np.array([x[0] for x in orbits]));m=np.zeros(256,dtype=int)
 for orb in orbits:
  for i in orb:m[i]=orb[0]
 np.save(work/('h_ind_map'+str(j)+'.npy'),m)
