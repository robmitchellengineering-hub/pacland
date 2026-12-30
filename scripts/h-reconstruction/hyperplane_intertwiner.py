import json, sympy as s
from pathlib import Path
P = Path('/tmp/h-recon-inputs')
data = json.loads((P/'PACLAND-recovered-presentations.json').read_text())
fox = json.loads((P/'PACLAND-group-ring-filter.json').read_text())
def sign(c,t): return (-1)**(bin(c&t).count('1')%2)

def diag_kernel_and_decomp(d,f):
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
    V0=B[0]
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
    cols=[cupval(V0[i],V0[j]) for i in range(4) for j in range(i+1,4)]
    T=s.Matrix.hstack(*cols); ns=T.nullspace()
    K=s.Matrix.hstack(*ns) if ns else s.zeros(6,0)
    # for each kernel basis 2-form (6-dim), its skew matrix, and its decomposition (rank-2)
    # the hyperplane H = span of the 2-planes (decompositions). 
    # For a rank-2 skew matrix w = u∧v, the 2-plane is the row space of w (image of w).
    planes=[]
    for c in range(K.cols):
        w = K[:,c]  # 6-dim: (x01,x02,x03,x12,x13,x23)
        M = s.zeros(4,4)
        M[0,1]=w[0];M[1,0]=-w[0];M[0,2]=w[1];M[2,0]=-w[1];M[0,3]=w[2];M[3,0]=-w[2]
        M[1,2]=w[3];M[2,1]=-w[3];M[1,3]=w[4];M[3,1]=-w[4];M[2,3]=w[5];M[3,2]=-w[5]
        # image of M (the 2-plane span{u,v}) = the row space of M
        img = M.T.nullspace()  # kernel of M^T = annihilator of image... 
        # actually image of M = column space; use M.columnspace()
        cs = M.columnspace()
        planes.append(cs)  # 2-dim column space = the 2-plane
    # the common hyperplane H = span of all the 2-planes' generators
    allgen = [v for cs in planes for v in cs]
    H = s.Matrix.hstack(*allgen)  # 4 x (3*2 = 6)
    return H  # the hyperplane (rank 3)

print("=== the hyperplane H (span of the diagonal 2-planes) per presentation ===")
Hs = []
for d,f in zip(data,fox):
    H = diag_kernel_and_decomp(d,f)
    Hs.append(H)
    print(f"  index {d['index']}: H is 4x{H.cols}, rank {H.rank()} (expect 3 = hyperplane)")
# compare: is there a GL(4) map T with T·H_{-1} = H_i? (both rank-3 hyperplanes)
print("\n=== hyperplane equivalence (T·H_{-1} = H_i over GL(4)) ===")
# the hyperplane is the row space; T maps H_{-1} to H_i iff T maps the row space
# equivalently, the annihilator line n_i (H_i^⊥) maps n_{-1} -> n_i under T^{-T}
for ii in range(1,5):
    H0, Hi = Hs[0], Hs[ii]
    # annihilator of H = nullspace of H^T (a 1-dim line in Q^4)
    n0 = H0.T.nullspace()[0]  # normal vector to H_{-1}
    ni = Hi.T.nullspace()[0]  # normal vector to H_i
    # T maps H_{-1} to H_i iff T^{-T} n0 = ni (up to scale), i.e., n0 = T^T ni
    # so any T with T^T ni = n0 works; the simplest is the "Householder-like" map
    print(f"  -1 vs {[-1,0,2,8,10][ii]}: normal n0={[str(x) for x in n0]}, ni={[str(x) for x in ni]}")
