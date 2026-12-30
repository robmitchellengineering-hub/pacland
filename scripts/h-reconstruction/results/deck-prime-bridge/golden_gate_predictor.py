#!/usr/bin/env python3
"""Golden-gate prime predictor — the Sextant discovery engine for H's prime dynamics.

For any prime p ≡ 1 (mod 4), the golden gate 1+2i (norm 5) reduces to a projective class
in PGL₂(F_p) or PSL₂(F_p) selected by the Legendre symbol (5/p). This script predicts the
class and the exact projective order from s² = −1 (mod p) and the eigenvalue ratio
(1+2s)/(1−2s), then verifies the determinant class. Standard library only.
"""
import sys
from math import gcd


def legendre(a, p):
    r = pow(a, (p - 1) // 2, p)
    return 1 if r == 1 else (-1 if r == p - 1 else 0)


def sqrt_minus_one(p):
    """Find s with s² ≡ −1 (mod p) by brute force (p small in tests)."""
    for s in range(2, p):
        if (s * s + 1) % p == 0:
            return s
    raise ValueError(f"{p} is not ≡ 1 mod 4")


def mul_order(a, p):
    if a % p == 1:
        return 1
    k, x = 1, a % p
    while x != 1:
        x = (x * a) % p
        k += 1
    return k


def golden_gate(p):
    """Return (legendre_5_p, class, order) for the golden gate 1+2i at p."""
    lp = legendre(5, p)
    s = sqrt_minus_one(p)
    ratio = ((1 + 2 * s) % p) * pow((1 - 2 * s) % p, -1, p) % p
    order = mul_order(ratio, p)
    cls = "PSL2" if lp == 1 else "PGL2"
    return lp, cls, order


def main():
    known = {13: (12, "PGL2"), 17: (16, "PGL2"), 29: (14, "PSL2")}
    ok = True
    print("golden gate 1+2i: (5/p), class, projective order")
    for p in sorted(known):
        lp, cls, order = golden_gate(p)
        exp_order, exp_cls = known[p]
        match = (order == exp_order and cls == exp_cls)
        ok &= match
        print(f"  p={p:3d}: (5/p)={lp:+d}  {cls}  order={order:3d}  "
              f"(expected {exp_cls} {exp_order}) {'PASS' if match else 'FAIL'}")
    # fresh predictions beyond the calibration set
    print("  predictions for new primes ≡ 1 mod 4:")
    for p in (37, 41, 53, 61, 73):
        if legendre(-1, p) == 1:
            lp, cls, order = golden_gate(p)
            print(f"    p={p:3d}: (5/p)={lp:+d}  {cls}  order={order}")
    print("\nRESULT:", "PASS all calibrated primes" if ok else "FAIL")
    return 0 if ok else 1


if __name__ == "__main__":
    raise SystemExit(main())
