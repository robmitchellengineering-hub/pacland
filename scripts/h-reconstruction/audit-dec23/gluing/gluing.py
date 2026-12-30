import json,sympy as s
from sympy.matrices.normalforms import hermite_normal_form,smith_normal_form
from sympy.polys.domains import ZZ
from math import lcm
X=json.load(open('/mnt/data/files/PACLAND-group-ring-filter.json'))
for r in X:
 d=r['deck_images']; F=r['fox']; edges=[(g,g^a) for a in d for g in range(16)]; paths={0:s.zeros(400,1)}
 while len(paths)<16:
  for i,(u,v) in enumerate(edges):
   if u in paths and v not in paths: paths[v]=paths[u].copy();paths[v][i]+=1
   elif v in paths and u not in paths: paths[u]=paths[v].copy();paths[u][i]-=1
 Z=s.Matrix.hstack(*[paths[u]-paths[v]+s.eye(400)[:,i] for i,(u,v) in enumerate(edges)])
 rows=[]; sizes=[]
 for c in range(16):
  sign=[(-1)**((c&g).bit_count()%2) for g in range(16)]
  A=s.Matrix([[sum(a*b for a,b in zip(entry,sign)) for entry in row] for row in F]); N=A.nullspace(); D=s.Matrix([sign[a]-1 for a in d]); assert A*D==s.zeros(36,1)
  basis=[] if D==s.zeros(25,1) else [D]; selected=[]
  for v in N:
   if s.Matrix.hstack(*(basis+[v])).rank()>len(basis): basis.append(v);selected.append(v)
  sizes.append(len(selected))
  for v in selected:
   v=v*lcm(*[q.q for q in v]); rows.append([v[i//16]*sign[i%16] for i in range(400)])
 B=hermite_normal_form(s.Matrix(rows)*Z); assert B.rows==B.cols==35
 I=B.inv(); M=[]; start=0
 for k in sizes:
  # dual projection of L^* onto character block, scaled to integers
  P=I.T[start:start+k,:]; scale=lcm(*[q.q for q in P]); H=hermite_normal_form((P*scale).applyfunc(int)); E=scale*H.inv().T
  M.append(E);start+=k
 G=I*s.diag(*M); assert all(v.q==1 for v in G)
 S=smith_normal_form(G.applyfunc(int),domain=ZZ); factors=[abs(S[i,i]) for i in range(35)]; print(r['index'],sizes,factors,flush=True)
 json.dump({'index':r['index'],'sizes':sizes,'B':[[str(v) for v in row] for row in B.tolist()],'M':[[str(v) for v in row] for row in s.diag(*M).tolist()],'factors':list(map(int,factors))},open('/mnt/data/gluing-'+str(r['index'])+'.json','w'))
