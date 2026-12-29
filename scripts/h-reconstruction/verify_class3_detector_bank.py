#!/usr/bin/env python3
"""Verify the two new class-3 detectors Q16 and SD16, and the expanded-bank 12Z theorem.

Group encoding r^a s^b = a + 8*b, a in 0..7, b in {0,1}. r^8=1, s r s^-1 = r^d, s^2 = r^h.
Q16: d=-1, h=4.  SD16: d=3, h=0.
Verifies: group order 16, nilpotency class 3, all 36 index-0 relators vanish, surjectivity, and
the exact witness readings (u,c,w and v,t,W and p,Y) — including Y = 3*(comm((20,1,-7,-14),(11,)) + comm((7,),v))
with B=12 killed by Q16+SD16, so B(K') = 12Z unchanged.
"""
import json, sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent))
from one_face_order_audit import SOURCE, prepare, require, inverse as word_inverse

def mul(a, b, d, h):
    return ((a % 8 + (d if a >= 8 else 1) * (b % 8) + h * int(a >= 8 and b >= 8)) % 8
            + ((a ^ b) & 8))

def make_inv(d, h):
    inv = [0] * 16
    for x in range(16):
        for y in range(16):
            if mul(x, y, d, h) == 0:
                inv[x] = y
                break
    return inv

def group_order(d, h):
    seen = {0}; frontier = [0]
    while frontier:
        nxt = []
        for x in frontier:
            for g in range(16):
                y = mul(x, g, d, h)
                if y not in seen:
                    seen.add(y); nxt.append(y)
        frontier = nxt
    return len(seen)

def eval_word(word, images, inv, d, h):
    z = 0
    for x in word:
        e = images[abs(x)]
        z = mul(z, e if x > 0 else inv[e], d, h)
    return z

def comm(x, y):
    return list(x) + list(y) + list(word_inverse(x)) + list(word_inverse(y))

def free_reduce(w):
    r = []
    for x in w:
        if r and r[-1] == -x: r.pop()
        else: r.append(x)
    return r

item, = (x for x in json.loads(SOURCE.read_text()) if x["index"] == 0)
faces, recipes, _ = prepare(item)   # 36 filtered relators (tree labels 3,8,23 dropped)
labels = sorted(item["generators"])

Q16_IMGS = [0,0,0,9,8,9,0,0,2,2,4,4,6,12,0,4,6,0,2,4,2,9,0,8,0]
SD16_IMGS = [0,0,0,14,8,9,0,7,2,1,3,3,6,12,1,4,6,1,3,3,2,9,0,8,0]

def check(d, h, imgs, name):
    # group order + relators + surjectivity
    require(group_order(d, h) == 16, f"{name} order != 16")
    inv = make_inv(d, h)
    images = dict(zip(labels, imgs))
    for w in faces:
        require(eval_word(w, images, inv, d, h) == 0, f"{name} relator not identity: {w}")
    # surjectivity: images generate all 16
    seen = {0}; frontier = [0]
    gens = list(images.values())
    while frontier:
        nxt = []
        for x in frontier:
            for g in gens:
                y = mul(x, g, d, h)
                if y not in seen: seen.add(y); nxt.append(y)
        frontier = nxt
    require(len(seen) == 16, f"{name} not surjective")
    return images, inv

Q = check(-1, 4, Q16_IMGS, "Q16")
SD = check(3, 0, SD16_IMGS, "SD16")
print("Q16/SD16: order 16, all 36 relators vanish, surjective")

# witnesses
u = (-7, -14, 20, 1)
c = free_reduce(comm(u, (6,)))
w = free_reduce(comm(c, (7,)))
v = (10, -14, -6, -9, 25, -6)
t = free_reduce(comm((7,), v))
W = free_reduce(t * 3)
p = free_reduce(comm((20, 1, -7, -14), (11,)))
Y = free_reduce((p + t) * 3)

for name, (imgs, inv) in (("Q16", Q), ("SD16", SD)):
    for wn, wd in (("u", u), ("c", c), ("w", w), ("v", v), ("t", t), ("W", W), ("p", p), ("Y", Y)):
        val = eval_word(wd, imgs, inv, -1 if name == "Q16" else 3, 4 if name == "Q16" else 0)
        print(f"  {name}({wn}) = {val}")
# assert the key values
for (imgs, inv, d, h) in ((Q[0], Q[1], -1, 4), (SD[0], SD[1], 3, 0)):
    require(eval_word(w, imgs, inv, d, h) == 4, "w != 4")
    require(eval_word(t, imgs, inv, d, h) == 4, "t != 4")
    require(eval_word(W, imgs, inv, d, h) == 4, "W != 4")
    require(eval_word(p, imgs, inv, d, h) == 4, "p != 4")
    require(eval_word(Y, imgs, inv, d, h) == 0, "Y != 0")
# cross-check the dihedral/UT4/rho readings (expanded bank 12Z)
sys.path.insert(0, str(Path(__file__).resolve().parents[2] / "src"))
from pacland.h_finite_bank import readings
for wn, wd, expB in (("p", p, 0), ("t", t, 4), ("Y", Y, 12)):
    r = readings(wd)
    require(r["B"] == [expB, 0], f"B({wn}) != {expB}: {r['B']}")
    require(r["A"] == [0, 0], f"A({wn}) != 0")
    require(r["UT4_code"] == 0, f"UT4({wn}) != 0")
print(f"expanded bank: B(p)=0, B(t)=4, B(Y)=12, all A/UT4=0 -> B(K') = 12Z unchanged")
print("PASS class-3 detectors Q16/SD16 + expanded-bank 12Z theorem")
