"""Exact interacting local Wilson polynomial on TWO adjacent cubes."""
from pathlib import Path
import sys
sys.path.insert(0,str(Path(__file__).resolve().parents[4]/"src"))
from itertools import product
from fractions import Fraction as Q
from collections import Counter
from math import prod
import sympy as s
from verify_spin_network import stack
from pacland.h_spin_network import contract
from pacland.h_normalized_jets import normalize

def check(v,msg):
    if not v:raise ArithmeticError(msg)

def build(source=None):
    faces=stack(2)
    del faces[10] # duplicate shared base face, leaving eleven distinct faces
    shared=4
    marked=[4,5,10] # shared face and two opposite faces
    t=s.symbols("a b c")
    betas=[s.S.One]*11
    for j,k in enumerate(marked):betas[k]=1+t[j]
    weights=[[1+b,b] for b in betas]
    b=betas[shared]
    weights[shared]=[1+b+b*b/2,b+b*b,b*b/2]
    terms=[]
    for powers in product(*(range(len(w)) for w in weights)):
        exp=list(powers)
        if source is not None:exp[source]+=1
        parity=Counter(abs(e) for i,f in enumerate(faces) if exp[i]%2 for e in f["edges"])
        if any(k%2 for k in parity.values()):continue
        words=[f for i,f in enumerate(faces) for _ in range(exp[i])]
        r=contract(2,words) if words else dict(value="1",higher_valence_edges=0)
        coeff=s.Rational(r["value"])
        terms.append((powers,coeff,r["higher_valence_edges"],coeff*prod(weights[i][k] for i,k in enumerate(powers))))
    return t,terms

def main():
    t,z=build()
    _,a=build(5)
    check(len(z)==len(a)==6,"surface parity screening")
    zc=sorted((sum(p),p[4],v) for p,v,_,_ in z)
    expected=sorted([(0,0,s.S.One),(2,2,s.Rational(1,4)),(6,1,s.Rational(1,1024)),
                     (6,1,s.Rational(1,1024)),(10,0,s.Rational(1,262144)),
                     (12,2,s.Rational(1,524288))])
    check(zc==expected,"independent two-cube surface coefficients")
    Z=s.expand(sum(f for *_,f in z));N=s.expand(sum(f for *_,f in a))
    base=dict.fromkeys(t,0)
    def jet(expr):
        out=[]
        for mask in range(8):
            d=expr
            for j,x in enumerate(t):
                if mask&(1<<j):d=s.diff(d,x)
            out.append(str(d.subs(base)))
        return out
    r=normalize(["shared","oppositeA","oppositeB"],jet(Z),{"traceA":jet(N)})
    check(r["normalized"]["traceA"]==jet(N/Z),"higher-valence normalized derivative")
    # Perturb only the doubly occupied closed-sheet coefficient to the product
    # of the separate cube coefficients. Both raw denominator and resulting
    # normalized response must change.
    Zfake=Z-next(f/2 for p,v,h,f in z if sum(p)==12)
    check(Z.subs(base)!=Zfake.subs(base) and jet(N/Z)!=jet(N/Zfake),"factorization mutation")
    print("two-cube Taylor terms",zc)
    print("opposite-B response of traceA =",r["normalized"]["traceA"][4])
    print("PASS coupled Wilson jets: 3072 candidates -> 6 terms each, exact higher-valence Taylor channel and 8 normalized derivatives")

if __name__=="__main__":main()
