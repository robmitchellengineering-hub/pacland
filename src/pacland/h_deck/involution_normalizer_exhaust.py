"""Exact affine quadratic reduction of involutions in integral-lift fibers.
Run from PACLAND root. Requires integral_lift_cut.py.
"""
import json
import numpy as np
from .integral_lift_cut import *

I=flat([1<<i for i in range(35)])
def times(a,b): return flat(mul(rows(a),rows(b)))
def br(a,b): return times(a,b)^times(b,a)
def square(a):return times(a,a)

def solve(cols,target):
    """Solve column linear system over GF2, return one solution + kernel."""
    piv={};ker=[]
    for i,x in enumerate(cols):
        c=1<<i
        while x:
            k=x.bit_length()-1
            if k in piv:
                y,w=piv[k];x^=y;c^=w
            else:piv[k]=(x,c);break
        if not x:ker.append(c)
    x=target;c=0
    while x:
        k=x.bit_length()-1
        if k not in piv:return None,ker
        y,w=piv[k];x^=y;c^=w
    return c,ker

def blocks(p,B,H):
    rn=np.array(R,dtype=np.int64);tn=np.array(T,dtype=np.int64)
    maxB=max(abs(x) for b in B for x in b)
    assert 35**2*maxB*max(abs(int(x)) for x in rn.flat)*max(abs(int(x)) for x in tn.flat)<2**63
    cols=[]
    for b in B:
        y=tn@np.array(b,dtype=np.int64).reshape(35,35)@rn
        assert np.all(y%4==0)
        y=y//4
        cols.append(pack([y[i,j] for c in range(16) for i in range(st[pm(p,c)],st[pm(p,c)+1]) for j in range(st[c],st[c+1])]))
    return [combine(cols,h) for h in H]

def block_ok(p,x):
    bs=[];off=0
    for d in ds:
        bs.append([(x>>(off+d*i))&((1<<d)-1) for i in range(d)])
        off+=d*d
    return all(mul(bs[pm(p,c)],bs[c])==[1<<i for i in range(ds[c])] for c in range(16))

def cross_span(F):
    # Squares linear on coefficients modulo the span of polarization terms.
    return span(br(a,b) for i,a in enumerate(F) for b in F[:i])

def reduce_fiber(P,F):
    history=[]
    while True:
        C=cross_span(F)
        target=square(P)^I
        cols=[residual(br(P,a)^square(a),C) for a in F]
        off=residual(target,C)
        sol,ker=solve(cols,off)
        step={"dim":len(F),"cross_rank":len(C),"linear_rank":len(F)-len(ker),"consistent":sol is not None}
        history.append(step)
        if sol is None:return None,[],history
        newP=P^combine(F,sol);newF=[combine(F,c) for c in ker]
        assert len(span(newF))==len(newF)
        P,F=newP,newF
        if step["dim"]==len(F):return P,F,history

def normalizer_reduce(P,F,indices):
    """Necessary quadratic membership for P s P, valid for involutions."""
    result=[]
    def rem(x):
        c=sum(((x>>f)&1)<<i for i,f in enumerate(q["free"]))
        return x^combine(s,c)
    for index in indices:
        a=s[index];Ps=times(P,a);Fs=[times(b,a) for b in F]
        target=rem(times(Ps,P))
        cols=[rem(times(Ps,b)^times(Fs[i],P)^times(Fs[i],b)) for i,b in enumerate(F)]
        C=span(rem(times(Fs[i],F[j])^times(Fs[j],F[i])) for i in range(len(F)) for j in range(i))
        sol,ker=solve([residual(x,C) for x in cols],residual(target,C))
        result.append({"basis_index":index,"dim":len(F),"cross_rank":len(C),"linear_rank":len(F)-len(ker),"consistent":sol is not None})
        if sol is None:return None,[],result
        P=P^combine(F,sol);F=[combine(F,c) for c in ker]
    return P,F,result

def exhaust(P,F,p):
    """Every candidate in the final affine supersets, with exact full conditions."""
    assert len(F)<=16
    n=len(F)
    def rem(x):
        c=sum(((x>>f)&1)<<i for i,f in enumerate(q["free"]))
        return x^combine(s,c)
    def qvec(x):
        c=sum(((x>>f)&1)<<i for i,f in enumerate(q["free"]))
        return mv([pack(r) for r in q["Q"]],c)
    def polys(a,project):
        Ps=times(P,a);Fs=[times(b,a) for b in F]
        C=project(times(Ps,P))
        L=[project(times(Ps,b)^times(Fs[i],P)^times(Fs[i],b)) for i,b in enumerate(F)]
        Q=[[project(times(Fs[i],F[j])^times(Fs[j],F[i])) for j in range(i)] for i in range(n)]
        return C,L,Q
    def evaluate(poly,m):
        C,L,Q=poly
        while m:
            i=m.bit_length()-1;m^=1<<i;C^=L[i]
            x=m
            while x:
                b=x&-x;C^=Q[i][b.bit_length()-1];x^=b
        return C
    total=1<<n
    pol=polys(I,lambda x:x)
    active=[m for m in range(total) if evaluate(pol,m)==I]
    square_count=len(active)
    filter_counts=[]
    for i,a in enumerate(s):
        if not active:break
        before=len(active)
        if before<=8:
            active=[m for m in active if rem(times(times(P^combine(F,m),a),P^combine(F,m)))==0]
        else:
            pol=polys(a,rem)
            active=[m for m in active if evaluate(pol,m)==0]
        if len(active)!=before:filter_counts.append([i,len(active)])
    # Full membership and involution checked. Now test both quotient targets.
    targets={}
    for name,filename,key in [('fixed_section','prime-observations/bockstein-fixed-section.json','generators'),('tensor_quotient','H-TENSOR-COHERENT-QUOTIENT-DEC30.json','originalCoordinateGenerators')]:
        rec=next(y for y in read(filename)[key] if tuple(y['permutation'])==tuple(p))
        targets[name]=[pack(r) for r in rec['matrix']]
    matched={k:active.copy() for k in targets}
    for a in s:
        if not any(matched.values()):break
        pol=polys(a,qvec);v=qvec(a)
        for name,M in targets.items():
            want=mv(M,v)
            matched[name]=[m for m in matched[name] if evaluate(pol,m)==want]
    examples={name:(rows(P^combine(F,ms[0])) if ms else None) for name,ms in matched.items()}
    # Independently reconjugate one survivor and check the full 210-element basis.
    if active:
        witness=P^combine(F,active[0]);assert square(witness)==I and audit(witness)['fail']==0
    return {"enumerated":total,"involutions":square_count,"normalizers":len(active),"filter_counts":filter_counts,"quotient_matches":{k:len(v) for k,v in matched.items()},"quotient_examples":examples,"normalizer_example":rows(P^combine(F,active[0])) if active else None}

def run(p):
    B,bits,steps=saturated(p)
    H=rels([signature(x) for x in bits]); reduced=[combine(bits,c) for c in H]
    bc=blocks(p,B,H)
    bp=list(span(bc).values())
    F=[combine(reduced,c) for c in rels(bc)]
    assert len(F)==66
    # Product-three vanishes for integral reductions with even character blocks,
    # from R (2X)(2Y)(2Z) R^-1 = 2 R XYZ T. Check the stronger computational form:
    prod=span(times(a,b) for a in F for b in F)
    assert all(times(a,b)==0 and times(b,a)==0 for a in prod.values() for b in F)
    out=[]
    for j in range(1<<len(bp)):
        x=combine(bp,j)
        if not block_ok(p,x):continue
        c,_=solve(bc,x);assert c is not None
        P=combine(reduced,c)
        assert inverse(rows(P)) is not None
        P1,F1,hist=reduce_fiber(P,F)
        item={"pattern":str(x),"history":hist,"surviving_dim":None if P1 is None else len(F1)}
        if P1 is not None:
            rng=Random(20261230);count=0;example=None
            for k in range(128):
                z=P1^combine(F1,rng.getrandbits(len(F1)))
                if square(z)==I:
                    count+=1
                    if example is None:example={"rows":rows(z),"normalizer":audit(z)}
            item.update({"involution_samples":count,"example":example})
            P2,F2,nh=normalizer_reduce(P1,F1,[1,2,3,4,5,6,7,8,9,10,20,30,40,50,60,70,80,90,100,110,120,130,140,150,160,170,180,190,200,209])
            item.update({"normalizer_history":nh,"normalizer_surviving_dim":None if P2 is None else len(F2)})
            if P2 is not None:item["exhaustion"]=exhaust(P2,F2,p)
        out.append(item)
    assert len(out)==4
    return {"p":p,"fiber_dim":len(F),"product_span_dim":len(prod),"branches":out}
if __name__=="__main__":
    print(json.dumps([run(p) for p in [(1,0,2,3),(0,2,1,3),(0,1,3,2)]],indent=2))
