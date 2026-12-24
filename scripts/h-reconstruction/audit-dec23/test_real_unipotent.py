import sympy as s,json
from pathlib import Path
P=Path(__file__).parent
for p in sorted(P.glob('stabilizer-*.json')):
 d=json.loads(p.read_text()); E=d['elementary']; n=35
 def mat(v):
  M=s.zeros(n)
  for (i,j),x in zip(E,v):M[i,j]=s.Rational(x)
  return M
 B=[mat(v) for v in d['basis']]; flat=lambda M:s.Matrix([M[i,j] for i,j in E]); D=[mat(v) for v in s.Matrix.hstack(*[flat(x*y-y*x) for x in B for y in B]).columnspace()]
 assert len(D)==6 and all(x*y==s.zeros(n) for x in D for y in D)
 C=s.eye(n)+sum((s.Rational(j+1,17)*x for j,x in enumerate(D)),s.zeros(n))
 A=s.Matrix.hstack(*[s.Matrix(list(x)) for x in D]); b=s.Matrix(list(C)); rows=list(A.T.rref()[1]); M=A*A[rows,:].inv(); c=b-M*b[rows,:]
 from affine_congruence import solve
 cs=[]
 for i in range(n*n):
  den=s.ilcm(*[x.q for x in list(M[i,:])+[c[i]]])
  if den>1:cs.append(([int(den*x) for x in M[i,:]],-int(den*c[i]),int(den)))
 z=solve(6,cs); assert z['status']=='witness'; u=A[rows,:].inv()*(z['a']-b[rows,:]); R=C+sum((x*y for x,y in zip(u,D)),s.zeros(n)); assert all(x.q==1 for x in R) and R.det()==1
 print(d['index'],len(cs),'PASS',flush=True)
