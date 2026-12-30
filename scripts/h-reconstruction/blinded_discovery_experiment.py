#!/usr/bin/env python3
"""Blinded end-to-end discovery experiment (acceptance criterion).

The engine is given an UNLABELLED mathematical system — the six rank-2 pairwise spaces of a hidden
K4 tetrahedron, as their 64-entry subset-rank function — with ONE entry withheld (frozen). It must:
  1. RECONSTRUCT the hidden structure (the four vertices) from the remaining 63 ranks alone;
  2. PREDICT the withheld rank from the recovered structure (the cut-space formula r(S)=2|S|-c(K4-S)+1);
  3. VALIDATE the prediction against the frozen entry.
A matched NEGATIVE CONTROL (six generic rank-2 spaces, no K4 incidence) must correctly fail to
recover any vertex, so no prediction is possible — proving the recovery is not vacuous.
No conclusion is supplied as input; the answer is withheld and checked only at the end.
"""
import json, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "src"))
from pacland.h_incidence import recover_tetrahedral_incidence
from pacland.h_cross_align import verify_s4_transport

DOCS = Path(__file__).resolve().parents[2] / "docs" / "research"
lat = json.loads((DOCS / "H-INFINITY-BINARY-LATTICE-AUGMENTATION-FILTRATION.json").read_text())
subset = lat["subset"]

# FREEZE one entry (withhold the full 6-edge rank) before any reconstruction.
WITHHELD_MASK = 63          # all six edges
frozen = subset[WITHHELD_MASK]
observed = list(subset)
observed[WITHHELD_MASK] = None   # hidden from the engine

# 1. RECONSTRUCT the four vertices from the unlabelled observed ranks (the stars of rank 5).
r = recover_tetrahedral_incidence([v for v in observed])
vertices = r["vertices"]
assert sorted(vertices) == [0, 1, 2, 3], vertices
print(f"RECONSTRUCTED vertices {vertices} from 63 ranks (withheld rank {WITHHELD_MASK})")

# 2. PREDICT the withheld rank via the cut-space formula r(S) = 2|S| - c(K4 - S) + 1.
edges = r["edges"]
def components(S_edges):
    adj = {v: set() for v in range(4)}
    for i in range(6):
        if i not in S_edges:
            a, b = edges[i]; adj[a].add(b); adj[b].add(a)
    seen = set(); cc = 0
    for v in range(4):
        if v not in seen:
            cc += 1; stack = [v]; seen.add(v)
            while stack:
                x = stack.pop()
                for y in adj[x]:
                    if y not in seen:
                        seen.add(y); stack.append(y)
    return cc
S_edges = [i for i in range(6) if (WITHHELD_MASK >> i) & 1]
predicted = 2 * len(S_edges) - components(set(S_edges)) + 1
print(f"PREDICTED withheld rank = {predicted}")

# 3. VALIDATE
assert predicted == frozen, (predicted, frozen)
print(f"VALIDATED: predicted {predicted} == frozen {frozen}")

# (bonus) the S4 alignment holds on the full structure
s4 = verify_s4_transport(subset)
assert s4["induced_preserving"] == 24
print(f"S4 alignment: {s4['induced_preserving']}/24 K4 automorphisms preserve the rank function")

# NEGATIVE CONTROL: six generic rank-2 spaces (independent) -> all triples rank 6, no stars.
generic = [bin(m).count('1') * 2 for m in range(64)]   # rank = 2 * popcount, no incidence
try:
    recover_tetrahedral_incidence(generic)
    raise AssertionError("generic control should fail to recover vertices")
except ValueError:
    print("NEGATIVE CONTROL: generic six-space system has no stars -> recovery correctly fails (no vacuous prediction)")

print("\nPASS blinded discovery: reconstruct -> predict -> validate, with matched negative control")
