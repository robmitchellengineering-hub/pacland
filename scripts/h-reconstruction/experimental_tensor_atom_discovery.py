#!/usr/bin/env python3
"""Find low-cost character atoms via intersections of contraction kernels.
Randomized candidate generation; deterministic direct-sum and optimality
certificate. Falls back/refuses when geometry does not certify the claim.
"""
import json,random
from time import perf_counter
import experimental_representation_discovery as M
from experimental_representation_discovery import Linear,Group,check,bits,apply,dot,character_cost,hidden_group

def fast_basis(vs):
    out=[];p={}
    for v in vs:
        x=v
        while x and x.bit_length()-1 in p:x^=p[x.bit_length()-1]
        if x:p[x.bit_length()-1]=x;out.append(v)
    return out
# Equivalent incremental basis implementation for pilot 5's decoder.
M.basis=fast_basis

def null_rows(rows,m):
    p={}
    for x in rows:
        while x and x.bit_length()-1 in p:x^=p[x.bit_length()-1]
        if x:p[x.bit_length()-1]=x
    out=[]
    for j in range(m):
        if j in p:continue
        x=1<<j
        for k in sorted(p):
            if dot(x,p[k]):x^=1<<k
        out.append(x)
    return out

def canon(vs):
    # canonical reduced basis for deduplication.
    p={}
    for v in vs:
        while v and v.bit_length()-1 in p:v^=p[v.bit_length()-1]
        if v:p[v.bit_length()-1]=v
    for k in sorted(p):
        for j in sorted(p):
            if j>k and p[j]>>k&1:p[j]^=p[k]
    return tuple(p[i] for i in sorted(p))

def intersect(U,V):
    K=Linear(list(U)+list(V)).kernel
    return canon(apply(U,k&((1<<len(U))-1)) for k in K)

def inside(U,L):
    return all(in_span(u,L) for u in U)
def in_span(x,L):
    while x:
        i=x.bit_length()-1
        if i not in L.p:return False
        x^=L.p[i][0]
    return True

def isolate(spaces,m):
    spaces=sorted(spaces,key=lambda u:(len(u),u))
    atoms=[]
    while len(atoms)<m:
        L=Linear(atoms)
        U=next((u for u in spaces if not inside(u,L)),())
        if not U:break
        while len(U)>1:
            for V in spaces:
                if len(V)==1:continue
                X=intersect(U,V)
                if 0<len(X)<len(U) and not inside(X,L):
                    U=X;break
            else:return atoms
        atoms.append(U[0])
    return atoms

def certificate(G,ls):
    if len(ls)!=G.m or Linear(ls).rank!=G.m:return None
    costs=[character_cost(G,l) for l in ls]
    # Direct-sum condition implies that the joint radical is zero and
    # V -> sum V/R_i is invertible. Check both, not only rank sum.
    if sum(r for _,r,_ in costs)!=G.n or any(d for _,_,d in costs):return None
    if Linear([r for l in ls for r in M.alternating_rows(G,l)]).rank!=G.n:return None
    return dict(degree=sum(c for c,_,_ in costs),ranks=sorted(r for _,r,_ in costs))

def discover(G,seed,max_samples=2048):
    rng=random.Random(seed)
    # b(e_i,e_j) stored as W bit vectors; vector contraction directly.
    B=[[0 if i==j else G.b[min(i,j),max(i,j)] for j in range(G.n)] for i in range(G.n)]
    spaces=set();samples=0;atoms=[]
    for goal in (16,32,64,128,256,512,1024,2048):
        goal=min(goal,max_samples)
        for _ in range(samples,goal):
            v=rng.getrandbits(G.n);rows=[0]*G.n
            for i in bits(v):
                rows=[a^b for a,b in zip(rows,B[i])]
            U=canon(null_rows(rows,G.m))
            if U:spaces.add(U)
        samples=goal
        atoms=isolate(spaces,G.m)
        cert=certificate(G,atoms)
        if cert:return atoms,cert,samples,len(spaces)
        if samples==max_samples:break
    return atoms,None,samples,len(spaces)

def run(dims,seed,exhaustive=False,roundtrips=16):
    G,*_=hidden_group(dims,seed)
    t=perf_counter();ls,cert,samples,spaces=discover(G,seed+1);sec=perf_counter()-t
    check(cert is not None,"no direct-sum certificate within budget")
    baseline=None
    if exhaustive:
        t=perf_counter();old,cost,_=M.discover(G);dt=perf_counter()-t
        check(cost==cert["degree"] and set(old)==set(ls),"exhaustive optimum disagreement")
        baseline=dict(degree=cost,seconds=round(dt,4),candidates=2**G.m-1)
    t=perf_counter();D=[M.Detector(G,l) for l in ls];J=M.Joint(G,D);compile_sec=perf_counter()-t
    rng=random.Random(seed+2);d=G.n+G.m
    points=list(range(1<<d)) if d<=10 else [rng.getrandbits(d) for _ in range(roundtrips)]
    for a in points:
        check(J.decode(J.encode(a))==a,"reverse translation")
        b=rng.getrandbits(d)
        sig=J.encode(G.mul(a,b));pa=J.encode(a);pb=J.encode(b)
        check(sig==tuple(x.T.mul(y,z) for x,y,z in zip(D,pa,pb)),"joint product transfer")
    print(json.dumps(dict(n=G.n,m=G.m,group_bits=d,candidate_space=2**G.m-1,
        contraction_samples=samples,distinct_subspaces=spaces,degree=cert["degree"],
        ranks=cert["ranks"],discovery_s=round(sec,4),decoder_compile_s=round(compile_sec,4),
        exact_compare=baseline,roundtrips=len(points)),sort_keys=True),flush=True)

def negative():
    # Same coupled 64-element fixture as previous pilot; no certificate
    # permitting direct-sum optimum. Exact method still works.
    n=4;m=2;b={(i,j):0 for i in range(n) for j in range(i+1,n)}
    b[0,1]=1;b[2,3]=2;b[0,2]=3
    G=Group(n,m,[2,0,1,0],b)
    ls,cert,samples,spaces=discover(G,72,max_samples=128)
    check(cert is None,"invalid direct-sum certificate")
    _,cost,_=M.discover(G)
    print(json.dumps(dict(negative="coupled",direct_sum_rejected=True,
        samples=samples,exact_fallback_degree=cost)),flush=True)

if __name__=="__main__":
    run([2,2],71,True)
    run([2,4,6]*4,73,True,32)
    run([2,4,6]*12,74,False,16)
    negative()
