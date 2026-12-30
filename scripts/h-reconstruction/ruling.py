import json, sympy as s
from pathlib import Path
P = Path('/tmp/h-recon-inputs')
data = json.loads((P/'PACLAND-recovered-presentations.json').read_text())
fox = json.loads((P/'PACLAND-group-ring-filter.json').read_text())
def sign(c,t): return (-1)**(bin(c&t).count('1')%2)

def diag_kernel(d,f):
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
    T=s.Matrix.hstack(*cols)
    ns=T.nullspace(); return s.Matrix.hstack(*ns) if ns else s.zeros(6,0)

# exterior basis of Λ²(Q^4): (01,02,03,12,13,23)  -> 4x4 skew matrix
def skew(x):
    # x = [x01,x02,x03,x12,x13,x23]
    M = s.zeros(4,4)
    M[0,1]=x[0]; M[1,0]=-x[0]
    M[0,2]=x[1]; M[2,0]=-x[1]
    M[0,3]=x[2]; M[3,0]=-x[2]
    M[1,2]=x[3]; M[2,1]=-x[3]
    M[1,3]=x[4]; M[3,1]=-x[4]
    M[2,3]=x[5]; M[3,2]=-x[5]
    return M

print("=== ruling of the diagonal kernel (α-plane = common point, β-plane = common hyperplane) ===")
for d,f in zip(data,fox):
    K = diag_kernel(d,f)  # 6x3, columns = 3 decomposable 2-forms
    # the 3 basis 2-forms, each a 4x4 skew matrix; kernel = 2-dim annihilator
    kers = []
    for c in range(3):
        M = skew(list(K[:,c]))
        kers.append(M.nullspace())  # list of 2-dim kernels
    # intersection of the 3 kernels (each 2-dim subspace of Q^4)
    # check dim of intersection of the 3 kernels
    # stack all kernel basis vectors (up to 6 vectors), rank = dim of span
    allv = []
    for kk in kers:
        for v in kk: allv.append(v)
    stacked = s.Matrix.hstack(*allv)  # 4 x (up to 6)
    span_rank = stacked.rank()
    # dim of intersection of 3 kernels = 3*2 - span_rank (by inclusion-exclusion if generic)
    # simpler: the intersection = kernel of the 4x6 matrix stacked (rows = ...)  -- use the annihilator
    # A point p in the intersection of kernels means p ⊥ all the 2-planes span{u_i,v_i}
    # = p is orthogonal to all 6 vectors = p in the annihilator of span(all 6 basis vectors)
    # dim of common point = 4 - rank(all 6 vectors as columns) = 4 - span_rank
    common_dim = 4 - span_rank
    ruling = "α-plane (common line, dim " + str(common_dim) + ")" if common_dim >= 1 else "β-plane (common hyperplane)"
    print(f"  index {d['index']}: kernel-span rank {span_rank}, common-point dim {common_dim} -> {ruling}")
