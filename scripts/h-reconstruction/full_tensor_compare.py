import json, sympy as s
from pathlib import Path
P = Path('/tmp/h-recon-inputs')
data = json.loads((P/'PACLAND-recovered-presentations.json').read_text())
fox = json.loads((P/'PACLAND-group-ring-filter.json').read_text())
def sign(c,t): return (-1)**(bin(c&t).count('1')%2)

def full_tensor(d,f):
    a=d['deck_images']; gs=d['generators']
    W=[[(gs.index(abs(x)),1 if x>0 else -1) for x in w if abs(x) in gs] for w in d['words']]
    B=[];Q=[]
    for c in range(16):
        A=s.Matrix([[sum(v*sign(c,t) for t,v in enumerate(z)) for z in row] for row in f['fox']])
        cob=s.Matrix([sign(c,t)-1 for t in a])
        ns=A.nullspace(); basis=[] if c==0 else [cob]; keep=[]
        for v in ns:
            if s.Matrix.hstack(*(basis+[v])).rank()>len(basis): basis.append(v); keep.append(v)
        B.append(keep); Q.append(s.Matrix.hstack(*A.T.nullspace()).T)
    mult=[len(b) for b in B]
    def cupval(u,v,c,e):
        vals=[]
        for w in W:
            t=0;p=0;q=0;area=0
            for g,sg in w:
                z=t^a[g]; base=t if sg==1 else z
                x=sg*sign(c,base)*u[g]; y=sg*sign(e,base)*v[g]
                area+=p*y-q*x;p+=x;q+=y;t=z
            vals.append(area/2)
        return Q[c^e]*s.Matrix(vals)
    # full tensor: for each pair (c<=e), the cup product vectors
    tensors = {}
    for c in range(16):
        for e in range(c,16):
            cols=[]
            for i in range(mult[c]):
                for j in range(mult[e]):
                    if c==e and i>=j: continue
                    cols.append(cupval(B[c][i],B[e][j],c,e))
            if cols: tensors[(c,e)] = s.Matrix.hstack(*cols)
    return tensors, mult

# compare full tensors of -1 and 2 (same diagonal hyperplane)
T_neg, mult_neg = full_tensor(data[0], fox[0])
T_2, mult_2 = full_tensor(data[2], fox[2])
print("=== comparing full multiplication tensors: -1 vs 2 ===")
diffs = []
for (c,e) in sorted(T_neg.keys()):
    A = T_neg[(c,e)]; B = T_2[(c,e)]
    if A == B:
        pass  # same
    else:
        diffs.append((c,e))
print(f"pairs with DIFFERENT tensors: {diffs if diffs else 'NONE (identical tensors)'}")

# compare -1 vs 0
T_0, _ = full_tensor(data[1], fox[1])
print("\n=== -1 vs 0 ===")
diffs0 = []
for (c,e) in sorted(T_neg.keys()):
    if T_neg[(c,e)] != T_0[(c,e)]:
        diffs0.append((c,e))
print(f"pairs with DIFFERENT tensors: {diffs0}")
