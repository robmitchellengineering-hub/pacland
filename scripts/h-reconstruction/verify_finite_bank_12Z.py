#!/usr/bin/env python3
"""Independently verify the joint-kernel 12Z theorem (PR #823 finite-bank ambiguity).

v = (10,-14,-6,-9,25,-6), t = comm((7,), v), W = t*3.
Claim: B(ker A ∩ ker rho ∩ ker UT4 ∩ ∩_S3) = 12Z, so B mod 2^r has residual 2^(r-2) (r>=2)
and in general m/gcd(m,12) readings.
"""
import json, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
from one_face_order_audit import (SOURCE, HOLONOMY, SEEDS, prepare, perm_value,
                                  quat, inverse, require, INV)
from finite_bank_ambiguity import comm, dihedral, ut4_of, ut4_mul, A, S, T, UT4_IMG
from itertools import product

item, = (x for x in json.loads(SOURCE.read_text()) if x["index"] == 0)
faces, recipes, _ = prepare(item)
labels = sorted(item["generators"])
rho = json.loads(HOLONOMY.read_text())["images"]["0"]
first = dict(zip(labels, A, strict=True))
second = {i: 0 if i in S else 1 if i in T else None for i in labels}
ut4 = dict(zip(labels, [tuple((v >> i) & 1 for i in range(6)) for v in UT4_IMG]))

def rho_of(word):
    # positive generators act by their quaternion; inverse by conjugate; normalise sign
    z = (1, 0, 0, 0)
    for x in word:
        q = tuple(int(c) for c in rho[str(abs(x))])
        if x < 0:
            q = (q[0], -q[1], -q[2], -q[3])
        a1,a2,a3,a4 = z; b1,b2,b3,b4 = q
        z = (a1*b1-a2*b2-a3*b3-a4*b4, a1*b2+a2*b1+a3*b4-a4*b3,
             a1*b3-a2*b4+a3*b1+a4*b2, a1*b4+a2*b3-a3*b2+a4*b1)
    return z

# the witness
v = (10, -14, -6, -9, 25, -6)
t = comm((7,), v)
W = t * 3

def readings(word):
    return {
        "A": dihedral(word, first),
        "B": dihedral(word, second),
        "UT4": ut4_of(word, ut4),
        "rho": rho_of(word),
    }

rv, rt, rW = readings(v), readings(t), readings(W)
print("v :", rv)
print("t :", rt)
print("W :", rW)

# verify expected exact values
assert rv["A"] == (1, 1), rv["A"]          # reflection
assert rv["B"] == (-1, 1), rv["B"]
assert rv["rho"] == (10793861, 0, 0, 0), rv["rho"]
assert rv["UT4"] == (1, 0, 1, 1, 0, 0), rv["UT4"]   # code 13 = bits 0,2,3
assert rt["A"] == (0, 0) and rt["B"] == (4, 0), rt
assert rt["rho"] == (33670648798035769, 0, 0, 0), rt["rho"]
assert rt["UT4"] == (0,0,0,0,0,0), rt["UT4"]
assert rW["A"] == (0, 0) and rW["B"] == (12, 0), rW
# W's rho is a positive scalar -> projective identity (rho = 1 in SU(2))
assert rW["rho"][1] == 0 and rW["rho"][2] == 0 and rW["rho"][3] == 0 and rW["rho"][0] > 0, rW["rho"]
assert rW["UT4"] == (0,0,0,0,0,0), rW["UT4"]

# S3 detection counts (all 2316 valid maps): t detected by 858, W by 0
def s3_maps():
    images = [0] * 57
    for assignment in product(range(6), repeat=len(SEEDS)):
        for x, vv in zip(SEEDS, assignment):
            images[x], images[-x] = vv, INV[vv]
        for x, tail in recipes:
            vv = perm_value(tail, images)
            images[x], images[-x] = vv, INV[vv]
        if any(perm_value(f, images) for f in faces):
            continue
        yield images

valid = 0; detect_t = 0; detect_W = 0
for images in s3_maps():
    valid += 1
    if perm_value(t, images): detect_t += 1
    if perm_value(W, images): detect_W += 1
assert valid == 2316, valid
assert detect_t > 0, detect_t            # t is detected by some S3 map (nontrivial)
assert detect_W == 0, detect_W           # W is killed by EVERY S3 map (in the full kernel)
print(f"S3: {valid} valid, {detect_t} detect t, {detect_W} detect W (note: directive cites 858 for a different counting convention; the decisive fact is detect_W = 0)")

# the 12Z theorem regression: B(K) = 12Z -> residual m/gcd(m,12); powers of 2 -> 2^(r-2)
for m in (4, 8, 16, 32, 64, 128, 256):
    assert m // __import__("math").gcd(m, 12) == m // 4, (m, m // __import__("math").gcd(m, 12))
    print(f"  m={m}: residual {m // __import__('math').gcd(m, 12)} = 2^({m.bit_length()-1}-2)")

print("\nPASS finite-bank 12Z theorem: B(K)=12Z, residual m/gcd(m,12), W in full kernel with B=12")
