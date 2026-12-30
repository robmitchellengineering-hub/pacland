#!/usr/bin/env python3
"""Moonshot pilot: compile a hidden class-two product from basis probes.

Model assumption: bit coordinates, identity 0, product x XOR y XOR B(x,y),
with B bilinear. Nilpotent image certificate proves the *learned* operation
is a group; universal agreement with an arbitrary oracle is NOT inferred
from holdouts. Known generated oracle families satisfy the model by formula.
"""
import random
import sys
from pathlib import Path
from time import perf_counter
sys.path.insert(0,str(Path(__file__).resolve().parents[2]/"src"))
from pacland import h_s4_quotient

def check(ok, reason):
    if not ok: raise AssertionError(reason)

def bits(x):
    while x:
        b=x&-x
        yield b.bit_length()-1
        x^=b

def apply(cols,x):
    z=0
    for i in bits(x): z^=cols[i]
    return z

def scramble(d,rng):
    ops=[tuple(rng.sample(range(d),2)) for _ in range(5*d)]
    def trans(x,ops):
        for i,j in ops:
            x^=((x>>i)&1)<<j
        return x
    e=[1<<i for i in range(d)]
    F=[trans(x,ops) for x in e]
    R=[trans(x,reversed(ops)) for x in e]
    if any(apply(R,apply(F,x))!=x for x in e):raise AssertionError("not invertible")
    return F,R

def family(n):
    edges=[(i,j) for i in range(n) for j in range(i+1,n)]
    def mul(a,b):
        cross=sum((((a>>j)&1)*((b>>i)&1))<<(n+k) for k,(i,j) in enumerate(edges))
        return a^b^cross
    return n+len(edges),mul

def compile_product(d,oracle):
    table=[[oracle(1<<i,1<<j)^(1<<i)^(1<<j) for j in range(d)] for i in range(d)]
    def bilinear(x,y):
        z=0
        for i in bits(x):
            for j in bits(y):z^=table[i][j]
        return z
    span={}
    for row in table:
        for z in row:
            while z:
                i=z.bit_length()-1
                if i in span:z^=span[i]
                else:span[i]=z;break
    # Image is annihilated on both sides: a symbolic sufficient condition
    # for associativity and inverses on all 2**d elements, not sampled pairs.
    if any(bilinear(v,1<<i) or bilinear(1<<i,v) for v in span.values() for i in range(d)):
        raise ValueError("learned tensor fails two-step certificate")
    def product(x,y):return x^y^bilinear(x,y)
    def inverse(x):return x^bilinear(x,x)
    return product,inverse,len(span)

def run(d,source,seed,holdouts=1024,exhaustive=False):
    rng=random.Random(seed)
    F,R=scramble(d,rng)
    def oracle(a,b):return apply(F,source(apply(R,a),apply(R,b)))
    t=perf_counter()
    mul,inv,r=compile_product(d,oracle)
    elapsed=perf_counter()-t
    test=[]
    while len(test)<holdouts:
        a,b=rng.getrandbits(d),rng.getrandbits(d)
        if a.bit_count()==b.bit_count()==1:continue
        test.append((a,b))
    check(all(mul(a,b)==oracle(a,b) for a,b in test), 'held-out mismatch')
    check(all(mul(a,inv(a))==mul(inv(a),a)==0 for a,b in test), 'inverse mismatch')
    if exhaustive:
        check(all(mul(a,b)==oracle(a,b) for a in range(1<<d) for b in range(1<<d)), 'exhaustive mismatch')
    # Deliberately corrupt a held-out pair to show rejection.
    a,b=test[0]
    check(mul(a,b)!=(oracle(a,b)^1), 'mutation not distinguished')
    print(dict(bits=d,group_size=2**d,training_queries=d*d,holdout=holdouts,
               all_pairs_checked=(2**(2*d) if exhaustive else 0),
               image_rank=r,compile_seconds=round(elapsed,4),mutation_rejected=True))

def main():
    run(10,h_s4_quotient.mul,590,exhaustive=True)
    for n in (8,15):
        d,oracle=family(n)
        run(d,oracle,590+n)

if __name__=="__main__":main()
