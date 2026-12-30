"""Independent permutation model for the H ten-bit class-two quotient."""
from itertools import combinations
from sympy.combinatorics import Permutation, PermutationGroup

pairs = list(combinations(range(4), 2))

def mul(a, b, n, edges):
    c = a ^ b
    for k, (i, j) in enumerate(edges):
        c ^= (((a >> j) & 1) * ((b >> i) & 1)) << (n + k)
    return c

def proj(a, k):
    i, j = pairs[k]
    return ((a >> i) & 1) | (((a >> j) & 1) << 1) | (((a >> (4 + k)) & 1) << 2)

def perm(a):
    return Permutation([k * 8 + mul(proj(a, k), x, 2, [(0, 1)])
                        for k in range(6) for x in range(8)])

def main():
    G = PermutationGroup([perm(1 << i) for i in range(4)])
    if len({tuple(proj(a, k) for k in range(6)) for a in range(1024)}) != 1024:
        raise AssertionError("nonfaithful projection")
    if not all(proj(mul(a, b, 4, pairs), k) == mul(proj(a, k), proj(b, k), 2, [(0, 1)])
               for a in range(1024) for b in [1, 2, 4, 8] for k in range(6)):
        raise AssertionError("projection not homomorphic on generators")
    actual = (G.order(), G.derived_subgroup().order(), G.center().order())
    if actual != (1024, 64, 64):
        raise AssertionError(actual)
    print("Faithful six-pair embedding: all 1024 distinct; 24576 generator product checks")
    print("Independent SymPy permutation group:", actual[0])
    print("Derived subgroup:", actual[1])
    print("Center:", actual[2])
    print("Abelianization order:", actual[0] // actual[1])

if __name__ == "__main__":
    main()
