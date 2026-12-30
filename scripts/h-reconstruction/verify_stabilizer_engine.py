#!/usr/bin/env python3
"""Replay: the H cubic-tensor stabiliser Lie algebra (all authoritative certificates, exact)."""
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "src"))
from pacland.h_stabilizer import (stabilizer_dimension, lower_central_series, centres,
                                  semidirect_decomposition, derived_rank)

sd = stabilizer_dimension()
assert sd["dimension"] == 198 and sd["errors"] == 0, sd
lcs = lower_central_series()
assert lcs["series"] == [193, 107, 38, 6, 0], lcs
assert lcs["graded_dimensions"] == [86, 69, 32, 6], lcs
assert lcs["nilpotency_class"] == 4
c = centres()
assert c["nilpotent_centre"] == 14 and c["full_centre"] == 0, c
dec = semidirect_decomposition()
assert dec["decomposition"] == "n_193 ⋊ Q^5" and dec["complement_gram_det"] == "5905580032", dec
dr = derived_rank()
assert dr["total"] == 193, dr
print("PASS stabiliser: dim 198, errors 0, LCS 193->107->38->6->0 (graded 86,69,32,6), centre (14,0), n_193 ⋊ Q^5, det 5905580032")
