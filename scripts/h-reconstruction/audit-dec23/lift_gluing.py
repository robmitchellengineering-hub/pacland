import numpy as np, sympy as s,json
from sympy.matrices.normalforms import hermite_normal_form
from pathlib import Path
import random
root=Path(__file__).parent
def load(i):
 d=json.loads((root/f'gluing-{i}.json').read_text()); H=hermite_normal_form((4*s.Matrix(d['M']).inv()*s.Matrix(d['B'])).applyfunc(int));return H,d['sizes']
A,sizes=load(-1); n=35; blocks=[];p=0
for k in sizes:blocks.append(list(range(p,p+k)));p+=k
pairs=[(i,j) for b in blocks for i in b for j in b]
for target in [0,8]:
 B,_=load(target); Q=4*B.inv(); assert all(x.q==1 for x in Q)
 D=np.array([list(Q[:,i]*A[j,:]) for i,j in pairs],dtype=np.int64).T%4
 m=len(pairs); V=np.eye(m,dtype=np.int64);r=0
 # diagonalize unit pivots using row and column operations
 while r<m:
  loc=np.argwhere(D[r:,r:]%2)
  if not len(loc):break
  i,j=loc[0]+r;D[[r,i]]=D[[i,r]];D[:,[r,j]]=D[:,[j,r]];V[:,[r,j]]=V[:,[j,r]]
  D[r]=D[r]*D[r,r]%4
  col=D[:,r].copy();col[r]=0;D=(D-col[:,None]*D[r])%4
  row=D[r].copy();row[r]=0;D=(D-D[:,r,None]*row)%4;V=(V-V[:,r,None]*row)%4;r+=1
 t=r
 while t<m:
  loc=np.argwhere(D[t:,t:]==2)
  if not len(loc):break
  i,j=loc[0]+t;D[[t,i]]=D[[i,t]];D[:,[t,j]]=D[:,[j,t]];V[:,[t,j]]=V[:,[j,t]]
  col=D[:,t]//2;col[t]=0;D=(D-col[:,None]*D[t])%4
  row=D[t]//2;row[t]=0;D=(D-D[:,t,None]*row)%4;V=(V-V[:,t,None]*row)%4;t+=1
 print(target,'unit',r,'two',t-r,'free',m-t,flush=True)
 rng=np.random.default_rng(123);found=False
 for batch in range(100):
  Y=rng.integers(0,2,(m-t,10000)); X=(V[:,t:]@Y)%2
  good=np.ones(10000,dtype=bool);p=0
  for k in sizes:
   # determinant parity via permutations
   import itertools
   det=np.zeros(10000,dtype=np.int64)
   for perm in itertools.permutations(range(k)):
    det^=np.prod(X[[p+i*k+perm[i] for i in range(k)]],axis=0)
   good &= det.astype(bool);p+=k*k
  if good.any():
   y=Y[:,np.flatnonzero(good)[0]];u=V[:,t:]@y%4;U=s.zeros(n)
   for (i,j),v in zip(pairs,u):U[i,j]=int(v)
   assert all(v.q==1 for v in B.inv()*U*A)
   assert all(int(U.extract(b,b).det())%2 for b in blocks)
   (root/f'gluing-witness-{target}.json').write_text(json.dumps({'target':target,'U':[[int(v) for v in row] for row in U.tolist()]}));print('FOUND',target,flush=True);found=True;break
 print('found?',found,flush=True)
