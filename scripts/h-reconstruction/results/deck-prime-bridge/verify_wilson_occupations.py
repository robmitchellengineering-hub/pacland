"""Exact weighted Taylor and centered derivative regression."""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parents[4]/"src"))
from fractions import Fraction as Q
from itertools import product
from math import factorial,comb
import sympy as s
from pacland.h_character_channels import moment
from pacland.h_intertwiners import su
from pacland.h_wilson_occupations import compile,poisson_tail,occupation_tail
from verify_spin_network import stack
from verify_coupled_wilson_jets import build

def check(x,msg):
    if not x:raise ArithmeticError(msg)

def term(edges,coef=1,closed=True,boundary=None):
    return dict(coefficient=coef,words=[dict(edges=edges,closed=closed)],boundary=boundary or [])

def main():
    # The high-order character algorithm is independent of the tensor
    # nullspace. Compare to the completed exact projector at feasible sizes.
    count=0
    for n in (2,3,4,5):
        for p,q in ((0,0),(1,1),(2,2),(3,0),(4,0),(5,0),(3,3),(4,1),(2,0),(0,4)):
            r=moment(n,p,q)["invariant_dimension"]
            if p+q and n**(p+q)<=100000:
                check(r==su(n,[1]*p+[-1]*q)["invariant_dimension"],"determinant-shift rank")
                count+=1
    for m in (20,50,100):
        check(moment(2,m,m)["invariant_dimension"]==comb(2*m,m)//(m+1),"large SU2 Catalan")
    check(moment(3,50,50)["partitions_visited"]==234,"SU3 high-order partitions")
    # Exact local actual shifted Wilson polynomial on two adjacent cubes.
    fs=stack(2);del fs[10]
    faces=[dict(id=str(i),edges=f["edges"],beta=1,cutoff=2 if i==4 else 1) for i,f in enumerate(fs)]
    r=compile(2,faces,{"traceA":[term(fs[5]["edges"])]},marks=["4","5","10"])
    check(r["partition_stats"]==dict(theoretical=3072,center_survivors=6,nonzero=6,sectors=4),"center pruning")
    check(r["numerator_stats"]["traceA"][0]["center_survivors"]==6,"insertion center pruning")
    check(r["normalized"]["traceA"][4]=="25039994880/7945088693686763641","known response")
    # Independent symbolic rational derivatives: the prior direct network
    # term enumerator uses uncentered raw derivatives, whose common scalar
    # must cancel in the normalized result.
    t,z=build();_,a=build(5)
    Z=s.expand(sum(f for *_,f in z));N=s.expand(sum(f for *_,f in a))
    for m,value in enumerate(r["normalized"]["traceA"]):
        expr=N/Z
        for j,x in enumerate(t):
            if m&(1<<j):expr=s.diff(expr,x)
        check(expr.subs(dict.fromkeys(t,0))==s.Rational(value),"normalized derivative replay")
    print("two-cube center sectors",r["partition_stats"],"visits",r["total_center_visits"])
    # Composite center Z/4 (not GF(4)). Defining real character mixture:
    # independent Taylor evaluation via character moments at one Haar face.
    for n in (3,4):
        k=4;b=Q(3,2)
        face=[dict(id="p",edges=[1],beta=str(b),cutoff=k)]
        a=compile(n,face,{"trace":[term([1])]},marks=["p"])
        def sums(extra):
            out=Q(0);der=Q(0)
            for p in range(k+1):
                for q in range(k-p+1):
                    for r in range(k-p-q+1):
                        w=b**(p+q+r)/(factorial(p)*factorial(q)*factorial(r)*2**(p+q))
                        h=Q(moment(n,p+extra,q)["normalized_moment"])
                        out+=w*h;der+=(p+q+r-2*b)*w*h
            return out,der
        check(list(map(Q,a["raw_denominator"]))==list(sums(0)),"character shifted partition")
        check(list(map(Q,a["raw_numerators"]["trace"]))==list(sums(1)),"complex center source")
    # Two independent Haar faces: marked spectator derivative cancels after
    # common normalization, before any absolute coefficient bounds.
    faces=[dict(id="a",edges=[1],beta=1,cutoff=6),dict(id="b",edges=[2],beta=2,cutoff=5)]
    r=compile(2,faces,{"f":[term([1])]},marks=["a","b"])
    check(r["normalized"]["f"][2:]==["0","0"] and "b" in r["inactive"]["f"],"spectator exact")
    check(r["factorized_components"]>0,"component factorization")
    # Same trace expressed as open fixed matrix element. Gauge conjugation
    # symmetry yields equal normalized diagonal entry.
    f=[dict(id="p",edges=[1],beta=1,cutoff=4)]
    rr=compile(2,f,{"trace":[term([1])],"entry":[term([1],closed=False,boundary=[dict(word=0,corner=0,value=0),dict(word=0,corner=1,value=0)])]})
    check(rr["normalized"]["trace"]==rr["normalized"]["entry"],"boundary adapter")
    # Rigorous finite-cutoff uncertainty: compare a lower-cutoff answer
    # to a second much higher cutoff WITH its certified remaining tail.
    for n,b,k,hi in ((2,10,40,80),(3,2,10,26)):
        f=lambda K:[dict(id="p",edges=[1],beta=str(b),cutoff=K)]
        lo=compile(n,f(k),{"trace":[term([1])]},marks=["p"])
        high=compile(n,f(hi),{"trace":[term([1])]},marks=["p"])
        for j in (0,1):
            err=Q(lo["full_law_derivative_errors"]["trace"][j])+Q(high["full_law_derivative_errors"]["trace"][j])
            check(abs(Q(lo["normalized"]["trace"][j])-Q(high["normalized"]["trace"][j]))<=err,"certified cutoff comparison")
        check(Q(high["total_occupation_tail"])<Q(lo["total_occupation_tail"]),"tail improves")
    # Overlapping local weights on the same Haar holonomy, rather than
    # independent spectators: mixed normalized derivatives are nonzero.
    def joint(K):
        faces=[dict(id="a",edges=[1],beta=2,cutoff=K),dict(id="b",edges=[1],beta=3,cutoff=K)]
        obs={"R0":[term([1])],"R1":[term([1],coef="1/2")],"R2":[term([1],coef="1/4")]}
        return compile(2,faces,obs,marks=["a","b"],q="1/2",returns=["R0","R1","R2"])
    lo=joint(16);hi=joint(32)
    check(Q(hi["normalized"]["R0"][3])!=0,"coupled mixed derivative")
    for m in range(4):
        diff=abs(Q(lo["signed_defect"][m])-Q(hi["signed_defect"][m]))
        err=Q(lo["signed_defect_errors"][m])+Q(hi["signed_defect_errors"][m])
        check(diff<=err,"signed common-normalizer derivative cutoff")
    for lam,K in ((Q(2),12),(Q(40),90),(Q(0),0)):
        a=poisson_tail(lam,K);check(0<=a<=1,"tail probability range")
        check(a==min(Q(lam)**r*Q(factorial(K+1-r),factorial(K+1)) for r in range(K+2)),"factorial Markov minimization")
    out=occupation_tail("20",80,100,"2")
    check(2**out["threshold"]>=1764*(8+3*2),"animal threshold")
    print("rank comparisons",count)
    print("PASS Wilson occupations: determinant shifts, composite center, exact six-channel cube jets, boundary/spectator, rational cutoff and centered derivative bounds")

if __name__=="__main__":main()
