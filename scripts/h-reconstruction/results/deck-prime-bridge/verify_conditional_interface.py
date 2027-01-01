"""Interface-only conditional projection and outward signed HS bound."""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parents[4]/"src"))
from fractions import Fraction as Q
import sympy as s
from pacland.h_conditional_interface import measure,conditional,choose
from pacland.h_boundary_blocks import project,ONE,multiply,conjugate
from verify_block_composition import column

def check(b,msg):
    if not b:raise ArithmeticError(msg)

def enc(M):
    return [[str(s.expand(x).as_real_imag()[0]) if not s.expand(x).as_real_imag()[1] else [str(s.expand(x).as_real_imag()[0]),str(s.expand(x).as_real_imag()[1])] for x in row] for row in M.tolist()]

def main():
    # Arbitrary complex external functions: interface basis is dependent
    # and not orthonormal. Verify exact conditional Gram against explicit
    # tensor-Hilbert projection while leaving the external rows untouched.
    P=s.Matrix([[1,s.I,1+s.I],[0,1,1]])
    fs=[s.Matrix([[1+s.I,2],[3,s.I]]),s.Matrix([[2,1],[s.I,5]])]
    k=P.cols;m=len(fs)
    funcs=[F*P[:,i].conjugate() for i in range(k) for F in fs]
    U=s.Matrix.hstack(*funcs)
    V=s.Matrix.hstack(*(s.Matrix(list(F)) for F in fs))
    G=P.H*P;M=U.H*U;N=V.H*V
    r=conditional(enc(G),enc(M),enc(N),["a","b","a+b"],["Z","N"],["b"])
    QP=P[:,1]*P[:,1].H/(P[:,1].H*P[:,1])[0]
    # F external rows, interface columns; pointwise projection on y.
    rem=[F*(s.eye(2)-QP.T) for F in fs]
    V2=s.Matrix.hstack(*(s.Matrix(list(F)) for F in rem))
    check(r["residual_gram"]==enc(V2.H*V2),"complex conditional projection")
    full=conditional(enc(G),enc(M),enc(N),["a","b","a+b"],["Z","N"])
    check(full["exact_channels"]==["Z","N"] and full["rank"]==2,"dependent interface closure")
    # Mutate one dependent coefficient moment and require rejection despite PSD.
    bad=M+s.diag(0,0,0,0,1,0)
    try:conditional(enc(G),enc(bad),enc(N),["a","b","a+b"],["Z","N"])
    except ValueError:pass
    else:raise ArithmeticError("dependent conditional moment mutation accepted")

    # Actual 3-cube column: middle tube X,Y and right cap Y. Measure Y
    # moments twice with Y+interior replicated and X shared. Compare the
    # outgoing X-function error with the previous exact product block.
    c=column()
    def face(i,j):return dict(id=f"{i}-{j}",edges=c[i][j]["edges"],beta=1,cutoff=1)
    def t(i,j):return [dict(coefficient="1",words=[c[i][j]],boundary=[])]
    WX=[face(0,5)];WY=[face(1,5)]
    X=list(map(abs,c[0][5]["edges"]));Y=list(map(abs,c[1][5]["edges"]))
    A=[face(0,j) for j in range(5)]
    B=[face(1,j) for j in range(4)]
    C=[face(2,j) for j in (0,1,2,3,5)]
    bx={"unit":ONE,"trace":t(0,5)};by={"unit":ONE,"trace":t(1,5)}
    L=measure(2,X,Y,B,by,external_faces=WX,interface_faces=WY)
    R=measure(2,[],Y,C,by,interface_faces=WY)
    target=choose(L,R,[[1]],initial=["unit"],max_rank=1)
    check(Q(target["bound_squared"])>0 and target["status"]=="rank_budget","nonzero interface-only remainder")
    adaptive=choose(L,R,[[1]],initial=["unit"])
    check(adaptive["status"]=="target_met" and adaptive["selected"]==["unit","trace"] and adaptive["bound_squared"]=="0","conditional basis adaptation")
    ax=project(2,X,A,bx,{},WX)
    bm={f"{a},{b}":multiply(x,conjugate(y)) for a,x in bx.items() for b,y in by.items()}
    M2=project(2,X+Y,B,bm,{},WX+WY)
    R2=project(2,Y,C,by,{},WY)
    GX=s.Matrix(ax["gram"]);GY=s.Matrix(R2["gram"])
    M=s.Matrix(2,2,list(s.Matrix(M2["coefficients"])[:,0]))
    r=s.Matrix(R2["coefficients"])[:,0]
    exact=M*GY*r
    approximate=(M*GY[:,0])*(GY[0,:]*r)[0]/GY[0,0]
    d=exact-approximate
    e2=(d.T*GX*d)[0]
    check(e2>0 and e2<=s.Rational(target["bound_squared"]),"outward X-function error certified")
    # More than a scalar pairing: external X boundary remains nonconstant.
    check(exact[1]!=0,"retained external source mode")
    print("conditional outward error squared",e2,"certified bound",target["bound_squared"])
    print("PASS conditional interface: complex correlated Gram, 3-cube partial projection, signed quadratic outward error, exact adaptive closure")

if __name__=="__main__":main()
