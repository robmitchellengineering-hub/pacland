#!/usr/bin/env python3
"""Exact first dyadic lift on the actual H rank-35 deck/cubic fixture.

All 6144 archived constrained binary candidates. The correction matrix X
in P(I+2X) has 1225 binary coordinates; simultaneous deck and cubic conditions
are linear, and their homogeneous kernel is shared across all candidates.
Then solve the involution condition within that kernel. No Coxeter coherence
or integral lift inferred from individual mod4 lifts. Run from repo root.
Optional argument: path for surviving binary/particular-lift JSON.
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
surv=[]
for j,g in enumerate(json.load(open(D/'H-ACTUAL-QUOTIENT-ACTIONS-DEC30.json'))):
 seen=set()
 out={'total':0,'obstructed':0,'liftable':0,'involutory_particular':0,'involution_liftable':0,'involution_obstructed':0};used={};examples=[]
 for branch in g['branches']:
  e=branch['exhaustion'];o=int(e['affine_origin']);f=list(map(int,e['affine_basis']))
  for a in e['actions']:
   for m in a['masks']:
    z=o
    for i in range(len(f)):
     if m>>i&1:z^=f[i]
    check(z not in seen,'duplicate candidate');seen.add(z)
    p=np.array([[(z>>idx(i,k))&1 for k in range(n)] for i in range(n)],dtype=np.int64)
    b=packed_rhs(p,g['p']);x,w=get_x(b);out['total']+=1
    if x is None:
     out['obstructed']+=1;used[w]=used.get(w,0)+1
    else:
     out['liftable']+=1
     X=np.array([[(x>>idx(i,k))&1 for k in range(n)] for i in range(n)],dtype=np.int64)
     q=p@(I+2*X)%4
     check(all(not np.any((A[perm(y,g['p'])]@q-q@A[y])%4) for y in range(16)),'deck lift')
     check(not np.any((np.einsum('abc,ai,bj,ck->ijk',T,q,q,q,optimize=True)-T)%4),'cube lift')
     if np.array_equal(q@q%4,I):out['involutory_particular']+=1
     R,r2=involution(q,p)
     if R is None:out['involution_obstructed']+=1
     else:
      out['involution_liftable']+=1
      check(all(not np.any((A[perm(y,g['p'])]@R-R@A[y])%4) for y in range(16)),'corrected deck lift')
      check(not np.any((np.einsum('abc,ai,bj,ck->ijk',T,R,R,R,optimize=True)-T)%4),'corrected cube lift')
      surv.append({'generator':j,'binary':str(z),'particular':R.tolist(),'involution_kernel_dim':46-r2})
     if not examples:examples.append(q.tolist())
 check(out['total']==2048 and out['obstructed']==1536 and out['liftable']==512 and out['involution_liftable']==256,'expected exact counts')
 print(j,out,'distinct obstruction certificates',len(used),'max certificate weight',max(map(int.bit_count,used),default=0),flush=True)

if len(sys.argv)>1:Path(sys.argv[1]).write_text(json.dumps(surv))
