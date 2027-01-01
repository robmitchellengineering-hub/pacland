"""Exact relative-rate pencils, monotone signed adaptive projections."""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parents[4]/"src"))
from fractions import Fraction as Q
import sympy as s
from pacland.h_adaptive_boundary import adaptive,relative_slack,adaptive_blocks
from pacland.h_boundary_blocks import project
from verify_boundary_blocks import fixture,term,ONE

def check(b,msg):
    if not b:raise ArithmeticError(msg)

def enc(M):
    out=[]
    for row in M.tolist():
        r=[]
        for x in row:
            a,b=s.expand(x).as_real_imag()
            r.append(str(a) if not b else [str(a),str(b)])
        out.append(r)
    return out

def data(P,L,R):
    return dict(gram=enc(P.H*P),left_moments=enc(P.H*L),right_moments=enc(P.H*R),left_norm=enc(L.H*L),right_norm=enc(R.H*R))

def main():
    # Relative slack on A=diag(1,0): ordinary positive slack can suffice,
    # kernel and kernel-cross obstructions cannot be repaired by any slack.
    A=[[1,0],[0,0]]
    a=relative_slack(A,[[-1,1],[1,2]],2)
    check(a["status"]=="certified" and Q(a["slack_bracket"][1])==Q(3,2),"Schur slack")
    check(relative_slack(A,[[0,0],[0,-1]],100)["status"]=="kernel_obstruction","kernel deficit")
    a=relative_slack(A,[[-1,[0,1]],[[0,-1],0]],100)
    check(a["status"]=="kernel_cross_obstruction" and Q(a["cross_form"])<0,"complex kernel coupling")
    check(relative_slack(A,[[-1,0],[0,0]],"1/2")["status"]=="outside_budget","finite rate cap")
    # Small physical drop mode vs an arbitrarily large irrelevant channel.
    # Actual represented heat model diag(1,.8), selected physical vector e2.
    P=s.eye(3);s0=s.Rational(4,5)
    L=s.Matrix([[0,0,0,10000],[1,s0,s0**2,0],[0,0,0,0]])
    R=s.Matrix([[0,10000],[1,0],[0,0]])
    r=adaptive(**data(P,L,R),labels=["giant","needed","unused"],left_channels=["l0","l1","l2","spectator"],right_channels=["r","spectator"],
               left_lags=[["l0"],["l1"],["l2"]],right_bank=["r"],q="7/10",cap="3/20")
    check(r["status"]=="certified" and r["selected"]==["needed"],"target selection ignores large unrelated tensor")
    check(Q(r["certified_q"])>=Q(4,5) and Q(r["certified_q"])<=Q(4,5)+Q(1,1000000),"relative heat rate")
    # Omit the required boundary direction: no candidate can improve the
    # failed witness, and the routine must not certify by fitting a rank.
    r2=adaptive(**data(P[:,[0,2]],L,R),labels=["giant","unused"],left_channels=["l0","l1","l2","spectator"],right_channels=["r","spectator"],
                left_lags=[["l0"],["l1"],["l2"]],right_bank=["r"],q="7/10",cap="3/20")
    check(r2["status"]=="candidate_span_cannot_improve_direction","candidate obstruction")
    # True complex two-source bank with a vacuum contribution. All selected
    # observations exact; reference rank singular (vacuum-only prep).
    P=s.eye(3);X=s.Matrix([[1,1],[s.I,0],[1,0]])
    T=s.diag(1,s.Rational(1,4),s.Rational(3,4))
    L=s.Matrix.hstack(X,T*X,T*T*X);R=X
    r=adaptive(**data(P,L,R),labels=["v","f","s"],left_channels=["x0","v0","x1","v1","x2","v2"],right_channels=["x","v"],
               left_lags=[["x0","v0"],["x1","v1"],["x2","v2"]],right_bank=["x","v"],q="1/2",cap="2/5")
    check(r["status"]=="certified" and Q(r["certified_q"])<1,"complex bank certified")
    check(s.Matrix(r["reference_lower"]).rank()==1,"vacuum is not assigned arbitrary positive drop")
    # Measured two-cube boundary bank, not a fitted transfer. Source labels
    # are diagnostic; they are not claimed to be actual physical returns.
    fs,Afaces,Bfaces,bd,W=fixture()
    basis={"one":ONE,"trace":term(fs[4]),"redundant":term(fs[4])}
    l=project(2,bd,Afaces,basis,{"trace":term(fs[5]),"trace2":term(fs[5],copies=2)},W)
    rr=project(2,bd,Bfaces,basis,{},W)
    r=adaptive(l["observed_gram"],l["observed_moments"],rr["observed_moments"],l["observed_norm"],rr["observed_norm"],
               l["labels"],l["channels"],rr["channels"],[["Z"],["trace"],["trace2"]],["Z"],"1/2","1/4")
    check(r["status"]=="certified" and "redundant" not in r["selected"],"actual weighted boundary adaptive diagnostic")
    # Full untruncated finite exponential law sign, not merely the
    # Taylor model: cutoff penalty is fixed by a basis-independent Z bound.
    def tr(k):return [dict(coefficient=1,words=[dict(edges=[1],closed=True)]*k)]
    W2=[dict(id="p",edges=[1],beta=1,cutoff=20)]
    basis2={"unit":ONE,"trace":tr(1),"square":tr(2)}
    a=project(2,[1],[],basis2,{"trace":tr(1),"square":tr(2)},W2)
    b=project(2,[1],[],basis2,{},W2)
    full=adaptive_blocks(a,b,[["Z"],["trace"],["square"]],["Z"],"1/2","1/4")
    check(full["status"]=="certified" and Q(full["total_cutoff_tail"])>0 and Q(full["certified_q"])==Q(1,2),"full finite exponential cutoff certificate")
    # Exact finite rank at every scale can still hide a vanishing physical
    # gap. Never infer a common margin from separate certified rates.
    for D in (4,20,100):
        s0=Q(1)-Q(1,D);q0=Q(1,2)
        x=relative_slack([[str(1-s0)]],[[str((q0-s0)*(1-s0))]],"1/4")
        check((x["status"]=="certified")== (s0<=Q(3,4)),"gapless sequence cap guard")
    print("weighted two-cube target selected",r["selected"],"quality",r["certified_q"])
    print("PASS adaptive boundary: Loewner gain replay, vacuum kernel/cross obstruction, target selection, complex bank, weighted cube and full-law cutoff")

if __name__=="__main__":main()
