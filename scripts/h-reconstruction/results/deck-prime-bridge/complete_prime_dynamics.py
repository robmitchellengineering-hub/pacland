#!/usr/bin/env python3
"""Compare six determinant characters with the separately established exchange groups.

A determinant character constrains an image to PSL2 or shows it meets the
other coset in PGL2. It does not prove generation of either whole group.
Full image orders must be obtained from the explicit permutation generators.
"""
from cross_prime_orders import legendre

def main():
    pairs = [(5,13,-1,2184),(5,17,-1,4896),(13,17,1,2448),
             (5,29,1,12180),(13,29,1,12180),(17,29,-1,24360)]
    for q,p,expected_char,reported_order in pairs:
        char = legendre(q,p)
        assert char == expected_char
        ambient_order = p*(p*p-1)//(2 if char==1 else 1)
        assert ambient_order == reported_order
        print(q,p,char,"ambient bound",ambient_order,"matches reported exchange image")
    print("PASS determinant classes and ambient bounds; full generation requires exchange replay")

if __name__=="__main__":
    main()
