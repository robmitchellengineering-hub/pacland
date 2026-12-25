import json, sympy as s
from pathlib import Path
P = Path('/tmp/h-recon-inputs')
data = json.loads((P/'PACLAND-recovered-presentations.json').read_text())
fox = json.loads((P/'PACLAND-group-ring-filter.json').read_text())
def sign(c,t): return (-1)**(bin(c&t).count('1')%2)

def diag_block0_kernel(d,f):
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
    # diagonal cup product of block 0: Λ²(V_0) -> W_0, V_0 has dim 4 (B[0] has 4 vectors)
    V0 = B[0]  # 4 basis vectors
    def cupval(u,v):
        vals=[]
        for w in W:
            t=0;p=0;q=0;area=0
            for g,sg in w:
                z=t^a[g]; base=t if sg==1 else z
                x=sg*sign(0,base)*u[g]; y=sg*sign(0,base)*v[g]
                area+=p*y-q*x;p+=x;q+=y;t=z
            vals.append(area/2)
        return Q[0]*s.Matrix(vals)
    cols=[]
    for i in range(4):
        for j in range(i+1,4):
            cols.append(cupval(V0[i],V0[j]))
    T = s.Matrix.hstack(*cols)  # 6 columns (the Λ²(V_0) basis images)
    K = T.nullspace()  # 3-dim kernel of the diagonal cup product
    # canonical form: the kernel as a 3-dim subspace of Λ²(Q^4) = Q^6, basis in the exterior basis
    Kmat = s.Matrix.hstack(*K)  # 6 x 3
    return T.rank(), Kmat

print("=== diagonal cup product of block 0 (Λ²(Q^4), dim 6 -> W_0) ===")
kernels = []
for d,f in zip(data,fox):
    r, K = diag_block0_kernel(d,f)
    kernels.append(K)
    print(f"  index {d['index']}: rank {r} (kernel dim {6-r})")
# compare: are the kernels GL(4)-equivalent?  Check the Plücker-type invariant:
# a 3-plane in Λ²(Q^4) is the annihilator of a 3-plane; compare the wedge of the kernel basis
# (the "top form" of the kernel) up to scale.
print("\n=== comparing the 5 diagonal kernels (kernel basis wedge, up to scale) ===")
for ii in range(5):
    for jj in range(ii+1,5):
        Ki, Kj = kernels[ii], kernels[jj]
        # both are 6x3; the 3-dim subspace. Compare via the "Plücker" (the 3x3 minors of the 6x3 matrix)
        # normalized: is there a GL(3) change making them equal? check the row space equality.
        # simplest: check if the two 6x3 matrices have the same column space (rank of hstack)
        joint = s.Matrix.hstack(Ki, Kj).rank()
        same = (joint == Ki.rank() == Kj.rank())
        print(f"  {[-1,0,2,8,10][ii]} vs {[-1,0,2,8,10][jj]}: col-space rank {joint}, {'SAME kernel subspace' if same else 'DIFFERENT kernel subspace'}")
