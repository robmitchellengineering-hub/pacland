#!/usr/bin/env python3
"""Replay: the S4 cross-shadow transport (binary rank geometry = K4 vertex automorphisms)."""
import itertools, json, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "src"))
from pacland.h_cross_align import verify_s4_transport, invariant_under_edge_perm

lat = json.loads((Path(__file__).resolve().parents[2] / "docs/research/H-INFINITY-BINARY-LATTICE-AUGMENTATION-FILTRATION.json").read_text())
subset = lat["subset"]
r = verify_s4_transport(subset)
assert r["all_preserving"] == 24 and r["induced_preserving"] == 24 and r["distinct_edge_perms"] == 24, r
induced_set = {tuple(ep) for ep in r["edge_perms"]}
non_induced = next(tuple(ep) for ep in itertools.permutations(range(6)) if tuple(ep) not in induced_set)
assert not invariant_under_edge_perm(subset, list(non_induced)), "negative control failed"
print("PASS S4 transport: 24/24 K4 vertex automorphisms preserve the rank function (24 distinct), non-induced edge-perm rejected")
