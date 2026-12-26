"""Complete the missing directions before comparison with PACLAND's exchange table."""
from itertools import product
import json

from flat_holonomy import G, HERE, conjugate, multiply, norm, projective, source, word
from discover import fil

if not __debug__:
    raise SystemExit("Run without -O")


def complete(q):
    shells = {p:{projective(v) for v in q.values() if norm(v)==p} for p in (5,13,17)}
    assert [len(S) for S in shells.values()] == [6,14,12]
    seed = shells[17].copy()
    extra = {}
    # Solve a b = ± c d by right division over the already known six choices of d.
    for a,b in product(sorted(shells[5]),sorted(seed)):
        ab = multiply(a,b)
        candidates = [(projective(multiply(ab,conjugate(d))),d) for d in sorted(shells[5])]
        [(c,d)] = [(c,d) for c,d in candidates if norm(c)==17]
        assert projective(ab)==projective(multiply(c,d))
        if c not in seed:
            extra.setdefault(c,[]).append((a,b,d))
    assert len(extra)==6
    shells[17].update(extra)
    print("PASS completion 6,14,12 -> 6,14,18. New directions and witness counts",
          sorted((v,len(ws)) for v,ws in extra.items()))
    exchanges = {}
    for p,r in ((5,13),(5,17),(13,17)):
        X,Y = shells[p],shells[r]
        right = {projective(multiply(c,d)):(c,d) for c,d in product(Y,X)}
        assert len(right)==len(X)*len(Y)
        seen = set()
        for a,b in product(X,Y):
            ab = multiply(a,b)
            c,d = right[projective(ab)]
            seen.add((c,d))
            cd = multiply(c,d)
            assert ab==cd or ab==tuple(-x for x in cd)
            exchanges[a,b] = (c,d,int(ab!=cd))
        assert len(seen)==len(right)
    assert len(exchanges)==444
    print("PASS 444 unique exchanges reconstructed from edge values")
    return shells,exchanges


def compare(shells,exchanges):
    # Only now read the calibration. Its recovered positive-scalar representatives
    # align the symbol IDs. The comparisons are consistency tests on shared data.
    from rigidity import replay, rows
    vectors,signs = replay()
    assert len(vectors)==38 and set(vectors)==set.union(*shells.values())
    assert len(rows)==len(signs)==len(exchanges)
    for (a,b,c,d),sign in zip(rows,signs,strict=True):
        assert exchanges[vectors[a],vectors[b]]==(vectors[c],vectors[d],sign)
    assert sum(signs)==144
    from export_exchanges import bare, op
    engine = op.exchange_table().data
    assert rows == bare() and signs == engine["signs"] and vectors == engine["generators"]
    print("PASS engine comparison of all 38 directions, 444 labelled rows and 144 negative signs")


def rank(rows):
    pivots = {}
    for x in rows:
        while x:
            k = x.bit_length()-1
            if k not in pivots:
                pivots[k] = x
                break
            x ^= pivots[k]
    return len(pivots)


def sign_lifts(images):
    gens = G["generators"]
    def row(w):
        result = 0
        for x in w:
            result ^= 1 << gens.index(abs(x))
        return result
    constraints = [row(w) for w in fil(G)]
    assert rank(constraints)==18
    cert = json.loads((HERE/"certificate.json").read_text())
    for p in cert["permutations"]:
        constraints += [row([x]+w) for x,w in zip(gens,p["forward"],strict=True)]
    assert rank(constraints)==23
    def parity(n,p):
        bit = 0
        while n%p==0:
            n //= p
            bit ^= 1
        return bit
    chars = [sum(parity(norm(images[x]),p)<<i for i,x in enumerate(gens)) for p in (5,13)]
    assert rank(chars)==2
    assert all((z&r).bit_count()%2==0 for z,r in product(chars,constraints))
    print("PASS 128 lifts of the fixed projective map, four S4-equivariant lifts")


def check_images(q,images,raw):
    assert raw==json.loads(json.dumps({"edges":{i:q[i] for i in range(1,29)},"images":images}))
    for w in fil(G):
        v = word(images["0"],w)
        assert v[0]>0 and v[1:]==(0,0,0)


def controls(q,images,raw):
    # Check the relation and the sign separately. A changed sign still passes SO(3).
    for bad in [(1,0,0,0),tuple(-x for x in images["0"][1])]:
        changed = dict(images["0"])
        changed[1] = bad
        values = [word(changed,w) for w in fil(G)]
        assert any(v[0]<=0 or v[1:]!=(0,0,0) for v in values)
        if bad[1:]!=(0,0,0):
            assert all(v[1:]==(0,0,0) for v in values)
    altered = dict(raw, edges={**raw["edges"],"1":[1,0,0,0]})
    try:
        check_images(q,images,altered)
    except AssertionError:
        return
    raise AssertionError("accepted corrupted edge certificate")


def main():
    q,images = source()
    raw = json.loads((HERE/"flat_holonomy.json").read_text())
    check_images(q,images,raw)
    sign_lifts(images["0"])
    controls(q,images,raw)
    shells,exchanges = complete(q)
    compare(shells,exchanges)
    print("PASS flat holonomy, sign lifts, exchange completion and three negative controls")


if __name__=="__main__":
    main()
