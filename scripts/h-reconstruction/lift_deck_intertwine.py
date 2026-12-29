#!/usr/bin/env python3
"""Linear deck-intertwining solve for the coherent S4 section's lift to GL(35,F2).

The deck intertwining P A_h = A_{p(h)} P is LINEAR in the 1225 entries of P (unlike conjugation
normalisation, which involves P^-1). Solve it for each of the 3 adjacent transpositions. A nonzero
solution space means the LINEAR part of the lift is unobstructed (the nonlinear normalisation is a
separate, later check).
"""
import json
from pathlib import Path

root = Path(__file__).resolve().parents[2] / "docs" / "research"
deck = json.loads((root / "H-INFINITY-DECK-INTEGRAL-ACTIONS.json").read_text())["actions"]
A = [[[int(x) % 2 for x in row] for row in m] for m in deck]  # 16 x 35 x 35 over F2
section = json.loads((root / "H-TENSOR-COHERENT-QUOTIENT-DEC30.json").read_text())["originalCoordinateGenerators"]
perms = [tuple(g["permutation"]) for g in section]

def perm_mask(perm, mask):
    out = 0
    for i in range(4):
        if (mask >> i) & 1:
            out |= (1 << perm[i])
    return out

def gf2_rank(vecs):
    basis = {}
    for v in vecs:
        x = v
        while x:
            p = x.bit_length() - 1
            if p in basis: x ^= basis[p]
            else: basis[p] = x; break
    return len(basis)

N = 35
for perm in perms:
    eqs = []
    for h in range(16):
        Ah = A[h]
        Ap = A[perm_mask(perm, h)]
        for r in range(N):
            for c in range(N):
                coeff = 0
                # (P Ah)[r][c] = sum_k P[r][k] Ah[k][c]  -> var r*N+k
                for k in range(N):
                    if Ah[k][c]:
                        coeff ^= (1 << (r*N + k))
                # (Ap P)[r][c] = sum_k Ap[r][k] P[k][c] -> var k*N+c
                for k in range(N):
                    if Ap[r][k]:
                        coeff ^= (1 << (k*N + c))
                eqs.append(coeff)
    rank = gf2_rank(eqs)
    print(f"perm {perm}: deck-intertwining system rank {rank} over {N*N} variables -> kernel dim {N*N - rank}")
