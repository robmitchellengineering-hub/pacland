"""Read deck coordinates from the ordered quaternion steps of a based path."""
from collections import Counter
from itertools import permutations
import json
import subprocess
import sys

from sympy import Rational, factorint

from discover import data, deck, extend, fil, links, sub, tree
from flat_holonomy import (G, HERE, conjugate, family, multiply, norm, primitive,
                           projective, reconstruct, word)
from holonomy_kernel import WITNESS
from intrinsic_deck import columns, span

if not __debug__:
    raise SystemExit("Run without -O")

TETRA = [(1,1,1),(1,-1,-1),(-1,1,-1),(-1,-1,1)]
PAIRS = {multiply((0,*a),(0,*b))[1:]:(i,j)
         for i,a in enumerate(TETRA) for j,b in enumerate(TETRA) if i!=j}
assert len(PAIRS)==12


def valuation_bit(n,p):
    assert n>0
    bit = 0
    while n%p==0:
        n //= p
        bit ^= 1
    return bit


def decode(steps, reverse=False):
    # Only the primitive quaternion product and a three-bit register persist.
    q = (1,0,0,0)
    low = 0
    for step in steps:
        r = projective(step)
        p = norm(r)
        assert p in (5,13,17)
        if p==17:
            assert r[0]==3
            away = valuation_bit(norm(q),5)^valuation_bit(norm(q),17)
            i,j = PAIRS[r[1:]]
            bit = i if away^reverse else j
            low ^= (1<<bit)&7
        q = primitive(multiply(q,step))
    parity = valuation_bit(norm(q),5)
    assert parity==valuation_bit(norm(q),17), "not a return to the central vertex"
    return low | ((parity^(low.bit_count()%2))<<3),q


def opposition(g):
    # Work only with the uncollapsed faces. Ignore orientations for this step.
    parts = {x:{x} for x in range(1,29)}
    for w in g["words"]:
        assert len(w)==4
        for i in (0,1):
            group = parts[abs(w[i])]|parts[abs(w[i+2])]
            for x in group:
                parts[x] = group
    parts = sorted(set(tuple(sorted(v)) for v in parts.values()),key=len)
    assert list(map(len,parts))==[3,3,3,3,6,10]
    return parts


def edges_to_masks(g,parts):
    labels = {x:1<<i for i,part in enumerate(parts[:4]) for x in part}
    return [sum_xor(labels.get(abs(e),0) for e in tree(g)[x]) for x in g["generators"]]


def sum_xor(xs):
    s = 0
    for x in xs:
        s ^= x
    return s


def check_cells(z):
    hub = max(links(G),key=len)
    opposite = opposition(G)
    assert [set(norm(z[x]) for x in group) for group in opposite]==[{17}]*4+[{5},{13}]
    # Every spoke crosses the hub boundary. No other step does.
    assert all(((x in hub)!=(-x in hub))==(norm(z[x])!=13) for x in z)
    outward = {abs(x):PAIRS[z[x][1:]] for x in hub if norm(z[x])==17}
    assert set(outward.values())==set(permutations(range(4),2))
    assert {tuple(sorted(x for x,(_,j) in outward.items() if j==k)) for k in range(4)}==set(opposite[:4])
    counts = Counter()
    for w in G["words"]:
        pair = [outward[abs(x)] for x in w if abs(x) in outward]
        if pair:
            (a,j),(b,k) = pair
            assert a!=b and j==k
            counts[j,min(a,b),max(a,b)] += 1
    assert len(counts)==12 and set(counts.values())=={2}
    print("PASS four triples of opposite edges, 12 pair equalities each witnessed twice")


def check_extension(g,r,images):
    b = {int(k):v for k,v in r["betti"].items()}
    D = frozenset(r["deck"])
    Z = frozenset(r["zero"])
    P = D|Z
    def coset_scores(V):
        cosets = {frozenset(c^v for v in V) for c in b}
        return sorted(sum(b[x] for x in S) for S in cosets)
    assert coset_scores(D)==[0,24,24,24,24,24,24,35]
    assert coset_scores(P)==[35,48,48,48]
    assert sum(b.values())==179
    def chi(p):
        return sum(valuation_bit(norm(images[str(x)]),p)<<i for i,x in enumerate(g["generators"]))
    assert chi(5)==chi(17)==r["parity"]
    assert chi(13) in Z and span(list(D)+[chi(13)])==P
    if g["index"]!=-1:
        parts = opposition(g)
        paths = tree(g)
        chars = [sum((sum(abs(x) in part for x in paths[y])%2)<<i
                     for i,y in enumerate(g["generators"])) for part in parts]
        assert span(chars[:4])==D and span(chars)==P
        assert chars[4]==r["parity"] and chars[5] in Z
        if g["index"]==0:
            assert chars[5]==chi(13)


def compare_slopes(r):
    axes,_ = reconstruct()
    paths = tree(G)
    # All five survivors of complete exchange, before the primitive product test.
    expected = {"-3":([5,11],37), "-2":([5],37), "-1/2":([3,5],13),
                "2":([5,17],13), "3":([5,17],13)}
    spaces = set()
    extra = set()
    for name,(parity_primes,other) in expected.items():
        t = Rational(name)
        edges = {x:primitive([int(z*t.q**2) for z in v])
                 for x,v in family(axes,t).items()}
        norms = [factorint(norm(word(edges,paths[x]))) for x in G["generators"]]
        chars = {p:sum((v.get(p,0)%2)<<i for i,v in enumerate(norms))
                 for p in sorted(set.union(*(set(v) for v in norms)))}
        assert [p for p,c in chars.items() if c==r["parity"]]==parity_primes
        assert [p for p,c in chars.items() if c not in (0,r["parity"])]==[other]
        assert chars[other] in r["zero"]
        extra.add(chars[other])
        spaces.add(span(chars.values()))
    assert len(extra)==len(spaces)==1 and len(next(iter(spaces)))==4
    print("PASS five exchange slopes share the same norm character space")


def main():
    subprocess.run([sys.executable,str(HERE/"verify.py")],check=True)
    raw = json.loads((HERE/"flat_holonomy.json").read_text())
    z = {int(x):tuple(q) for x,q in raw["edges"].items()}
    z.update({-x:conjugate(q) for x,q in z.items()})
    check_cells(z)
    cert = json.loads((HERE/"certificate.json").read_text())
    intrinsic = json.loads((HERE/"intrinsic_deck.json").read_text())
    compare_slopes(intrinsic["0"])
    paths = tree(G)
    def read(w,reverse=False):
        return decode((z[x] for x in sub(paths,w)),reverse)
    for g,record in zip(data,deck,strict=True):
        idx = str(g["index"])
        gens = g["generators"]
        back = extend(dict(zip(gens,cert["maps"][idx]["backward"],strict=True)))
        masks = []
        for x in gens:
            m,q = read(back[x])
            assert list(q)==raw["images"][idx][str(x)]
            assert read(back[-x])==(m,conjugate(q))
            masks.append(m)
        assert masks==record["deck_images"]
        check_extension(g,intrinsic[idx],raw["images"][idx])
        coords = intrinsic[idx]["coordinates"]
        assert sum(columns(p)==masks for p in permutations(coords))==1
        if idx!="-1":  # -1 is supplied only as collapsed relators.
            local = edges_to_masks(g,opposition(g))
            assert sum(columns(p)==local for p in permutations(coords))==1
        for w in fil(g):
            assert read(sub(back,w))==(0,(1,0,0,0))
    print("PASS characteristic 32-sheet cover from opposite edges and norm-13 parity")
    print("PASS three-bit register recovers 125 marked generators, 125 inverses and 180 relations")
    assert sum(read(w,True)[0]!=0 for w in fil(G))==24
    assert read(WITNESS)==(5,(1,0,0,0))
    witnesses = {0:[]}
    for action in cert["permutations"]:
        f = extend(dict(zip(G["generators"],action["forward"],strict=True)))
        w = sub(f,WITNESS)
        m,q = read(w)
        assert q==(1,0,0,0)
        for k,v in list(witnesses.items()):
            witnesses.setdefault(k^m,v+w)
    assert set(witnesses)=={m for m in range(16) if m.bit_count()%2==0}
    assert all(read(w)==(m,(1,0,0,0)) for m,w in witnesses.items())
    print("PASS reversed rule fails 24 faces, eight distinct outputs share quaternion +1")
    print("PASS optimal three extra bits for ordered quaternion paths")


if __name__=="__main__":
    main()
