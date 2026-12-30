#!/usr/bin/env python3
"""Replay: matched-object distinctiveness controls (blinded experiment F)."""
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "src"))
from pacland.h_controls import distinctiveness_controls
r = distinctiveness_controls(3)
assert r["levi_civita_stabiliser"] == 8, r
assert r["rescaled_by_3"] == 8, r          # scale-invariant
assert r["perturbed_one_entry"] < 8, r     # sharp (drops under perturbation)
assert r["unrelated_symmetric_tensor"] != 8, r
assert r["distinctive"], r
print(f"PASS distinctiveness: Levi-Civita->8, perturbed->{r['perturbed_one_entry']}, rescaled->8, unrelated-symmetric->{r['unrelated_symmetric_tensor']} (sharp + scale-invariant distinguisher)")
