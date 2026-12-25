import json, sympy as s, itertools
from pathlib import Path
P=Path(__file__).parent/'files'
data=json.loads((P/'PACLAND-recovered-presentations.json').read_text()); fox=json.loads((P/'PACLAND-group-ring-filter.json').read_text())
def sign(c,t):return (-1)**((c&t).bit_count()%2)
out=[]
assert len(data)==len(fox)
for d,f in zip(data,fox):
 assert d['index']==f['index']; a=d['deck_images']; assert a==f['deck_images']; gs=d['generators']; W=[[(gs.index(abs(x)),1 if x>0 else -1) for x in w if abs(x) in gs] for w in d['words']]
 F=[[[0]*16 for _ in gs] for w in W]
 for k,w in enumerate(W):
  t=0
  for g,sg in w:
   z=t^a[g]; F[k][g][t if sg==1 else z]+=sg;t=z
  assert t==0
 assert F==f['fox'], ('Fox mismatch',d['index'])
 print('verified Fox',d['index'],flush=True)
 B=[];Q=[]
 for c in range(16):
  A=s.Matrix([[sum(v*sign(c,t) for t,v in enumerate(z)) for z in row] for row in F]); cob=s.Matrix([sign(c,t)-1 for t in a]); basis=[] if c==0 else [cob]; keep=[]
  for v in A.nullspace():
   if s.Matrix.hstack(*(basis+[v])).rank()>len(basis):basis.append(v);keep.append(v)
  B.extend((c,v) for v in keep); Q.append(s.Matrix.hstack(*A.T.nullspace()).T)
 n=len(B); assert n==35
 pairs=[[] for _ in range(16)]; cols=[[] for _ in range(16)]
 for i,j in itertools.combinations(range(n),2):
  c,u=B[i];e,v=B[j]; vals=[]
  for w in W:
   t=p=q=area=0
   for g,sg in w:
    z=t^a[g];base=t if sg==1 else z;x=sg*sign(c,base)*u[g];y=sg*sign(e,base)*v[g];area+=p*y-q*x;p+=x;q+=y;t=z
   assert t==p==q==0;vals.append(s.Rational(area,2))
  pairs[c^e].append((i,j));cols[c^e].append(Q[c^e]*s.Matrix(vals))


 # Character-15 contraction audit
 result={}
 for c in [15]:
  ids=[i for i,(k,v) in enumerate(B) if k==c]; zs=[i for i,(k,v) in enumerate(B) if k==0]
  lookup=dict(zip(pairs[c],cols[c])); X=s.symbols('x:4')
  M=s.Matrix.hstack(*[sum((X[k]*lookup[i,j] for k,i in enumerate(zs)),s.zeros(Q[c].rows,1)) for j in ids])
  minors=[s.expand(M.extract(rr,cc).det()) for rr in itertools.combinations(range(M.rows),2) for cc in itertools.combinations(range(M.cols),2)]
  polys=[v for v in minors if v!=0]; G=s.groebner(polys,*X) if polys else []
  result[str(c)]={'generic_rank':M.rank(),'rank_one_ideal':[str(v) for v in G],'rank_zero_linear_rank':s.Matrix([[s.expand(v).coeff(x) for x in X] for v in M]).rank()}
 out.append({'index':d['index'],'sectors':result})
(Path(__file__).parent/'contraction_audit.json').write_text(json.dumps(out,indent=2))
