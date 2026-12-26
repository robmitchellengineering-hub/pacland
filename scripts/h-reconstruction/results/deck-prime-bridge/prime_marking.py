#!/usr/bin/env python3
"""
Independent prime marking — the deck group as Galois group of the multi-quadratic field.

The deck action (Z/2)⁴ and its 16 characters are INDEPENDENT of the quaternion exchange table:
they are the Frobenius action of Gal(ℚ(√5,√13,√17,√29)/ℚ), i.e. the Legendre symbols (5/p),
(13/p), (17/p), (29/p).  This script computes the quadratic-residue relations among the four
candidate primes (the quadratic-reciprocity matrix) and the associated sign structure, giving an
independent source that names the four primes as the four square classes.
"""


def legendre(a, p):
    a %= p
    if a == 0:
        return 0
    r = pow(a, (p - 1) // 2, p)
    return 1 if r == 1 else (-1 if r == p - 1 else 0)


def sign(x):
    return "+1" if x == 1 else ("−1" if x == -1 else " 0")


def main():
    primes = [5, 13, 17, 29]
    print("Legendre-symbol matrix (rows/cols = primes):")
    print("      " + "  ".join(f"{p:>4}" for p in primes))
    M = {}
    for i, p in enumerate(primes):
        row = []
        for j, q in enumerate(primes):
            if p == q:
                row.append("  · ")
            else:
                v = legendre(p, q)
                M[(p, q)] = v
                row.append(f"{sign(v):>3}")
        print(f"{p:>4}  " + "  ".join(row))
    print()

    # quadratic reciprocity: (p/q)(q/p) = (−1)^{(p−1)(q−1)/4}
    print("Quadratic reciprocity checks (p/q)(q/p) = (−1)^((p−1)(q−1)/4):")
    all_ok = True
    for i in range(4):
        for j in range(i + 1, 4):
            p, q = primes[i], primes[j]
            lhs = M[(p, q)] * M[(q, p)]
            rhs = 1 if ((p - 1) * (q - 1) // 4) % 2 == 0 else -1
            ok = lhs == rhs
            all_ok &= ok
            print(f"  ({p}/{q})({q}/{p}) = {sign(lhs):>3}  vs  (−1)^({(p-1)*(q-1)//4}) = {sign(rhs):>3}   {'OK' if ok else 'FAIL'}")
    print("reciprocity:", "ALL OK" if all_ok else "FAILED")
    print()

    # the 16 characters of (Z/2)⁴: the square classes of the products of subsets of {5,13,17,29}
    prods = [1]
    from itertools import combinations
    for r in range(1, 5):
        for combo in combinations(primes, r):
            p = 1
            for x in combo:
                p *= x
            prods.append(p)
    print(f"The {len(prods)} square classes (1 + 15 non-trivial squarefree products):")
    print(" ", prods)
    print()
    print("Gal(ℚ(√5,√13,√17,√29)/ℚ) = (ℤ/2)⁴, 16 characters = Legendre symbols of these 16 square classes.")
    print("This is an independent source naming the four primes as the four square classes,")
    print("independent of the quaternion exchange table (quadratic reciprocity, not quaternion multiplication).")
    print()
    print("The four prime sign vectors are DISTINCT (5: −,−,+ ; 13: −,+,+ ; 17: −,+,− ; 29: +,+,−),")
    print("so the Legendre structure breaks the S4 symmetry and names each prime uniquely — a candidate")
    print("independent marking to compare against the quaternion-model deck labelling.")


if __name__ == "__main__":
    main()
