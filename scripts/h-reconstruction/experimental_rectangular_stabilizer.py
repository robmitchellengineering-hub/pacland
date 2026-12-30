#!/usr/bin/env python3
"""Indecomposable rectangular commutator tensor: intrinsic adjoint split,
complete tensor stabilizer, constructive lifts and indexed generators.
Requires explicit marked square/commutator data, not opaque recognition.
"""
import random,json,math
from time import perf_counter
from experimental_representation_discovery import Group,Linear,apply,bits,check,scramble
from experimental_tensor_atom_discovery import null_rows,fast_basis
from experimental_coupled_centroid import tensor_isos

class Reject(ValueError): pass
def outer(a,b,q):
    z=0
    for i in bits(a):z|=b<<(q*i)
    return z
def fixture(p,q,seed,negative=False):
    n,m=p+q,p*q;rng=random.Random(seed)
    V=scramble(n,rng);W=scramble(m,rng);mask=(1<<p)-1
    def sq(x):return outer(x&mask,x>>p,q)^((x&1) if negative else 0)
    def br(x,y):return outer(x&mask,y>>p,q)^outer(y&mask,x>>p,q)
    return Group(n,m,[apply(W,sq(v)) for v in V],
        {(i,j):apply(W,br(V[i],V[j])) for i in range(n) for j in range(i+1,n)})

def adjoint(G):
    n,m=G.n,G.m
    B=[[0 if i==j else G.b[min(i,j),max(i,j)] for j in range(n)] for i in range(n)]
    R=[[sum(((B[a][j]>>k)&1)<<a for a in range(n)) for k in range(m)] for j in range(n)]
    def rows():
        for i in range(n):
            for j in range(n):
                for k in range(m):
                    r=(R[j][k]<<(n*i))^(R[i][k]<<(n*n+n*j))
                    if r:yield r
    return null_rows(rows(),2*n*n)

def recover(G):
    n,m=G.n,G.m;N=n*n
    K=adjoint(G)
    if len(K)!=2:raise Reject("adjoint dimension %d not 2"%len(K))
    I=tuple(1<<i for i in range(n))
    def unpack(z):
        mask=(1<<n)-1
        return tuple((z>>(n*i))&mask for i in range(n)),tuple((z>>(N+n*i))&mask for i in range(n))
    for z in (K[0],K[1],K[0]^K[1]):
        X,Y=unpack(z)
        if not any(X) or X==I:continue
        if tuple(apply(X,x) for x in X)!=X or tuple(x^y for x,y in zip(X,Y))!=I:continue
        P,Q=fast_basis(X),fast_basis(Y)
        if len(P)<2 or len(Q)<2 or len(P)+len(Q)!=n or Linear(P+Q).rank!=n:continue
        if len(P)*len(Q)!=m:continue
        if any(G.square(x) for x in P+Q):continue
        if any(G.bracket(x,y) for U in (P,Q) for x in U for y in U):continue
        Z=[G.bracket(x,y) for x in P for y in Q]
        if Linear(Z).rank!=m:continue
        return P,Q,Z,len(K)
    raise Reject("no square-compatible rectangular split")

def gl_order(n):
    return math.prod((1<<n)-(1<<i) for i in range(n))

class Stabilizer:
    def __init__(self,G,P,Q,Z):
        self.G=G;self.P,self.Q,self.Z=P,Q,Z
        self.p,self.q=len(P),len(Q)
        self.V=P+Q;self.L=Linear(self.V);self.M=Linear(Z)
        self.generator_specs=[(block,i,i+1) for block,d in ((0,self.p),(1,self.q)) for i in range(d-1)]
        self.generator_specs += [(b,j,i) for b,i,j in self.generator_specs[:]]
        # adjacent elementary transvections generate GL in each block.
        if self.p==self.q:self.generator_specs.append(("swap",0,0))
    def pair(self,U,T,swap=False):
        G=self.G;p,q=self.p,self.q
        check(Linear(U).rank==p and Linear(T).rank==q,"singular factors")
        check(not swap or p==q,"unequal swap")
        if swap:
            imgs=[apply(self.Q,x) for x in U]+[apply(self.P,x) for x in T]
        else:imgs=[apply(self.P,x) for x in U]+[apply(self.Q,x) for x in T]
        A=[apply(imgs,self.L.solve(1<<i)) for i in range(G.n)]
        Znew=[G.bracket(x,y) for x in imgs[:p] for y in imgs[p:]]
        C=[apply(Znew,self.M.solve(1<<i)) for i in range(G.m)]
        # Independent marked relation checks; no inference from sample pairs.
        check(Linear(A).rank==G.n and Linear(C).rank==G.m,"singular pair")
        for i,j in G.edges:
            check(G.bracket(A[i],A[j])==apply(C,G.b[i,j]),"bracket relator")
        for i,a in enumerate(A):check(G.square(a)==apply(C,G.q[i]),"square relator")
        return A,C
    def lift(self,A,C,correction=None):
        G=self.G
        if correction is None:correction=[0]*G.n
        images=[a|(c<<G.n) for a,c in zip(A,correction)]
        LA,LC=Linear(A),Linear(C)
        def F(x):return G.word(images,x&G.mask)^(apply(C,x>>G.n)<<G.n)
        def I(y):
            v=LA.solve(y&G.mask)
            w=LC.solve((y^G.word(images,v))>>G.n)
            return v|(w<<G.n)
        return F,I
    def generator_pair(self,spec):
        b,i,j=spec;U=[1<<i for i in range(self.p)];T=[1<<i for i in range(self.q)]
        if b=="swap":return self.pair(U,T,True)
        (U if b==0 else T)[i]^=1<<j
        return self.pair(U,T)
    def generator(self,spec):return self.lift(*self.generator_pair(spec))
    def central_generator(self,i,j):
        G=self.G
        check(0<=i<G.n and 0<=j<G.m,"central indices")
        # basis element of Hom(V,W), involution.
        def F(x):return x^((((x>>i)&1)<<j)<<G.n)
        return F,F
    def order(self):
        return gl_order(self.p)*gl_order(self.q)*(2 if self.p==self.q else 1)<<(self.G.n*self.G.m)

def marked_isomorphism(G,H,P,Q,Z,R,T,U):
    # Given independently recovered rectangular splittings, align factors
    # of equal dimension and derive the centre map from cross commutators.
    if len(P)!=len(R):
        R,T=T,R
        U=[H.bracket(x,y) for x in R for y in T]
    check(len(P)==len(R) and len(Q)==len(T),"component dimension mismatch")
    L,M=Linear(P+Q),Linear(Z)
    A=[apply(R+T,L.solve(1<<i)) for i in range(G.n)]
    C=[apply(U,M.solve(1<<i)) for i in range(G.m)]
    LA,LC=Linear(A),Linear(C)
    check(LA.rank==G.n and LC.rank==G.m,"isomorphism rank")
    for i,j in G.edges:
        check(H.bracket(A[i],A[j])==apply(C,G.b[i,j]),"isomorphism bracket")
    for i,a in enumerate(A):check(H.square(a)==apply(C,G.q[i]),"isomorphism square")
    def F(x):return H.word(A,x&G.mask)^(apply(C,x>>G.n)<<H.n)
    def I(y):
        v=LA.solve(y&H.mask)
        return v|(LC.solve((y^H.word(A,v))>>H.n)<<G.n)
    return F,I

def run(p,q,seed):
    G=fixture(p,q,seed);t=perf_counter();P,Q,Z,dim=recover(G)
    sec=perf_counter()-t;S=Stabilizer(G,P,Q,Z)
    check(sorted((len(P),len(Q)))==sorted((p,q)),"block dimensions")
    t=perf_counter();rng=random.Random(seed+1);d=G.n+G.m
    generator_checks=0
    for spec in S.generator_specs:
        F,I=S.generator(spec)
        x,y=rng.getrandbits(d),rng.getrandbits(d)
        check(I(F(x))==F(I(x))==x and F(G.mul(x,y))==G.mul(F(x),F(y)),"generator transfer")
        generator_checks+=1
    # Entire indexed kernel is known, sample endpoints and random combination.
    for i,j in ((0,0),(G.n-1,G.m-1)):
        F,I=S.central_generator(i,j)
        x,y=rng.getrandbits(d),rng.getrandbits(d)
        check(I(F(x))==x and F(G.mul(x,y))==G.mul(F(x),F(y)),"central generator")
    A,C=S.pair(scramble(S.p,rng),scramble(S.q,rng),S.p==S.q)
    F,I=S.lift(A,C,[rng.getrandbits(G.m) for _ in range(G.n)])
    for _ in range(32):
        x,y=rng.getrandbits(d),rng.getrandbits(d)
        check(I(F(x))==F(I(x))==x and F(G.mul(x,y))==G.mul(F(x),F(y)),"random lift")
    el=perf_counter()-t
    tensor_order=gl_order(p)*gl_order(q)*(2 if p==q else 1)
    baseline=None;closure=None
    if G.n<=4:
        baseline=tensor_isos(G,G)
        check(baseline==tensor_order,"small exhaustive GL disagreement")
        gens=[S.generator_pair(s)[0] for s in S.generator_specs]
        e=tuple(1<<i for i in range(G.n));seen={e};queue=[e]
        for a in queue:
            for b in gens:
                c=tuple(apply(a,x) for x in b)
                if c not in seen:seen.add(c);queue.append(c)
        closure=len(seen)
        check(closure==baseline,"generated stabilizer closure disagreement")
    # Fresh independent marking, no supplied alignment.
    H=fixture(p,q,seed+100);R,T,U,_=recover(H)
    F,I=marked_isomorphism(G,H,P,Q,Z,R,T,U)
    for _ in range(32):
        x,y=rng.getrandbits(d),rng.getrandbits(d)
        check(I(F(x))==x and F(G.mul(x,y))==H.mul(F(x),F(y)),"cross-presentation transfer")
    print(json.dumps(dict(p=p,q=q,n=G.n,m=G.m,group_bits=d,adjoint_dimension=dim,
       centroid_dimension=1,tensor_order=str(tensor_order),automorphism_order=str(S.order()),
       quotient_generators=len(S.generator_specs),indexed_central_generators=G.n*G.m,
       generator_checks=generator_checks,random_lift_checks=32,discovery_s=round(sec,4),
       generator_verify_s=round(el,4),exact_small_GL=baseline,small_generated_closure=closure,
       independent_marking_isomorphism_checks=32)),flush=True)

if __name__=="__main__":
    run(2,2,901)
    run(4,6,902)
    run(12,12,903)
    try:recover(fixture(3,4,904,True))
    except Reject as e:print(json.dumps(dict(negative="same bracket, different square",rejection=str(e))),flush=True)
    else:raise AssertionError("square obstruction accepted")
