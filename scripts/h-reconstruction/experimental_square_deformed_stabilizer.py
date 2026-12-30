#!/usr/bin/env python3
"""Square-deformed indecomposable rectangular tensor, one-sided nilpotent
linear constraint. Recover full stabilizer by module units and a point stabilizer.
No search over large GL; exact bounded external-to-method enumeration on 4 bits.
"""
import json,random,math
from collections import Counter
from time import perf_counter
from experimental_representation_discovery import Group,Linear,apply,bits,check,scramble
from experimental_tensor_atom_discovery import fast_basis
from experimental_rectangular_stabilizer import adjoint,outer,gl_order,Stabilizer,Reject,marked_isomorphism
from experimental_coupled_centroid import tensor_isos,gl

def ident(n):return [1<<i for i in range(n)]
def compose(A,B):return [apply(A,x) for x in B]
def xor(A,B):return [x^y for x,y in zip(A,B)]
def fixture(lengths,q,seed,bad=False):
    p=sum(lengths);n=p+q;m=p*q;rng=random.Random(seed)
    N=[0]*p;offset=0
    for s in lengths:
        for i in range(offset,offset+s-1):N[i]=1<<(i+1)
        offset+=s
    V=scramble(n,rng);W=scramble(m,rng);mask=(1<<p)-1
    a=rng.randrange(1,1<<q)
    def sq(v):
        x,y=v&mask,v>>p
        z=outer(x,y,q)^outer(apply(N,x),a,q)
        if bad:z^=outer(x,1 if a!=1 else 2,q)
        return z
    def br(x,y):return outer(x&mask,y>>p,q)^outer(y&mask,x>>p,q)
    return Group(n,m,[apply(W,sq(v)) for v in V],
       {(i,j):apply(W,br(V[i],V[j])) for i in range(n) for j in range(i+1,n)})

def recover(G):
    n,m=G.n,G.m;K=adjoint(G)
    if len(K)!=2:raise Reject("adjoint not rectangular")
    I=ident(n);mask=(1<<n)-1
    for z in (K[0],K[1],K[0]^K[1]):
        X=[(z>>(n*i))&mask for i in range(n)]
        Y=[(z>>(n*n+n*i))&mask for i in range(n)]
        if X==I or not any(X) or compose(X,X)!=X or xor(X,Y)!=I:continue
        P,Q=fast_basis(X),fast_basis(Y)
        if len(P)<2 or len(Q)<2 or Linear(P+Q).rank!=n or len(P)*len(Q)!=m:continue
        if any(G.bracket(x,y) for U in (P,Q) for x in U for y in U):continue
        if not any(G.square(x) for x in P) or any(G.square(x) for x in Q):continue
        Z=[G.bracket(x,y) for x in P for y in Q]
        M=Linear(Z)
        if M.rank!=m:continue
        p,q=len(P),len(Q);W=[M.solve(G.square(x)) for x in P]
        rows=[(w>>(q*i))&((1<<q)-1) for w in W for i in range(p)]
        a=next((x for x in rows if x),0)
        if not a or any(r not in (0,a) for r in rows):continue
        T=[sum(int((w>>(q*i))&((1<<q)-1)==a)<<i for i in range(p)) for w in W]
        check(all(outer(t,a,q)==w for t,w in zip(T,W)),"square factor")
        # nonzero nilpotent; otherwise do not assume module classification.
        U=ident(p)
        for _ in range(p):U=compose(T,U)
        if any(U):raise Reject("square endomorphism not nilpotent")
        return P,Q,Z,T,a
    raise Reject("no rank-one one-sided square deformation")

def jordan(T):
    p=len(T);powers=[ident(p)]
    for _ in range(p):powers.append(compose(T,powers[-1]))
    check(not any(powers[-1]),"not nilpotent")
    chains=[];B=[]
    for s in range(p,0,-1):
        for x in Linear(powers[s]).kernel:
            C=[apply(powers[j],x) for j in range(s)]
            if Linear(B+C).rank==len(B)+s:
                chains.append(C);B+=C
    check(len(B)==p and Linear(B).rank==p,"Jordan basis incomplete")
    check(all(apply(T,x)==(c[i+1] if i+1<len(c) else 0)
              for c in chains for i,x in enumerate(c)),"Jordan relations")
    return chains

def change(A,B):
    L=Linear(B)
    return [apply(B,apply(A,L.solve(1<<i))) for i in range(len(B))]

def nilpotent_units(T):
    chains=jordan(T);p=len(T);lengths=[len(c) for c in chains];B=sum(chains,[])
    starts=[];x=0
    for s in lengths:starts.append(x);x+=s
    # filtration order: increasing chain level, then decreasing length.
    order=sorted(range(p),key=lambda j:next((j-o,-s,t) for t,(o,s) in enumerate(zip(starts,lengths)) if o<=j<o+s))
    pos={j:i for i,j in enumerate(order)}
    J=[];S=[];I=ident(p);counts=Counter(lengths)
    for i,s in enumerate(lengths):
        for j,t in enumerate(lengths):
            for shift in range(max(0,t-s),t):
                E=[0]*p
                for k in range(s):
                    if k+shift<t:E[starts[i]+k]=1<<(starts[j]+k+shift)
                if s==t and shift==0:
                    if i!=j:S.append(xor(I,E))
                else:
                    check(all(pos[v]>pos[k] for k,e in enumerate(E) for v in bits(e)),"radical triangularity")
                    J.append(E)
    # E basis has pairwise disjoint supports; J basis adapted to strictly
    # triangular gap filtration. 1+E generate all 1+J by elimination.
    gen=[change(xor(I,E),B) for E in J]+[change(A,B) for A in S]
    check(all(Linear(A).rank==p and compose(A,T)==compose(T,A) for A in gen),"module unit generator")
    dim=sum(min(s,t) for s in lengths for t in lengths)
    check(len(J)==dim-sum(k*k for k in counts.values()),"radical dimension")
    order=(1<<len(J))*math.prod(gl_order(k) for k in counts.values())
    return gen,order,dict(jordan_lengths=lengths,endomorphism_dimension=dim,radical_dimension=len(J),
                          radical_generators=len(J),semisimple_generators=len(S))

def point_units(a,q):
    B=fast_basis([a]+ident(q));I=ident(q);gen=[]
    # Fix first basis vector, arbitrary invertible complement modulo it.
    for i in range(1,q):
        A=I[:];A[i]^=1;gen.append(change(A,B))
    for i in range(1,q-1):
        for u,v in ((i,i+1),(i+1,i)):
            A=I[:];A[u]^=1<<v;gen.append(change(A,B))
    check(all(apply(A,a)==a and Linear(A).rank==q for A in gen),"point stabilizer")
    return gen,gl_order(q)//((1<<q)-1)

def normalized_marking(G):
    P,Q,Z,T,a=recover(G)
    chains=jordan(T)
    types=tuple(sorted((len(c) for c in chains),reverse=True))
    B=sum(sorted(chains,key=len,reverse=True),[])
    D=fast_basis([a]+ident(len(Q)))
    P=[apply(P,x) for x in B];Q=[apply(Q,x) for x in D]
    return types,P,Q,[G.bracket(x,y) for x in P for y in Q]

def align(G,H):
    t,P,Q,Z=normalized_marking(G);u,R,S,U=normalized_marking(H)
    if t!=u or len(Q)!=len(S):raise Reject("different intrinsic square-deformation type")
    return marked_isomorphism(G,H,P,Q,Z,R,S,U)

def check_local_units():
    # Independent GL3 check on a mixed-length module [2,1].
    T=[2,0,0];gens,order,info=nilpotent_units(T)
    exact=sum(compose(A,T)==compose(T,A) for A in gl(3))
    e=tuple(ident(3));seen={e};queue=[e]
    for A in queue:
        for B in gens:
            C=tuple(compose(A,B))
            if C not in seen:seen.add(C);queue.append(C)
    check(order==exact==len(seen),"mixed Jordan unit order")
    print(json.dumps(dict(local_mixed_Jordan=[2,1],exact_GL3=exact,generated_closure=len(seen))),flush=True)

def run(lengths,q,seed):
    G=fixture(lengths,q,seed);t=perf_counter()
    P,Q,Z,T,a=recover(G);U,uorder,info=nilpotent_units(T);V,vorder=point_units(a,len(Q))
    sec=perf_counter()-t
    check(sorted(info["jordan_lengths"])==sorted(lengths),"Jordan type mismatch")
    S=Stabilizer(G,P,Q,Z);p=len(P)
    pairs=[];t=perf_counter();rng=random.Random(seed+1);d=G.n+G.m
    for A,B in [(A,ident(q)) for A in U]+[(ident(p),B) for B in V]:
        A,C=S.pair(A,B);pairs.append(A)
        F,I=S.lift(A,C);x,y=rng.getrandbits(d),rng.getrandbits(d)
        check(I(F(x))==F(I(x))==x and F(G.mul(x,y))==G.mul(F(x),F(y)),"generator map")
    # Any element from generated family with all central shifts allowed.
    A,B=ident(p),ident(q)
    for _ in range(64):
        if rng.randrange(2):A=compose(rng.choice(U),A)
        else:B=compose(rng.choice(V),B)
    A,C=S.pair(A,B);F,I=S.lift(A,C,[rng.getrandbits(G.m) for _ in range(G.n)])
    for _ in range(32):
        x,y=rng.getrandbits(d),rng.getrandbits(d)
        check(I(F(x))==F(I(x))==x and F(G.mul(x,y))==G.mul(F(x),F(y)),"lift")
    elapsed=perf_counter()-t
    tensor=uorder*vorder;baseline=None;closure=None
    if G.n<=4:
        baseline=tensor_isos(G,G)
        check(baseline==tensor,"exhaustive local GL disagreement")
        e=tuple(ident(G.n));seen={e};queue=[e]
        for a0 in queue:
            for b0 in pairs:
                c=tuple(compose(a0,b0))
                if c not in seen:seen.add(c);queue.append(c)
        closure=len(seen)
        check(closure==tensor,"generated closure disagreement")
    H=fixture(lengths,q,seed+100);F,I=align(G,H)
    for _ in range(32):
        x,y=rng.getrandbits(d),rng.getrandbits(d)
        check(I(F(x))==x and F(G.mul(x,y))==H.mul(F(x),F(y)),"cross-marking deformation alignment")
    print(json.dumps(dict(p=p,q=q,group_bits=d,types=info,quotient_generators=len(pairs),
        indexed_central_generators=G.n*G.m,tensor_order=str(tensor),
        automorphism_order=str(tensor<<(G.n*G.m)),discovery_s=round(sec,4),
        generator_verify_s=round(elapsed,4),random_lift_checks=32,exhaustive_GL=baseline,
        generated_closure=closure,independent_marking_checks=32)),flush=True)

if __name__=="__main__":
    check_local_units()
    run([2],2,1001)
    run([3,3,2],5,1002)
    run([5,5,3,3,2],12,1003)
    try:recover(fixture([3,2],4,1004,True))
    except Reject as e:print(json.dumps(dict(negative="rank-two deformation",rejection=str(e))),flush=True)
    else:raise AssertionError("unsupported deformation accepted")

    try:align(fixture([3,1],3,1005),fixture([2,2],3,1006))
    except Reject as e:print(json.dumps(dict(negative="unequal Jordan types",rejection=str(e))),flush=True)
    else:raise AssertionError("non-isomorphic types aligned")
