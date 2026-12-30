#!/usr/bin/env python3
"""Audit two stale H integration-ledger items against pinned source inputs.

Checks the original/expanded kernel witnesses under *all* old bank
observations, and the actual marked ten-bit quotient. This supplements,
not replaces, verify_class3_detector_bank and verify_finite_bank_12Z.
"""
import json
import sys
from itertools import product
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
sys.path[:0] = [str(ROOT / "scripts/h-reconstruction"), str(ROOT / "src")]
import one_face_order_audit as o
import finite_bank_ambiguity as f
from pacland import h_s4_quotient as s

def main():
    item = next(x for x in json.loads(o.SOURCE.read_text()) if x["index"] == 0)
    rho = json.loads(o.HOLONOMY.read_text())["images"]["0"]
    faces, recipes, _ = o.prepare(item)
    labels = sorted(item["generators"])
    first = dict(zip(labels, f.A, strict=True))
    second = {i: 0 if i in f.S else 1 if i in f.T else None for i in labels}
    ut4 = dict(zip(labels, [tuple((v >> i) & 1 for i in range(6)) for v in f.UT4_IMG]))
    t = f.comm((7,), (10, -14, -6, -9, 25, -6))
    p = f.comm((20, 1, -7, -14), (11,))
    W, Y = t * 3, (p + t) * 3
    for w in [W,Y]:
        o.require(f.dihedral(w,first)==(0,0) and f.dihedral(w,second)==(12,0), "dihedral witness")
        o.require(f.ut4_of(w,ut4)==(0,)*6 and f.scalar_one(o.quat(w,rho)), "UT4/rho witness")
    for w in faces:
        o.require(f.scalar_one(o.quat(w,rho)) and f.dihedral(w,first)==(0,0)
                  and f.dihedral(w,second)==(0,0) and f.ut4_of(w,ut4)==(0,)*6, "relator")
    valid = detW = detY = 0
    images = [0]*57
    for assn in product(range(6), repeat=len(o.SEEDS)):
        for x,v in zip(o.SEEDS,assn):
            images[x],images[-x] = v,o.INV[v]
        for x,tail in recipes:
            v = o.perm_value(tail,images)
            images[x],images[-x] = v,o.INV[v]
        if any(o.perm_value(w,images) for w in faces):
            continue
        valid += 1
        detW += bool(o.perm_value(W,images))
        detY += bool(o.perm_value(Y,images))
    o.require((valid,detW,detY)==(2316,0,0), "S3 full bank witness")
    print("Original and expanded witnesses: A=0, B=12, UT4=0, signed rho identity, all S3 maps",valid,"detect W/Y",detW,detY)
    o.require(all(s.eval_word(w)==0 for w in faces), "S4 relators")
    seen,queue = {0},[0]
    for a in queue:
        for g in s.GEN_CODES:
            b = s.mul(a,g)
            if b not in seen:
                seen.add(b);queue.append(b)
    o.require(len(seen)==1024 and s.witness_code()[0]==640
              and s.eval_word(f.comm(f.comm(f.U,(6,)),(7,)))==0, "S4 control")
    print("Actual S4 quotient: 36 relators, order 1024, joint witness 640, third-order witness 0")

if __name__ == "__main__":
    main()
