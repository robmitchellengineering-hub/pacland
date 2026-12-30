"""Solve the block-0 β-plane transport Λ²(R_0)K_ref = K_8 exactly (witness R_0)."""
import json, sympy as s
from itertools import combinations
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
Bn,Qn,Wn,an = extract(data[0], fox[0])
B8,Q8,W8,a8 = extract(data[[-1,0,2,8,10].index(8)], fox[[-1,0,2,8,10].index(8)])
def cup(B,Q,W,a,c,e,u,v):
    vals=[]
    for w in W:
        t=0;p=0;q=0;area=0
        for g,sg in w:
            z=t^a[g]; base=t if sg==1 else z
            x=sg*sign(c,base)*u[g]; y=sg*sign(e,base)*v[g]
            area+=p*y-q*x;p+=x;q+=y;t=z
        vals.append(area/2)
    return Q[c^e]*s.Matrix(vals)
def diag_kernel(B,Q,W,a):
    cols=[cup(B,Q,W,a,0,0,B[0][i],B[0][j]) for i in range(4) for j in range(i+1,4)]
    return s.Matrix.hstack(*s.Matrix.hstack(*cols).nullspace())
Kn0 = diag_kernel(Bn,Qn,Wn,an); K80 = diag_kernel(B8,Q8,W8,a8)

# R_0 = 4x4 symbolic. The β-plane transport is 9 quadratic equations. Use a Groebner-free solve:
# parameterize R_0 as a product R_0 = S · T, where T maps the reference β-plane to a "standard" β-plane
# and S maps the standard to the target β-plane. Both are β-plane transports to a FIXED standard plane.
# Since any two β-planes are GL(4)-equivalent, fix the standard β-plane = the reference one, and solve
# R_0 = S with Λ²(S) K_ref = K_8 directly.
x = s.symbols('r0:16')
R0 = s.Matrix(4,4,list(x))
def wedge2_4(M):
    ps4=[(0,1),(0,2),(0,3),(1,2),(1,3),(2,3)]
    W=s.zeros(6,6)
    for a,(i,j) in enumerate(ps4):
        for b,(u,v) in enumerate(ps4):
            W[a,b]=M[u,i]*M[v,j]-M[v,i]*M[u,j]
    return W
W2 = wedge2_4(R0)
img = W2 * Kn0
ann = K80.T.nullspace()
eqs=[s.expand((y.T*img[:,c])[0]) for y in ann for c in range(3)]
eqs=[e for e in eqs if e!=0]
print("equations:", len(eqs), "(9 expected)")
# Solve: fix 7 entries via chart (set the non-diagonal to 0, diagonals to 1 initially is a bad guess).
# Instead use the standard β-plane-transport decomposition: R0 = U (maps K_ref to standard) then V (standard to K_8).
# For speed, impose a block-triangular chart: R0 = [[a,b,c,d],[0,e,f,g],[0,0,h,i],[0,0,0,j]] and solve.
r0,r1,r2,r3,r4,r5,r6,r7,r8,r9 = s.symbols('a b c d e f g h i j')
R0t = s.Matrix([[r0,r1,r2,r3],[0,r4,r5,r6],[0,0,r7,r8],[0,0,0,r9]])
W2t = wedge2_4(R0t)
imgt = W2t * Kn0
eqt=[s.expand((y.T*imgt[:,c])[0]) for y in ann for c in range(3)]
eqt=[e for e in eqt if e!=0]
print("triangular equations:", len(eqt))
# Solve with a chart r0=r4=r7=r9=1 (nonzero diagonal)
sub = {r0:1,r4:1,r7:1,r9:1}
eqt_sub = [e.subs(sub) for e in eqt]
sol = s.solve(eqt_sub, [r1,r2,r3,r5,r6,r8], dict=True)
print("triangular witness solutions:", sol[:2] if sol else "NONE")
