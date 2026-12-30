#!/usr/bin/env python3
"""Intrinsic centroid decomposition of marked class-two elementary extensions.
Linear equations, Boolean idempotents, square-compatibility, exact factor
maps, and bounded-factor full automorphism-order calculation.
"""
import math,random,json
from time import perf_counter
from experimental_representation_discovery import Group,Linear,apply,bits,check,scramble
from experimental_tensor_atom_discovery import null_rows,fast_basis

def add(a,b):return tuple(x^y for x,y in zip(a,b))
def compose(a,b,n):return tuple(apply(a[:n] if i<n else a[n:],x) for i,x in enumerate(b))
def encode(p,n,m):
    x=sum(v<<(n*i) for i,v in enumerate(p[:n]))
    for k in range(m):
        x|=sum(((p[n+j]>>k)&1)<<j for j in range(m))<<(n*n+k*m)
    return x
def unpack(x,n,m):
    return tuple((x>>(n*i))&((1<<n)-1) for i in range(n))+tuple(
        sum(((x>>(n*n+k*m+j))&1)<<k for k in range(m)) for j in range(m))
def combine(ps,mask):
    out=(0,)*len(ps[0])
    for i in bits(mask):out=add(out,ps[i])
    return out

def centroid(G):
    n,m=G.n,G.m
    B=[[0 if i==j else G.b[min(i,j),max(i,j)] for j in range(n)] for i in range(n)]
    # b(X e_i,e_j)=Z b(e_i,e_j). Swapping i,j supplies the other equality.
    R=[[sum(((B[a][j]>>k)&1)<<a for a in range(n)) for k in range(m)] for j in range(n)]
    def equations():
        for i in range(n):
            for j in range(n):
                for k in range(m):
                    r=(R[j][k]<<(n*i))^(B[i][j]<<(n*n+k*m))
                    if r:yield r
    check(Linear(list(G.b.values())).rank==m,"derived image not whole W")
    check(Linear([r for row in R for r in row]).rank==n,"nonzero radical")
    C=[unpack(x,n,m) for x in null_rows(equations(),n*n+m*m)]
    # The centroid is commutative because b is surjective/nondegenerate.
    for i,x in enumerate(C):
        for y in C[:i]:check(compose(x,y,n)==compose(y,x,n),"centroid noncommuting")
    E=[combine(C,k) for k in Linear([encode(add(compose(p,p,n),p),n,m) for p in C]).kernel]
    check(E,"no identity idempotent")
    # Square defects are additive on centroid idempotents:
    # b(Pv,Qv)=P_W Q_W b(v,v)=0.
    defects=[]
    for p in E:
        d=sum((G.square(p[i])^apply(p[n:],G.q[i]))<<(m*i) for i in range(n))
        defects.append(d)
    F=[combine(E,k) for k in Linear(defects).kernel]
    identity=tuple(1<<i for i in range(n))+tuple(1<<i for i in range(m))
    zero=(0,)*(n+m)
    def split(ps):
        atoms=[identity]
        for p in ps:
            new=[]
            for a in atoms:
                u=compose(p,a,n);v=add(a,u)
                if u!=zero:new.append(u)
                if v!=zero:new.append(v)
            atoms=new
        return atoms
    atoms=split(F)
    check(len(atoms)==len(F),"Boolean atom count")
    check(combine(atoms,(1<<len(atoms))-1)==identity,"sum of atoms")
    for i,p in enumerate(atoms):
        check(compose(p,p,n)==p,"not idempotent")
        for q in atoms[:i]:check(compose(p,q,n)==zero,"not orthogonal")
        for a in range(n):
            check(G.square(p[a])==apply(p[n:],G.q[a]),"square compatibility")
            for b in range(n):
                check(G.bracket(p[a],1<<b)==apply(p[n:],B[a][b]),"centroid equation")
    return atoms,dict(centroid_dimension=len(C),b_idempotent_dimension=len(E),
                      q_idempotent_dimension=len(F),b_only_factors=len(split(E)))

class Factor:
    def __init__(self,G,p):
        n=G.n
        self.V=fast_basis(p[:n]);self.W=fast_basis(p[n:])
        self.L=Linear(self.V);self.M=Linear(self.W)
        self.X,self.Z=p[:n],p[n:]
        v=self.V;k=len(v)
        self.T=Group(k,len(self.W),[self.M.solve(G.square(x)) for x in v],
            {(i,j):self.M.solve(G.bracket(x,v[j])) for i,x in enumerate(v) for j in range(i+1,k)})
    def embed(self,G,x):
        y=G.word(self.V,x&self.T.mask)
        return y^(apply(self.W,x>>self.T.n)<<G.n)

class Product:
    def __init__(self,G,atoms):
        self.G=G;self.fs=[Factor(G,p) for p in atoms]
        check(sum(f.T.n for f in self.fs)==G.n and sum(f.T.m for f in self.fs)==G.m,"factor dimensions")
    def encode(self,ys):
        x=0
        for f,y in zip(self.fs,ys):x=self.G.mul(x,f.embed(self.G,y))
        return x
    def decode(self,x):
        G=self.G
        ys=[f.L.solve(apply(f.X,x&G.mask)) for f in self.fs]
        y=self.encode(ys);w=(x^y)>>G.n
        check((x^y)&G.mask==0,"quotient residual")
        ys=tuple(a|(f.M.solve(apply(f.Z,w))<<f.T.n) for f,a in zip(self.fs,ys))
        check(self.encode(ys)==x,"factor roundtrip")
        return ys

def fixture(k,seed,couple=False,mixed=False):
    # k blocks of prior non-product 4+2 tensor; obscure both markings.
    n,m=4*k,2*k
    q=[0]*n;b={(i,j):0 for i in range(n) for j in range(i+1,n)}
    for t in range(k):
        i=4*t;w=1<<(2*t)
        b[i,i+1]=w;b[i+2,i+3]=w<<1;b[i,i+2]=w|(w<<1)
        q[i]=w<<1;q[i+2]=w
        if mixed and t%2:q[i+1]=w
    if couple:q[0]^=1<<2 # square couples commutator-separate factors 0,1
    A=Group(n,m,q,b);rng=random.Random(seed)
    V=scramble(n,rng);W=scramble(m,rng)
    return Group(n,m,[apply(W,A.square(v)) for v in V],
        {(i,j):apply(W,A.bracket(V[i],V[j])) for i,j in A.edges})

def gl(n):
    def rec(cols,span):
        if len(cols)==n:yield tuple(cols);return
        for x in range(1,1<<n):
            if x not in span:yield from rec(cols+[x],span|{x^y for y in span})
    yield from rec([],{0})

def tensor_maps(A,B):
    if (A.n,A.m)!=(B.n,B.m):return
    n,m=A.n,A.m
    check(n<=4,"local GL budget")
    # Solve forced central map once per candidate from image of commutators.
    bc=[A.b[i,j] for i,j in A.edges];L=Linear(bc)
    basis_words=[L.solve(1<<i) for i in range(m)]
    table=[[B.bracket(x,y) for y in range(1<<n)] for x in range(1<<n)]
    qs=[B.square(x) for x in range(1<<n)]
    for a in gl(n):
        images=[table[a[i]][a[j]] for i,j in A.edges]
        C=[apply(images,z) for z in basis_words]
        if Linear(C).rank!=m:continue
        if any(apply(C,z)!=y for z,y in zip(bc,images)):continue
        if any(apply(C,A.q[i])!=qs[a[i]] for i in range(n)):continue
        yield a,C

def tensor_isos(A,B,first=False):
    maps=tensor_maps(A,B)
    return int(next(maps,None) is not None) if first else sum(1 for _ in maps)

def automorphism_order(P):
    # Every tensor isomorphism permutes primitive square-compatible
    # centroid idempotents. Cross-factor central corrections are arbitrary.
    if any(f.T.n>4 for f in P.fs):return None
    types=[]
    for f in P.fs:
        for t in types:
            if tensor_isos(t[0],f.T,True):t[1]+=1;break
        else:types.append([f.T,1,tensor_isos(f.T,f.T)])
    tensor=math.prod(a**k*math.factorial(k) for _,k,a in types)
    n,m=P.G.n,P.G.m
    return dict(types=[dict(n=t.n,m=t.m,multiplicity=k,local_tensor_aut=a) for t,k,a in types],
                tensor_order=tensor,correction_bits=n*m,
                automorphism_order=str(tensor<< (n*m)))

def local_map(A,B,mat,x):
    a,c=mat
    return B.word(a,x&A.mask)^(apply(c,x>>A.n)<<B.n)

def local_inverse(A,B,mat,y):
    a,c=mat
    v=Linear(a).solve(y&B.mask)
    w=Linear(c).solve((y^B.word(a,v))>>B.n)
    return v|(w<<A.n)

def sample_automorphism(P,rng):
    # One operational automorphism, chosen from the entire parameterization:
    # type-compatible factor permutation, local isos, all central corrections.
    fs=P.fs;G=P.G;pending=set(range(len(fs)));perm={};maps={}
    while pending:
        i=min(pending)
        compatible=[j for j in sorted(pending) if tensor_isos(fs[i].T,fs[j].T,True)]
        pending.difference_update(compatible)
        dst=compatible[:];rng.shuffle(dst)
        for a,b in zip(compatible,dst):
            perm[a]=b;maps[a]=rng.choice(list(tensor_maps(fs[a].T,fs[b].T)))
    correction=[rng.getrandbits(G.m) for _ in range(G.n)]
    def forward(x):
        ys=P.decode(x);out=[0]*len(fs)
        for i,j in perm.items():out[j]=local_map(fs[i].T,fs[j].T,maps[i],ys[i])
        return P.encode(out)^(apply(correction,x&G.mask)<<G.n)
    def backward(y):
        # Undo tensor action first for quotient coordinates; correction
        # depends only on that original quotient, not on the central part.
        def undo(z):
            ys=P.decode(z)
            return P.encode([local_inverse(fs[i].T,fs[j].T,maps[i],ys[j]) for i,j in sorted(perm.items())])
        x=undo(y)
        return undo(y^(apply(correction,x&G.mask)<<G.n))
    return forward,backward

def small_exhaustive(P,expected):
    G=P.G
    check(len(P.fs)==1 and G.n+G.m==6,"small check scope")
    T=P.fs[0].T;seen=set()
    # Enumerate all 512 maps in factor coordinates; check permutation
    # and independent multiplication by each normal-form generator.
    for mat in tensor_maps(T,T):
        for u in range(1<<(T.n*T.m)):
            c=[(u>>(i*T.m))&((1<<T.m)-1) for i in range(T.n)]
            perm=tuple(local_map(T,T,mat,x)^(apply(c,x&T.mask)<<T.n) for x in range(64))
            check(len(set(perm))==64,"nonbijective small automorphism")
            for x in range(64):
                for i in range(6):
                    y=1<<i
                    check(perm[T.mul(x,y)]==T.mul(perm[x],perm[y]),"small automorphism product")
            seen.add(perm)
    check(len(seen)==expected,"small enumeration order")
    return len(seen)

def path_fixture(k,seed):
    # Overlapping commutator forms: two edges share one quotient direction.
    n,m=3*k,2*k
    q=[0]*n;b={(i,j):0 for i in range(n) for j in range(i+1,n)}
    for t in range(k):
        i=3*t;w=1<<(2*t)
        b[i,i+1]=w;b[i+1,i+2]=w<<1
    A=Group(n,m,q,b);rng=random.Random(seed)
    V=scramble(n,rng);W=scramble(m,rng)
    return Group(n,m,[apply(W,A.square(v)) for v in V],
        {(i,j):apply(W,A.bracket(V[i],V[j])) for i,j in A.edges})

def run(k,seed,couple=False,mixed=False,path=False):
    G=path_fixture(k,seed) if path else fixture(k,seed,couple,mixed);t=perf_counter();atoms,info=centroid(G);dt=perf_counter()-t
    P=Product(G,atoms)
    expected=k-1 if couple else k
    check(len(P.fs)==expected,"unexpected factor count")
    rng=random.Random(seed);d=G.n+G.m
    points=list(range(1<<d)) if d<=6 else [rng.getrandbits(d) for _ in range(64)]
    for x in points:
        a=P.decode(x)
        check(P.encode(a)==x,"roundtrip")
        y=rng.getrandbits(d);b=P.decode(y)
        check(P.decode(G.mul(x,y))==tuple(f.T.mul(u,v) for f,u,v in zip(P.fs,a,b)),"factor product")
    t=perf_counter();aut=automorphism_order(P);at=perf_counter()-t
    sample_tests=0;small_count=0
    if aut is not None:
        F,I=sample_automorphism(P,rng)
        for _ in range(16):
            x,y=rng.getrandbits(d),rng.getrandbits(d)
            check(I(F(x))==x and F(I(x))==x,"sample automorphism inverse")
            check(F(G.mul(x,y))==G.mul(F(x),F(y)),"sample automorphism product")
            sample_tests+=1
        if k==1 and not path:small_count=small_exhaustive(P,int(aut["automorphism_order"]))
    print(json.dumps(dict(n=G.n,m=G.m,group_bits=d,expected_blocks=k,coupled=couple,overlapping_bracket=path,
       factors=sorted((f.T.n,f.T.m) for f in P.fs),centroid=info,
       decomposition_s=round(dt,4),roundtrips=len(points),automorphisms=aut,
       count_s=round(at,4),sample_automorphism_tests=sample_tests,
       exhaustive_automorphisms=small_count)),flush=True)

if __name__=="__main__":
    run(1,801)
    run(6,802,mixed=True)
    run(6,803,couple=True,mixed=True)
    run(12,804,mixed=True)
    run(8,805,path=True)
