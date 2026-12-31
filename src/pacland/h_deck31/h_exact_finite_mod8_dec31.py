#!/usr/bin/env python3
"""Exact finite lift solver for the actual marked rank-35 H candidate families.
Input: coherent mod4 witness or previous mod4 survivor bank / exact symmetry partition.
Output: verified mod8 witness or complete obstruction, exact lift counts.
The residual degree <=2 by size-2 correction valuation. Linear systems are
solved by exact GF2 elimination; nonzero quadratic terms use complete finite
Gray-code evaluation of the reduced fibre (bounded at 24 dimensions).
No general integral or unbounded reconstruction claim.
"""
import numpy as np,itertools,json,sys
from pathlib import Path
D=Path(__file__).resolve().parents[3]/'docs'/'research'; n=35
A=np.array(json.load(open(D/'H-INFINITY-DECK-INTEGRAL-ACTIONS.json'))['actions'],dtype=np.int64)
T=np.zeros((n,n,n),dtype=np.int64)
for key,v in json.load(open(D/'H-INFINITY-DECK-INTEGRAL-CUBIC-LIFT.json'))['tensor']:
 p=tuple(map(int,key.split(',')))
 for q in itertools.permutations(p): T[q]=v*(-1)**sum(p.index(q[i])>p.index(q[j]) for i in range(3) for j in range(i+1,3))
P=[np.array([[(r>>j)&1 for j in range(n)] for r in rows],dtype=np.int64) for rows in json.load(open(D/'H-DISCOVERED-COHERENT-AMBIENT-SECTION-DEC30.json'))['verifiedWitness']['generators']]
perms=[(1,0,2,3),(0,2,1,3),(0,1,3,2)]
def perm(x,p):return sum(((x>>i)&1)<<p[i] for i in range(4))
def check(b,m):
 if not b:raise ValueError(m)
check(np.max(np.abs(A))<=11 and np.max(np.abs(T))<=24,'exact arithmetic bounds')
check(all(np.array_equal(np.einsum('abc,ai,bj,ck->ijk',T,a,a,a,optimize=True),(-1)**y.bit_count()*T) for y,a in enumerate(A)),'deck cubic sign')
def idx(a,b):return n*a+b
eq=[];rhs=[[] for p in P]; labels=[]
for y in [1,2,4,8]:
 a=A[y];res=[]
 for p,g in zip(P,perms):
  d=A[perm(y,g)]@p-p@a
  check(not np.any(d%2),'binary deck')
  res.append((p@(d//2))%2)
 for i,j in itertools.product(range(n),repeat=2):
  row=0
  for k in range(n):
   if a[k,j]&1:row^=1<<idx(i,k)
   if a[i,k]&1:row^=1<<idx(k,j)
  eq.append(row);labels.append(('deck',y,i,j))
  for r,z in zip(rhs,res):r.append(int(z[i,j]))
res=[]
for p in P:
 c=np.einsum('abc,ai,bj,ck->ijk',T,p,p,p,optimize=True)
 check(not np.any((T-c)%2),'binary cubic')
 res.append(((T-c)//2)%2)
for i,j,k in itertools.combinations(range(n),3):
 row=0
 for a in range(n):
  if T[a,j,k]&1:row^=1<<idx(a,i)
  if T[i,a,k]&1:row^=1<<idx(a,j)
  if T[i,j,a]&1:row^=1<<idx(a,k)
 eq.append(row);labels.append(('cube',i,j,k))
 for r,z in zip(rhs,res):r.append(int(z[i,j,k]))
def solve(eq,b):
 piv={};proof={}; contradictions=[]
 for i,(row,v) in enumerate(zip(eq,b)):
  w=1<<i
  while row:
   k=row.bit_length()-1
   if k in piv:
    a,z=piv[k];row^=a;v^=z;w^=proof[k]
   else:piv[k]=(row,v);proof[k]=w;break
  if not row and v:contradictions.append(w);break
 if contradictions:return len(piv),None,contradictions[0]
 x=0
 for k,(row,v) in sorted(piv.items()):
  if ((row&x).bit_count()&1)!=v:x^=1<<k
 return len(piv),x,None
print('homogeneous rank',solve(eq,[0]*len(eq))[0], 'rows',len(eq),flush=True)
for j,(p,b) in enumerate(zip(P,rhs)):
 rank,x,w=solve(eq,b)
 if w is not None:
  ids=[i for i in range(len(eq)) if w>>i&1]
  print(j,'obstruction',len(ids),'deck',sum(i<4900 for i in ids),'cube',sum(i>=4900 for i in ids),flush=True)
 else:
  X=np.array([[(x>>idx(i,k))&1 for k in range(n)] for i in range(n)],dtype=np.int64)
  q=(p@(np.eye(n,dtype=np.int64)+2*X))%4
  check(all(not np.any((A[perm(y,perms[j])]@q-q@A[y])%4) for y in range(16)),'deck lift check')
  check(not np.any((np.einsum('abc,ai,bj,ck->ijk',T,q,q,q,optimize=True)-T)%4),'cube lift check')
  print(j,'lift',rank, 'free',n*n-rank,'involution errors', np.count_nonzero((q@q-np.eye(n,dtype=np.int64))%4),flush=True)
# Build independent row witnesses and full left-nullspace once, reuse for every binary candidate.
piv={}; proof={}; deps=[]
for i,row in enumerate(eq):
 w=1<<i
 while row:
  k=row.bit_length()-1
  if k in piv:row^=piv[k];w^=proof[k]
  else:piv[k]=row;proof[k]=w;break
 if not row:deps.append(w)
# Put the known common obstruction first; retain every left-nullspace dependency.
_,_,w=solve(eq,rhs[0])
deps.remove(w);deps.insert(0,w)
tr=np.array(list(itertools.combinations(range(n),3))).T
I=np.eye(n,dtype=np.int64)
def packed_rhs(p,g):
 rr=[]
 check(np.array_equal(p@p%2,I),'involution')
 for y in [1,2,4,8]:
  d=A[perm(y,g)]@p-p@A[y]
  check(not np.any(d%2),'deck parity')
  rr.append((p@(d//2)).ravel()%2)
 c=np.einsum('abc,ai,bj,ck->ijk',T,p,p,p,optimize=True)
 r=(T-c)[tuple(tr)]
 check(not np.any(r%2),'cube parity')
 rr.append(r//2%2)
 return int.from_bytes(np.packbits(np.concatenate(rr),bitorder='little').tobytes(),'little')
def get_x(b):
 for w in deps:
  if (w&b).bit_count()&1:return None,w
 x=0
 for k,row in sorted(piv.items()):
  if ((row&x).bit_count()+(proof[k]&b).bit_count())&1:x^=1<<k
 return x,None
# Kernel basis: free variables determine all pivot variables.
free=sorted(set(range(n*n))-set(piv));K=[]
for f in free:
 x=1<<f
 for k,row in sorted(piv.items()):
  if (row&x).bit_count()&1:x^=1<<k
 K.append(x)
check(len(K)==46 and all(not ((r&x).bit_count()&1) for x in K for r in eq),'kernel')
KM=np.array([[[(x>>idx(i,k))&1 for k in range(n)] for i in range(n)] for x in K],dtype=np.int64)
def packmat(M):
 return int.from_bytes(np.packbits(M.ravel()%2,bitorder='little').tobytes(),'little')
def involution(q,p):
 defect=(q@q-I)//2%2
 V=(p@KM@p+KM)%2
 piv2={}
 for i,v in enumerate(V):
  row=packmat(v);w=1<<i
  while row:
   j=row.bit_length()-1
   if j in piv2:a,b=piv2[j];row^=a;w^=b
   else:piv2[j]=(row,w);break
 b=packmat(defect);w=0
 while b:
  j=b.bit_length()-1
  if j not in piv2:return None,len(piv2)
  a,c=piv2[j];b^=a;w^=c
 Y=sum((KM[i] for i in range(len(K)) if w>>i&1),np.zeros_like(I))
 R=q@(I+2*Y)%4
 check(np.array_equal(R@R%4,I),'involutory lift')
 return R,len(piv2)

words=[(0,0),(1,1),(2,2),(0,1)*3,(1,2)*3,(0,2)*2]
def word(q,w,mod):
 r=I.copy()
 for a in w:r=r@q[a]%mod
 return r
def packv(v):
 return int.from_bytes(np.packbits(np.array(v,dtype=np.uint8).ravel()%2,bitorder='little').tobytes(),'little')
def derivative_rhs(q,g,m):
 p=q%2;rr=[]
 for y in [1,2,4,8]:
  d=A[perm(y,g)]@q-q@A[y]
  check(not np.any(d%m),'deck lower precision')
  rr.append((p@(d//m)).ravel()%2)
 # reduce entries at each contraction to avoid overflow for high precision
 mod=2*m
 c=np.einsum('abc,ai->ibc',T%mod,q,optimize=True)%mod
 c=np.einsum('ibc,bj->ijc',c,q,optimize=True)%mod
 c=np.einsum('ijc,ck->ijk',c,q,optimize=True)%mod
 r=(T-c)[tuple(tr)]
 check(not np.any(r%m),'cube lower precision')
 rr.append(r//m%2)
 return packv(np.concatenate(rr))
def vecmat(x):
 return np.array([[(x>>idx(i,k))&1 for k in range(n)] for i in range(n)],dtype=np.int64)
def group_correct(q,m):
 b=[];blocks=[]
 for w in words:
  z=word(q,w,2*m)
  check(not np.any((z-I)%m),'not coherent at base')
  b.extend(((z-I)//m%2).ravel())
  L=[I.copy()]
  for a in w:L.append((L[-1]@q[a])%2)
  R=[I.copy() for a in range(len(w)+1)]
  for i in reversed(range(len(w))):R[i]=(q[w[i]]@R[i+1])%2
  v=np.zeros((3,len(K),35,35),dtype=np.int64)
  for i,a in enumerate(w):v[a]^=L[i+1]@KM@R[i+1]%2
  blocks.append(v.reshape(3*len(K),-1))
 M=np.concatenate(blocks,axis=1)
 c=packv(b);piv={}
 for i,row in enumerate(M):
  a=packv(row);v=1<<i
  while a:
   j=a.bit_length()-1
   if j in piv:x,y=piv[j];a^=x;v^=y
   else:piv[j]=a,v;break
 v=0
 while c:
  j=c.bit_length()-1
  if j not in piv:return None,len(piv)
  x,y=piv[j];c^=x;v^=y
 R=[]
 for a in range(3):
  X=sum((KM[i] for i in range(len(K)) if v>>(a*len(K)+i)&1),np.zeros_like(I))
  R.append(q[a]@(I+m*X)%(2*m))
 check(all(np.array_equal(word(R,w,2*m),I) for w in words),'coherent relations')
 return np.array(R),len(piv)
def verify(q,m):
 for p,g in zip(q,perms):
  check(all(not np.any((A[perm(y,g)]@p-p@A[y])%m) for y in range(16)),'deck')
  c=np.einsum('abc,ai->ibc',T%m,p,optimize=True)%m
  c=np.einsum('ibc,bj->ijc',c,p,optimize=True)%m
  c=np.einsum('ijc,ck->ijk',c,p,optimize=True)%m
  check(not np.any((c-T)%m),'cube')
 check(all(np.array_equal(word(q,w,m),I) for w in words),'Coxeter')
def lift(q,m):
 q0=[]
 for j,(p,g) in enumerate(zip(q,perms)):
  b=derivative_rhs(p,g,m);x,w=get_x(b)
  if x is None:return None,{'stage':'deck+cubic','gen':j,'obstruction_weight':w.bit_count()}
  q0.append(p@(I+m*vecmat(x))%(2*m))
 R,r=group_correct(q0,m)
 if R is None:return None,{'stage':'Coxeter','rank':r}
 verify(R,2*m);return R,{'stage':'pass','rank':r,'fibre_dim':3*len(K)-r}

def colsolve(cols,target=0):
 piv={};ker=[]
 for i,z in enumerate(cols):
  w=1<<i
  while z:
   j=z.bit_length()-1
   if j in piv:a,v=piv[j];z^=a;w^=v
   else:piv[j]=z,w;break
  if not z:ker.append(w)
 w=0
 while target:
  j=target.bit_length()-1
  if j not in piv:return None,ker,len(piv)
  a,v=piv[j];target^=a;w^=v
 return w,ker,len(piv)
def group_columns(q):
 blocks=[]
 for w in words:
  L=[I.copy()]
  for a in w:L.append((L[-1]@q[a])%2)
  R=[I.copy() for a in range(len(w)+1)]
  for i in reversed(range(len(w))):R[i]=(q[w[i]]@R[i+1])%2
  v=np.zeros((3,len(K),35,35),dtype=np.int64)
  for i,a in enumerate(w):v[a]^=L[i+1]@KM@R[i+1]%2
  blocks.append(v.reshape(3*len(K),-1))
 return [packv(x) for x in np.concatenate(blocks,axis=1)]
def cor(v):
 return np.array([sum((KM[i] for i in range(len(K)) if v>>(a*len(K)+i)&1),np.zeros_like(I))%2 for a in range(3)])
pivD={};proofD={};depsD=[]
for i,row in enumerate(eq[:4900]):
 w=1<<i
 while row:
  k=row.bit_length()-1
  if k in pivD:row^=pivD[k];w^=proofD[k]
  else:pivD[k]=row;proofD[k]=w;break
 if not row:depsD.append(w)
print('deck rank',len(pivD),flush=True)
def ds(q):
 out=[]
 for p,g in zip(q,perms):
  rr=[]
  for y in [1,2,4,8]:
   d=A[perm(y,g)]@p-p@A[y];check(not np.any(d%4),'base deck')
   rr.extend(((p%2)@(d//4)).ravel()%2)
  b=packv(rr)
  out.extend((w&b).bit_count()&1 for w in depsD)
 return packv(out)
def combine(v,arr):return sum((arr[i] for i in range(len(arr)) if v>>i&1),np.zeros_like(arr[0]))
def linpart(b):
 x=0
 for k,row in sorted(piv.items()):
  if ((row&x).bit_count()+(proof[k]&b).bit_count())&1:x^=1<<k
 return x
def solve_poly(f0,F,G):
 # exact affine solve when all quadratic coefficients cancel; otherwise Gray walk
 d=len(F);quad=sum(v!=0 for v in G.values())
 x,ker,r=colsolve(F,f0)
 if not quad:return x,0 if x is None else 1<<len(ker),r,quad
 if d>24:raise ValueError("quadratic dimension outside bounded solver contract")
 # compact span coordinates preserve all zero tests
 piv={}
 def compress(z):
  r=0
  while z:
   j=z.bit_length()-1
   if j in piv:a,b=piv[j];z^=a;r^=b
   else:b=1<<len(piv);piv[j]=z,b;r^=b;break
  return r
 c=compress(f0);f=list(map(compress,F));g={ij:compress(v) for ij,v in G.items()}
 prev=0;v=c;count=int(v==0);first=0 if v==0 else None
 for step in range(1,1<<d):
  gray=step^(step>>1);i=(gray^prev).bit_length()-1;v^=f[i]
  for j in range(d):
   if j!=i and prev>>j&1:v^=g[max(i,j),min(i,j)]
  prev=gray
  if v==0:
   count+=1
   if first is None:first=gray
 return first,count,r,quad
def joint8(q):
 q,r=group_correct(q,2)
 if q is None:return {'status':'mod4_obstructed'},None
 verify(q,4)
 gc=group_columns(q);_,ker,r=colsolve(gc);B=np.array([q@cor(v) for v in ker]);dim4=len(ker)
 base=ds(q);cols=[ds(q+2*b)^base for b in B]
 x,k2,r2=colsolve(cols,base)
 if x is None:return {'status':'deck_obstructed','dim4':dim4,'deck_rank':r2},None
 q0=q+2*combine(x,B);B2=np.array([combine(w,B) for w in k2]);d=len(B2)
 GP={}
 for row in gc:
  a=row
  while a:
   j=a.bit_length()-1
   if j in GP:a^=GP[j]
   else:GP[j]=a;break
 def syndrome(q):
  vals=[];q0=[]
  for p,g in zip(q,perms):
   b=derivative_rhs(p,g,4);vals.extend((w&b).bit_count()&1 for w in deps)
   q0.append((p@(I+4*vecmat(linpart(b))))%8)
  c=packv(np.concatenate([((word(q0,w,8)-I)//4%2).ravel() for w in words]))
  for j,a in sorted(GP.items(),reverse=True):
   if c>>j&1:c^=a
  return packv(vals) | (c<<len(vals))
 f0=syndrome(q0);F=[syndrome(q0+2*b)^f0 for b in B2]
 G={(i,j):syndrome(q0+2*(B2[i]+B2[j]))^f0^F[i]^F[j] for i in range(d) for j in range(i)}
 x,count,r3,quad=solve_poly(f0,F,G)
 info={'dim4':dim4,'deck_rank':r2,'remaining':d,'quadratic':quad,'linear_rank':r3,'base_count':count,'lift_count':str(count*(1<<dim4))}
 if x is None:return {**info,'status':'obstructed'},None
 R,info2=lift((q0+2*combine(x,B2))%4,4)
 check(R is not None,'syndrome zero');verify(R,8)
 return {**info,'status':'liftable'},R
def ds_ind(p,g):
 rr=[]
 for y in [1,2,4,8]:
  d=A[perm(y,g)]@p-p@A[y];check(not np.any(d%4),'base deck')
  rr.extend(((p%2)@(d//4)).ravel()%2)
 b=packv(rr)
 return packv([(w&b).bit_count()&1 for w in depsD])
def individual(p,g):
 P=p%2;cols=[packmat(v) for v in (P@KM@P+KM)%2];_,ker,r=colsolve(cols)
 B=np.array([p@(combine(v,KM)%2) for v in ker])
 base=ds_ind(p,g);cs=[ds_ind(p+2*b,g)^base for b in B];x,k2,r2=colsolve(cs,base)
 if x is None:return {'status':'deck_obstructed','dimension4':len(ker),'deck_rank':r2},None
 q=p+2*combine(x,B);B=np.array([combine(w,B) for w in k2]);d=len(B)
 IP={}
 for z in cols:
  while z:
   j=z.bit_length()-1
   if j in IP:z^=IP[j]
   else:IP[j]=z;break
 def syndrome(q):
  b=derivative_rhs(q,g,4);v=packv([(w&b).bit_count()&1 for w in deps])
  q0=q@(I+4*vecmat(linpart(b)))%8
  c=packmat((q0@q0-I)//4)
  for j,a in sorted(IP.items(),reverse=True):
   if c>>j&1:c^=a
  return v|(c<<len(deps))
 f0=syndrome(q);F=[syndrome(q+2*b)^f0 for b in B];G={}
 for i in range(d):
  for j in range(i):G[i,j]=syndrome(q+2*(B[i]+B[j]))^f0^F[i]^F[j]
 # exact coefficient evaluation; if quadratic terms vanish solve linear, otherwise exhaustive small fibre
 x,count,rank,quad=solve_poly(f0,F,G)
 info={'dimension4':len(ker),'deck_rank':r2,'remaining':d,'quadratic':quad,'linear_rank':rank,'base_count':count,'lift_count':str(count*(1<<len(ker)))}
 if x is None:return {**info,'status':'obstructed'},None
 q=(q+2*combine(x,B))%4
 b=derivative_rhs(q,g,4);v,w=get_x(b);check(v is not None,'cube/deck lift')
 q=q@(I+4*vecmat(v))%8;z=packmat((q@q-I)//4)
 u,_,_=colsolve(cols,z);check(u is not None,'involution lift')
 q=q@(I+4*combine(u,KM))%8
 check(np.array_equal(q@q%8,I),'involution')
 check(all(not np.any((A[perm(y,g)]@q-q@A[y])%8) for y in range(16)),'deck')
 check(not np.any((np.einsum('abc,ai,bj,ck->ijk',T,q,q,q,optimize=True)-T)%8),'cube')
 return {**info,'status':'liftable'},q

def main():
 import argparse
 parser=argparse.ArgumentParser(description=__doc__)
 parser.add_argument('mode',choices=['individual','joint','witness'])
 parser.add_argument('--work',type=Path,default=Path('/tmp'),help='directory with survivor and orbit files, outputs here')
 a=parser.parse_args();d=a.work
 if a.mode=='witness':
  q=np.array(json.loads((D/'H-JOINT-COHERENT-MOD8-DEC31.json').read_text())['generators'],dtype=np.int64)
  verify(q,8);info,R=joint8(q%4)
  check(R is not None,'verified witness lost')
  print(json.dumps(info));return
 if a.mode=='individual':
  S=json.loads((d/'h_mod4_survivors.json').read_text())
  Pbank=[np.array([x['particular'] for x in S if x['generator']==j],dtype=np.int64) for j in range(3)]
  for j in range(3):
   reps=np.load(d/('h_ind_reps'+str(j)+'.npy'));results=[]
   for ix in reps:
    info,q=individual(Pbank[j][ix],perms[j]);print(j,int(ix),info,flush=True);results.append([int(ix),info,None if q is None else q.tolist()])
   (d/('h_ind8_results'+str(j)+'.json')).write_text(json.dumps(results))
 else:
  Z=np.load(d/'h_orbit_partition.npz');Q=Z['Q'];reps=Z['reps']
  maps=[np.load(d/('h_ind_map'+str(j)+'.npy')) for j in range(3)]
  allowed=[]
  for j in range(3):
   rs=json.loads((d/('h_ind8_results'+str(j)+'.json')).read_text());allowed.append({x[0] for x in rs if x[1]['status']=='liftable'})
  selected=[(i,t) for i,t in enumerate(reps) if all(maps[j][t[j]] in allowed[j] for j in range(3))]
  print('joint reps after individual exact screen',len(selected),flush=True)
  results=[]
  for i,t in selected:
   info,R=joint8([Q[j][t[j]] for j in range(3)]);print(i,t.tolist(),info,flush=True);results.append([i,t.tolist(),info,None if R is None else R.tolist()])
   (d/'h_joint8_results.json').write_text(json.dumps(results))
if __name__=='__main__':main()
