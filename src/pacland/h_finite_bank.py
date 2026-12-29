"""Finite-observation-bank ambiguity of the second dihedral reading B (callable).

Exposes the UT4(F2) / infinite-dihedral A,B / S3 / signed-quaternion observation bank and the
12Z theorem as a general operation: given a word, return its A, B, UT4, and signed-quaternion
readings; and report the residual B-ambiguity B(K) = 12Z (so B mod m has m/gcd(m,12) readings,
2^(r-2) at powers of 2 for r>=2). Reuses one_face_order_audit + finite_bank_ambiguity machinery.
"""
from __future__ import annotations
import json, sys
from math import gcd
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "scripts" / "h-reconstruction"))

from one_face_order_audit import SOURCE, HOLONOMY, prepare, inverse
from finite_bank_ambiguity import comm, dihedral, ut4_of, A, S, T, UT4_IMG

_labels = None
_first = None
_second = None
_ut4 = None
_rho = None

def _init():
    global _labels, _first, _second, _ut4, _rho
    if _labels is not None:
        return
    item, = (x for x in json.loads(SOURCE.read_text()) if x["index"] == 0)
    _labels = sorted(item["generators"])
    _first = dict(zip(_labels, A, strict=True))
    _second = {i: 0 if i in S else 1 if i in T else None for i in _labels}
    _ut4 = dict(zip(_labels, [tuple((v >> i) & 1 for i in range(6)) for v in UT4_IMG]))
    _rho = {int(k): tuple(int(c) for c in v) for k, v in json.loads(HOLONOMY.read_text())["images"]["0"].items()}

def _quat_mul(a, b):
    a1,a2,a3,a4 = a; b1,b2,b3,b4 = b
    return (a1*b1-a2*b2-a3*b3-a4*b4, a1*b2+a2*b1+a3*b4-a4*b3,
            a1*b3-a2*b4+a3*b1+a4*b2, a1*b4+a2*b3-a3*b2+a4*b1)

def _rho_of(word):
    z = (1,0,0,0)
    for x in word:
        q = _rho[abs(x)]
        if x < 0:
            q = (q[0], -q[1], -q[2], -q[3])
        z = _quat_mul(z, q)
    return z

def readings(word):
    """A, B, UT4 code (int), and signed quaternion of a word."""
    _init()
    a = dihedral(word, _first)
    b = dihedral(word, _second)
    u = ut4_of(word, _ut4)
    ucode = sum((1 << i) for i in range(6) if u[i])
    r = _rho_of(word)
    return {"A": list(a), "B": list(b), "UT4_code": ucode, "rho": list(r)}

def residual_ambiguity(modulus):
    """Residual B-translation readings for a target modulus under the full bank = m / gcd(m, 12)."""
    return modulus // gcd(modulus, 12)

def joint_kernel_witness():
    """The 12Z witness W = 3*comm((7,), v), v=(10,-14,-6,-9,25,-6): B=12, killed by the full bank."""
    v = (10, -14, -6, -9, 25, -6)
    return 3 * comm((7,), v)
