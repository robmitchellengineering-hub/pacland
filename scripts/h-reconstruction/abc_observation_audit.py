"""Exact controls for the 29 Dec abc and observation audit. Python 3.10+."""
import json
from collections import Counter
from fractions import Fraction
from itertools import product
from math import gcd

from one_face_order_audit import (
    SOURCE, HOLONOMY, SEEDS, INV, prepare, inverse, perm_value, quat, require,
)

A = (1, 1, None, 1, 0, None, 1, 1, None, 1, None, None, 1, 2, 1, None,
     1, None, 1, None, None, 1, None, 2, 1)
S, T = {6, 16, 27}, {5, 7, 25}
U = (-7, -14, 20, 1)


def comm(x, y):
    return x + y + inverse(x) + inverse(y)


def dihedral(word, images):
    # Each generator acts as the identity or x -> d-x, hence is self-inverse.
    a = b = 0
    for x in word:
        d = images[abs(x)]
        if d is not None:
            a += -d if b else d
            b ^= 1
    return a, b


def scalar_one(q):
    return q[0] > 0 and q[1:] == (0, 0, 0)


def coordinate(q):
    return Fraction(q[0] ** 2, sum(x*x for x in q))


def s3_counts(faces, recipes, c, w):
    images = [0] * 57
    valid = detects_c = detects_w = 0
    for assignment in product(range(6), repeat=len(SEEDS)):
        for x, v in zip(SEEDS, assignment):
            images[x], images[-x] = v, INV[v]
        for x, tail in recipes:
            v = perm_value(tail, images)
            images[x], images[-x] = v, INV[v]
        if any(perm_value(f, images) for f in faces):
            continue
        valid += 1
        detects_c += bool(perm_value(c, images))
        detects_w += bool(perm_value(w, images))
        require(not perm_value(w*3, images), "S3 cube")
    return valid, detects_c, detects_w


def run():
    item, = (x for x in json.loads(SOURCE.read_text()) if x["index"] == 0)
    faces, recipes, _ = prepare(item)
    images = json.loads(HOLONOMY.read_text())["images"]["0"]
    labels = sorted(item["generators"])
    first = dict(zip(labels, A, strict=True))
    second = {i: 0 if i in S else 1 if i in T else None for i in labels}
    for f in faces:
        require(scalar_one(quat(f, images)), "signed relator")
        for obs in first, second:
            require(dihedral(f, obs) == (0, 0), "dihedral relator")
    require(any(dihedral(f, {**second, 7: None}) != (0, 0) for f in faces),
            "bad map should fail")
    c = comm(U, (6,))
    w = comm(c, (7,))
    require(scalar_one(quat(U, images)), "U")
    require(dihedral(c, first) == dihedral(c, second) == (2, 0), "c")
    counts = s3_counts(faces, recipes, c, w)
    require(counts == (2316, 924, 522), "S3 enumeration")
    z = w
    fibres = {}
    for k in range(2, 6):
        require(scalar_one(quat(z, images)), "signed kernel")
        require(dihedral(z, first) == (0, 0), "A kernel")
        require(dihedral(z, second) == (2**k, 0), "B displacement")
        for r in range(k, 9):
            step, flip = dihedral(z*3, second)
            reached = {i*step % (2**r) for i in range(2**(r-k))}
            require(not flip and reached == set(range(0, 2**r, 2**k)), "lift")
        fibres[k] = len(reached)
        z = comm(z, (7,))

    for p in (5, 13, 17):
        require({pow(x, 4, p) for x in range(p)}.isdisjoint({2, p-2}), "residue")
    for i in labels:
        q = images[str(i)]
        norm = sum(y*y for y in q)
        for p in (5, 13, 17):
            while norm % p == 0:
                norm //= p
        require(norm == 1, "norm outside support")
    results = Counter()
    examples = []
    for word in [(i,) for i in labels] + list(product(labels, repeat=2)):
        x = coordinate(quat(word, images))
        if x in (0, 1):
            results["degenerate"] += 1
            continue
        results["nondegenerate"] += 1
        for j in range(7 if len(word) == 1 else 4):
            u, v = x.numerator, x.denominator
            t = abs(2*u-v)
            require(gcd(t, 2*u*(v-u)*v) == 1, "old support")
            require(j < 2 or t > 1, "unit after warmup")
            if t == 1:
                results["unit_steps"] += 1
            if word == (1,) and j < 3:
                examples.append(t)
            x = Fraction(t*t, v*v)
            require(x == coordinate(quat(word * 2**(j+1), images)), "squaring")
            results["steps"] += 1
    require(examples == [11, 73, 17903], "generator 1")
    print(json.dumps(dict(faces=len(faces), s3=counts, lifts_mod_256=fibres,
                          quaternion=results, g1=examples), sort_keys=True))


if __name__ == "__main__":
    run()
