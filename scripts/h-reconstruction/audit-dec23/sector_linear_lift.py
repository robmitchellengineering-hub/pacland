import json,sympy as s
from pathlib import Path
P=Path(__file__).parent
code=(P/'multiplication_image_audit.py').read_text().split(' result={}')[0]
code=code.replace('out=[]','out=[]; tensors={}').rstrip()+'\n tensors[d["index"]]=[(ps,s.Matrix.hstack(*cs)) for ps,cs in zip(pairs,cols)]\n'
exec(code)
results=[]
for i in [0,2,8,10]:
 ranks=[]
 for c,((ps,A),(qs,B)) in enumerate(zip(tensors[-1],tensors[i])):
  assert ps==qs
  ranks.append([c,A.rank(),B.rank(),A.col_join(B).rank()])
 results.append({'index':i,'identity_sector_ranks':ranks});print(results[-1],flush=True)
(P/'identity_tensor_check.json').write_text(json.dumps(results))
