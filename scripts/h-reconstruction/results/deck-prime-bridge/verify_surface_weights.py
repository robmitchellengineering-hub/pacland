"""Exact orientation and character-channel controls, plus tensor replay."""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parents[4]/"src"))
from pacland.h_surface_weights import surface
from verify_wilson_cube_jets import closed_surface
from fractions import Fraction as Q

def check(v,msg):
    if not v: raise ArithmeticError(msg)

def cube():
    edges={}
    out=[]
    for orth in range(3):
        a,b=[i for i in range(3) if i!=orth]
        for side in (0,1):
            base=[0]*3;base[orth]=side
            va=base.copy();va[a]+=1
            vb=base.copy();vb[b]+=1
            f=[]
            for v,i,sgn in [(base,a,1),(va,b,1),(vb,a,-1),(base,b,-1)]:
                key=tuple(v),i
                if key not in edges:edges[key]=len(edges)+1
                f.append(sgn*edges[key])
            if (orth+side)%2:f=[-e for e in f[::-1]]
            out.append(f)
    return out

def torus(L):
    def edge(x,y,a):return (x%L)*2*L+(y%L)*2+a+1
    return [[edge(x,y,0),edge(x+1,y,1),-edge(x,y+1,0),-edge(x,y,1)]
            for x in range(L) for y in range(L)]

def main():
    c=cube();w=surface(c,2,"real-selfdual")
    check((w["vertices"],w["edges"],w["faces"],w["euler"])==(8,12,6,2),"cube geometry")
    check(Q(w["normalized_weight"])==closed_surface()==Q(1,1024),"independent cube tensor")
    for L in (3,4,5):
        t=torus(L);r=surface(t,3,"real-complex")
        check((r["vertices"],r["edges"],r["faces"],r["total_genus"])==(L*L,2*L*L,L*L,1),"torus geometry")
        check(Q(r["normalized_weight"])==Q(3)**(-2*L*L)*Q(2)**(1-L*L),"complex trace surface")
    two=c+[[((abs(x)+12) if x>0 else -(abs(x)+12)) for x in f] for f in c]
    r=surface(two,2)
    check(r["components"]==2 and Q(r["normalized_weight"])==Q(1,1024)**2,"disconnected product")
    for bad in (c[:-1], [c[0]+[c[0][0]]]+c[1:], [[-e for e in c[0]]]+c[1:]):
        try:surface(bad,2)
        except ValueError:pass
        else:raise ArithmeticError("malformed surface accepted")
    print("PASS surface weights: cube tensor, 3 tori, disconnected product, 3 boundary/orientation controls")
if __name__=="__main__":main()
