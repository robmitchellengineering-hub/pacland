import json, sympy as s
from pathlib import Path
P = Path('/tmp/h-recon-inputs')
data = json.loads((P/'PACLAND-recovered-presentations.json').read_text())
fox = json.loads((P/'PACLAND-group-ring-filter.json').read_text())
def sign(c,t): return (-1)**(bin(c&t).count('1')%2)

def extract(d,f):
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
    return B,Q,W,a

def pair_kernel(B,Q,W,a,c,e):
    def cupval(u,v):
        vals=[]
        for w in W:
            t=0;p=0;q=0;area=0
            for g,sg in w:
                z=t^a[g]; base=t if sg==1 else z
                x=sg*sign(c,base)*u[g]; y=sg*sign(e,base)*v[g]
                area+=p*y-q*x;p+=x;q+=y;t=z
            vals.append(area/2)
        return Q[c^e]*s.Matrix(vals)
    cols=[]
    for i in range(len(B[c])):
        for j in range(len(B[e])):
            if c==e and i>=j: continue
            cols.append(cupval(B[c][i],B[e][j]))
    T=s.Matrix.hstack(*cols) if cols else s.Matrix([])
    return T

# T_8 ⊗ I on V_8 ⊗ V_c (both dim 2): basis (00,01,10,11)
def T8_tensor_I(a,b,c_,d):
    TI = s.zeros(4,4)
    TI[0,0]=a; TI[2,0]=c_; TI[1,1]=a; TI[3,1]=c_
    TI[0,2]=b; TI[2,2]=d; TI[1,3]=b; TI[3,3]=d
    return TI

print("=== FULL block-8 intertwiner from ALL fixed pairs (8, c) for c in {1..7,15} ===")
for idx in [0,2,8,10]:
    pos = [-1,0,2,8,10].index(idx)
    Bn,Qn,Wn,an = extract(data[0],fox[0])
    Bi,Qi,Wi,ai = extract(data[pos],fox[pos])
    a,b,c_,d = s.symbols('a b c_ d')
    TI = T8_tensor_I(a,b,c_,d)
    eqs = []
    for cc in [1,2,3,4,5,6,7]:  # the 2-dim fixed blocks (c=15 is 3-dim, handled separately)
        Tn = pair_kernel(Bn,Qn,Wn,an,8,cc)  # tensor -1
        Ti = pair_kernel(Bi,Qi,Wi,ai,8,cc)  # tensor i
        Kn = Tn.nullspace(); Ki = Ti.nullspace()
        if not Kn or not Ki: continue
        Kmat = s.Matrix.hstack(*Kn); Kimat = s.Matrix.hstack(*Ki)
        ann = Kimat.T.nullspace()  # y with y^T Kimat = 0
        for kcol in range(Kmat.cols):
            TIk = TI * Kmat[:,kcol]
            for y in ann:
                eqs.append((y.T * TIk)[0])
    # solve
    sol = s.solve([s.expand(e) for e in eqs], [a,b,c_,d], dict=True)
    if sol:
        sol = sol[0]
        # substitute to get the family (any free params remain)
        T8 = s.Matrix([[sol.get(a,a), sol.get(b,b)], [sol.get(c_,c_), sol.get(d,d)]])
        detT = s.simplify(T8.det())
        print(f"  -1 -> {idx}: {len(eqs)} equations, T_8 = {T8.tolist()}, det = {detT}")
    else:
        print(f"  -1 -> {idx}: {len(eqs)} equations, NO solution (inconsistent)")
