#!/usr/bin/env python3
"""
Intrinsic height/norm constraint — characterize the "1 + v" family over the rotation lattice.

The six prime-5 generators (1±2i, 1±2j, 1±2k) are "1 + v" for v in the norm-4 shell of the
primitive rotation lattice  Λ = 2Z³ + Z(1,1,1)  (q = x²+y²+z²).  CONIC.md shows projective
agreement alone admits alternatives (11−4i norm 137, 177−88i norm 39073, …).  This script
isolates the intrinsic structure that selects the norm-5 shell: the sign line L = Z(1,1,1)
is the radical of the alternating bracket (bridge.py), hence NOT a rotation, so the rotation
family must live in the even coset 2Z³; its minimal nonzero shell is the six norm-4 vectors,
and "1 + (minimal rotation vector)" is exactly the six norm-5 generators.
"""
from itertools import product


def q(v):
    return sum(x * x for x in v)


def lattice_vectors(bound):
    """Λ = 2Z³ + Z(1,1,1):  v = (2a+n, 2b+n, 2c+n) with n ∈ {0,1}."""
    out = []
    for n in (0, 1):
        for a, b, c in product(range(-bound, bound + 1), repeat=3):
            out.append((2 * a + n, 2 * b + n, 2 * c + n))
    return out


def main():
    vecs = lattice_vectors(3)
    # minimal norm overall, and per coset (even n=0, odd n=1)
    even = [v for v in vecs if all(x % 2 == 0 for x in v)]
    odd = [v for v in vecs if all(x % 2 == 1 for x in v)]
    print("minimal norm overall:", min(q(v) for v in vecs if v != (0, 0, 0)))
    print("minimal norm even coset 2Z³:", min(q(v) for v in even if v != (0, 0, 0)))
    print("minimal norm odd coset 2Z³+(1,1,1):", min(q(v) for v in odd))
    print()

    norm4 = sorted(v for v in vecs if q(v) == 4)
    norm3 = sorted(v for v in vecs if q(v) == 3)
    print("norm-4 shell (should be ±2 axes):", norm4)
    print("norm-3 shell (should be ±(1,1,1), the sign line):", norm3)
    print()

    # the six prime-5 generators are "1 + v" for v in the norm-4 shell
    # (embed v as the pure quaternion (0,v); the quaternion is (1, v) i.e. 1 + v1 i + v2 j + v3 k)
    gens = [(1, v[0], v[1], v[2]) for v in norm4]
    print("'1 + v' for v in norm-4 shell (quaternion = (1, v)):")
    for g in gens:
        print(f"  {g}   norm = {sum(x*x for x in g)}")
    print()

    # the norm-3 shell "1 + (1,1,1)" gives (1,1,1,1), norm 4 = 2²  (NOT prime — the sign line)
    for v in norm3:
        g = (1, v[0], v[1], v[2])
        print(f"'1 + {v}' = {g}  norm = {sum(x*x for x in g)}  (sign line — excluded, not a rotation)")
    print()

    # the alternative 11−4i = (11,−4,0,0) = "1 + (10,−4,0)"; (10,−4,0) is an even-coset vector
    v_alt = (10, -4, 0)
    print(f"alternative 11−4i = 1 + {v_alt};  v_alt in even coset = {all(x%2==0 for x in v_alt)},  q(v_alt) = {q(v_alt)}")
    print(f"  quaternion (11,−4,0,0) norm = 121+16 = 137")
    print()
    print("CONCLUSION: the sign line (1,1,1) is the bracket radical (bridge.py), excluded from rotations,")
    print("so the rotation family is the even coset 2Z³. Its minimal nonzero shell is norm 4 (six vectors),")
    print("giving the six norm-5 generators. Norm 5 = 2²+1 is the minimal PRIME norm = 1 mod 4 (split in B).")
    print("Within the even coset, 'minimal norm' is still a selection rule — higher even vectors")
    print("(e.g. (10,−4,0), norm 116) give the norm-137 alternatives. The intrinsic bound is therefore:")
    print("  (i)  sign-line exclusion  (radical, not a rotation)  — forces the even coset;")
    print("  (ii) minimal-norm selection within the even coset  —  ±2 axes, norm 5.")
    print("(ii) remains an imposed minimization unless an independent measurement or order structure supplies it.")


if __name__ == "__main__":
    main()
