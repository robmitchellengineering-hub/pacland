"""Class-3 detector evaluations + the observation-capacity distinction (callable).

Distinguishes WITNESS DETECTION from TARGET RESOLUTION:
  - detector_evaluation(word): does each detector (Q16, SD16, A, B, UT4, rho) read the word?
  - joint_target_capacity(): the residual B-ambiguity of the (expanded) bank = m/gcd(m,12).
  - compensating_witness(): the word Y that is detected by neither new detector yet has B=12,
    proving Q16/SD16 add NO target resolution despite detecting w.

Q16: generalised quaternion, order 16, d=-1, h=4.  SD16: semidihedral, order 16, d=3, h=0.
Element encoding r^a s^b = a + 8*b.
"""
from __future__ import annotations
import json, sys
from math import gcd
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "scripts" / "h-reconstruction"))
from one_face_order_audit import SOURCE, prepare, inverse as word_inverse
from .h_finite_bank import readings

Q16_IMGS = [0,0,0,9,8,9,0,0,2,2,4,4,6,12,0,4,6,0,2,4,2,9,0,8,0]
SD16_IMGS = [0,0,0,14,8,9,0,7,2,1,3,3,6,12,1,4,6,1,3,3,2,9,0,8,0]
GEN_ORDER = [1,2,4,5,6,7,9,10,11,12,13,14,15,16,17,18,19,20,21,22,24,25,26,27,28]

def mul(a, b, d, h):
    return ((a % 8 + (d if a >= 8 else 1) * (b % 8) + h * int(a >= 8 and b >= 8)) % 8 + ((a ^ b) & 8))

def _inv(d, h):
    t = [0]*16
    for x in range(16):
        for y in range(16):
            if mul(x, y, d, h) == 0:
                t[x] = y; break
    return t

_Qinv = _inv(-1, 4); _Sinv = _inv(3, 0)
_Qmap = dict(zip(GEN_ORDER, Q16_IMGS)); _Smap = dict(zip(GEN_ORDER, SD16_IMGS))

def _eval(word, images, inv, d, h):
    z = 0
    for x in word:
        e = images[abs(x)]
        z = mul(z, e if x > 0 else inv[e], d, h)
    return z

def comm(x, y):
    return list(x) + list(y) + list(word_inverse(x)) + list(word_inverse(y))

def detector_evaluation(word):
    """All six readings of a word: A, B, UT4, rho, Q16, SD16."""
    r = readings(word)
    return {**r, "Q16": _eval(word, _Qmap, _Qinv, -1, 4),
                   "SD16": _eval(word, _Smap, _Sinv, 3, 0)}

def joint_target_capacity(modulus=8):
    """Residual B readings of the FULL expanded bank = m/gcd(m,12)."""
    return {"residual": modulus // gcd(modulus, 12), "bank": "A + rho + UT4 + all-S3 + Q16 + SD16"}

def compensating_witness():
    v = (10, -14, -6, -9, 25, -6)
    t = comm((7,), v)
    p = comm((20, 1, -7, -14), (11,))
    Y = (p + t) * 3
    return {"word": Y, "readings": detector_evaluation(Y),
            "note": "Y has B=12 and is killed by Q16 and SD16, so the new detectors add no target resolution"}
