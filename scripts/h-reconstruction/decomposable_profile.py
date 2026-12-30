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
    V0 = B[0]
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
    T = s.Matrix.hstack(*cols)
    ns = T.nullspace(); return s.Matrix.hstack(*ns) if ns else s.zeros(6,0)  # 6x3

# Pfaffian quadratic form on Λ²(Q^4), exterior basis (01,02,03,12,13,23):
# Pf(x) = x0*x5 - x1*x4 + x2*x3
def pfaffian(x):
    return x[0]*x[5] - x[1]*x[4] + x[2]*x[3]

print("=== decomposable-rank profile of the diagonal block-0 kernel ===")
for d,f in zip(data,fox):
    K = diag_block0_kernel(d,f)  # 6x3
    # a general element of K: K * a, a in Q^3
    a0,a1,a2 = s.symbols('a0 a1 a2')
    a = s.Matrix([a0,a1,a2])
    x = K * a  # 6-dim general kernel element
    Pf = pfaffian(list(x))  # quadratic form in a
    Pf = s.expand(Pf)
    # the quadratic form coefficients (3x3 symmetric matrix Q with a^T Q a = Pf)
    # extract: coefficient of a_i a_j
    Q = s.zeros(3,3)
    for i in range(3):
        for j in range(i,3):
            ai, aj = [a0,a1,a2][i], [a0,a1,a2][j]
            c = Pf.coeff(ai*aj)
            Q[i,j] = c; Q[j,i] = c
    # is Pf isotropic on K? i.e. does Q represent 0 nontrivially?
    # check: det(Q) != 0 and Q is definite (anisotropic) vs isotropic
    detQ = Q.det()
    # a 3-dim quadratic form over Q: anisotropic iff det != 0 and it doesn't represent 0
    # heuristic: check if Q is (equivalent to) a sum of squares (definite) or indefinite
    # simplest: test the isotropic vector on a small search, and compute the "signature" via the
    # number of positive/negative eigenvalues over R
    eig = Q.eigenvals()  # over rationals may be symbolic; use float for signature
    try:
        evals = [complex(v.evalf()) for v in eig for _ in range(eig[v])]
        pos = sum(1 for e in evals if e.real > 1e-9)
        neg = sum(1 for e in evals if e.real < -1e-9)
        signature = (pos, neg)
    except Exception:
        signature = "?"
    print(f"  index {d['index']}: Pfaffian form det={s.simplify(detQ)}, signature≈{signature}")
