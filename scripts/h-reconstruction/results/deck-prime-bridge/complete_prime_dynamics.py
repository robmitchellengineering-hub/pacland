#!/usr/bin/env python3
"""
Complete independent prime dynamics — the Legendre symbols determine ALL six PGL₂/PSL₂ classes.

For acting prime q (the norm of a quaternion element) and target prime p, the determinant of the
matrix reduction is q mod p, so the Legendre symbol (q/p) selects PGL₂ (non-square) vs PSL₂ (square).
This script verifies all six (acting, target) pairs from EXCHANGES.md against the Legendre symbols,
and checks the group orders p(p²−1) / p(p²−1)/2 — an independent quadratic-reciprocity datum.
"""


def legendre(a, p):
    a %= p
    if a == 0:
        return 0
    r = pow(a, (p - 1) // 2, p)
    return 1 if r == 1 else -1


def main():
    # (acting prime q, target prime p, group from EXCHANGES.md)
    pairs = [
        (5, 13, "PGL2", 2184),
        (5, 17, "PGL2", 4896),
        (13, 17, "PSL2", 2448),
        (5, 29, "PSL2", 12180),
        (13, 29, "PSL2", 12180),
        (17, 29, "PGL2", 24360),
    ]
    print("Acting q  Target p   (q/p)   det class   group(EXCHANGES)  order  check")
    all_ok = True
    for q, p, expected_group, expected_order in pairs:
        sym = legendre(q, p)
        det = "non-square(PGL2)" if sym == -1 else "square(PSL2)"
        got_group = "PGL2" if sym == -1 else "PSL2"
        order = p * (p * p - 1) if sym == -1 else p * (p * p - 1) // 2
        ok = (got_group == expected_group) and (order == expected_order)
        all_ok &= ok
        print(f"  {q:>2}      {p:>3}      {sym:>+3}    {det:>17}   {expected_group:>4}       {order:>6}  {'OK' if ok else 'FAIL'}")
    print()
    print("ALL SIX DETERMINANT CLASSES FIXED BY LEGENDRE SYMBOLS" if all_ok else "MISMATCH")
    print()
    print("The complete prime dynamics (which acting prime gives PGL₂ vs PSL₂ at which target, hence")
    print("the six group orders and the Move^112/84/48 isolation powers) is fixed by the Legendre")
    print("symbols (q/p) — a quadratic-reciprocity datum independent of the quaternion exchange table.")


if __name__ == "__main__":
    main()
