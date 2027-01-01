"""Integral finite polynomial dual: actual rank-35 deck action, no dense monomial blowup."""
from pathlib import Path
from math import prod
import sys,json
import sympy as sp
from sympy.matrices.normalforms import hermite_normal_form, smith_normal_form
from sympy.polys.domains import ZZ
ROOT=Path(__file__).resolve().parents[4]
sys.path.insert(0,str(ROOT/"src"))
from pacland.h_polynomial_envelope import finite_coordinate_ring

def need(ok,msg):
    if not ok: raise ValueError(msg)

def main():
    data=json.loads((ROOT/"docs/research/H-INFINITY-DECK-INTEGRAL-ACTIONS.json").read_text())
    A=[sp.Matrix([[int(x) for x in row] for row in m]) for m in data["actions"]]
    need(len(A)==16 and A[0]==sp.eye(35),"deck identity")
    need(all(A[i]*A[j]==A[i^j] for i in range(16) for j in range(16)),"deck multiplication")
    points=[[int(x) for x in a] for a in A]
    r=finite_coordinate_ring(points,2,True)
    expected=[1]*11+[2]*3+[4]*2
    need(r["history"][1]["smith"]==expected,"degree 1 Smith")
    need(r["history"][2]["smith"]==[1]*16,"degree 2 Smith")
    need(len(r["selectors"])==16,"missing selector")
    need(all(sum(c*prod(p[j] for j in m) for m,c in f)==int(i==k)
             for i,f in enumerate(r["selectors"]) for k,p in enumerate(points)),"selector evaluation")
    need(all(len(m)<=2 for f in r["selectors"] for m,c in f),"selector degree")
    stored=json.loads((ROOT/"docs/research/H-GLN-DECK-SELECTORS-JAN02.json").read_text())
    need(len(stored["selectors"])==16 and max(abs(c) for f in stored["selectors"] for m,c in f)==6,
         "stored reduced selector coefficient bound")
    need(all(sum(c*prod(p[j] for j in m) for m,c in f)==int(i==k)
             for i,f in enumerate(stored["selectors"]) for k,p in enumerate(points)),"stored selector evaluation")
    # Independent dense linear HNF, then basis-products, no greedy monomial route.
    Y=sp.Matrix([[1]+p for p in points])
    H=hermite_normal_form(Y)
    S=smith_normal_form(H,domain=ZZ)
    need([abs(int(S[i,i])) for i in range(16)]==expected,"independent Smith")
    K=hermite_normal_form(sp.Matrix.hstack(*(H[:,i].multiply_elementwise(H[:,j])
                                            for i in range(16) for j in range(16))))
    need(K==sp.eye(16),"independent quadratic lattice")
    bad=finite_coordinate_ring(points[:15]+[points[0]],2,True)
    need(bad["history"][-1]["rank"]==15 and "selectors" not in bad,"duplicate-state negative control")
    print(json.dumps({"history":r["history"],"selector_nonzero_terms":[len(f) for f in r["selectors"]]}))
    print("PASS GLN deck ring: 256 products, integral Smith 128 to 1, 16 quadratic selectors, duplicate-state guard")
if __name__=="__main__": main()
