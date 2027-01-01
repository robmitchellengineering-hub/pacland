"""Actual reflection block score and physical Taylor projection error controls."""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parents[4]/"src"))
from fractions import Fraction as Q
import sympy as s
from pacland.h_reflection_band import physical_band,rooted_derivative_band,score
from pacland.h_boundary_blocks import project,ONE
from pacland.h_wilson_occupations import poisson_tail
from verify_boundary_blocks import fixture,term

def check(v,msg):
    if not v:raise ArithmeticError(msg)

def enc(M):
    return [[str(s.expand(x).as_real_imag()[0]) if not s.expand(x).as_real_imag()[1] else [str(s.expand(x).as_real_imag()[0]),str(s.expand(x).as_real_imag()[1])] for x in row] for row in M.tolist()]

def main():
    # Exact reflection Gram with a huge vacuum component and a physical
    # contraction on a complex bank; centering discards vacuum before
    # feature selection. This model is a control, not a Yang-Mills source.
    P=s.eye(3)
    V=s.Matrix([1,0,0]);T=s.diag(1,s.Rational(1,4),s.Rational(4,5))
    X=s.Matrix([[10000,1],[0,0],[s.I,0]])
    Y=T*X
    F=s.Matrix.hstack(V,X,Y)
    data=dict(observed_gram=enc(P.H*P),observed_moments=enc(P.H*F),
              observed_norm=enc(F.H*F),labels=["vacuum","fast","slow"],
              channels=["Z","x","v","y","w"])
    r=score(data,["x","v"],["y","w"],"1/2",slack_cap="3/10",max_rank=3)
    check(r["status"]=="certified" and r["selected"]==["slow"],"vacuum-free signed selection")
    check(Q(r["certified_q"])>=Q(4,5) and Q(r["certified_q"])<=Q(4,5)+Q(1,1000000),"true relative q")
    check(r["one_sided_residual"]==[["0","0"],["0","0"]],"exact signed residual")
    try:score(data,["x"],["w"],"1/2")
    except ValueError:pass
    else:raise ArithmeticError("unequal translated means accepted")

    # Actual finite weighted cube half, source pair shifted in mean by a
    # constant only to exercise the equal-mean cut algebra. Not a literal
    # public time translation. The entire half partition is shared.
    fs,A,_,bd,W=fixture()
    basis={"unit":ONE,"trace":term(fs[4])}
    f=term(fs[5]);g=term(fs[0])
    d=project(2,bd,A,basis,{"F":f,"G":g},W)
    N=s.Matrix(d["observed_norm"]);mu=(N[0,1]-N[0,2])/N[0,0]
    G=g+[dict(coefficient=str(mu),words=[])]
    d=project(2,bd,A,basis,{"F":f,"F1":G},W)
    a=score(d,["F"],["F1"],"1/2",selected=["unit"])
    b=score(d,["F"],["F1"],"1/2",selected=["unit","trace"])
    check(Q(b["projected_lower_form"][0][0])-Q(a["projected_lower_form"][0][0])>=0,"actual score monotone")
    check(b["one_sided_residual"]==[["0"]],"actual half reflection target exact")
    check(Q(b["drop0"][0][0])-Q(b["drop1"][0][0])>=0,"cut difference norm")

    # Exact nested Taylor polynomial half weights in a one-link boundary.
    # True high polynomial is itself a positive truncated exp, so
    # w_low/w_high >= 1 - tail_low/(1-tail_high).
    # The entire low polynomial source is in degree K_low+1.
    beta=Q(1,10);lo=2;hi=6
    face=[dict(id="p",edges=[1],beta=str(beta),cutoff=hi)]
    def power(k):return [dict(coefficient=1,words=[dict(edges=[1],closed=True)]*k)]
    d=project(2,[1],face,{str(k):power(k) for k in range(lo+2)},{"F":power(1)})
    norm=s.Matrix(d["norm"]);E=s.Matrix(d["residual_gram"]);Z=Q(str(norm[0,0]))
    delta=poisson_tail(2*beta,lo)/(1-poisson_tail(2*beta,hi))
    check(0<=Q(E[1,1])/Z<=delta**2 and Q(E[1,1])>0,"physical band projection tail")

    # The explicit degree and residual budget shrink at physical mesh
    # for fixed polynomial source cost, despite growing boundary size.
    for D in (10,100,1000,10**6):
        beta=3*(D.bit_length())
        r=physical_band(beta,D,2,7,4,2,constant=3)
        check(r["cutoff"]<=4*beta+(4+2+5)*(D-1).bit_length(),"logarithmic degree")
        check(Q(r["normalized_signed_residual_squared"])<=16*9*(6*2**4)**2*Q(D)**(-6),"absolute physical residual")
    for D in (10,100,1000,10**6):
        b=rooted_derivative_band(4*(D.bit_length()),D,2,7,4,action_moment_C=2,accuracy_power=2)
        check(Q(b["animal_ratio_upper"])<=Q(1,2),"rooted exponential summability")
        # ceil dyadic sqrt may at most double; physical 6P^4 D^4 roots
        # combined with sqrt(delta) and fixed-source powers still vanish.
        check(Q(b["all_root_tail_norm_bound"])<= 8*(6*2**4)**2*Q(D)**(-2),"all-root physical projection tail")
    print("nested half relative projection residual <=",delta**2)
    print("PASS reflection band: vacuum-centered score, actual reflected block, nested Taylor, physical-scale and rooted derivative bounds")

if __name__=="__main__":main()
