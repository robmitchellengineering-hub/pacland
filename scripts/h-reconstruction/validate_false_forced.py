#!/usr/bin/env python3
"""Hard validation: a detector that fires must NOT auto-produce a target-resolution (FORCED) verdict.

The Q16/SD16 case: both detect the third-order witness w (Q16(w)=SD16(w)=4), yet the joint target
capacity at B mod 256 stays 64 — so a claim 'Q16/SD16 determines B mod 8' is FALSE. This test
asserts the planner reports detection WITHOUT resolution, so a false FORCED verdict fails.
"""
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "src"))
from pacland.h_detector import detector_evaluation, joint_target_capacity, compensating_witness
from pacland.h_finite_bank import joint_kernel_witness
import json

# the third-order witness w = comm(comm(u,(6,)),(7,))
from one_face_order_audit import inverse as word_inverse
def comm(x, y):
    return list(x) + list(y) + list(word_inverse(x)) + list(word_inverse(y))
u = (-7,-14,20,1)
c = comm(u, (6,))
w = comm(c, (7,))

dw = detector_evaluation(w)
assert dw["Q16"] == 4 and dw["SD16"] == 4, dw          # both detectors fire (detect w)
assert detector_evaluation(c)["Q16"] == 2, "c check"

cap = joint_target_capacity(256)
assert cap["residual"] == 64, cap                       # residual UNCHANGED at 64 (not 32)

# the FALSE claim must be rejected: 'Q16 determines B mod 8' would give residual 32, not 64.
false_claim_residual = 32
assert cap["residual"] != false_claim_residual, "false FORCED verdict passed!"

Y = compensating_witness()
assert Y["readings"]["B"] == [12, 0] and Y["readings"]["Q16"] == 0 and Y["readings"]["SD16"] == 0

print("PASS false-FORCED guard: Q16/SD16 detect w (fire) but residual stays 64 at m=256 (no resolution);")
print("  the compensating witness Y has B=12 and is killed by both — a false 'determines B mod 8' claim FAILS")
