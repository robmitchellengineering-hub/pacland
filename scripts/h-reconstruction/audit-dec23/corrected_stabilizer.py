import json, sympy as s, itertools
from pathlib import Path
P=Path(__file__).parent/'files'
data=json.loads((P/'PACLAND-recovered-presentations.json').read_text()); fox=json.loads((P/'PACLAND-group-ring-filter.json').read_text())
def sign(c,t):return (-1)**((c&t).bit_count()%2)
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
 elems=[(i,j) for i in range(n) for j in range(n) if B[i][0]==B[j][0]];assert len(elems)==81
 blocks=[]; ranks=[]
 for ps,cs in zip(pairs,cols):
  T=s.Matrix.hstack(*cs); r=T.rank();ranks.append(r); K=s.Matrix.hstack(*T.nullspace()); T=T[list(T.T.rref()[1]),:]; lookup={p:k for k,p in enumerate(ps)}
  columns=[]
  for a0,b0 in elems:
   L=s.zeros(len(ps),len(ps))
   for k,(i,j) in enumerate(ps):
    for x,y in ([(a0,j)] if i==b0 else [])+ ([(i,a0)] if j==b0 else []):
     if x!=y:L[lookup[tuple(sorted((x,y)))],k]+=1 if x<y else -1
   columns.append(s.Matrix(list(T*L*K)))
  blocks.append(s.Matrix.hstack(*columns))
 M=s.Matrix.vstack(*blocks); ns=M.nullspace(); identity=s.Matrix([int(i==j) for i,j in elems]);assert M*identity==s.zeros(M.rows,1)
 print('RESULT',d['index'],'ranks',ranks,'kernel',595-sum(ranks),'nullity',len(ns),flush=True)
 out={'index':d['index'],'ranks':ranks,'kernel':595-sum(ranks),'nullity':len(ns),'basis':[[str(x) for x in v] for v in ns],'elementary':elems}
 Path(f'/mnt/data/stabilizer-{d["index"]}.json').write_text(json.dumps(out))