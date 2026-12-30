#!/usr/bin/env python3
"""Polynomial reconstruction/decoding in free class-two involution groups
with a full-rank bank of linear central measurements. No raw coordinates
are exposed to the compiler. All family/measurement premises are explicit.
"""
import random
from time import perf_counter
from experimental_product_compiler import family, check, bits, h_s4_quotient
from experimental_opaque_compiler import Oracle, Reject

def apply(cols, x):
    z=0
    for i in bits(x): z^=cols[i]
    return z

class Linear:
    def __init__(self, cols):
        self.pivots={}; self.kernel=[]
        for i,v in enumerate(cols):
            v,w=self.reduce(v,1<<i)
            if v:self.pivots[v.bit_length()-1]=(v,w)
            else:self.kernel.append(w)
    def reduce(self,v,w=0):
        while v:
            p=v.bit_length()-1
            if p not in self.pivots: break
            a,b=self.pivots[p];v^=a;w^=b
        return v,w
    @property
    def rank(self):return len(self.pivots)
    def solve(self,v):
        r,w=self.reduce(v)
        if r:raise Reject("measurement outside calibrated image")
        return w

def independent(vs):
    basis=[]; piv={}
    for v in vs:
        r=v
        while r and r.bit_length()-1 in piv:r^=piv[r.bit_length()-1]
        if r:piv[r.bit_length()-1]=r;basis.append(v)
    return basis

def comm(mul,a,b):
    inv=lambda x:mul(mul(x,x),x)
    return mul(mul(mul(inv(a),inv(b)),a),b)

def word(mul,e,gs,x):
    for i in bits(x):e=mul(e,gs[i])
    return e

def pairs(n):return [(i,j) for i in range(n) for j in range(i+1,n)]

class Sensors:
    """Synthetic detector bank, behind opaque oracle. Defined ONLY on centre."""
    def __init__(self,o,n,seed,defect=0):
        self.o,self.n=o,n
        m=n*(n-1)//2;rng=random.Random(seed)
        rows=[1<<i for i in range(m)]
        for _ in range(10*m):
            if m>1:
                a,b=rng.sample(range(m),2);rows[a]^=rows[b]
        rows=rows[:m-defect]
        self.rows=rows+[apply(rows,rng.getrandbits(len(rows))) for _ in range(8)]
        rng.shuffle(self.rows); self.calls=0
    def read(self,t,indices=None):
        x=self.o.reverse[t]
        if x&((1<<self.n)-1):raise Reject("central sensor used on noncentral input")
        z=x>>self.n
        if indices is None:indices=range(len(self.rows))
        out=0
        for j,i in enumerate(indices):
            out|=((self.rows[i]&z).bit_count()&1)<<j
            self.calls+=1
        return out

def recover(n,mul,sample,e,read,budget=1000):
    if n<2:raise Reject("rank below supported range")
    edges=pairs(n);m=len(edges)
    for _ in range(budget):
        a,b=sample(),sample()
        cb=read(comm(mul,a,b))
        if cb:break
    else:raise Reject("no observable noncommuting anchor")
    gs=[a,b]; images=[cb]
    for _ in range(budget):
        if len(gs)==n:break
        x=sample();c=read(comm(mul,a,x))
        if Linear(images+[c]).rank>len(images):
            gs.append(x);images.append(c)
    if len(gs)!=n:raise Reject("not enough observed independent directions")
    cs=[comm(mul,gs[i],gs[j]) for i,j in edges]
    C=Linear([read(c) for c in cs])
    if C.rank!=m:raise Reject("central measurement rank deficient: %d/%d"%(C.rank,m))
    squares=[C.solve(read(mul(g,g))) for g in gs]
    # Algebra of linear coordinate functions restricted to nonzero involutions:
    # x_i^2=x_i; x_i*x_j = sum_t squares[t]_(i,j) * x_t.
    products={(i,j):sum(((s>>k)&1)<<t for t,s in enumerate(squares))
              for k,(i,j) in enumerate(edges)}
    def prod(i,j):
        if i==j:return 1<<i
        return products[min(i,j),max(i,j)]
    # Simultaneous eigenspaces of commuting idempotents M_{x_i}.
    spaces=[(0,[1<<j for j in range(n)])]
    for i in range(n):
        M=[prod(i,j) for j in range(n)]
        new=[]
        for mask,vs in spaces:
            on=independent([apply(M,v) for v in vs])
            off=independent([v^apply(M,v) for v in vs])
            if len(on)+len(off)!=len(vs):raise Reject("not split idempotent")
            if on:new.append((mask|(1<<i),on))
            if off:new.append((mask,off))
        spaces=new
    masks=[mask for mask,vs in spaces]
    if len(masks)!=n or any(len(vs)!=1 for _,vs in spaces) or Linear(masks).rank!=n:
        raise Reject("not the split involution algebra")
    invol=[word(mul,e,gs,x) for x in masks]
    if any(mul(g,g)!=e for g in invol):raise Reject("recovered non-involution")
    centre=[comm(mul,invol[i],invol[j]) for i,j in edges]
    if Linear([read(c) for c in centre]).rank!=m:raise Reject("centre certificate failed")
    for c in centre:
        if mul(c,c)!=e or any(mul(c,g)!=mul(g,c) for g in invol):
            raise Reject("central relator failed")
    return invol,centre

class Decoder:
    def __init__(self,mul,e,read,invol,centre):
        self.mul,self.e,self.read,self.gs=mul,e,read,invol+centre
        self.n=len(invol);self.m=len(centre)
        self.D=Linear([read(c) for c in centre])
        # With full rank two anchors suffice; for defective bank add until
        # quotient rank is full or all anchors are exhausted.
        cols=[0]*self.n;self.anchors=[]
        for i,g in enumerate(invol):
            vals=[read(comm(mul,g,h)) for h in invol]
            # Concatenate blocks with fixed width >= bit length.
            width=max(1,max(vals).bit_length())
            offset=sum(w for _,w in self.anchors)
            cols=[v^(y<<offset) for v,y in zip(cols,vals)]
            self.anchors.append((g,width))
            # Width must accommodate all valid linear combinations.
            if Linear(cols).rank==self.n:break
        self.Q=Linear(cols)
    def encode(self,z):return word(self.mul,self.e,self.gs,z)
    def decode(self,x):
        if self.Q.rank!=self.n:raise Reject("quotient observations not separating")
        obs=offset=0
        for g,width in self.anchors:
            y=self.read(comm(self.mul,g,x))
            if y>>width:raise Reject("out-of-image anchor observation")
            obs|=y<<offset;offset+=width
        v=self.Q.solve(obs)
        u=self.encode(v)
        inv=self.mul(self.mul(u,u),u)
        residual=self.mul(inv,x)
        z=v|(self.D.solve(self.read(residual))<<self.n)
        if not self.D.kernel:
            if self.encode(z)!=x:raise Reject("forward verification failed")
            return z,()
        return z,tuple(k<<self.n for k in self.D.kernel)

def run(name,n,source,seed,trials,full=False):
    d,mul=family(n);o=Oracle(d,source,seed);bank=Sensors(o,n,seed+1)
    t=perf_counter()
    invol,centre=recover(n,o.mul,o.sample,o.identity,bank.read)
    decoder=Decoder(o.mul,o.identity,bank.read,invol,centre)
    secs=perf_counter()-t;calls=o.calls;reads=bank.calls;samples=o.samples
    rng=random.Random(seed+2)
    targets=list(range(1<<d)) if full else [rng.getrandbits(d) for _ in range(trials)]
    t=perf_counter()
    for x in targets:
        token=o.token(x)
        z,k=decoder.decode(token)
        check(not k and decoder.encode(z)==token,"reverse round trip")
        a,b=rng.getrandbits(d),rng.getrandbits(d)
        check(o.mul(decoder.encode(a),decoder.encode(b))==decoder.encode(mul(a,b)),
              "product transfer")
    elapsed=perf_counter()-t
    # Rank-deficient bank with true kernel, calibrated using known recovered
    # basis; distinct candidates cannot be distinguished by these channels.
    weak=Sensors(o,n,seed+3,defect=1)
    ambiguous=Decoder(o.mul,o.identity,weak.read,invol,centre)
    check(ambiguous.D.rank==len(centre)-1,"negative control rank")
    token=o.token(rng.getrandbits(d))
    z,k=ambiguous.decode(token)
    check(len(k)==1,"ambiguity dimension")
    p,q=ambiguous.encode(z),ambiguous.encode(z^k[0])
    check(p!=q and token in (p,q),"ambiguity candidates")
    # Same detector output after stripping common quotient; also same
    # commutator readings with every anchor.
    check(all(weak.read(comm(o.mul,g,p))==weak.read(comm(o.mul,g,q)) for g in invol),
          "quotient ambiguity witness")
    delta=o.mul(o.mul(o.mul(p,p),p),q)
    check(weak.read(delta)==0 and delta!=o.identity,"central ambiguity witness")
    # Actively choose ONE detector that separates the explicit ambiguity.
    before=bank.calls
    chosen=next((j for j in range(len(bank.rows)) if bank.read(delta,[j])),None)
    if chosen is None:raise Reject("no available detector resolves ambiguity")
    selection_queries=bank.calls-before
    def repaired_read(t):
        return weak.read(t)|(bank.read(t,[chosen])<<len(weak.rows))
    repaired=Decoder(o.mul,o.identity,repaired_read,invol,centre)
    check(repaired.D.rank==len(centre),"chosen detector failed to repair rank")
    for x in (token,p,q):
        zz,kk=repaired.decode(x)
        check(not kk and repaired.encode(zz)==x,"repaired reverse decoding")
    print(dict(model=name,n=n,bits=d,group_order=2**d,products=calls,samples=samples,
               atomic_measurements=reads,compile_s=round(secs,4),
               central_rank=decoder.D.rank,quotient_rank=decoder.Q.rank,
               anchors=len(decoder.anchors),roundtrips=len(targets),
               roundtrip_and_product_s=round(elapsed,4),
               deficient_rank=ambiguous.D.rank,ambiguity=2,
               added_detectors=1,selection_queries=selection_queries,repaired=True),flush=True)

def main():
    run("actual H with synthetic central detectors",4,h_s4_quotient.mul,1729,1024,True)
    for n,trials in ((8,256),(15,1024),(24,256)):
        d,m=family(n)
        run("synthetic",n,m,1729+n,trials)
if __name__=="__main__":main()
