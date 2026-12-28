#!/usr/bin/env python3
"""Replay: recover the Eisenstein structure from the H interaction matrix (blinded experiment B)."""
import json, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "src"))
from pacland.h_quadratic import recover_quadratic_structure

d = json.loads((Path(__file__).resolve().parents[2] / "docs/research/H-INFINITY-DECK-EXACT-RATIONAL-EISENSTEIN.json").read_text())
Z = [[int(x) for x in row] for row in d["Z"]]
r = recover_quadratic_structure(Z, int(d["Zden"]))
assert r["is_eisenstein"] and r["discriminant"] == -3 and r["trace"] == -1 and r["determinant"] == 1, r
# negative control: not a cube root of unity
c = recover_quadratic_structure([[2,1],[1,3]])
assert not c["is_eisenstein"], c
print("PASS Eisenstein recovery: Z -> trace -1, det 1, disc -3 (x^2+x+1=0, norm a^2-ab+b^2, 6 units); control rejected")
