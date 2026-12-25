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
 B=[mat(v) for v in d['basis']]; flat=lambda M:s.Matrix([M[i,j] for i,j in E]); C=s.Matrix.hstack(*[flat(x*y-y*x) for x in B for y in B]); D=[mat(v) for v in C.columnspace()]; assert len(D)==6
 blocks=[]
 for i,j in E:
  if i==j and not any(i in b for b in blocks):blocks.append(sorted(k for k,l in E if l==i))
 rec=[]
 for b in blocks:
  ds=[x[b,b] for x in D]; bs=[x[b,b] for x in B]; U=s.Matrix.hstack(*ds); F=s.Matrix.vstack(*ds); rec.append(dict(dim=len(b),derived_image=U.rank(),derived_fixed=len(b)-F.rank(),derived_action_rank=s.Matrix.hstack(*[s.Matrix(list(x)) for x in ds]).rank(),full_action_rank=s.Matrix.hstack(*[s.Matrix(list(x)) for x in bs]).rank()))
 assert all(x*y==s.zeros(n) for x in D for y in D)
 r=dict(index=d['index'],image=s.Matrix.hstack(*D).rank(),fixed=n-s.Matrix.vstack(*D).rank(),sectors=rec);out.append(r);print(r,flush=True)
(P/'representation_audit.json').write_text(json.dumps(out,indent=2))