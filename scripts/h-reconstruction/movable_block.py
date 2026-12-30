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
    return B, Q, W, a

def pair_tensor(B,Q,W,a, c, e):
    # the cup product V_c ⊗ V_e -> W_{c^e}: columns = basis pairs (i,j)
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
    mc, me = len(B[c]), len(B[e])
    for i in range(mc):
        for j in range(me):
            if c==e and i>=j: continue
            cols.append(cupval(B[c][i], B[e][j]))
    T = s.Matrix.hstack(*cols) if cols else s.Matrix([])
    return T

# construct the block-8 intertwiner T_8 from the pair (8,1) where block 1 is fixed (trivial)
print("=== block-8 intertwiner from the fixed pair (8,1) ===")
for idx in [0, 2, 8, 10]:  # target presentations
    pos = [-1,0,2,8,10].index(idx)
    Bn, Qn, Wn, an = extract(data[0], fox[0])   # -1
    Bi, Qi, Wi, ai = extract(data[pos], fox[pos])
    # pair (8,1): tensor T_{81} = V_8 ⊗ V_1 -> W_9
    Tn = pair_tensor(Bn,Qn,Wn,an, 8, 1)   # presentation -1
    Ti = pair_tensor(Bi,Qi,Wi,ai, 8, 1)   # presentation idx
    # kernels
    Kn = Tn.nullspace()  # kernel of -1
    Ki = Ti.nullspace()  # kernel of idx
    # solve for T_8 (2x2) with (T_8 ⊗ I) Kn = Ki
    # V_8 ⊗ V_1 basis: (u_8^i ⊗ v_1^j), i,j in {0,1}
    # T_8 ⊗ I acts: (T_8 u_8^i) ⊗ v_1^j
    # represent T_8 = [[a,b],[c,d]]
    a,b,c,d = s.symbols('a b c d')
    T8 = s.Matrix([[a,b],[c,d]])
    # (T_8 ⊗ I) on the 4-dim V_8⊗V_1, basis (00,01,10,11):
    # (T_8⊗I)(u_i ⊗ v_j) = (T_8 u_i) ⊗ v_j = (a u_0 + c u_1) ⊗ v_j (for i=0) etc.
    TI = s.zeros(4,4)
    # basis order: 00,01,10,11 -> u_0⊗v_0, u_0⊗v_1, u_1⊗v_0, u_1⊗v_1
    # T_8 u_0 = a u_0 + c u_1, T_8 u_1 = b u_0 + d u_1
    # (T_8⊗I)(u_0⊗v_0) = (a u_0 + c u_1)⊗v_0 = a(00) + c(10)
    # (T_8⊗I)(u_0⊗v_1) = a(01) + c(11)
    # (T_8⊗I)(u_1⊗v_0) = b(00) + d(10)
    # (T_8⊗I)(u_1⊗v_1) = b(01) + d(11)
    TI[0,0]=a; TI[2,0]=c
    TI[1,1]=a; TI[3,1]=c
    TI[0,2]=b; TI[2,2]=d
    TI[1,3]=b; TI[3,3]=d
    # condition: (T_8⊗I) maps Kn to Ki, i.e. for each kernel vector k in Kn, (T_8⊗I)k in Ki
    # equivalently: the image of Kn under TI is contained in Ki
    # = for each k, TI k is in the column space of Ki
    # solve the linear system: (TI k) ⊥ Ki^⊥
    # Ki^⊥ = nullspace of Ki^T... use: TI k in span(Ki) iff the matrix [Ki | TI k] has rank = rank(Ki)
    # For a basis of Kn, require TI k in span(Ki).
    # This gives linear equations in a,b,c,d.
    eqs = []
    Kmat = s.Matrix.hstack(*Kn) if Kn else s.Matrix([])  # columns = kernel basis of -1
    Kimat = s.Matrix.hstack(*Ki) if Ki else s.Matrix([])  # columns = kernel basis of i
    # TI k in span(Kimat) for each k in Kn
    # use the condition: the rank of [Kimat | TI k] equals rank(Kimat), i.e. TI k is in the column space
    for kcol in range(Kmat.cols):
        k = Kmat[:, kcol]
        TIk = TI * k  # 4-dim
        # TIk in span(Kimat): the augmented [Kimat | TIk] has same rank as Kimat
        aug = s.Matrix.hstack(Kimat, TIk)
        # rank equality: all (rank+1) minors vanish -> but symbolic; use the annihilator approach
        # Kimat^⊥ : nullspace of Kimat^T
        ann = Kimat.T.nullspace()  # vectors y with y^T Kimat = 0
        for y in ann:
            eqs.append((y.T * TIk)[0])
    # solve the linear equations in a,b,c,d
    sol = s.solve([s.expand(e) for e in eqs], [a,b,c,d], dict=True)
    print(f"  -1 -> {idx}: equations = {len(eqs)}, solutions = {sol[:2] if sol else 'NONE'} (showing first 2)")
