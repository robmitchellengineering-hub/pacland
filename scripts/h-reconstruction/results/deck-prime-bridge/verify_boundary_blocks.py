"""Exact shared-boundary Wilson compression and signed residual tests."""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parents[4]/"src"))
from fractions import Fraction as Q
import sympy as s
from pacland.h_boundary_blocks import compress,project,glue,heat_glue
from pacland.h_wilson_occupations import compile
from verify_spin_network import stack

def check(v,msg):
    if not v:raise ArithmeticError(msg)

def term(f,coef="1",copies=1):
    return [dict(coefficient=coef,words=[f]*copies)]

ONE=[dict(coefficient="1",words=[])]

def fixture():
    fs=stack(2)
    def face(i,k=1):return dict(id=str(i),edges=fs[i]["edges"],beta=1,cutoff=k)
    W=[face(4,2)]
    A=[face(i) for i in range(6) if i!=4]
    B=[face(i) for i in range(6,12) if i!=10]
    bd=list(map(abs,fs[4]["edges"]))
    return fs,A,B,bd,W

def main():
    fs,A,B,bd,W=fixture()
    a={"trace":term(fs[5]),"trace2":term(fs[5],copies=2)}
    b={"trace":term(fs[11]),"trace2":term(fs[11],copies=2)}
    basis={"one":ONE,"trace":term(fs[4]),"redundant":term(fs[4])}
    L=project(2,bd,A,basis,a,W);R=project(2,bd,B,basis,b,W)
    check(L["rank"]==R["rank"]==2 and L["basis_labels"]==["one","trace"],"boundary quotient rank")
    check(L["exact_channels"]==R["exact_channels"]==["Z","trace","trace2"],"exact block reconstruction")
    # No separate normalization; shared degree-two plaquette is owned
    # by the boundary metric exactly ONCE in each mixed/norm integral.
    rtn=[["trace2","Z"],["trace","trace"],["Z","trace2"]]
    g=glue(L,R,returns=rtn,q="1/2")
    direct=compile(2,A+B+W,{"traceA":a["trace"],"R0":a["trace2"],
                 "R1":[dict(coefficient=1,words=[fs[5],fs[11]])],"R2":b["trace2"]},q="1/2",returns=["R0","R1","R2"])
    check(g["projected_denominator"]==direct["raw_denominator"][0],"same unnormalized partition")
    check(g["pairs"]["trace"]["Z"]["normalized_interval"]==[direct["normalized"]["traceA"][0]]*2,"trace gluing")
    check(g["signed_defect"]["normalized_interval"]==[direct["signed_defect"][0]]*2,"signed block gluing")
    small={"one":ONE}
    l=project(2,bd,A,small,a,W);r=project(2,bd,B,small,b,W)
    check(l["rank"]==1 and not l["exact_channels"],"nonzero genuine discarded channels")
    gg=glue(l,r,returns=rtn,q="1/2")
    for x,truth in [(gg["denominator_interval"],direct["raw_denominator"][0]),
                    (gg["pairs"]["trace"]["Z"]["normalized_interval"],direct["normalized"]["traceA"][0]),
                    (gg["signed_defect"]["normalized_interval"],direct["signed_defect"][0])]:
        check(Q(x[0])<=Q(truth)<=Q(x[1]),"certified compressed interval")
    # Entire source matrix: three aligned left lag banks with a common
    # right bank. Compare the compressed all-coefficient form bounds
    # against the exact full-basis block without fitting a spectral radius.
    left_lags=[["trace2","Z"],["trace","trace"],["Z","trace2"]]
    right_channels=["Z","trace"]
    exact_matrix=heat_glue(L,R,left_lags,right_channels,"1/2")
    small_matrix=heat_glue(l,r,left_lags,right_channels,"1/2")
    E=s.Matrix(exact_matrix["projected_signed_gram"])
    Lo=s.Matrix(small_matrix["truncated_lower_form"])
    Up=s.Matrix(small_matrix["truncated_upper_form"])
    check((E-Lo).is_positive_semidefinite and (Up-E).is_positive_semidefinite,"whole preparation form enclosure")
    # Build a diagnostic signed source combination whose nonconstant
    # boundary channel cancels, while each separate block has residual.
    # Exact rank-2 coefficients determine independent source combinations.
    i=L["channels"].index("Z");j=L["channels"].index("trace")
    c=Q(L["coefficients"][1][j]);d=Q(L["coefficients"][1][i])
    check(c and d,"nonzero channels for cancellation")
    # signed defect = .5*(2*c Z) - 1.5*(2*d/3 trace) + 0, whose slope is zero.
    aa={"R0":[dict(coefficient=str(2*c),words=[])],"R1":term(fs[5],str(2*d/3)),
        "R2":[dict(coefficient="0",words=[])]}
    sl=project(2,bd,A,small,aa,W)
    out=glue(sl,r,returns=[["R0","Z"],["R1","Z"],["R2","Z"]],q="1/2")
    check(Q(out["pairs"]["R0"]["Z"]["residual_bound_squared"])>0 and Q(out["pairs"]["R1"]["Z"]["residual_bound_squared"])>0,"individual residuals")
    check(out["signed_defect"]["residual_bound_squared"]=="0","signed residual cancels")
    # Need true verified common denominator; altered metric must be rejected.
    bad=[dict(f,beta=2) for f in W]
    Rbad=project(2,bd,B,small,b,bad)
    try:glue(l,Rbad)
    except ValueError:pass
    else:raise ArithmeticError("mismatching boundary metric accepted")
    # Complex abstract Hilbert data with dependent basis and nonzero residual:
    # phi=[e1,2e1], F=[(1+i,1), (2, i)].
    P=s.Matrix([[1,2],[0,0]]);X=s.Matrix([[1+s.I,2],[1,s.I]])
    def enc(M):return [[str(s.simplify(s.re(x))) if not s.simplify(s.im(x)) else [str(s.simplify(s.re(x))),str(s.simplify(s.im(x)))] for x in row] for row in M.tolist()]
    z=compress(enc(P.H*P),enc(P.H*X),enc(X.H*X),["p","2p"],["Z","N"])
    check(z["rank"]==1 and z["residual_gram"]==enc(s.Matrix([[1,s.I],[-s.I,1]])),"complex residual")
    # Abstract exact control: signed left residual cancels before taking
    # any norm, even though the right bank retains a discarded direction.
    P=s.Matrix([[1],[0]])
    def c(F,names):return compress(enc(P.H*P),enc(P.H*F),enc(F.H*F),["p"],names)
    AB=s.Matrix([[1,4,2,2],[1,3,3,3]])
    RB=s.Matrix([[1,1],[0,2]])
    ul=c(AB,["Z","l0","l1","l2"]);ur=c(RB,["Z","r"])
    h=heat_glue(ul,ur,[["l0"],["l1"],["l2"]],["r"],"1/2")
    check(h["truncated_nonnegative"] and h["residual_form_bound"]==[["0"]] and h["projected_signed_gram"]==[["1"]],"signed whole-bank certificate")
    h=heat_glue(ul,ur,[["l2"],["l1"],["l0"]],["r"],"1/2")
    # Reverse of this example gives positive 2, so negate source values
    # instead; projected negative form is exact with residual zero.
    neg=c(-AB,["Z","l0","l1","l2"])
    h=heat_glue(neg,ur,[["l0"],["l1"],["l2"]],["r"],"1/2")
    check(h["robust_negative_coefficients"] is not None and not h["truncated_nonnegative"],"robust truncated negative direction")
    try:compress([["1"]],[["2"]],[["1"]],["p"],["Z"])
    except ValueError:pass
    else:raise ArithmeticError("negative residual accepted")
    print("weighted shared-face Z",g["projected_denominator"],"rank",L["rank"],"all 3 channels exact")
    print("constant-only compressed signed interval",gg["signed_defect"]["normalized_interval"])
    print("signed residual combination exact after constant-only compression",out["signed_defect"]["residual_bound_squared"])
    print("PASS boundary blocks: two-cube common metric, exact and truncated rank, signed scalar and whole-bank residual cancellation, complex/inconsistent controls")

if __name__=="__main__":main()
