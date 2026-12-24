import json,sympy as s
from pathlib import Path
P=Path(__file__).parent
code=(P/'multiplication_image_audit.py').read_text().split(' result={}')[0]
code=code.replace('out=[]','out=[]; tensors={}').rstrip()+'\n tensors[d["index"]]=(B,[(ps,s.Matrix.hstack(*cs)) for ps,cs in zip(pairs,cols)])\n'
exec(code)
results={}
for i in [0,2,8,10]:
 dims=[]
 for c in range(16):
  groups=[]
  for idx in [-1,i]:
   B,T=tensors[idx]; ps,A=T[c]; A=A[list(A.T.rref()[1]),:]; g={}
   for k,(u,v) in enumerate(ps):g.setdefault((B[u][0],B[v][0]),[]).append(k)
   groups.append((A.rows,{key:A[:,ks] for key,ks in g.items()}))
  n,G=groups[0]; m,H=groups[1]; assert n==m and G.keys()==H.keys()
  rows=[]
  for key,U in G.items():
   for v in U.columnspace():
    for w in H[key].T.nullspace():rows.append([w[a]*v[b] for a in range(n) for b in range(n)])
  A=s.Matrix(rows) if rows else s.zeros(0,n*n); dims.append(n*n-A.rank())
 results[i]=dims;print(i,dims,sum(dims),flush=True)
(P/'quotient_alignment.json').write_text(json.dumps(results))
