"""Three adjacent Wilson cubes, partial block gluing with two interfaces."""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parents[4]/"src"))
from fractions import Fraction as Q
from pacland.h_boundary_blocks import project,compose,conjugate,multiply,ONE
from pacland.h_wilson_occupations import compile

def check(v,msg):
    if not v:raise ArithmeticError(msg)

def column():
    edges={};out=[]
    for z in range(3):
        fs=[]
        for orth in range(3):
            a,b=[i for i in range(3) if i!=orth]
            for side in (0,1):
                base=[0,0,z];base[orth]+=side
                va=base.copy();va[a]+=1
                vb=base.copy();vb[b]+=1
                face=[]
                for v,i,sgn in [(base,a,1),(va,b,1),(vb,a,-1),(base,b,-1)]:
                    key=tuple(v),i
                    if key not in edges:edges[key]=len(edges)+1
                    face.append(sgn*edges[key])
                if (orth+side)%2:face=[-q for q in face[::-1]]
                fs.append(dict(edges=face,closed=True))
        out.append(fs)
    return out

def main():
    c=column()
    def face(i,j):return dict(id=f"{i}-{j}",edges=c[i][j]["edges"],beta=1,cutoff=1)
    def t(i,j):return [dict(coefficient="1",words=[c[i][j]],boundary=[])]
    WX=[face(0,5)];WY=[face(1,5)]
    X=list(map(abs,c[0][5]["edges"]));Y=list(map(abs,c[1][5]["edges"]))
    A=[face(0,j) for j in range(5)]
    B=[face(1,j) for j in range(4)]
    C=[face(2,j) for j in (0,1,2,3,5)]
    bx={"unit":ONE,"trace":t(0,5)};by={"unit":ONE,"trace":t(1,5)}
    bm={f"{a},{b}":multiply(x,conjugate(y)) for a,x in bx.items() for b,y in by.items()}
    L=project(2,X,A,bx,{"obs":t(0,4)},WX)
    M=project(2,X+Y,B,bm,{},WX+WY)
    R=project(2,Y,C,by,{"obs":t(2,5)},WY)
    check(L["exact_channels"]==["Z","obs"] and M["exact_channels"]==["Z"] and R["exact_channels"]==["Z","obs"],"exact partial boundary ranks")
    z=compose(L,M,R)
    n=compose(L,M,R,"obs","Z","obs")
    direct=compile(2,A+B+C+WX+WY,{"obs":multiply(t(0,4),t(2,5))})
    check(z["value"]==direct["raw_denominator"][0] and z["absolute_error"]=="0","recursive exact Z")
    check(n["value"]==direct["raw_numerators"]["obs"][0] and n["absolute_error"]=="0","recursive exact numerator")
    # Compress each interface to constants. General HS bound is valid,
    # explicitly not the two-sided residual-only bound for full interfaces.
    small={"unit":ONE}
    l=project(2,X,A,small,{},WX)
    m=project(2,X+Y,B,{"unit,unit":ONE},{},WX+WY)
    r=project(2,Y,C,small,{},WY)
    a=compose(l,m,r)
    check(abs(Q(a["value"])-Q(z["value"]))<=Q(a["absolute_error"]) and Q(a["absolute_error"])>0,"partial composition enclosure")
    try:compose(L,M,r)
    except ValueError:pass
    else:raise ArithmeticError("incompatible product basis accepted")
    print("three-cube direct center occupations",direct["partition_stats"],"ranks",L["rank"],M["rank"],R["rank"])
    print("coarse right coefficients",z["coarse_conjugate_coefficients"],"exact Z",z["value"])
    print("PASS block composition: two partial interfaces, exact recursive partition and source, compressed Hilbert-Schmidt bound")

if __name__=="__main__":main()
