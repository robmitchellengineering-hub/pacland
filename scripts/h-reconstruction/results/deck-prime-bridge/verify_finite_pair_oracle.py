"""Explicit independent-slice finite Wilson source bank, no fabricated continuum input."""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parents[4]/"src"))
from fractions import Fraction as Q
from pacland.h_wilson_occupations import FinitePairOracle
from pacland.h_heat_moments import audit

def check(x,msg):
    if not x:raise ArithmeticError(msg)

def fixture():
    faces=[dict(id=str(j),edges=[j+1],beta=1,cutoff=4) for j in range(3)]
    pairs=[]
    for n in range(3):
        for a in ("one","trace"):
            for b in ("one","trace"):
                words=[]
                if a=="trace":words.append(dict(edges=[1],closed=True))
                if b=="trace":words.append(dict(edges=[n+1],closed=True))
                pairs.append(dict(left=a,right=b,lag=n,terms=[dict(coefficient=1,words=words)]))
    return FinitePairOracle(2,faces,pairs,marks=["0","1"])

def main():
    oracle=fixture()
    mu=oracle("one","trace",0)
    r2=oracle("trace","trace",0)
    check(r2>mu**2,"nonconstant actual finite Wilson reading")
    for n in (1,2):
        check(oracle("trace","trace",n)==mu**2,"exact independent slices, same law")
    preps=[(["one"],[1]),(["trace","one"],[2,-1])]
    raw=[]
    for lag in range(3):
        raw.append([[str(sum(Q(c)*Q(d)*oracle(x,y,lag) for x,c in zip(a,ca) for y,d in zip(b,cb)))
                     for b,cb in preps] for a,ca in preps])
    q="1/2"
    exact=audit(raw,q,depth=0,error=0)
    check(exact["status"]=="finite_bank_pass","truncated finite heat bank")
    errs=oracle.bank_errors(preps,3)
    check(all(Q(e)>0 for e in errs),"propagated source coefficient error")
    tested=audit(raw,q,depth=0,error=errs)
    check(tested["status"]!="flat_bank_rate_certificate","uncertainty guard")
    # Optional run with Mac r4 source when supplied by the caller. This
    # regression itself remains independent of that integration branch.
    if len(sys.argv)>1:
        import importlib.util
        spec=importlib.util.spec_from_file_location("mac_bridge",sys.argv[1]);mod=importlib.util.module_from_spec(spec);spec.loader.exec_module(mod)
        got=mod.heat_moments_input(preps,oracle,q,0,error=errs)
        check(got["error"]==errs,"Mac error handoff")
        check([[[str(Q(x)) for x in row] for row in mat] for mat in got["returns"]]==raw,"Mac pair callback matches")
        check(mod.run_heat_moments(preps,oracle,q,0,error=errs)==tested,"Mac audit matches")
        print("Mac r4 injected callback and error propagation PASS")
    print("PASS finite Wilson pair oracle: common-normalized matrix bank, coefficient-weighted errors, no synthesized pairWord")
if __name__=="__main__":main()
