"""Exact sparse higher-valence Wilson controls and boundary labels."""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parents[4]/"src"))
from fractions import Fraction as Q
from math import factorial
from pacland.h_spin_network import contract
from pacland.h_intertwiners import character_moment

def check(v,msg):
    if not v:raise ArithmeticError(msg)

def stack(m):
    """Abstract cube exteriors share exactly one base face.
    m=2 embeds as adjacent cubes; m=3 as three cube directions at a 4D face.
    Every exterior edge is distinct except the four shared-face boundary edges.
    """
    edgeids={};out=[]
    for layer in range(m):
        for orth in range(3):
            a,b=[i for i in range(3) if i!=orth]
            for side in (0,1):
                base=[0]*3;base[orth]=side
                va=base.copy();va[a]+=1
                vb=base.copy();vb[b]+=1
                f=[]
                for v,i,sgn in [(base,a,1),(va,b,1),(vb,a,-1),(base,b,-1)]:
                    key=(tuple(v),i,0 if v[2]==0 and i!=2 else layer+1)
                    if key not in edgeids:edgeids[key]=len(edgeids)+1
                    f.append(sgn*edgeids[key])
                if (orth+side)%2:f=[-x for x in f[::-1]]
                out.append(dict(edges=f,closed=True))
    return out

def main():
    for n,m in ((2,1),(2,2),(2,3),(3,2),(4,2)):
        r=contract(n,stack(m))
        # Each open cubical disk gives d^-8 times its oriented normalized
        # boundary trace. Each glued base trace supplies conjugate orientation.
        # So contraction = d^-8m * E|tr(U)/d|^(2m).
        mom=Q(character_moment(n,m)["moment"])
        expected=Q(n)**(-8*m)*mom
        check(Q(r["value"])==expected,"independent disk gluing moment")
        if m>1:check(r["higher_valence_edges"]==4 and all(e["valence"]==2*m for e in r["edge_ranks"]),"higher valence")
        print("SU",n,"cube stack",m,"value",r["value"],"work",r["assignment_work"])
    # Boundary labels: integrate U U^-1 as a fixed open word.
    word=[dict(edges=[1,-1],closed=False)]
    for i in range(3):
        for j in range(3):
            r=contract(3,word,[dict(word=0,corner=0,value=i),dict(word=0,corner=2,value=j)])
            check(Q(r["value"])==int(i==j),"open identity boundary")
    # A true higher-valence source: SU(3) determinant tensor / 3! with sign.
    words=[dict(edges=[1],closed=False)]*3
    bound=[]
    for i,j in enumerate((1,0,2)):
        bound.extend((dict(word=i,corner=0,value=i),dict(word=i,corner=1,value=j)))
    r=contract(3,words,bound)
    check(Q(r["value"])==-Q(1,factorial(3)),"epsilon boundary sign")
    check(contract(3,[dict(edges=[1],closed=True)])["value"]=="0","unpaired edge")
    print("PASS spin network: five cube stacks, valence 4/6, 9 fixed boundaries, signed SU3 determinant source")

if __name__=="__main__":main()
