"""Independent exact Haar controls for differentiated projector compiler."""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parents[4]/"src"))
from fractions import Fraction as Q
from itertools import product
from math import factorial, comb
from random import Random
import sympy as s
from pacland.h_intertwiners import su,supplied,character_moment,supplied_character_moment

def check(v,msg):
    if not v:raise ArithmeticError(msg)

def decode(x):
    return s.Rational(x[0])+s.I*s.Rational(x[1]) if isinstance(x,list) else s.Rational(x)

# independent Haar SU2=S^3 moments for coordinate products
def moment(p):
    if any(x%2 for x in p):return s.S.Zero
    a=1;b=1
    for x in p:
        for j in range(1,x,2):a*=j
    for j in range(sum(p)//2):b*=4+2*j
    return s.Rational(a,b)

u=[[[ (0,1),(1,s.I)],[(2,1),(3,s.I)]],
   [[(2,-1),(3,s.I)],[(0,1),(1,-s.I)]]]
def haar(ori,left,right):
    pol={(0,0,0,0):s.S.One}
    for sign,a,b in zip(ori,left,right):
        terms=u[a][b] if sign==1 else [(j,s.conjugate(z)) for j,z in u[b][a]]
        out={}
        for p,z in pol.items():
            for j,v in terms:
                q=list(p);q[j]+=1;q=tuple(q)
                out[q]=out.get(q,0)+z*v
        pol=out
    return s.expand(sum(z*moment(p) for p,z in pol.items()))

def main():
    rng=Random(194)
    total=0
    for ori in ([1,-1],[1,1],[1,1,-1,-1],[1,-1,1,-1,1,-1],[1]*4+[-1]*4):
        states=list(product(range(2),repeat=len(ori)))
        pairs=list(product(states,repeat=2)) if len(ori)<=4 else [(rng.choice(states),rng.choice(states)) for _ in range(48)]
        # Guarantee nonzero controls at higher valence, too.
        if len(ori)>4:
            pairs += [(x,x) for x in states[::max(1,len(states)//16)]]
        queries=[dict(left=list(a),right=list(b)) for a,b in pairs]
        r=su(2,list(ori),queries,certificate=True)
        for (a,b),e in zip(pairs,r["entries"]):
            check(decode(e["value"])==haar(ori,a,b),"independent SU2 Haar moment")
        total+=len(pairs)
        B=s.Matrix([[decode(x) for x in row] for row in r["basis"]]);G=s.Matrix([[decode(x) for x in row] for row in r["gram_inverse"]])
        P=B*G*B.H
        check(P==P.H and P*P==P and s.trace(P)==r["invariant_dimension"],"projector replay")
    for k in range(1,6):
        r=su(2,[1]*k+[-1]*k)["invariant_dimension"]
        check(r==comb(2*k,k)//(k+1),"Catalan invariant rank")
    for d in (3,4,5):
        check(su(d,[1]*d)["invariant_dimension"]==1,"determinant channel")
        check(su(d,[1,-1,1,-1])["invariant_dimension"]==2,"two permutation channels")
        check(su(d,[1,1])["invariant_dimension"]==0,"central screen")
    # Supply actual real skew generators for SO(3), beyond SU(n).
    gens=[]
    for i,j in ((0,1),(0,2),(1,2)):
        M=s.zeros(3);M[i,j]=1;M[j,i]=-1;gens.append([[int(v) for v in row] for row in M.tolist()])
    reps={"vector":{"generators":gens}}
    fac=lambda k:[dict(rep="vector",orientation=1)]*k
    r=supplied(reps,fac(3),[dict(left=[0,1,2],right=[0,1,2]),dict(left=[0,1,2],right=[1,0,2]),dict(left=[0,0,2],right=[0,1,2])])
    check(r["invariant_dimension"]==1 and [e["value"] for e in r["entries"]]==["1/6","-1/6","0"],"SO3 epsilon")
    check(supplied(reps,fac(4))["invariant_dimension"]==3,"SO3 valence4")
    # Exact nonorthonormal basis: rationalize the invariant metric, not
    # the basis itself. Compare every valence-2 projector entry with transport
    # of the original SO(3) projector.
    S=s.Matrix([[1,1,0],[0,1,0],[0,0,2]])
    G=S.T*S
    def enc(M):return [[str(v) for v in row] for row in M.tolist()]
    shifted={"vector":{"generators":[enc(S.inv()*s.Matrix(M)*S) for M in gens],
                       "metric":enc(G)}}
    states=list(product(range(3),repeat=2))
    queries=[dict(left=list(a),right=list(b)) for a,b in product(states,repeat=2)]
    for ori in ([1,1],[1,-1]):
        factors=[dict(rep="vector",orientation=q) for q in ori]
        a=supplied(reps,factors,certificate=True)
        # Build original projector in conjugate/dual coordinates.
        B0=s.Matrix([[decode(x) for x in row] for row in a["basis"]])
        G0=s.Matrix([[decode(x) for x in row] for row in a["gram_inverse"]])
        P0=B0*G0*B0.H
        T=s.kronecker_product(S,S if ori[1]==1 else S.inv().T)
        P=T.inv()*P0*T
        b=supplied(shifted,factors,queries,True)
        check(b["invariant_dimension"]==1,"nonorthogonal rank")
        for q,e in zip(queries,b["entries"]):
            l,r=q["left"][:],q["right"][:]
            if ori[1]==-1:l[1],r[1]=r[1],l[1]
            check(decode(e["value"])==P[states.index(tuple(l)),states.index(tuple(r))],"nonorthogonal projector transport")
    m2=Q(supplied_character_moment(reps,"vector",1)["moment"])
    m4=Q(supplied_character_moment(reps,"vector",2)["moment"])
    check(m2==Q(1,9) and m4==Q(1,27) and m4/m2**2==3,"SO3 real character")
    # Nontrivial disconnected component action; no Lie approximation.
    c={"x":{"generators":[],"components":[[[0,1],[1,0]]]}}
    r=supplied(c,[dict(rep="x",orientation=1)], [dict(left=[0],right=[1])],True)
    check(r["invariant_dimension"]==1 and r["entries"][0]["value"]=="1/2","component action")
    try:supplied({"x":{"generators":[[[1]]] }},[dict(rep="x",orientation=1)])
    except ValueError:pass
    else:raise ArithmeticError("non-skew-Hermitian generator accepted")
    for n,w in [(2,Q(2)),(3,Q(3)),(4,Q(7,2)),(5,Q(3))]:
        m2=Q(character_moment(n,1,"real")["moment"]);m4=Q(character_moment(n,2,"real")["moment"])
        check(m4/m2**2==w,"real Wilson overlap multiplier")
    print("Haar entry comparisons:",total)
    print("PASS intertwiners: SU2 exact Haar and projector replay, Catalan ranks, SU3-5 determinant channels, SO3 epsilon and metric transport, component action, real character multipliers")

if __name__=="__main__":main()
