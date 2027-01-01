"""Exact differential controls; no lattice scale extrapolation."""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parents[4]/"src"))
import sympy as s
from pacland.h_normalized_jets import normalize
Q=s.Rational

def check(b,msg):
    if not b: raise ArithmeticError(msg)

def main():
    # Same polynomial SU(2) ring as PRIME-GATE-CANCELLATION-JAN01. The
    # transfer beta dependence is derived before truncating: w=1+beta(1+x.y).
    # Three independent bond coupling derivatives at beta=1.
    marks=[0,2,5]; names=list(map(str,marks))
    t=s.symbols("a b c")
    def transfer(beta,insert):
        if not insert:
            return s.diag(1+beta,*([beta/4]*4))
        M=s.zeros(5);M[0,1]=(1+beta)/4;M[1,0]=beta/4
        return M
    def trace(derivative,lag=None,symbolic=False):
        M=s.eye(5)
        for j in range(8):
            ins=lag is not None and j in (0,lag)
            if symbolic and j in marks:
                B=transfer(1+t[marks.index(j)],ins)
            elif j in marks and derivative&(1<<marks.index(j)):
                B=transfer(Q(2),ins)-transfer(Q(1),ins)
            else: B=transfer(Q(1),ins)
            M=M*B
        return s.expand(s.trace(M))
    z=[trace(m) for m in range(8)]
    ns={f"R{j-1}":[trace(m,j) for m in range(8)] for j in (1,2,3)}
    r=normalize(names,list(map(str,z)),{k:list(map(str,v)) for k,v in ns.items()},q="1/8",returns=["R0","R1","R2"])
    Z=trace(0,symbolic=True)
    syms=[trace(0,j,symbolic=True)/Z for j in (1,2,3)]
    syms.append(Q(1,8)*syms[0]-Q(9,8)*syms[1]+syms[2])
    values=[r["normalized"][f"R{j}"] for j in range(3)]+[r["signed_defect"]]
    for expr,out in zip(syms,values):
        for mask in range(8):
            d=expr
            for j,x in enumerate(t):
                if mask&(1<<j):d=s.diff(d,x)
            check(Q(out[mask])==d.subs(dict.fromkeys(t,0)),
                  "independent symbolic derivative")
    # Add a completely factorized spectator coupling to the SAME law and
    # raw numerators. Its nonzero raw derivatives must cancel after division.
    zs=z+[3*a for a in z]
    n2={k:list(map(str,v+[3*a for a in v])) for k,v in ns.items()}
    r2=normalize(names+["spectator"],list(map(str,zs)),n2,q="1/8",returns=["R0","R1","R2"])
    check(all(v[8:]==["0"]*8 and v[:8]==r["normalized"][k]
              for k,v in r2["normalized"].items()),"spectator cancellation")
    check(r2["signed_defect"][8:]==["0"]*8 and "spectator" in r2["defect_inactive"],
          "defect spectator")
    # Change one raw numerator derivative: spectator cancellation must break.
    n2["R0"][9]=str(Q(n2["R0"][9])+1)
    r3=normalize(names+["spectator"],list(map(str,zs)),n2,q="1/8",returns=["R0","R1","R2"])
    check("spectator" not in r3["defect_inactive"],"mutation sensitivity")
    print("PASS normalized jets: 32 symbolic coupled-ring derivatives, exact spectator cancellation, mutated control")
if __name__=="__main__":main()
