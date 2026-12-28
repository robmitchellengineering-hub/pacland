"""Recover the characteristic four-bit quotient from unmarked GAP relators."""
from collections import Counter
from functools import reduce
from hashlib import sha256
from itertools import combinations, permutations
import json
from operator import xor
from pathlib import Path
import re
import sys

from sympy import Matrix

if not __debug__:
    raise SystemExit("Run without -O")

HERE = Path(__file__).resolve().parent
SRC = HERE.parent / "class2-quotient"


def presentations():
    raw = (SRC / "nq-pquot.g").read_bytes()
    assert sha256(raw).hexdigest() == "abd062735be16389b8967f6c4c71e77ac39a88c7b765654ef7143a0e3ff295a7"
    blocks = re.findall(r'(G\w+) := F / \[(.*?)\];', raw.decode(), re.S)
    assert [name for name,_ in blocks] == ["Gm1","Gn0","Gn2","Gn8","Gn10"]
    for name,block in blocks:
        rel = []
        for line in block.split(","):
            w = []
            for token in line.strip().split("*"):
                number, neg = re.fullmatch(r'F\.(\d+)(\^-1)?',token).groups()
                assert 1 <= int(number) <= 25
                w.append(int(number)*(-1 if neg else 1))
            rel.append(w)
        assert len(rel)==36
        yield (-1 if name=="Gm1" else int(name[2:])),rel


def span(vectors):
    result = [0]
    for v in vectors:
        if v not in result:
            result += [x^v for x in result]
    return frozenset(result)


def characters(rel):
    pivots = {}
    for w in rel:
        row = reduce(xor, (1<<(abs(x)-1) for x in w), 0)
        while row:
            i = row.bit_length()-1
            if i not in pivots:
                pivots[i] = row
                break
            row ^= pivots[i]
    assert len(pivots)==18
    basis = []
    for i in range(25):
        if i in pivots:
            continue
        v = 1<<i
        for j,r in sorted(pivots.items()):
            v |= ((r&v).bit_count()%2)<<j
        basis.append(v)
    assert len(span(basis))==128
    return basis


def betti(rel,c):
    rows = []
    for w in rel:
        sign = 1
        row = [0]*25
        for x in w:
            i = abs(x)-1
            value = -1 if c>>i&1 else 1
            row[i] += sign if x>0 else -sign*value
            sign *= value
        assert sign==1
        rows.append(row)
    return 25 - Matrix(rows).to_DM().rank() - int(c!=0)


def four_spaces(basis):
    # Enumerate reduced row echelon bases, with leading pivots on the left.
    for piv in combinations(range(len(basis)),4):
        free = [(i,j) for i,p in enumerate(piv) for j in range(p+1,len(basis)) if j not in piv]
        for mask in range(1<<len(free)):
            rows = [basis[p] for p in piv]
            for k,(i,j) in enumerate(free):
                if mask>>k&1:
                    rows[i] ^= basis[j]
            yield span(rows)


def recover(rel):
    basis = characters(rel)
    b = {c:betti(rel,c) for c in sorted(span(basis))}
    assert Counter(b.values())=={0:16,1:48,2:62,3:1,4:1}
    zero = {c for c in b if b[c]==0}
    D = frozenset(x^y for x in zero for y in zero)
    assert len(D)==16 and span(D)==D and not zero.intersection(D)
    assert D=={x for x in b if {z^x for z in zero}==zero}
    [parity] = [c for c in b if b[c]==3]
    assert parity in D and b[0]==4
    scores = Counter()
    best = []
    optimum = -1
    for H in four_spaces(basis):
        score = sum(b[x] for x in H)
        scores[score] += 1
        if score>optimum:
            optimum,best = score,[]
        if score==optimum:
            best.append(H)
    assert sum(scores.values())==11811 and optimum==35 and len(set(best))==7
    assert [H for H in best if all(len(H&J)==8 for J in best if J!=H)]==[D]
    assert all(sorted(len(H&J) for J in best if J!=H)==[4]*5+[8] for H in best if H!=D)
    # This last choice of basis depends on the GAP generating list.
    least = min(x.bit_count() for x in b if x)
    short = sorted(x for x in b if x.bit_count()==least)
    assert least==3 and len(short)==3
    coords = short+[reduce(xor,short,parity)]
    assert span(coords)==D
    return dict(betti=b,zero=sorted(zero),deck=sorted(D),parity=parity,
                coordinates=coords,maximizers=sorted(sorted(H) for H in best))


def columns(coords):
    return [sum(((c>>i)&1)<<j for j,c in enumerate(coords)) for i in range(25)]


def compare(results):
    # First access to the marked data. Require equality up to permutation alone.
    ref = json.loads((SRC/"PACLAND-group-ring-filter.json").read_text())
    assert [x["index"] for x in ref]==list(results)
    for entry in ref:
        idx = entry["index"]
        r = results[idx]
        images = entry["deck_images"]
        [order] = [p for p in permutations(range(4))
                   if columns([r["coordinates"][i] for i in p])==images]
        assert reduce(xor,r["coordinates"])==r["parity"]
        print("index",idx,"coordinate order",order,"all 25 labels agree")
    print("PASS 125 deck labels up to coordinate permutations")


def main():
    results = {i:recover(rel) for i,rel in presentations()}
    print("PASS 640 exact twisted ranks, five affine zero sets, 11811 subspaces per group")
    if "--export" in sys.argv:
        print(json.dumps(results,separators=(",",":")))
        return
    raw = json.loads((HERE/"intrinsic_deck.json").read_text())
    assert raw==json.loads(json.dumps(results))
    compare(results)
    print("PASS characteristic deck quotient from unmarked GAP relations in all five groups")


if __name__=="__main__":
    main()
