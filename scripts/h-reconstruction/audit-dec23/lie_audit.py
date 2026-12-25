import sympy as s,json
from pathlib import Path
out=[]
for p in sorted(Path('/mnt/data').glob('stabilizer-*.json')):
 d=json.loads(p.read_text()); E=d['elementary']; n=35; pos={tuple(e):i for i,e in enumerate(E)}; B=s.Matrix.hstack(*[s.Matrix(v).applyfunc(s.Rational) for v in d['basis']]); m=B.cols
 def br(x,y):
  X=s.zeros(n);Y=s.zeros(n)
  for k,(i,j) in enumerate(E): X[i,j]=x[k];Y[i,j]=y[k]
  Z=X*Y-Y*X;return s.Matrix([Z[i,j] for i,j in E])
 rows=list(B.T.rref()[1]); inv=B[rows,:].inv(); ad=[]
 for i in range(m):
  C=s.Matrix.hstack(*[br(B[:,i],B[:,j]) for j in range(m)]); A=inv*C[rows,:];assert B*A==C;ad.append(A)
 D=s.Matrix.hstack(*ad).columnspace(); K=s.Matrix(m,m,lambda i,j:s.trace(ad[i]*ad[j])); DB=s.Matrix.hstack(*D); r=DB.cols; dr=list(DB.T.rref()[1]); di=DB[dr,:].inv(); da=[]
 for v in D:
  A=sum((v[i]*ad[i] for i in range(m)),s.zeros(m)); C=A*DB; a=di*C[dr,:];assert DB*a==C;da.append(a)
 KD=s.Matrix(r,r,lambda i,j:s.trace(da[i]*da[j])); dd=s.Matrix.hstack(*da).rank(); z=m-s.Matrix.vstack(*ad).rank(); inter=r-(K*DB).rank(); rec=dict(index=d['index'],dimension=m,derived=r,centre=z,killing_rank=K.rank(),derived_killing_rank=KD.rank(),derived_perfect=dd,derived_centre=r-s.Matrix.vstack(*da).rank(),killing_radical_intersection_derived=inter,derived_killing_det=str(KD.det()),structure_constants=[[[str(x) for x in row] for row in A.tolist()] for A in ad]);out.append(rec);print({k:v for k,v in rec.items() if k!='structure_constants'},flush=True)
Path('/mnt/data/lie_audit.json').write_text(json.dumps(out))