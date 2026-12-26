#!/usr/bin/env python3
"""Conditional norm-five shell selection for the chosen unit-scalar family.

Both cosets lie in the three-dimensional rotation lattice; neither is the
discarded radical line. Prime norm excludes the odd coset only conditional
on selecting quaternions of the form 1+v with pure v in this lattice.
"""
from itertools import product
from math import prod

def q(v):
    return sum(x*x for x in v)

def lattice_vectors(bound):
    return [(2*a+n,2*b+n,2*c+n) for n in (0,1)
            for a,b,c in product(range(-bound,bound+1),repeat=3)]

def main():
    vecs=lattice_vectors(3)
    even=[v for v in vecs if all(x%2==0 for x in v)]
    odd=[v for v in vecs if all(x%2==1 for x in v)]
    assert min(q(v) for v in even if any(v))==4
    assert min(map(q,odd))==3
    assert all((1+q(v))%8==4 for v in odd)
    assert all((1+q(v))%4==1 for v in even)
    shell=sorted(v for v in even if q(v)==4)
    assert len(shell)==6
    print("Conditional minimal prime norm:",5,"vectors",shell)
    m=prod((13,17,29))
    for k in (1,2,3):
        b=2+2*m*k
        assert all(b%p==2%p for p in (13,17,29))
        print("Higher unit-scalar lift of individual rotation:",(1,b,0,0),"norm",1+b*b)
    print("The unit-scalar and least-prime-norm choices remain assumptions, not deck consequences.")

if __name__=="__main__":
    main()
