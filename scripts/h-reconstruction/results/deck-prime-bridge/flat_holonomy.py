"""Reconstruct an equivariant flat SU(2) family from presentation 0.

Python 3.10+, SymPy. Run without -O. The source phase imports no prime table.
Quaternion numerators stand for q/sqrt(N(q)). Positive factors may be removed.
"""
import json
import subprocess
import sys
from collections import Counter
from itertools import combinations, product
from math import gcd
from pathlib import Path

from sympy import Matrix, Poly, eye, factor, gcd_list, groebner, symbols

from discover import canon, data, deck, fil, run, tree

if not __debug__:
    raise SystemExit("Run without -O")
HERE = Path(__file__).resolve().parent
G = data[1]
SEEDS = (1, 2, 11, 4)
FACES = ((-28, -25, -18, -7), (-27, 11, 16, -24), (-28, -21, -14, -24))
A, B, C, D = symbols("a b c d")
T = C


def multiply(q, r):
    a, b, c, d = q
    e, f, g, h = r
    return (a*e-b*f-c*g-d*h, a*f+b*e+c*h-d*g,
            a*g-b*h+c*e+d*f, a*h+b*g-c*f+d*e)


def conjugate(q):
    return (q[0], -q[1], -q[2], -q[3])


def word(labels, w):
    z = (1, 0, 0, 0)
    for x in w:
        q = labels[abs(x)]
        z = multiply(z, q if x > 0 else conjugate(q))
    return z


def norm(q):
    return sum(x*x for x in q)


def primitive(q):
    g = gcd(*q)
    assert g
    return tuple(int(x)//g for x in q)


def projective(q):
    v = primitive(q)
    return v if next(x for x in v if x) > 0 else tuple(-x for x in v)


def rotate(cols):
    tetra = Matrix([[1,1,1], [1,-1,-1], [-1,1,-1], [-1,-1,1]]).T
    m = tetra[:, [x.bit_length()-1 for x in cols]] * tetra.T / 4
    r = m.det()*m
    assert r.T*r == eye(3) and r.det() == 1
    return r


def reconstruct():
    actions = list(run(1, 1))
    assert len(actions) == 24 and G["index"] == 0
    cert = json.loads((HERE/"certificate.json").read_text())
    lifted = {tuple(p["columns"]):p["forward"] for p in cert["permutations"]}
    assert len(lifted) == 24
    for cols, f, _, _ in actions:
        assert [f[x] for x in G["generators"]] == lifted[tuple(cols)]
    orbits = [{canon([m[x] for x in face]) for _,_,_,m in actions} for face in FACES]
    assert [len(o) for o in orbits] == [12,12,12]
    assert set.union(*orbits) == set(map(canon, G["words"]))
    axes = {}
    for seed in SEEDS:
        fixes = [rotate(cols)-eye(3) for cols,_,_,m in actions if m[seed]==seed]
        line = Matrix.vstack(*fixes).nullspace()
        assert len(line) == 1
        v = line[0]
        assert all(x.is_Integer for x in v) and gcd(*v)==1
        for cols,_,_,m in actions:
            for sign in (1,-1):
                item = (seed, tuple(map(int,sign*rotate(cols)*v)))
                assert axes.setdefault(sign*m[seed],item) == item
    assert set(axes) == set(range(-28,29))-{0}
    assert Counter(e for e,_ in axes.values()) == {1:8,2:24,11:12,4:12}
    return axes, actions


def make(axes, params):
    return {x:(params[e][0], *(params[e][1]*y for y in v))
            for x,(e,v) in axes.items()}


def family(axes, t):
    return make(axes, {1:(1+t-t*t,t), 2:(1+t,t),
                       11:(1,t), 4:(1+t,t*(t-1))})


def minors(p, q):
    return [p[i]*q[j]-p[j]*q[i] for i,j in combinations(range(4),2)]


def classify(axes):
    # Every Q-rational direction with odd scalar and even vector lies in this chart.
    q = make(axes,dict(zip(SEEDS, ((1,x) for x in (A,B,C,D)))))
    eqs = []
    for w in FACES:
        eqs += minors(word(q,w[:2]), conjugate(word(q,w[2:])))
    basis = groebner(eqs,A,B,C,D,domain="QQ")
    for p in ((1+C)*B-C, (1+C)*D-C*(C-1), (1+C-C*C)*A-C):
        assert basis.reduce(p)[1] == 0
    z = family(axes,T)
    n = [factor(norm(z[e])) for e in SEEDS]
    assert n[0] == n[3]
    outcomes = Counter()
    for w in G["words"]:
        value = tuple(factor(x) for x in word(z,w))
        assert value[1:] == (0,0,0)
        outcomes[value[0]] += 1
    assert outcomes == Counter({factor(x*y):12 for x,y in combinations(n[:3],2)})
    print("PASS slope constraints and all 36 positive polynomial face identities")
    print("Norm polynomials", [str(x) for x in n])


def select(axes):
    # The two smaller colours have 6 and 14 distinct directed symbols.
    six = (11,-11,12,-12,19,-19)
    fourteen = (1,-1,10,-10,14,-14,18,-18,4,-4,8,-8,23,-23)
    q = family(axes,T)
    left = multiply(q[11],q[1])
    roots = set()
    for i,j in product(fourteen,six):
        right = multiply(q[i],q[j])
        poly = Poly(gcd_list(minors(left,right),T),T,domain="QQ")
        assert not poly.is_zero
        roots.update(poly.ground_roots())
    assert sorted(map(str,roots)) == ["-1", "-1/2", "0", "1", "2", "3"]
    survivors = []
    for t in sorted(roots):
        z = family(axes,t)
        integral = {x:primitive([int(v*t.q**2) for v in p]) for x,p in z.items()}
        odd = all(v[0]%2 and all(x%2==0 for x in v[1:]) for v in integral.values())
        l = [projective(multiply(integral[i],integral[j])) for i,j in product(six,fourteen)]
        r = [projective(multiply(integral[j],integral[i])) for i,j in product(six,fourteen)]
        closed = set(l)==set(r) and len(set(l))==84
        if closed and odd:
            survivors.append(t)
        print("slope",t,"unique exchanges",closed,"primitive parity",odd)
    assert survivors == [2]
    print("PASS t=2 unique in the specified rational completion class")


def holonomy(axes, actions):
    q = family(axes,2)
    assert all(q[-x] == conjugate(q[x]) for x in q)
    assert [norm(q[x]) for x in SEEDS] == [13,17,5,13]
    base = {x:primitive(word(q,w)) for x,w in tree(G).items() if x>0}
    assert len(base)==25
    for cols,f,_,_ in actions:
        r = rotate(cols)
        for x,v in base.items():
            expected = (v[0], *map(int,r*Matrix(v[1:])))
            assert primitive(word(base,f[x])) == expected
    certificate = json.loads((HERE/"certificate.json").read_text())
    all_maps = {}
    for g,record in zip(data,deck,strict=True):
        back = certificate["maps"][str(g["index"])]["backward"]
        images = {x:primitive(word(base,w)) for x,w in zip(g["generators"],back,strict=True)}
        for w in fil(g):
            value = word(images,w)
            assert value[0]>0 and value[1:]==(0,0,0)
        parity = []
        for x,mask in zip(g["generators"],record["deck_images"],strict=True):
            n = norm(images[x])
            bits = []
            for p in (5,13,17):
                bit = 0
                while n%p==0:
                    n //= p
                    bit ^= 1
                bits.append(bit)
            assert n==1 and bits[0]==bits[2]==mask.bit_count()%2
            parity.append((mask,bits[1]))
        # Image of deck and norm-13 character has 32 elements.
        span = {0}
        for mask,bit in parity:
            span |= {v ^ (mask | bit<<4) for v in span}
        assert len(span)==32
        all_maps[str(g["index"])] = images
    print("PASS 600 equivariance tests, 180 positive relator products, 125 norm-parity checks")
    loops = [1,10,14,18]
    mask = dict(zip(G["generators"],deck[1]["deck_images"],strict=True))
    assert all(mask[e]==0 and norm(base[e])==13 for e in loops)
    letters = loops + [-x for x in loops]
    for x,y in product(letters,repeat=2):
        vanishes = all(a%13==0 for a in word(base,[x,y]))
        assert vanishes == (x==-y)
    assert word(base,[1,10]) != word(base,[10,1])
    print("PASS all 64 mod-13 adjacency tests for the free rank-four subgroup")
    return q,all_maps


def source():
    subprocess.run([sys.executable,str(HERE/"verify.py")],check=True)
    axes,actions = reconstruct()
    classify(axes)
    select(axes)
    return holonomy(axes,actions)


if __name__=="__main__":
    q,images = source()
    if "--export" in sys.argv:
        print(json.dumps({"edges":{i:q[i] for i in range(1,29)},"images":images},
                         separators=(",",":")))
