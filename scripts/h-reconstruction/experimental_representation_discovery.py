#!/usr/bin/env python3
"""Discover minimum-cost binary central detector bases and certify lift of
a specified quotient automorphism for marked elementary central extensions.
Exhaustive character search is exponential in centre rank, not universal.
"""
import random, json
from time import perf_counter

def check(test,msg):
    if not test:raise ValueError(msg)
def bits(x):
    while x:
        b=x&-x;yield b.bit_length()-1;x^=b
def apply(c,x):
    z=0
    for i in bits(x):z^=c[i]
    return z
def dot(a,b):return (a&b).bit_count()&1
class Linear:
    def __init__(self,cols):
        self.p={};self.kernel=[]
        for i,z in enumerate(cols):
            w=1<<i
            while z and z.bit_length()-1 in self.p:
                v,u=self.p[z.bit_length()-1];z^=v;w^=u
            if z:self.p[z.bit_length()-1]=(z,w)
            else:self.kernel.append(w)
    @property
    def rank(self):return len(self.p)
    def solve(self,z):
        w=0
        while z:
            i=z.bit_length()-1
            if i not in self.p:raise ValueError("outside image")
            v,u=self.p[i];z^=v;w^=u
        return w

def basis(vs):
    out=[]
    for v in vs:
        if Linear(out+[v]).rank>len(out):out.append(v)
    return out

def scramble(n,rng):
    c=[1<<i for i in range(n)]
    for _ in range(8*n):
        if n>1:
            i,j=rng.sample(range(n),2);c[i]^=c[j]
    return c

class Group:
    def __init__(self,n,m,q,b):
        self.n,self.m,self.q,self.b=n,m,q,b
        self.mask=(1<<n)-1
        self.edges=[(i,j) for i in range(n) for j in range(i+1,n)]
    def cross(self,x,y):
        z=apply(self.q,x&y)
        for j in bits(x):
            for i in bits(y&((1<<j)-1)):z^=self.b[i,j]
        return z
    def mul(self,x,y):
        return x^y^(self.cross(x&self.mask,y&self.mask)<<self.n)
    def square(self,v):return self.cross(v,v)
    def bracket(self,u,v):return self.cross(u,v)^self.cross(v,u)
    def word(self,gs,mask):
        z=0
        for i in bits(mask):z=self.mul(z,gs[i])
        return z

def hidden_group(dims,seed):
    # Independent extraspecial blocks, both plus and minus types, hidden by
    # invertible changes in quotient and centre coordinates. q nonzero on
    # first symplectic pair of alternate blocks. No block map given to solver.
    rng=random.Random(seed);n=sum(dims);m=len(dims)
    q=[0]*n;b={(i,j):0 for i in range(n) for j in range(i+1,n)}
    starts=[];s=0
    for k,d in enumerate(dims):
        starts.append(s)
        for i in range(s,s+d,2):b[i,i+1]=1<<k
        if k%2:q[s]=q[s+1]=1<<k
        s+=d
    G=Group(n,m,q,b);V=scramble(n,rng);W=scramble(m,rng)
    H=Group(n,m,[apply(W,G.square(x)) for x in V],
       {(i,j):apply(W,G.bracket(V[i],V[j])) for i,j in G.edges})
    S=Linear(V)
    def conjugate(cols):return [S.solve(apply(cols,x)) for x in V]
    # Valid orthogonal transvection on minus-type block, invalid symplectic
    # transvection on plus-type block (square obstruction, same bracket).
    A=[1<<i for i in range(n)];s=starts[1];A[s+1]^=1<<s
    B=[1<<i for i in range(n)];B[1]^=1
    # Cross-block shear: commutator relation defect.
    C=[1<<i for i in range(n)];C[0]^=1<<starts[1]
    return H,conjugate(A),conjugate(B),conjugate(C)

def alternating_rows(G,l):
    rows=[0]*G.n
    for i,j in G.edges:
        if dot(l,G.b[i,j]):rows[i]|=1<<j;rows[j]|=1<<i
    return rows

def character_cost(G,l):
    L=Linear(alternating_rows(G,l))
    # On radical, q_l is linear. Retain one extra direction if nonzero.
    delta=int(any(dot(l,G.square(v)) for v in L.kernel))
    return (1<<(L.rank+delta+1),L.rank,delta)

class Detector:
    def __init__(self,G,l):
        self.G,self.l=G,l
        R=Linear(alternating_rows(G,l)).kernel
        # Kernel of q_l restricted to radical.
        Q=Linear([dot(l,G.square(x)) for x in R])
        kill=[apply(R,k) for k in Q.kernel]
        full=basis(kill+[1<<i for i in range(G.n)])
        self.k=G.n-len(kill)
        self.V=full[len(kill):]+kill
        self.S=Linear(self.V)
        v=self.V[:self.k]
        self.T=Group(self.k,1,[dot(l,G.square(x)) for x in v],
           {(i,j):dot(l,G.bracket(x,v[j])) for i,x in enumerate(v) for j in range(i+1,len(v))})
        for x in kill:
            check(dot(l,G.square(x))==0 and not any(dot(l,G.bracket(x,1<<i)) for i in range(G.n)),"kernel relators")
    def project(self,x):
        a=self.S.solve(x&self.G.mask)
        y=self.G.word(self.V,a)
        return (a&((1<<self.k)-1))|(dot(self.l,(x^y)>>self.G.n)<<self.k)

def discover(G):
    # Minimum weight basis of the full centre character vector matroid,
    # with additive regular-permutation-degree cost.
    candidates=sorted((character_cost(G,l),l) for l in range(1,1<<G.m))
    selected=[];total=0
    for (cost,r,delta),l in candidates:
        if Linear(selected+[l]).rank>len(selected):
            selected.append(l);total+=cost
        if len(selected)==G.m:break
    return selected,total,candidates

class Joint:
    """Bidirectional translation between original model and detector tuple."""
    def __init__(self,G,D):
        self.G,self.D=G,D
        def gather(a):
            z=offset=0
            for x,y in zip(D,a):
                z|=(y&((1<<x.k)-1))<<offset;offset+=x.k
            return z
        self.gather=gather
        self.V=Linear([gather(self.encode(1<<i)) for i in range(G.n)])
        self.W=Linear([sum(dot(x.l,1<<i)<<j for j,x in enumerate(D)) for i in range(G.m)])
        check(self.V.rank==G.n and self.W.rank==G.m,"noninjective joint representation")
    def encode(self,a):return tuple(x.project(a) for x in self.D)
    def decode(self,y):
        check(len(y)==len(self.D) and all(0<=v<1<<(x.k+1) for x,v in zip(self.D,y)),"invalid detector tuple")
        v=self.V.solve(self.gather(y))
        base=self.encode(v)
        w=self.W.solve(sum(((a^b)>>x.k)<<j for j,(x,a,b) in enumerate(zip(self.D,y,base))))
        a=v|(w<<self.G.n)
        check(self.encode(a)==tuple(y),"incompatible detector tuple")
        return a

def lift(G,A):
    # A on V; commutators span W, so C is uniquely determined if it exists.
    check(Linear(A).rank==G.n,"singular quotient candidate")
    pairs=G.edges;bc=[G.b[i,j] for i,j in pairs]
    images=[G.bracket(A[i],A[j]) for i,j in pairs]
    P=Linear(bc)
    check(P.rank==G.m,"commutator image not surjective")
    C=[apply(images,P.solve(1<<i)) for i in range(G.m)]
    for k,z in enumerate(bc):
        if apply(C,z)!=images[k]:return None,dict(kind="commutator",pair=pairs[k],required=images[k],actual=apply(C,z))
    if Linear(C).rank!=G.m:return None,dict(kind="singular_centre")
    for i,x in enumerate(A):
        if apply(C,G.q[i])!=G.square(x):return None,dict(kind="square",generator=i,required=G.square(x),actual=apply(C,G.q[i]))
    def F(x):
        y=G.word(A,x&G.mask)
        return y^(apply(C,x>>G.n)<<G.n)
    return F,dict(kind="lift",central_correction_bits=G.n*G.m)

def run(dims,seed):
    G,A,B,C=hidden_group(dims,seed);d=G.n+G.m
    t=perf_counter();ls,cost,cand=discover(G);D=[Detector(G,l) for l in ls];sec=perf_counter()-t
    naive=sum(character_cost(G,1<<i)[0] for i in range(G.m))
    check(sum(1<<(x.k+1) for x in D)==cost,"detector degree mismatch")
    # Joint injection: centre chars span; quotient common radical trivial.
    check(Linear(ls).rank==G.m,"centre rank")
    check(Linear([r for l in ls for r in alternating_rows(G,l)]).rank==G.n,"joint radical")
    J=Joint(G,D)
    F,ok=lift(G,A);bad1=lift(G,B)[1];bad2=lift(G,C)[1]
    check(F is not None and bad1["kind"]=="square" and bad2["kind"]=="commutator","lift controls")
    rng=random.Random(seed+1)
    targets=range(1<<d) if d<=10 else [rng.getrandbits(d) for _ in range(128)]
    observed=set();checks=0
    for a in targets:
        sig=J.encode(a);observed.add(sig)
        check(J.decode(sig)==a,"reverse detector translation")
        bs=[1<<i for i in range(d)] if d<=10 else [rng.getrandbits(d)]
        for b in bs:
            for x in D:check(x.project(G.mul(a,b))==x.T.mul(x.project(a),x.project(b)),"detector homomorphism")
            check(F(G.mul(a,b))==G.mul(F(a),F(b)),"lift homomorphism")
            checks+=1
    if d<=10:check(len(observed)==1<<d and len({F(a) for a in targets})==1<<d,"exhaustive injectivity")
    print(json.dumps(dict(dims=dims,n=G.n,m=G.m,group_bits=d,group_order=2**d,
          candidates=len(cand),optimal_degree=cost,coordinate_basis_degree=naive,
          detector_ranks=[character_cost(G,l)[1] for l in ls],compile_s=round(sec,4),
          product_checks=checks,reverse_checks=len(targets),exhaustive_elements=(1<<d if d<=10 else 0),
          positive=ok,negative_square=bad1,negative_commutator=bad2)),flush=True)

def coupled():
    n=4;m=2
    b={(i,j):0 for i in range(n) for j in range(i+1,n)}
    b[0,1]=1;b[2,3]=2;b[0,2]=3
    G=Group(n,m,[2,0,1,0],b)
    ls,cost,cand=discover(G);D=[Detector(G,l) for l in ls]
    J=Joint(G,D)
    check(any(character_cost(G,l)[2] for l in ls),"radical square control not exercised")
    for a in range(64):
        check(J.decode(J.encode(a))==a,"coupled reverse")
        for b in range(64):
            for x in D:check(x.project(G.mul(a,b))==x.T.mul(x.project(a),x.project(b)),"coupled exhaustive product")
    print(json.dumps(dict(model="coupled extension",order=64,degree=cost,
        selected=[(l,character_cost(G,l)) for l in ls],all_products=4096,roundtrips=64)),flush=True)

if __name__=="__main__":
    for dims,seed in [([2,2],71),([2,2,4,4,6,2,4,2],72),([2,4,6]*4,73)]:run(dims,seed)
    coupled()
