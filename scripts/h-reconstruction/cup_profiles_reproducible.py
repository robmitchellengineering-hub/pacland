import json,itertools,sympy as s
from pathlib import Path
P=Path('/tmp/h-recon-inputs')
data=json.loads((P/'PACLAND-recovered-presentations.json').read_text())
fox=json.loads((P/'PACLAND-group-ring-filter.json').read_text())
out=[]
def sign(c,t):return (-1)**(bin(c&t).count('1')%2)
for d,f in zip(data,fox):
    a=d['deck_images']; gs=d['generators']
    W=[[ (gs.index(abs(x)),1 if x>0 else -1) for x in w if abs(x) in gs] for w in d['words']]
    F=[]; B=[]; Q=[]
    for c in range(16):
        A=s.Matrix([[sum(v*sign(c,t) for t,v in enumerate(z)) for z in row] for row in f['fox']])
        F.append(A)
        cob=s.Matrix([sign(c,t)-1 for t in a])
        ns=A.nullspace(); basis=[] if c==0 else [cob]; keep=[]
        for v in ns:
            if s.Matrix.hstack(*(basis+[v])).rank()>len(basis): basis.append(v); keep.append(v)
        B.append(keep); Q.append(s.Matrix.hstack(*A.T.nullspace()).T)
    cols={c:[] for c in range(16)}; ranks=[]
    for c in range(16):
        for e in range(c,16):
            vectors=[]
            for i,u in enumerate(B[c]):
                for j,v in enumerate(B[e]):
                    if c==e and i>=j: continue
                    vals=[]
                    for w in W:
                        t=0; p=0; q=0; area=0
                        for g,sg in w:
                            z=t^a[g]; base=t if sg==1 else z
                            x=sg*sign(c,base)*u[g]; y=sg*sign(e,base)*v[g]
                            area+=p*y-q*x; p+=x; q+=y; t=z
                        assert t==0 and p==0 and q==0
                        vals.append(area/2)
                    vec=Q[c^e]*s.Matrix(vals); vectors.append(vec); cols[c^e].append(vec)
        ranks.append([c,e,s.Matrix.hstack(*vectors).rank() if vectors else 0])
    total=[s.Matrix.hstack(*cols[c]).rank() if cols[c] else 0 for c in range(16)]
    out.append(dict(index=d['index'],pair_ranks=ranks,image_ranks=total))
    print(d['index'], total, 'sum', sum(total), flush=True)
(P/'PACLAND-cup-profiles-reproduced.json').write_text(json.dumps(out))
print('reproduced image ranks:', [o['image_ranks'] for o in out])
