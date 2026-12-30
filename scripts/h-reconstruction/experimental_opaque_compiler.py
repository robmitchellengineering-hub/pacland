#!/usr/bin/env python3
"""Opaque-label reconstruction for the free class-two involution family.

Only equality, hashing, product, identity, random samples and known n are
used by recover(). The model is the group on n involutions with independent
central pair commutators of order two. The large-case isomorphism uses this
family premise; arbitrary black-box identification is not claimed.
"""
import random
from time import perf_counter
from experimental_product_compiler import family, check, bits, h_s4_quotient

class Reject(ValueError):
    pass

class Oracle:
    """Test harness: private arbitrary one-to-one tokens, no exposed marking."""
    def __init__(self, d, mul, seed):
        self.d, self.source = d, mul
        self.rng = random.Random(seed)
        self.forward, self.reverse = {}, {}
        self.calls = self.samples = 0
        self.identity = self.token(0)
    def token(self, x):
        if x not in self.forward:
            t = self.rng.randbytes(24)
            while t in self.reverse:
                t = self.rng.randbytes(24)
            self.forward[x], self.reverse[t] = t, x
        return self.forward[x]
    def sample(self):
        self.samples += 1
        return self.token(self.rng.getrandbits(self.d))
    def mul(self, a, b):
        self.calls += 1
        return self.token(self.source(self.reverse[a], self.reverse[b]))

def recover(n, mul, sample, identity, budget=1000):
    if n<2: raise Reject("rank below supported range")
    # In the promised family exponent divides 4; inverse is cube.
    def inv(x):
        return mul(mul(x, x), x)
    def comm(a,b):
        return mul(mul(mul(inv(a),inv(b)),a),b)
    for _ in range(budget):
        a,b=sample(),sample()
        c=comm(a,b)
        if c!=identity: break
    else: raise Reject("no noncommuting anchor within sample budget")
    # For nonzero a mod centre, x -> [a,x] has kernel span(a)
    # in V for the free wedge family. Distinct span labels certify
    # independence of the selected images without inspecting token data.
    basis=[a,b]; span={identity,c}
    for _ in range(budget):
        if len(basis)==n: break
        x=sample(); c=comm(a,x)
        if c in span: continue
        coset={mul(c,y) for y in span}
        if len(coset)!=len(span) or coset&span:
            raise Reject("commutator span is not elementary abelian")
        span.update(coset); basis.append(x)
    if len(basis)!=n: raise Reject("insufficient independent directions")
    # Generate one representative for every vector mod centre.
    # Involutivity is independent of the central component (exponent two).
    reps=[identity]
    for g in basis: reps.extend(mul(x,g) for x in reps[:])
    pivots={}; involutions=[]
    for mask,x in enumerate(reps):
        if mask==0 or mul(x,x)!=identity: continue
        z=mask
        while z:
            p=z.bit_length()-1
            if p in pivots: z^=pivots[p]
            else:
                pivots[p]=z; involutions.append(x); break
        if len(involutions)==n: break
    if len(involutions)!=n: raise Reject("involutions do not span quotient")
    centre=[comm(involutions[i],involutions[j]) for i in range(n) for j in range(i+1,n)]
    if len(set(centre))!=len(centre) or identity in centre:
        raise Reject("degenerate commutator labels")
    for c in centre:
        if mul(c,c)!=identity: raise Reject("commutator of wrong order")
        if any(mul(c,g)!=mul(g,c) for g in involutions):
            raise Reject("commutator not central in generated subgroup")
    # Pairwise commutation of central generators follows from their being
    # words in involutions and centralizing each involution (group premise).
    gens=involutions+centre
    def encode(x):
        if x<0 or x>>len(gens): raise ValueError("coordinate out of range")
        y=identity
        for i in bits(x): y=mul(y,gens[i])
        return y
    return encode, gens

def dihedral(a,b):
    i,j=a&3,a>>2; k,l=b&3,b>>2
    return ((i+(-k if j else k))%4)|((j^l)<<2)

def quaternion(a,b):
    # 1,i,j,k and sign bit; i*j=k, j*k=i, k*i=j
    u,v=a&3,b&3
    sign=(a^b)>>2
    if u and v:
        if u==v or (u,v) in ((2,1),(3,2),(1,3)): sign^=1
    return (u^v)|(sign<<2)

def run(name,n,source,seed,exhaustive=False):
    d,model=family(n)
    o=Oracle(d,source,seed)
    t=perf_counter()
    encode,gens=recover(n,o.mul,o.sample,o.identity)
    elapsed=perf_counter()-t
    calls,samples=o.calls,o.samples
    rng=random.Random(seed+1)
    for k in range(1024):
        a,b=rng.getrandbits(d),rng.getrandbits(d)
        check(o.mul(encode(a),encode(b))==encode(model(a,b)), "holdout transfer")
    comparisons=0
    if exhaustive:
        labels=[encode(a) for a in range(1<<d)]
        check(len(set(labels))==1<<d,"noninjective encoding")
        # Full decoder from labels, valid for this small group.
        decode={label:x for x,label in enumerate(labels)}
        if source is h_s4_quotient.mul:
            reconstructed=0
            for letter in h_s4_quotient.witness_code()[1]:
                old=h_s4_quotient.CODES[abs(letter)]
                if letter<0: old=h_s4_quotient.inverse(old)
                reconstructed=model(reconstructed,decode[o.token(old)])
            check(encode(reconstructed)==o.token(640),"H marked witness transfer")
        for a in range(1<<d):
            for b in range(1<<d):
                check(decode[o.mul(labels[a],labels[b])]==model(a,b),"full transfer")
                comparisons+=1
    print(dict(name=name,n=n,bits=d,group_order=2**d,training_products=calls,
        samples=samples,compile_seconds=round(elapsed,4),heldout=1024,
        exhaustive_products=comparisons,full_decoder=exhaustive),flush=True)

def main():
    run("H actual opaque quotient",4,h_s4_quotient.mul,1029,True)
    run("independent dihedral D8",2,dihedral,1030,True)
    for n in (8,15):
        d,m=family(n)
        run("synthetic opaque",n,m,1030+n)
    o=Oracle(3,quaternion,1031)
    try:
        recover(2,o.mul,o.sample,o.identity)
    except Reject as e:
        print(dict(negative="Q8",rejected=str(e)),flush=True)
    else: raise AssertionError("Q8 accepted")
if __name__=="__main__": main()
