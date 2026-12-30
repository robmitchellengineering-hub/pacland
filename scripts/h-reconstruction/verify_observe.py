#!/usr/bin/env python3
"""Replay: the unified structure-discovery router routes all observation types + rejects unknown."""
import json, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "src"))
from pacland.h_observe import discover_structure

levi = [[[0,0,0],[0,0,1],[0,-1,0]],[[0,0,-1],[0,0,0],[1,0,0]],[[0,1,0],[-1,0,0],[0,0,0]]]
assert discover_structure({"type":"tensor","data":levi})["result"]["dimension"] == 8
lat = json.loads((Path(__file__).resolve().parents[2] / "docs/research/H-INFINITY-BINARY-LATTICE-AUGMENTATION-FILTRATION.json").read_text())
r = discover_structure({"type":"subset_ranks","data":lat["subset"]})
assert r["result"]["vertices"] == [0,1,2,3]
d = json.loads((Path(__file__).resolve().parents[2] / "docs/research/H-INFINITY-DECK-EXACT-RATIONAL-EISENSTEIN.json").read_text())
Z = [[int(x) for x in row] for row in d["Z"]]
r = discover_structure({"type":"matrix","data":Z,"denominator":int(d["Zden"])})
assert r["result"]["is_eisenstein"]
assert "unknown" in discover_structure({"type":"bogus","data":[]})["error"]
print("PASS unified router: tensor->sl(3)=8, subset_ranks->K4 vertices, matrix->Eisenstein, unknown rejected")
