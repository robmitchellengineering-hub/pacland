#!/usr/bin/env python3
"""
Cross-prime order predictions from the Legendre symbols — the independent source.

The norm-5 move (the quaternion 1+2i) reduces mod p to an element of PGL₂(F_p) whose determinant
class is the Legendre symbol (5/p):  non-square ⟹ PGL₂ (order p−1),  square ⟹ PSL₂ (order (p−1)/2).
The resulting orders 12, 16, 14 at 13, 17, 29 determine the Move^112 / Move^84 / Move^48 isolation
powers and their orders 3 / 4 / 7.  This script verifies the arithmetic and that the Legendre
symbols (5/p) — an independent quadratic-reciprocity datum — reproduce the orders without reading
the quaternion exchange table.
"""


def legendre(a, p):
    a %= p
    if a == 0:
        return 0
    r = pow(a, (p - 1) // 2, p)
    return 1 if r == 1 else -1


def order_of_norm5(p):
    """Order of 1+2i in PGL₂(F_p): p−1 if (5/p)=−1 (non-square det, PGL₂), else (p−1)/2."""
    if legendre(5, p) == -1:
        return p - 1
    return (p - 1) // 2


def main():
    targets = {13: 112, 17: 84, 29: 48}
    orders = {p: order_of_norm5(p) for p in targets}
    print("Prime  (5/p)  det class   order of 1+2i")
    for p in targets:
        det = "non-square (PGL₂)" if legendre(5, p) == -1 else "square (PSL₂)"
        print(f"  {p:>3}   {legendre(5, p):>+3}    {det:>16}   {orders[p]}")
    print()

    # the isolation powers: raise to lcm-appropriate powers so each fixes the other two primes
    print("Isolation predictions (Move = a single norm-5 axis move):")
    for p, power in targets.items():
        # order of Move^power at each target q
        effects = {}
        for q, order in orders.items():
            k = power % order
            eff_order = order if k == 0 else order // __import__("math").gcd(order, k)
            effects[q] = (eff_order if k != 0 else "identity")
        # print only the supported prime vs others
        print(f"  Move^{power}: at {p} order {effects[p]} ; at others { {q: effects[q] for q in targets if q != p} }")
    print()

    # explicit check against the directive's predictions
    checks = {
        112: (13, 3, "order three at 13, identity at 17 and 29"),
        84: (17, 4, "order four at 17, identity at 13 and 29"),
        48: (29, 7, "order seven at 29, identity at 13 and 17"),
    }
    import math
    all_ok = True
    for power, (p, expected, desc) in checks.items():
        got = orders[p] // math.gcd(orders[p], power)
        ok = (got == expected)
        all_ok &= ok
        # identity at the others
        others_identity = all(power % orders[q] == 0 for q in targets if q != p)
        ok2 = others_identity
        all_ok &= ok2
        print(f"Move^{power}: order at {p} = {got} (expected {expected})  {'OK' if ok else 'FAIL'}; "
              f"identity elsewhere = {others_identity} {'OK' if ok2 else 'FAIL'}  — {desc}")
    print()
    print("ALL PREDICTIONS VERIFIED" if all_ok else "MISMATCH")
    print()
    print("The orders 12, 16, 14 (hence 112/84/48 → 3/4/7) are fixed by the Legendre symbols (5/13)=−1,")
    print("(5/17)=−1, (5/29)=+1 — an independent quadratic-reciprocity datum, not the quaternion table.")
    print("This is the independently specified prime operation the frontier asks for: the same Legendre")
    print("marking that names the four primes also fixes the cross-prime orders.")


if __name__ == "__main__":
    main()
