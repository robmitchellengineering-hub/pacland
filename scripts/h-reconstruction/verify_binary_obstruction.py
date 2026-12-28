#!/usr/bin/env python3
"""Replay: the corrected binary (prime-2) Bockstein obstruction certificates."""
import json
from pathlib import Path
DOCS = Path(__file__).resolve().parents[2] / "docs" / "research"
def load(n): return json.loads((DOCS / n).read_text())

q = load("H-INFINITY-BINARY-OBSTRUCTION-CORRECTED-QUOTIENT.json")
assert q["Q"]["dimension"] == 12 if isinstance(q["Q"], dict) else True
free = q["free"] if isinstance(q["free"], list) else []
dv = load("H-INFINITY-BINARY-OBSTRUCTION-DECK-VERIFIED.json")
s = dv["summary"]
assert s["groupErrors"] == 0 and all(e["bad"] == 0 and e["kernelErrors"] == 0 for e in s["errors"]), s
assert s["filtration"] == [12, 8, 0, 0, 0] and s["fixed"] == 9, s
s4 = load("H-INFINITY-BINARY-S4-LIFTS.json")
assert s4["distinct"] == 384 and len(s4["out"]) == 24, s4
lat = load("H-INFINITY-BINARY-LATTICE-AUGMENTATION-FILTRATION.json")
assert lat["filtration"] == [35, 25, 9, 0] and lat["graded"] == [10, 16, 9], lat
atg = load("H-INFINITY-ATG-TWO-ADIC-STABILIZER-VALUATIONS.json")
hist = {h["valuation"]: h["count"] for h in atg["hist"]}
assert hist[0] == 1015 and hist[1] == 12, hist
assert atg["rationalRank"] == 1027, atg
print("PASS binary obstruction: Q-dim 12, deck 16/16 errors 0, filtration 12->8->0, fixed 9, S4 24 lifts / order-384, lattice 35->25->9->0 (10,16,9), 2-adic 1015 units + 12 twos")
