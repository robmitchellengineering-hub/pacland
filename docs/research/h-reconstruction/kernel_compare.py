import json,itertools,sympy as s
from pathlib import Path
from math import lcm
P=Path(__file__).parent
src=(P/'cup_profiles.py').read_text().replace("out=[]","out=[]; tensors={}; labels={}; scales={}").replace('cols={c:[] for c in range(16)}; ranks=[]','cols={c:[] for c in range(16)}; ranks=[]; labs={c:[] for c in range(16)}; offsets=list(itertools.accumulate([0]+[len(b) for b in B])); scales[d[\'index\']]=s.diag(*[lcm(*[q.q for q in v]) for b in B for v in b])').replace('vectors.append(vec);cols[c^e].append(vec)','vectors.append(vec);cols[c^e].append(vec);labs[c^e].append((offsets[c]+i,offsets[e]+j))').replace(' total=[',' tensors[d[\'index\']]=[s.Matrix.hstack(*cols[c]) for c in range(16)];labels[d[\'index\']]=labs\n total=[').split("(P/'PACLAND-cup-profiles.json').write_text")[0]
exec(src)
def M(i):return s.Matrix(json.loads((P/f'gluing-{i}.json').read_text())['M'])
results=[]
for i in [0,2,8,10]:
 j=0 if i in [0,2] else 8
 U=s.Matrix(json.loads((P/f'gluing-witness-{j}.json').read_text())['U'])
 # A homology -> B homology in unscaled dual coordinates; pullback on cohomology
 V=scales[-1]*0 if False else scales[-1] # scales convert original cocycle basis to integer basis
 # evaluation coordinates are scaled cocycles; pullback columns in unscaled basis
 W=scales[-1]* (M(i)*U*M(-1).inv()).T * scales[i].inv()
 # W maps target cohomology to original
 rr=[]
 for c in range(16):
  a=labels[-1][c]; b=labels[i][c]; E=s.Matrix([[W[p,r]*W[q,t]-W[p,t]*W[q,r] for r,t in b] for p,q in a]); A=tensors[-1][c]*E; B=tensors[i][c]; ra=A.rank();rb=B.rank(); joint=A.col_join(B).rank();rr.append([c,ra,rb,joint])
 print('comparison',i,rr,flush=True);results.append({'index':i,'sectors':rr,'matches':sum(a==b==j for c,a,b,j in rr)})
(P/'PACLAND-kernel-comparison.json').write_text(json.dumps(results))