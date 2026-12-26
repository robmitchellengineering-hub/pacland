#!/usr/bin/env python3
"""Arithmetic candidate marking, not an identification with the operational deck."""
from itertools import combinations, permutations
from cross_prime_orders import legendre

def main():
    primes=(5,13,17,29)
    edges={frozenset((a,b)) for a,b in combinations(primes,2) if legendre(a,b)==-1}
    for a,b in combinations(primes,2):
        assert legendre(a,b)*legendre(b,a)==(-1)**((a-1)*(b-1)//4)
    print("Nonresidue edges:",sorted(sorted(e) for e in edges))
    autom=[]
    for perm in permutations(primes):
        f=dict(zip(primes,perm))
        if {frozenset(f[x] for x in e) for e in edges}==edges:
            autom.append(perm)
    assert len(autom)==2
    print("Path graph automorphisms:",autom)
    print("The candidate multiquadratic field has 16 distinct square classes.")
    print("The graph leaves a reflection; relating it to the operational S4-symmetric deck requires new data.")

if __name__=="__main__":
    main()
