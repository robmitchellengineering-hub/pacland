"""Exact independent controls; run under python -O, no assert-based verdicts."""
from collections import deque
from fractions import Fraction
from itertools import product
from pathlib import Path
import json
import sys
ROOT=Path(__file__).resolve().parents[4]
sys.path.insert(0,str(ROOT/"src"))
from pacland.h_polynomial_envelope import envelope, integral_envelope

def need(ok,message):
    if not ok: raise ValueError(message)

def actual():
    source=Path(__file__).resolve().parents[1]/"class2-quotient"/"PACLAND-recovered-presentations.json"
    item=next(x for x in json.loads(source.read_text()) if x["index"]==0)
    labels=item["generators"]
    # Exact archived maps A,S,T, from finite_bank_ambiguity.py; do not infer maps from samples.
    A=(1,1,None,1,0,None,1,1,None,1,None,None,1,2,1,None,1,None,1,None,None,1,None,2,1)
    S,T={6,16,27},{5,7,25}
    B=[0 if i in S else 1 if i in T else None for i in labels]
    pair={i:tuple((1,0) if a is None else (-1,a) for a in (x,y))
          for i,x,y in zip(labels,A,B)}
    def mul(x,y,p=None):
        t=tuple((a*c,a*d+b) for (a,b),(c,d) in zip(x,y))
        return t if p is None else tuple((a%p,b%p) for a,b in t)
    ident=((1,0),(1,0))
    def word(w):
        z=ident
        for i in w:
            if abs(i) in pair: z=mul(z,pair[abs(i)]) # all generators involutions
        return z
    need(all(word(w)==ident for w in item["words"]),"actual relators")
    need(word([1,6,1,6])==((1,2),(1,0)),"A translation")
    need(word([5,6,5,16])==((1,0),(1,2)),"B translation")
    need(word([1])==((-1,1),(1,0)) and word([7])==((1,0),(-1,1)),"independent reflection signs")
    need(word([1,6,7])==((1,1),(1,-1)),"diagonal translation")
    need(all((a+b-(s==-1)-(t==-1))%2==0 for ((s,a),(t,b)) in pair.values()),"integral parity character")
    mats={str(i):[[[a,b],[0,1]] for a,b in z] for i,z in pair.items()}
    return mats,pair,mul,ident

def evalrow(state,monomials,p=None):
    x=[v for a,b in state for v in (a,b,0,1)]
    from math import prod
    return [prod(x[i] for i in t) if p is None else prod(x[i] for i in t)%p for t in monomials]

def rank_mod(rows,p):
    # Independent column-first elimination of the explicitly enumerated image.
    rows=[list(r) for r in rows]; k=0
    for j in range(len(rows[0])):
        i=next((i for i in range(k,len(rows)) if rows[i][j]%p),None)
        if i is None: continue
        rows[k],rows[i]=rows[i],rows[k]
        inv=pow(rows[k][j]%p,-1,p)
        for i in range(k+1,len(rows)):
            c=rows[i][j]*inv%p
            if c: rows[i]=[(x-c*y)%p for x,y in zip(rows[i],rows[k])]
        k+=1
        if k==len(rows): break
    return k

def check_relations(result,states,p=None):
    for st in states:
        row=evalrow(st,result["monomials"],p)
        for rel in result["relations"]:
            v=sum(Fraction(a)*row[i] for i,a in rel)
            need(v==0 if p is None else v%p==0,"bad vanishing relation")

def main():
    mats,pair,mul,ident=actual()
    out={}
    for d in range(4):
        r=envelope(mats,d)
        # Normal forms s^i t^j a^k b^l, i,j in {0,1}; total degree<=d.
        expect=sum((d-i-j+1)*(d-i-j+2)//2 for i,j in product(range(2),repeat=2) if i+j<=d)
        need(r["rank"]==expect,"rational product Hilbert function")
        check_relations(r,[((s,a),(t,b)) for s,t in product((-1,1),repeat=2)
                           for a,b in product(range(-2,3),repeat=2)])
        out[f"Q:d{d}"]=[r["rank"],r["deficit"],r["closure_checks"]]
    for p in (2,3,5):
        seen={ident}; q=deque([ident])
        while q:
            x=q.popleft()
            for g in pair.values():
                y=mul(x,g,p)
                if y not in seen: seen.add(y); q.append(y)
        for d in (1,2,3):
            r=envelope(mats,d,p)
            need(r["rank"]==rank_mod([evalrow(x,r["monomials"],p) for x in seen],p),"explicit finite image rank")
            check_relations(r,seen,p)
            out[f"F{p}:d{d}"]=[r["rank"],r["deficit"],len(seen)]
    for modulus,expected in [(4,32),(8,128),(16,512)]:
        seen={ident}; q=deque([ident])
        while q:
            x=q.popleft()
            for g in pair.values():
                y=mul(x,g,modulus)
                if y not in seen: seen.add(y); q.append(y)
        need(len(seen)==expected,"dyadic index-two image")
        need(all((a+b-(s==modulus-1)-(t==modulus-1))%2==0
                 for ((s,a),(t,b)) in seen),"dyadic parity")
        out[f"mod{modulus}:joint_image"]=len(seen)
    import sympy as sp
    from sympy.matrices.normalforms import hermite_normal_form
    for d,expected in [(1,[1,1,1,2,4]),(2,[1,1,1,1,2,2,2,2,2,4,4,8,16])]:
        r=integral_envelope(mats,d)
        # Independent Newton-grid basis for every integer translation in each sign coset.
        # Degree <= d in both lattice coordinates; integer binomial interpolation.
        states=[((s,k+(s==-1)),(t,-k+2*l+(t==-1)))
                for s,t in product((-1,1),repeat=2) for k,l in product(range(d+1),repeat=2)]
        H=hermite_normal_form(sp.Matrix([evalrow(st,r["monomials"]) for st in states]).T)
        need(H==sp.Matrix(r["column_hnf"]),"integral HNF versus Newton-grid lattice")
        need(r["smith"]==expected,"integral elementary divisors")
        out[f"Z:d{d}"]=[r["rank"],r["smith"],r["saturation_index"]]
    # A missing independent generator causes a strictly smaller rank: not a vacuous check.
    changed={k:v for k,v in mats.items() if k=="1"}
    need(envelope(changed,2)["rank"]<envelope(mats,2)["rank"],"missing-channel mutation")
    try:
        envelope({"bad":[[[0,0],[0,0]]]},1)
    except ValueError: pass
    else: raise ValueError("singular input accepted")
    print(json.dumps(out,sort_keys=True)); print("PASS: actual H relators, rational Hilbert ranks, explicit finite image ranks, held-out relations, integer HNF, mutation")
if __name__=="__main__": main()
