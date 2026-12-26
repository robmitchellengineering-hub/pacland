#!/usr/bin/env python3
"""Exact projective order of the calibrated axis move, without the exchange table.

A determinant character does NOT determine projective order. Since these target
primes split x^2+1, diagonalize the explicitly specified quaternion 1+2i.
The resulting eigenvalue ratio determines its projective order.
This calculation assumes that generator; it is not independent operational data.
"""
from math import gcd

def legendre(a, p):
    r = pow(a % p, (p-1)//2, p)
    return -1 if r == p-1 else r

def order_of_norm5(p):
    """Order of the calibrated 1+2i for the split targets p != 5."""
    s = next(i for i in range(p) if i*i % p == p-1)
    assert (1-2*s) % p and (1+2*s) % p
    r = (1+2*s) * pow((1-2*s)%p,-1,p) % p
    return next(n for n in range(1,p) if pow(r,n,p)==1)

def main():
    orders = {p: order_of_norm5(p) for p in (13,17,29)}
    assert orders == {13:12,17:16,29:14}
    for p,n in orders.items():
        print(p, "determinant character", legendre(5,p), "actual order",n)
    expected={112:{13:3,17:1,29:1},84:{13:1,17:4,29:1},48:{13:1,17:1,29:7}}
    for k,signature in expected.items():
        got={p:n//gcd(n,k) for p,n in orders.items()}
        assert got==signature
        print("power",k,got)
    # A nonsquare determinant need not have maximum order:
    assert legendre(5,13)==-1 and pow(5,2,13)==12 and pow(5,4,13)==1
    print("PASS exact calibrated orders and isolation; determinant-only inference refuted")

if __name__=="__main__":
    main()
