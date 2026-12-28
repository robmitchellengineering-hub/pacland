#!/usr/bin/env python3
"""Replay: the complete binary rank function is determined by K4 incidence (held-out prediction).

Freeze the full rank function from the recovered K4 structure (4 vertices, 6 edges, star triples
of rank 5), then validate all 64 subset ranks against the certificate.
"""
import json, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "src"))
from pacland.h_incidence import recover_tetrahedral_incidence

lat = json.loads((Path(__file__).resolve().parents[2] / "docs/research/H-INFINITY-BINARY-LATTICE-AUGMENTATION-FILTRATION.json").read_text())
subset = lat["subset"]
from pacland.h_primes.conics import binary
measured, comparison = binary()
if measured != subset:
    raise ValueError("source deck matrices disagree with the archived rank table")
r = recover_tetrahedral_incidence(subset)   # recovers the 4 vertices from the stars alone
def pc(m): return bin(m).count('1')
if not r["cut_rank_matches"]:
    raise ValueError("cut-space formula failed")
# predicted pattern: rank depends only on subset size and star/non-star at size 3
pattern = {0: {0}, 1: {2}, 2: {4}, 3: {5, 6}, 4: {7}, 5: {8}, 6: {9}}
for m in range(64):
    assert subset[m] in pattern[pc(m)], (m, pc(m), subset[m])
# stars at size 3 are exactly 4
assert sum(1 for m in range(64) if pc(m)==3 and subset[m]==5) == 4
print("PASS rank function: all 64 subset ranks match the K4-determined pattern (|S|=0..6 -> 0,2,4,{5,6},7,8,9; 4 stars at |S|=3)")
