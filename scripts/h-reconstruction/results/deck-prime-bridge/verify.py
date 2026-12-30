"""Independent replay of the free-group witnesses. Python 3.10+, no dependencies."""
from collections import Counter
from hashlib import sha256
from itertools import permutations, product
from pathlib import Path
import json
import re
import sys

if not __debug__:
    raise SystemExit("Run without -O. Verification requires assertions.")

BASE = Path(__file__).resolve().parent
SRC = Path(sys.argv[1]) if len(sys.argv) > 1 else BASE.parent / "class2-quotient"
HASHES = {
    "pres.json": ("PACLAND-recovered-presentations.json", "01cf1d15cba049cd57085eadfd99f5b73c6533846eae5e96cf564bfa62b65ff1"),
    "deck.json": ("PACLAND-group-ring-filter.json", "a2bc7c32a62532ccf1372c0d0dda1657c5e3e51ee92b982a290cfc5cdc335831"),
    "nq-pquot.g": ("nq-pquot.g", "abd062735be16389b8967f6c4c71e77ac39a88c7b765654ef7143a0e3ff295a7"),
}

def read(name):
    original, digest = HASHES[name]
    raw = (SRC / original).read_bytes()
    assert sha256(raw).hexdigest() == digest, name
    return raw.decode()

def inverse(word):
    return [-x for x in reversed(word)]

def substitute(images, word):
    result = []
    for letter in word:
        replacement = images[abs(letter)]
        for x in (replacement if letter > 0 else inverse(replacement)):
            if result and result[-1] == -x:
                result.pop()
            else:
                result.append(x)
    return result

def canonical(w):
    # Inputs are freely reduced. Drop conjugating ends, keep multiplicities.
    while w and w[0] == -w[-1]:
        w = w[1:-1]
    assert w
    return min(tuple(s[k:] + s[:k]) for s in (w, inverse(w)) for k in range(len(s)))

def compose(f, g):
    """Apply f first, then g."""
    return {x: substitute(g, w) for x, w in f.items()}

def xor_sum(xs):
    out = 0
    for x in xs:
        out ^= x
    return out

def linear(cols, v):
    return xor_sum(c for k, c in enumerate(cols) if v & (1 << k))

indices = [-1, 0, 2, 8, 10]
basis = (1, 2, 4, 8)
labels = [i for i in range(1, 29) if i not in (3, 8, 23)]
identity = {i: [i] for i in labels}
words, deck = {}, {}
gap = re.findall(r'(G\w+) := F / \[(.*?)\];', read("nq-pquot.g"), re.S)
for i, g, d, (name, block) in zip(indices, json.loads(read("pres.json")),
                                  json.loads(read("deck.json")), gap, strict=True):
    assert i == g["index"] == d["index"] and g["generators"] == labels
    assert name == ("Gm1" if i == -1 else "Gn" + str(i))
    words[i] = [[x for x in w if abs(x) in labels] for w in g["words"]]
    gap_words = [[labels[int(n)-1] * (-1 if neg else 1)
                  for n, neg in re.findall(r'F\.(\d+)(\^-1)?', w)] for w in block.split(",")]
    assert len(words[i]) == 36 and words[i] == gap_words
    deck[i] = dict(zip(labels, d["deck_images"], strict=True))
    span = {0}
    for y in deck[i].values():
        span |= {z ^ y for z in span}
    assert span == set(range(16))
    for word, stored in zip(words[i], d["fox"], strict=True):
        z = 0
        row = [[0]*16 for _ in labels]
        for x in word:
            after = z ^ deck[i][abs(x)]
            row[labels.index(abs(x))][z if x > 0 else after] += 1 if x > 0 else -1
            z = after
        assert z == 0 and row == stored
print("PASS 180 GAP words, 72000 Fox coefficients, five surjective deck maps")

def verify(i, j, f, h, cols=basis):
    assert compose(f, h) == compose(h, f) == identity
    for a, b, m in ((i, j, f), (j, i, h)):
        got = Counter(canonical(substitute(m, w)) for w in words[a])
        expected = Counter(canonical(substitute(identity, w)) for w in words[b])
        assert got == expected
        for x, w in m.items():
            projected = xor_sum(deck[b][abs(y)] for y in w)
            if a == i and m is f:
                assert projected == linear(cols, deck[a][x])
            else:
                assert linear(cols, projected) == deck[a][x]

def unpack(obj):
    return tuple(dict(zip(labels, obj[key], strict=True)) for key in ("forward", "backward"))

cert = json.loads((BASE / "certificate.json").read_text())
assert cert["source"] == 0 and cert["generators"] == labels
maps = {int(i): unpack(pair) for i, pair in cert["maps"].items()}
assert sorted(maps) == indices and maps[0] == (identity, identity)
for i, j in product(indices, repeat=2):
    f = compose(maps[i][1], maps[j][0])
    h = compose(maps[j][1], maps[i][0])
    verify(i, j, f, h)
print("PASS all 20 directed nonidentity pairs and 5 controls, deck fixed pointwise")
actions = {}
for record in cert["permutations"]:
    cols = tuple(record["columns"])
    f, h = unpack(record)
    verify(0, 0, f, h, cols)
    assert cols not in actions
    actions[cols] = f
assert set(actions) == set(permutations(basis))
for p, q in product(actions, repeat=2):
    target = tuple(linear(q, x) for x in p)
    assert compose(actions[p], actions[q]) == actions[target]
print("PASS S4 lifts on presentation 0, all 576 products on free words")
f, h = maps[8]
for bad in ({**f, 1: []}, {**f, 1: inverse(f[1])}, {**f, 2: f[1]}):
    try:
        verify(0, 8, bad, h)
    except AssertionError:
        continue
    raise RuntimeError("Accepted corrupted map")
print("PASS three corrupted maps rejected")
