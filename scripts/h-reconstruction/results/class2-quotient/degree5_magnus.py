"""Extend the Magnus algebra to degree 5 (class-5 truncated group algebra)."""
import json
from itertools import product

d = json.load(open('/tmp/h-run/DEGREE3-MAGNUS-ALGEBRA-DEC24.json'))
words = d['words']
gens = ['0','1','2','3','4','5','6']
widx = {w:i for i,w in enumerate(words)}
deg5 = [''.join(p) for p in product(gens, repeat=5)]
print("degree-5 words:", len(deg5), "(expect 16807)")

def decode(hexes):
    return [{words[i] for i in range(400) if (int(h,16)>>i)&1} for h in hexes]

# Use only the reference (-1) first to gauge tractability.
for res in d['results']:
    idx = res['index']
    rel_sets = decode(res['relators'])
    rels = [set(ws) for ws in rel_sets]
    # full two-sided ideal closure at degree<=5
    polys = list(rels)
    seen = set(frozenset(p) for p in polys)
    queue = list(polys)
    while queue:
        p = queue.pop()
        for g in gens:
            for side in (0,1):
                np = set((g+w) if side==0 else (w+g) for w in p)
                np = {w for w in np if len(w)<=5}
                if np and frozenset(np) not in seen:
                    seen.add(frozenset(np)); queue.append(np)
    print(f"  index {idx}: total ideal polynomials (deg<=5): {len(seen)}")
    # degree-5 terms
    deg5_index = {w:i for i,w in enumerate(deg5)}
    rows = []
    for p in seen:
        terms = [w for w in p if len(w)==5]
        if terms:
            # use bitmask (big int) for rank over F_2
            mask = 0
            for w in terms:
                mask ^= (1 << deg5_index[w])
            if mask:
                rows.append(mask)
    print(f"  index {idx}: degree-5 relation rows: {len(rows)}")
    # rank over F_2 (bit-packed Gaussian elimination)
    pivot = {}
    rank = 0
    for mask in rows:
        m = mask
        while m:
            b = (m & -m).bit_length() - 1  # lowest set bit
            if b in pivot:
                m ^= pivot[b]
            else:
                break
        if not m:
            continue
        b = (m & -m).bit_length() - 1
        pivot[b] = m
        rank += 1
    print(f"  index {idx}: degree-5 homogeneous relation rank {rank}, dim {16807-rank}")
