"""A free quotient and an explicit section on the joint kernel of presentation 0.
Use Python 3.10+, SymPy, and run verify.py before this script.
"""
from itertools import permutations
from functools import reduce
from operator import xor
import json
import sys
from discover import extend, sub, inv, tree, fil
from flat_holonomy import G, deck, family, primitive, reconstruct, word

if not __debug__:
    raise SystemExit("Assertions required")

labels = G["generators"]
masks = dict(zip(labels,deck[1]["deck_images"],strict=True))
identity = (1,0,0,0)
seed = [-7,-14,20,1]
tree_map = tree(G)
triples = [(2,20,26),(6,16,27),(5,7,25),(3,9,22)]
direction = {x:i for i,s in enumerate(triples) for x in s}
negative = {12,13,14,16,18,19,22,24,26}


def mask(w):
    return reduce(xor,(masks[abs(x)] for x in w),0)


def normal(seq, sign=0):
    # C2 * C2 * C2 * C2 normal form, plus a sign in the central extension.
    out = []
    for i in seq:
        if out and out[-1]==i:
            out.pop()
            sign ^= 1
        else:
            out.append(i)
    return sign,tuple(out)


def lift(w):
    raw = sub(tree_map,w)
    sign = sum(abs(x) in negative for x in w)
    sign += sum(x<0 and abs(x) in direction for x in raw)
    return normal((direction[abs(x)] for x in raw if abs(x) in direction),sign%2)


def project(w):
    return lift(w)[1]


def ab(w):
    # Integer character, coordinates in the stored generator order.
    v = [0,0,0,-1,1,0,0,-1,0,-1,-1,-1,0,1,1,0,0,1,1,-1,0,0,0,1,0]
    a = dict(zip(labels,v,strict=True))
    return sum(a[abs(x)]*(1 if x>0 else -1) for x in w)


def check():
    axes,actions = reconstruct()
    q = family(axes,2)
    based = {x:primitive(word(q,tree_map[x])) for x in labels}
    def rho(w):
        return primitive(word(based,w))
    rel = fil(G)
    assert len(rel)==36
    for r in rel:
        assert lift(r)==(0,()) and ab(r)==0 and mask(r)==0 and rho(r)==identity
    assert all(project(w)==(i,) for i,w in enumerate(([2,11],[6,11],[25,11],[11])))
    assert all(reduce(xor,(1<<i for i in project([x])),0)==masks[x] for x in labels)
    assert project(seed)==(2,3,0,3) and ab(seed)==2 and mask(seed)==5
    assert rho(seed)==identity
    orbit = {}
    for cols,f,_,_ in actions:
        perm = [x.bit_length()-1 for x in cols]
        for x in labels:
            assert project(f[x])==tuple(perm[j] for j in project([x]))
        w = sub(extend(f),seed)
        i,j,k,l = project(w)
        assert j==l and len({i,j,k})==3 and rho(w)==identity
        orbit[i,j,k]=w
    assert set(orbit)==set(permutations(range(4),3))
    original = seed+[-22,-6,1,25,-6,10,-26,5,10,-9,5,14]
    assert mask(original)==0 and rho(original)==identity and ab(original)==-4
    assert mask(seed*2)==0 and rho(seed*2)==identity and ab(seed*2)==4

    # Make preimages of all even words two letters at a time, inside ker rho.
    pair = {}
    for i,l in permutations(range(4),2):
        j,k = sorted(set(range(4))-{i,l})
        w = orbit[i,j,k]+inv(orbit[l,j,k])
        assert project(w)==(i,l) and rho(w)==identity
        pair[i,l]=w

    # Spanning tree of the four-cube: visit set bits from low to high.
    def path(x):
        return tuple(i for i in range(4) if x>>i&1)
    output = []
    tree_edges = 0
    for x in range(16):
        for j in range(4):
            y = x^(1<<j)
            if x>y:
                continue
            loop = normal(path(x)+(j,)+path(y)[::-1])[1]
            if not loop:
                tree_edges += 1
                continue
            assert len(loop)%2==0
            pre = sum((pair[k] for k in zip(loop[::2],loop[1::2])),[])
            assert mask(pre)==0 and rho(pre)==identity and project(pre)==loop
            output.append(dict(chord=[x,y],directions=loop,word=pre))
    assert tree_edges==15 and len(output)==17

    # The section does not exhaust the joint kernel. A second valid representation
    # detects a commutator in the kernel of the quotient itself.
    z = seed*2+[1]+inv(seed*2)+[-1]
    assert rho(z)==identity and not project(z) and mask(z)==0
    q3 = family(axes,3)
    b3 = {x:primitive(word(q3,tree_map[x])) for x in labels}
    assert all(primitive(word(b3,r))==identity for r in rel)
    c = primitive(word(b3,z))
    assert c==(64318658406673,-26023408748784,-84155465860704,166727859330960)
    assert 4*c[0]**2 % sum(a*a for a in c) != 0

    # A dense competing lift. Symbols are pure unit quaternions after normalisation.
    axes2 = [(0,3,4,0),(0,3,0,4),(0,0,1,0),(0,1,0,0)]
    alt = {}
    for x in labels:
        sign,letters = lift([x])
        z = word(dict(enumerate(axes2,1)),[i+1 for i in letters])
        alt[x] = tuple((-1)**sign*y for y in z)
    assert all(primitive(word(alt,r))==identity for r in rel)
    assert alt[1]==identity and based[1][1:]!=(0,0,0)
    assert primitive(word(alt,seed*2))[1:]!=(0,0,0)
    # Raw-edge diagnostic versus the same indices read as based generators.
    def coincides(values):
        p,r = (primitive(word(values,w)) for w in ([-21,-1],[-10,21]))
        return p==r or p==tuple(-x for x in r)
    assert coincides(q) and not coincides(based)
    return output


if __name__=="__main__":
    data = check()
    if "--export" in sys.argv:
        print(json.dumps(data,separators=(",",":")))
    else:
        print("PASS 36 relators, signed lift, deck factorisation, 600 intertwining identities")
        print("PASS original triple character -4, squared seed +4, both joint trivial in target")
        print("PASS 24 orbit words, 12 ordered pair lifts, 15 tree edges and 17 section generators")
        print("PASS commutator invisible to both maps, detected at slope 3")
        print("PASS alternate unit-quaternion representation and raw/based discrimination")
