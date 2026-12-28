"""Exact one-face order comparison for the five PACLAND presentations.

Run with Python 3.10+ from any directory. Output is deterministic JSON.
Use --full to include each mutation, its Hom count and reduction witnesses.
All permutations of three points are numbered 0..5 in lexicographic order.
"""
from collections import Counter, defaultdict, deque
from functools import lru_cache
from itertools import combinations, permutations, product
from math import factorial, prod
from pathlib import Path
import argparse
import json

BASE = Path(__file__).resolve().parent / "results"
SOURCE = BASE / "class2-quotient" / "PACLAND-recovered-presentations.json"
HOLONOMY = BASE / "deck-prime-bridge" / "flat_holonomy.json"
SEEDS = (1, 4, 6, 7, 11, 20, 26)
PERMS = list(permutations(range(3)))
MUL = [[PERMS.index(tuple(a[i] for i in b)) for b in PERMS] for a in PERMS]
INV = [row.index(0) for row in MUL]


def require(ok, reason):
    if not ok:
        raise ValueError(reason)


def inverse(word):
    return tuple(-x for x in reversed(word))


def prepare(item):
    labels = set(item["generators"])
    require(labels == set(range(1, 29)) - {3, 8, 23}, "unexpected labels")
    words = [tuple(x for x in w if abs(x) in labels) for w in item["words"]]
    require(len(words) == 36, "unexpected number of faces")
    changes = []
    for i, w in enumerate(words):
        require(len(set(map(abs, w))) == len(w) >= 2, "need distinct labels")
        # Cyclic rotations give equivalent equations. Keep the first letter fixed.
        changes.extend((i, w[:1] + p) for p in permutations(w[1:]) if p != w[1:])

    known = set(SEEDS)
    recipes = []
    while known != labels:
        for w in words:
            missing = [i for i, x in enumerate(w) if abs(x) not in known]
            if len(missing) == 1:
                j = missing[0]
                tail = w[j + 1:] + w[:j]
                x = w[j]
                recipes.append((abs(x), inverse(tail) if x > 0 else tail))
                known.add(abs(x))
                break
        else:
            raise ValueError("seed images no longer determine all labels")
    return words, recipes, changes


def cyclic(word):
    # A relation means word = identity, so free reduction, conjugation
    # and inversion preserve it. Keep a canonical representative.
    a = []
    for x in word:
        if a and a[-1] == -x:
            a.pop()
        else:
            a.append(x)
    while a and a[0] == -a[-1]:
        a = a[1:-1]
    if not a:
        return ()
    w = tuple(a)
    return min(t[i:] + t[:i] for t in (w, inverse(w)) for i in range(len(w)))


def prove(words, omit, target):
    """Find a derivation from the other 35 faces. Failure is inconclusive."""
    rules = defaultdict(list)
    for i, w in enumerate(words):
        if i == omit:
            continue
        for t in (w, inverse(w)):
            for j in range(len(t)):
                v = t[j:] + t[:j]
                for k in range(1, len(v) + 1):
                    rules[v[:k]].append((inverse(v[k:]), i + 1))
    start = cyclic(target)
    for limit in (4, 5, 6):
        queue = deque([start])
        paths = {start: []}
        while queue:
            w = queue.popleft()
            for j in range(len(w)):
                t = w[j:] + w[:j]
                for k in range(min(4, len(w)), 0, -1):
                    for sub, face in rules.get(t[:k], ()):
                        new = cyclic(sub + t[k:])
                        if len(new) > limit or new in paths:
                            continue
                        paths[new] = paths[w] + [(face, new)]
                        if not new:
                            return paths[new]
                        queue.append(new)
    raise ValueError(f"unresolved face {omit+1}: {target}")


def perm_value(w, images):
    value = 0
    for x in w:
        value = MUL[value][images[x]]
    return value


def s3(words, recipes, changes):
    # List all 6^7 assignments to the original seeds. Original faces
    # have been independently proved redundant one at a time, so any
    # one-face replacement can only filter this list, never enlarge it.
    images = [0] * 57  # labels +/-1..28 use disjoint Python list positions
    hist = Counter()
    witnesses = {}
    for seeds in product(range(6), repeat=len(SEEDS)):
        for x, v in zip(SEEDS, seeds):
            images[x], images[-x] = v, INV[v]
        for x, tail in recipes:
            v = perm_value(tail, images)
            images[x], images[-x] = v, INV[v]
        if any(perm_value(w, images) for w in words):
            continue
        mask = sum(1 << j for j, (_, w) in enumerate(changes) if perm_value(w, images))
        hist[mask] += 1
        witnesses.setdefault(mask, seeds)
    return hist, witnesses


def minimum_cover(witnesses, target):
    # At each step every cover must contain a map rejecting the selected
    # mutation. Exhaust all such maps before declaring the budget impossible.
    masks = sorted(witnesses, key=lambda m: (-m.bit_count(), m))
    groups = [[m for m in masks if m >> j & 1]
              for j in range(target.bit_length()) if target >> j & 1]
    bits = [1 << j for j in range(target.bit_length()) if target >> j & 1]

    @lru_cache(None)
    def search(remaining, k):
        if not remaining:
            return ()
        if k == 0:
            return None
        options = min((g for b, g in zip(bits, groups) if b & remaining), key=len)
        for m in options:
            tail = search(remaining & ~m, k - 1)
            if tail is not None:
                return (m,) + tail
        return None

    for k in range(target.bit_count() + 1):
        cover = search(target, k)
        if cover is not None:
            return [witnesses[m] for m in cover]
    raise ValueError("uncovered mutation")


def quat(w, images):
    # Positive norms cancel for the identity test on normalised quaternions.
    a, b, c, d = 1, 0, 0, 0
    for x in w:
        e, f, g, h = images[str(abs(x))]
        if x < 0:
            f, g, h = -f, -g, -h
        a, b, c, d = (a*e - b*f - c*g - d*h, a*f + b*e + c*h - d*g,
                      a*g - b*h + c*e + d*f, a*h + b*g - c*f + d*e)
    return a, b, c, d


def audit(item, images, full):
    words, recipes, changes = prepare(item)
    deletions = [prove(words, i, w) for i, w in enumerate(words)]
    hist, reps = s3(words, recipes, changes)
    original = sum(hist.values())
    require(original == 2316, "original Hom count changed")
    for w in words:
        a, b, c, d = quat(w, images)
        require(a > 0 and b == c == d == 0, "original signed image fails")
    report = []
    target = 0
    for j, (i, w) in enumerate(changes):
        lost = sum(n for mask, n in hist.items() if mask >> j & 1)
        a, b, c, d = quat(w, images)
        require(bool(lost) == (a <= 0 or b != 0 or c != 0 or d != 0),
                "independent quaternion test disagrees")
        record = {"face": i + 1, "word": w, "hom_S3": original - lost}
        if lost:
            target |= 1 << j
        else:
            record["proof"] = prove(words, i, w)
        report.append(record)
    # Handle simultaneous changes: both versions of each neutral face
    # follow from the fixed complement, even if all neutral faces change.
    neutral = {r["face"] for r in report if "proof" in r}
    for r in report:
        if "proof" in r:
            paths = (r["proof"], deletions[r["face"] - 1])
            require(all(face not in neutral for path in paths for face, _ in path),
                    "neutral proofs depend on other neutral faces")
    options = Counter(r["face"] for r in report if "proof" in r)
    total = prod(factorial(len(w) - 1) for w in words)
    same = prod(1 + n for n in options.values())
    panel = minimum_cover(reps, target)
    require(len(panel) == 4, "unexpected cover size")
    # Independent lower-bound check on all triples of distinct patterns.
    require(all(a | b | c != target for a, b, c in combinations(hist, 3)),
            "three maps already cover the changes")
    counts = [r["hom_S3"] for r in report]
    result = dict(index=item["index"], original=original, edits=len(changes),
                  changed=target.bit_count(), equivalent=len(counts)-target.bit_count(),
                  min_hom=min(counts), max_hom=max(counts),
                  deletion_steps=dict(Counter(map(len, deletions))),
                  equivalent_faces=[r["face"] for r in report if "proof" in r],
                  distinct_failure_patterns=len(hist), minimum_S3_panel=panel,
                  simultaneous_orders=str(total), same_marked_presentation=same)
    if full:
        result.update(deletions=deletions, edits_detail=report)
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--full", action="store_true")
    args = parser.parse_args()
    images = json.loads(HOLONOMY.read_text())["images"]
    items = json.loads(SOURCE.read_text())
    require([d["index"] for d in items] == [-1, 0, 2, 8, 10], "wrong archive")
    print(json.dumps([audit(d, images[str(d["index"])], args.full)
                      for d in items], indent=2))


if __name__ == "__main__":
    main()
