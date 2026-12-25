import sympy as s,json
from pathlib import Path
P=Path(__file__).parent
out=[]
for p in sorted(P.glob('stabilizer-*.json')):
 d=json.loads(p.read_text()); E=d['elementary']; n=35
 def mat(v):
  M=s.zeros(n)
  for (i,j),x in zip(E,v):M[i,j]=s.Rational(x)
  return M
 B=[mat(v) for v in d['basis']]; flat=lambda M:s.Matrix([M[i,j] for i,j in E]); D=[mat(v) for v in s.Matrix.hstack(*[flat(x*y-y*x) for x in B for y in B]).columnspace()]
 blocks=[]
 for i,j in E:
  if i==j and not any(i in b for b in blocks):blocks.append(sorted(k for k,l in E if l==i))
 active=[]; rows=[]
 for c,b in enumerate(blocks):
  ds=[x[b,b] for x in D]; R=s.Matrix.hstack(*[s.Matrix(list(x)) for x in ds]);
  if R.rank()==1:
   active.append(c);rows.append(R.rowspace()[0])
 L=s.Matrix.vstack(*rows); print(d['index'],active,'rank',L.rank(),flush=True)
 if L.rank()!=6:continue
 # canonical basis of N via six active sector functionals
 DD=[sum((D[k]*L.inv()[k,j] for k in range(6)),s.zeros(n)) for j in range(6)]
 b=blocks[0]; A=s.Matrix.hstack(*[s.Matrix(list(x[b,b])) for x in DD]); print('zero sector column ranks', [A[:,j].rank() for j in range(6)], 'kernel',A.nullspace(),flush=True)
 out.append(dict(index=d['index'],active=active,zero_sector_kernel=[[str(x) for x in v] for v in A.nullspace()],zero_sector_pair_ranks=[A[:,[i,j]].rank() for i in range(6) for j in range(i+1,6)]))
(P/'tensor_audit.json').write_text(json.dumps(out,indent=2))