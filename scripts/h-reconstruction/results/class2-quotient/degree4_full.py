"""Complete degree-4 two-sided ideal (full generator-multiplication closure)."""
import json
from itertools import product
from collections import defaultdict

d = json.load(open('/tmp/h-run/DEGREE3-MAGNUS-ALGEBRA-DEC24.json'))
words = d['words']
gens = ['0','1','2','3','4','5','6']
widx = {w:i for i,w in enumerate(words)}
deg4 = [''.join(p) for p in product(gens, repeat=4)]

def decode(hexes):
    return [{words[i] for i in range(400) if (int(h,16)>>i)&1} for h in hexes]

for res in d['results']:
    idx = res['index']
    rel_sets = decode(res['relators'])
    # relators as dict word->coeff (mod 2)
    rels = [{w:1 for w in ws} for ws in rel_sets]
    # full two-sided ideal closure at degree<=4:
    # iteratively left/right multiply by generators, keep polynomials of degree<=4
    # represent each polynomial as a set of words (mod 2); track in a set for dedup
    polys = [set(ws) for ws in rel_sets]  # each is a set of words
    seen = set(frozenset(p) for p in polys)
    queue = list(polys)
    while queue:
        p = queue.pop()
        for g in gens:
            for np in ([set(g+w for w in p if len(g+w)<=4)], [set(w+g for w in p if len(w+g)<=4)]):
                np = np[0]
                if np and frozenset(np) not in seen:
                    seen.add(frozenset(np))
                    queue.append(np)
    # collect degree-4 terms
    deg4_index = {w:i for i,w in enumerate(deg4)}
    rows = []
    for p in seen:
        terms = [w for w in p if len(w)==4]
        if terms:
            row = [0]*len(deg4)
            for w in terms:
                row[deg4_index[w]] ^= 1
            if any(row):
                rows.append(row)
    # rank over F_2
    pivot = {}
    rank = 0
    for row in rows:
        bits = [j for j,v in enumerate(row) if v]
        while bits:
            b = bits[0]
            if b in pivot:
                bits = sorted(set(bits) ^ set(pivot[b]))
            else:
                break
        if not bits:
            continue
        pivot[bits[0]] = bits
        rank += 1
    print(f"  index {idx}: degree-4 homogeneous relation rank {rank}, dim {2401-rank}")
