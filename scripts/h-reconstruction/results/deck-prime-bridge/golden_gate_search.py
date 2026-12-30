#!/usr/bin/env python3
"""Golden-gate prime search — surface the structure of the projective orders.

Scans primes p ≡ 1 (mod 4) and records the golden gate's class (PGL2/PSL2) and projective
order, flagging the *maximal-order* primes (order = p−1 for PGL2, (p−1)/2 for PSL2) — the
arithmetic analog of "optimal"/Ramanujan behaviour. Standard library only.
"""
import sys


def legendre(a, p):
    r = pow(a, (p - 1) // 2, p)
    return 1 if r == 1 else (-1 if r == p - 1 else 0)


def primes_upto(n):
    s = bytearray(b"\x01") * (n + 1)
    s[0] = s[1] = 0
    for i in range(2, int(n ** 0.5) + 1):
        if s[i]:
            s[i*i::i] = b"\x00" * ((n - i*i) // i + 1)
    return [i for i in range(n + 1) if s[i]]


def sqrt_minus_one(p):
    for s in range(2, p):
        if (s * s + 1) % p == 0:
            return s
    raise ValueError(p)


def mul_order(a, p):
    a %= p
    if a == 0:
        return 0  # degenerate (gate reduces to 0)
    x, k = a, 1
    while x != 1:
        x = (x * a) % p
        k += 1
    return k


def golden_gate(p):
    lp = legendre(5, p)
    s = sqrt_minus_one(p)
    ratio = ((1 + 2 * s) % p) * pow((1 - 2 * s) % p, -1, p) % p
    return lp, mul_order(ratio, p)


def main():
    bound = int(sys.argv[1]) if len(sys.argv) > 1 else 1000
    ps = [p for p in primes_upto(bound) if p > 5 and legendre(-1, p) == 1]  # p ≡ 1 mod 4, skip 5 (degenerate norm)
    maximal, others = [], []
    for p in ps:
        lp, order = golden_gate(p)
        max_order = (p - 1) if lp == -1 else (p - 1) // 2
        (maximal if order == max_order else others).append((p, lp, order, max_order))
    print(f"primes p ≡ 1 mod 4 up to {bound}: {len(ps)}")
    print(f"MAXIMAL-ORDER primes: {len(maximal)}")
    for p, lp, order, mo in maximal:
        print(f"  p={p:4d}  (5/p)={lp:+d}  order={order:4d} = max {mo}")
    print(f"non-maximal: {len(others)}  (sample: "
          + ", ".join(f"{p}:{o}/{mo}" for p, _, o, mo in others[:8]) + " …)")
    # pattern: for PSL2, order/((p-1)/2) is the "defect"; for PGL2, order/(p-1)
    from collections import Counter
    defect = Counter()
    for p, lp, order, mo in others:
        # defect denominator: how much smaller than max
        d = mo // order
        defect[( "PGL2" if lp == -1 else "PSL2", d)] += 1
    print("order-defect distribution (class, max/order):", dict(defect))


if __name__ == "__main__":
    main()
