import sympy as s,json
from pathlib import Path
P=Path(__file__).parent
exec((P/'tensor_audit.py').read_text().split('out=[]')[0])
def load(p):
 d=json.loads(p.read_text()); E=d['elementary']; n=35
 def mat(v):
  M=s.zeros(n)
  for (i,j),x in zip(E,v):M[i,j]=s.Rational(x)
  return M
 B=[mat(v) for v in d['basis']]; flat=lambda M:s.Matrix([M[i,j] for i,j in E]); D=[mat(v) for v in s.Matrix.hstack(*[flat(x*y-y*x) for x in B for y in B]).columnspace()]
 blocks=[]
 for i,j in E:
  if i==j and not any(i in b for b in blocks):blocks.append(sorted(k for k,l in E if l==i))
 active=[];rows=[]
 for c,b in enumerate(blocks):
  M=s.Matrix.hstack(*[s.Matrix(list(x[b,b])) for x in D])
  if M.rank()==1:active.append(c);rows.append(M.rowspace()[0])
 L=s.Matrix.vstack(*rows); assert L.shape==(6,6)
 N=[sum((D[k]*L.inv()[k,j] for k in range(6)),s.zeros(n)) for j in range(6)]
 for c in active:
  e=c^15
  if c>=e or e not in active:continue
  j,k=active.index(c),active.index(e); A=s.Matrix(list(N[j][blocks[0],blocks[0]])); B=s.Matrix(list(N[k][blocks[0],blocks[0]])); q=next(i for i,x in enumerate(B) if x); scale=A[q]/B[q]; assert A==scale*B; N[k]=scale*N[k]
 return blocks,N
bs,N=load(P/'stabilizer--1.json'); out=[]
for i in [0,2,8,10]:
 bt,M=load(P/f'stabilizer-{i}.json'); basis=[]; R=s.zeros(35); dims=[]
 for b,c in zip(bs,bt):
  n=len(b); assert n==len(c); X=[s.zeros(n) for _ in range(n*n)]
  for k,A in enumerate(X):A[k//n,k%n]=1
  A=s.Matrix.hstack(*[s.Matrix([v for U,V in zip(N,M) for v in Z*U[b,b]-V[c,c]*Z]) for Z in X]); ns=A.nullspace(); dims.append(len(ns)); import itertools
  import random
  rng=random.Random(23); W=None
  for _ in range(100):
   Z=s.Matrix(n,n,list(sum((rng.randint(-4,4)*v for v in ns),s.zeros(n*n,1))))
   if Z.det():W=Z;break
  if W is None:break
  for j,x in enumerate(c):
   for k,y in enumerate(b):R[x,y]=W[j,k]
 ok=R.det()!=0; assert not ok or all(R*U==V*R for U,V in zip(N,M)); print(i,dims,ok,flush=True);out.append({'index':i,'dimensions':dims,'invertible':ok,'R':[[str(x) for x in row] for row in R.tolist()] if ok else None})
(P/'actual_alignment.json').write_text(json.dumps(out))