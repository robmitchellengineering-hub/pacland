"""Replay the historical deck construction, without a quaternion oracle.
Python 3.10+, standard library. Input hashes for the basic records are in verify.py.
"""
from collections import Counter
from functools import reduce
from itertools import permutations
from operator import xor
from pathlib import Path
import json

if not __debug__:
    raise SystemExit("Assertions required")
HERE = Path(__file__).resolve().parent
SRC = HERE.parent / "class2-quotient"


def basis(rows):
    pivots = {}
    for x in rows:
        while x:
            k = x.bit_length()-1
            if k not in pivots:
                pivots[k] = x
                break
            x ^= pivots[k]
    return pivots


def recover(g):
    labels = sorted(g["generators"])
    assert len(labels) == 25 and labels == g["generators"]
    ix = {x:i for i,x in enumerate(labels)}
    W = [[(ix[abs(x)],x>0) for x in w if abs(x) in ix] for w in g["words"]]
    pivots = basis(reduce(xor,(1<<j for j,_ in w),0) for w in W)
    free = [i for i in range(len(labels)) if i not in pivots]
    assert len(free)==7
    chosen,dist = [],Counter()
    for number in range(1,128):
        c = sum(((number>>k)&1)<<j for k,j in enumerate(free))
        for j,row in sorted(pivots.items()):
            c |= ((row & c).bit_count()%2)<<j
        rows = []
        for w in W:
            for start in range(2):
                v,r = start,0
                for j,positive in w:
                    u = v ^ ((c>>j)&1)
                    r ^= 1<<(2*j+(v if positive else u))
                    v = u
                assert v==start
                rows.append(r)
        betti = 49-len(basis(rows))
        dist[betti] += 1
        if betti==11:
            chosen.append((number,c))
    assert len(chosen)==len(basis(c for _,c in chosen))==4
    images = [sum(((c>>j)&1)<<i for i,(_,c) in enumerate(chosen)) for j in range(25)]
    fox = []
    for w in W:
        row = [[0]*16 for _ in range(25)]
        v = 0
        for j,positive in w:
            u = v ^ images[j]
            row[j][v if positive else u] += 1 if positive else -1
            v = u
        assert v==0
        fox.append(row)
    print("index",g["index"],"free",[labels[i] for i in free],
          "counters",[n for n,_ in chosen],"Betti",dict(sorted(dist.items())))
    return images,fox


def main():
    G = json.loads((SRC/"PACLAND-recovered-presentations.json").read_text())
    assert [g["index"] for g in G]==[-1,0,2,8,10]
    results = [recover(g) for g in G]
    reference = json.loads((SRC/"PACLAND-group-ring-filter.json").read_text())
    for g,(images,fox),stored in zip(G,results,reference,strict=True):
        assert g["index"]==stored["index"]
        assert images==stored["deck_images"] and fox==stored["fox"]
    print("PASS 635 nonzero characters, 125 masks, 72000 Fox entries, original order")

    # An independent archival labelling of the same covers on the reduced generators.
    raw = json.loads((HERE/"deck_origin.json").read_text())
    labels = G[0]["generators"]
    masks = results[0][0]
    columns = [[m>>i&1 for m in masks] for i in range(4)]
    old_to_bit = []
    for ch in raw["characters"]:
        values = dict(zip(raw["generators"],ch,strict=True))
        for i,w in reversed(raw["eliminations"]):
            assert i not in values
            values[i] = sum(values[abs(x)] for x in w)%2
        assert sorted(values)==labels
        old_to_bit.append(columns.index([values[i] for i in labels]))
    assert old_to_bit==[2,1,0,3]
    body = [(1,1,1),(1,-1,-1),(-1,1,-1),(-1,-1,1)]
    def action(r,i):
        v = tuple(s*body[i][p] for s,p in zip(r["s"],r["p"],strict=True))
        return body.index(v if v in body else tuple(-x for x in v))
    # The historical permutations are pullbacks of characters.
    rot = raw["rotations"]
    assert {tuple(r["permutation"]) for r in rot}==set(permutations(range(4)))
    matches = [p for p in permutations(range(4)) if all(
        p[i]==action(r,p[j]) for r in rot for i,j in enumerate(r["permutation"]))]
    assert matches==[(3,0,2,1)]
    edges17 = {e+1 for t in raw["edge_orbits"] if t["prime"]==17 for e in t["edges"]}
    assert edges17=={2,3,5,6,7,9,16,20,22,25,26,27}
    print("PASS unique historical diagonal alignment, pullback convention")
    for i in range(4):
        j = old_to_bit.index(i)
        print("bit",i,"cover",j+1,"character",raw["characters"][j],
              "axis",body[matches[0][j]],"support",[x for x,m in zip(labels,masks) if m>>i&1])


if __name__=="__main__":
    main()
