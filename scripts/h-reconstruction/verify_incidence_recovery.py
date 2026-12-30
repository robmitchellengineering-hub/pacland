#!/usr/bin/env python3
"""Replay: recover tetrahedral incidence from unlabelled subset ranks (blinded experiment A)."""
import json, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "src"))
from pacland.h_incidence import recover_tetrahedral_incidence

lat = json.loads((Path(__file__).resolve().parents[2] / "docs/research/H-INFINITY-BINARY-LATTICE-AUGMENTATION-FILTRATION.json").read_text())
r = recover_tetrahedral_incidence(lat["subset"])
assert sorted(r["vertices"]) == [0, 1, 2, 3], r
assert len(r["stars"]) == 4 and r["recovered_without_labels"], r
# negative control: six generic rank-2 spaces (independent) -> all triples rank 6, no stars
generic = [bin(m).count('1') * 2 for m in range(64)]  # independent spaces: rank = 2 * popcount
try:
    recover_tetrahedral_incidence(generic)
    raise AssertionError("generic spaces should NOT have stars (negative control failed)")
except ValueError as e:
    assert "expected 4 stars" in str(e) or "rank" in str(e), e
print("PASS incidence recovery: 4 stars -> vertices {0,1,2,3} from unlabelled subset ranks; generic control has no stars")
