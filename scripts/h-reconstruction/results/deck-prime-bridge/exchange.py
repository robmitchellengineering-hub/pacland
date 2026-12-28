"""Compare the recovered order against PACLAND, then test deck characters."""
from collections import Counter
from itertools import combinations, product
from math import isqrt
from pathlib import Path
import json
import sys

from bridge import B0, H, coordinates
from sympy import Matrix

ROOT = Path(__file__).resolve().parents[4]
sys.path.insert(0, str(ROOT / "src"))
from pacland import operational_reconstruction as op


def shell(p):
    """Enumerate in the recovered order. Use positive real part for projective signs."""
    limit = isqrt(p)
    assert B0 == Matrix.diag(1, 2, 2, 2)
    axes = range(-limit, limit + 1, 2) if limit % 2 == 0 else range(1-limit, limit, 2)
    return [(a, *v) for a in range(1, limit+1, 2) for v in product(axes, repeat=3)
            if a*a + sum(x*x for x in v) == p]


def multiply(q, r):
    """Pair-of-Gaussian-integers rule, with integer real and imaginary parts."""
    def times(x, y):
        a, b = x
        c, d = y
        return a*c - b*d, a*d + b*c
    z, w = q[:2], q[2:]
    t, u = r[:2], r[2:]
    a, b = times(z, t)
    c, d = times(w, (u[0], -u[1]))
    e, f = times(z, u)
    g, h = times(w, (t[0], -t[1]))
    return a-c, b-d, e+g, f+h


def exchanges(p, q):
    reverse = {}
    for b, a in product(shell(q), shell(p)):
        for sign in (1, -1):
            value = tuple(sign*x for x in multiply(b, a))
            assert value not in reverse
            reverse[value] = (b, a, sign)
    return {(a, b): reverse[multiply(a, b)] for a,b in product(shell(p), shell(q))}


def rank(rows):
    basis = {}
    for x in rows:
        while x:
            k = x.bit_length()
            if k not in basis:
                basis[k] = x
                break
            x ^= basis[k]
    return len(basis)


def rotation_map(elements):
    result = {}
    for permutation, (_, S) in coordinates.items():
        R = (H*S*H.inv())[1:, 1:]
        assert R.det() == 1
        result[permutation] = {x: (x[0], *map(int, Matrix([x[1:]])*R)) for x in elements}
        assert set(result[permutation].values()) == set(elements)
    return result


def compare():
    record = op.exchange_table()
    assert record.source_independent is False
    data = record.data
    original = json.loads((ROOT / 'web/h-reconstruction-data.json').read_text())['prime_exchange']
    assert [list(g) for g in data['generators']] == original['generators']
    assert len(data['rows']) == len(data['signs']) == len(original['edges']) == 444
    assert all(sorted(shell(p)) == sorted(s) for p,s in zip((5,13,17),op.SHELLS))
    seen = set()
    for row, bit, edge in zip(data['rows'], data['signs'], original['edges']):
        p,i,q,j,q2,k,p2,l = row
        assert (p2,q2)==(p,q)
        a,b,c,d = [op.SHELLS[t][x] for t,x in ((p,i),(q,j),(q,k),(p,l))]
        assert (a,b) not in seen
        seen.add((a,b))
        assert table[a,b] == (c,d,(-1)**bit)
        assert edge == dict(a=op.SHELL_OFFSET[p]+i, b=op.SHELL_OFFSET[q]+j, sign=(-1)**bit)
    assert seen == set(table)
    print('PASS all 444 engine rows, signs and stored edges with one global labelling')



def nullspace(rows, n):
    """Binary elimination with highest bit as pivot. Return a complete kernel basis."""
    piv = {}
    for row in rows:
        while row:
            i = row.bit_length()-1
            if i not in piv:
                piv[i] = row
                break
            row ^= piv[i]
    for j in range(n):
        if j in piv:
            continue
        x = 1 << j
        for i in sorted(piv):
            if (piv[i] & x).bit_count() % 2:
                x ^= 1 << i
        yield x


def span(basis):
    space = [0]
    for row in basis:
        space += [x ^ row for x in space]
    return space


def permute(p, x):
    return sum(p[k] for k in range(4) if x & (1 << k))


def check_exchange_module(elements, table, rotations, signed):
    """Linear relations a+b=c+d+epsilon*z. z is invariant under the rotations."""
    bits = {g: 1 << i for i, g in enumerate(elements)}
    signbit = (1 << len(elements)) if signed else 0
    rows = [bits[a] ^ bits[b] ^ bits[c] ^ bits[d] ^ (signbit if s < 0 else 0)
            for (a,b),(c,d,s) in table.items()]
    r = rank(rows)
    assert r == {38:32, 68:61}[len(elements)]
    # Rank of (sigma-I) on the quotient is the increment over the relations.
    for p in ((2,1,8,4), (4,8,1,2), (8,4,2,1)):
        extra = [bits[g] ^ bits[rotations[p][g]] for g in elements]
        assert rank(rows+extra)-r == 1
        assert rank([x ^ y for x,y in zip((1,2,4,8), p)]) == 2

    # A permutation-valued target map is determined by its first coordinate,
    # fixed under the stabilizer of that coordinate. Transport to the other three.
    fixed = rows + [bits[g] ^ bits[rot[g]] for p,rot in rotations.items()
                    if p[0] == 1 for g in elements]
    vectors = span(list(nullspace(fixed, len(elements)+signed)))
    transports = [next(rot for p,rot in rotations.items() if p[i] == 1) for i in range(4)]
    histogram = Counter()
    for x in vectors:
        lab = {g: sum(1 << i for i,t in enumerate(transports) if x & bits[t[g]])
               for g in elements}
        z = 15 if x & signbit else 0
        assert all(lab[a]^lab[b]^lab[c]^lab[d] == (z if s < 0 else 0)
                   for (a,b),(c,d,s) in table.items())
        for p, rot in rotations.items():
            assert all(lab[rot[g]] == permute(p, lab[g]) for g in elements)
        histogram[rank([*lab.values(), z])] += 1
    n = {38:3,68:4}[len(elements)]
    assert histogram == {0:1, 1:2**(n+signed)-1}
    print("Exchange module", len(elements), "signed", signed,
          "dimension", len(elements)+signed-r, "map ranks", dict(histogram))


def check_presentation_module():
    from verify import actions, labels, words, deck, xor_sum
    bits = {x: 1 << i for i,x in enumerate(labels)}

    def word(w, lookup):
        return xor_sum(lookup[abs(y)] for y in w)

    rows = [word(w, bits) for w in words[0]]
    fixed = rows + [bits[g] ^ word(m[g], bits) for p,m in actions.items()
                    if p[0] == 1 for g in labels]
    maps = []
    transports = [next(m for p,m in actions.items() if p[i] == 1) for i in range(4)]
    for x in span(list(nullspace(fixed, len(labels)))):
        lab = {g: sum(1 << i for i,t in enumerate(transports)
                      if (x & word(t[g], bits)).bit_count() % 2) for g in labels}
        assert all(word(w,lab) == 0 for w in words[0])
        for p,m in actions.items():
            assert all(word(m[g],lab) == permute(p,lab[g]) for g in labels)
        maps.append(lab)
    onto = [m for m in maps if rank(m.values()) == 4]
    assert len(maps) == 8 and len(onto) == 4
    assert all(m[g]^deck[0][g] in (0,15) for g in labels for m in onto)
    assert [m for m in onto if max(v.bit_count() for v in m.values()) <= 2] == [deck[0]]
    print("PASS 8 equivariant maps, 4 onto, one modulo the diagonal, one sparse in marking 0")


def check_pair_action(table, rotations):
    # The four rows of H, with their first entries removed, represent the four
    # unoriented shortest directions of the normalized lattice.
    axes = [tuple(row) for row in H[:,1:].tolist()]
    points = shell(13)
    pairs = [{(1, *(s*2*x for x in v)) for s in (-1,1)} for v in axes]
    assert len(set.union(*pairs)) == 8 and set.union(*pairs) <= set(points)
    for p,rot in rotations.items():
        for i,pair in enumerate(pairs):
            assert {rot[x] for x in pair} == pairs[p[i].bit_length()-1]
    # The first output of a*b = sign*c*d defines a permutation b -> c for fixed a.
    moves = [tuple(points.index(table[a,b][0]) for b in points) for a in shell(5)]
    assert all(sorted(m) == list(range(14)) for m in moves)
    start = tuple(range(14))
    group, todo = {start}, [start]
    while todo:
        current = todo.pop()
        for move in moves:
            t = tuple(move[i] for i in current)
            if t not in group:
                group.add(t)
                todo.append(t)
    assert len(group) == len({p[:3] for p in group}) == 14*13*12
    codes = [sum(1 << points.index(x) for x in pair) for pair in pairs]
    orbit = {sum(1 << p[i] for i in range(14) if codes[0] & (1 << i)) for p in group}
    assert len(orbit) == 91 and rank(orbit) == 13 and rank(codes) == 4
    assert all(c.bit_count() == 2 for c in orbit)
    s4 = {tuple(points.index(rot[x]) for x in points) for rot in rotations.values()}
    assert len(s4) == 24 and s4 <= group
    def frame(p):
        return tuple(sorted(sum(1 << p[i] for i in range(14) if c & (1<<i)) for c in codes))
    frames = {frame(p) for p in group}
    stabilizer = {p for p in group if frame(p) == frame(start)}
    assert stabilizer == s4 and len(frames) == 91
    assert Counter(8-rank(codes+list(f)) for f in frames) == {0:66, 1:24, 4:1}
    # Choose a representative for each translated four-space. With row actions,
    # a move t after representative r is r*t = h*r' for h in the stabilizer.
    def compose(p,q):
        return tuple(q[i] for i in p)
    representatives = {}
    for r in sorted(group):
        representatives.setdefault(frame(r), r)
    def step(r,t):
        u = compose(r,t)
        target = representatives[frame(u)]
        h = compose(u, tuple(target.index(i) for i in start))
        assert h in s4 and compose(h,target) == u
        return target,h
    for r in representatives.values():
        for m,n in product(moves, repeat=2):
            mid,h = step(r,m)
            end,k = step(mid,n)
            assert step(r, compose(m,n)) == (end,compose(h,k))
    print("PASS 3276 two-step transports with stabilizer equal to lifted S4 on the shell")
    print("Frames", len(frames), "stabilizer", len(stabilizer),
          "intersections", dict(Counter(8-rank(codes+list(f)) for f in frames)))
    unseen = {x for x in range(1, 1<<14) if x.bit_count()%2 == 0}
    dimensions = Counter()
    while unseen:
        v = min(unseen)
        support = [i for i in range(14) if v & (1 << i)]
        block = {sum(1 << p[i] for i in support) for p in group}
        unseen -= block
        dimensions[rank(block)] += len(block)
    assert dimensions == {1:1, 13:8190}
    print("Span dimensions",dict(dimensions))
    print("PASS 4 paired directions, 2184 permutations, 91 pairs, stable span dimension 13")


primes = [5,13,17,29]
table = {}
for index,q in enumerate(primes):
    assert len(shell(q)) == q+1
    for p in primes[:index]:
        layer = exchanges(p,q)
        assert len(layer) == (p+1)*(q+1)
        table.update(layer)
        print(p,q,len(layer), Counter(s for c,d,s in layer.values()))
    if q == 17:
        compare()
    if q not in (17,29):
        continue
    elements = sum((shell(p) for p in primes[:index+1]), [])
    rotations = rotation_map(elements)
    for rot in rotations.values():
        assert all(table[rot[a],rot[b]] == (rot[c],rot[d],s)
                   for (a,b),(c,d,s) in table.items())
    for signed in (False, True):
        check_exchange_module(elements, table, rotations, signed)
    if q == 17:
        check_pair_action(table, rotations)
check_presentation_module()

def projective_model(p, source):
    """Identify moves by left multiplication on image lines over F_p."""
    root = next(x for x in range(p) if (x*x+1)%p==0)

    def matrix(q):
        a,b,c,d = q
        return ((a+root*b)%p,(c+root*d)%p,(-c+root*d)%p,(a-root*b)%p)

    def line(x,y):
        assert (x%p,y%p) != (0,0)
        return (x*pow(y,-1,p)%p, 1) if y%p else (1,0)

    def point(q):
        a,b,c,d = matrix(q)
        assert (a*d-b*c)%p == 0
        return line(a,c) if a or c else line(b,d)

    def compose_matrix(A,B):
        a,b,c,d = A
        e,f,g,h = B
        return tuple(x%p for x in (a*e+b*g,a*f+b*h,c*e+d*g,c*f+d*h))

    images = {b: point(b) for b in shell(p)}
    assert len(set(images.values())) == p+1
    moves = []
    for g in shell(source):
        a,b,c,d = matrix(g)
        assert (a*d-b*c)%p == source%p
        pi = []
        for q,(x,y) in images.items():
            assert matrix(multiply(g,q)) == compose_matrix(matrix(g),matrix(q))
            dest = line(a*x+b*y,c*x+d*y)
            assert dest == images[table[g,q][0]]
            pi.append(list(images.values()).index(dest))
        moves.append(tuple(pi))
    identity = tuple(range(p+1))
    generated, todo = {identity}, [identity]
    while todo:
        current = todo.pop()
        for move in moves:
            t = tuple(move[i] for i in current)
            if t not in generated:
                generated.add(t)
                todo.append(t)
    shell_points = list(images)
    subgroup = {tuple(shell_points.index(rot[b]) for b in shell_points)
                for rot in rotation_map(shell_points).values()}
    assert len(subgroup) == 24
    common = len(subgroup & generated)
    assert common == (12 if p == 29 and source in (5,13) else 24)
    print("Rotation intersection", source, "acting on",p,common)
    square = pow(source,(p-1)//2,p)==1
    assert len(generated) == p*(p*p-1)//(2 if square else 1)
    print("PASS projective action",p,"root",root,"PSL" if square else "PGL",len(generated))


for i,p in enumerate(primes):
    for source in primes[:i]:
        projective_model(p, source)
print("PASS all six projective actions and rotation intersections")
