"""Standalone lattice-to-conic reconstruction. No exchange or graph data as input."""
from itertools import product

from math import gcd
from geometry import mul, move_set, cycles, recover


def dot(a,b):
    return sum(x*y for x,y in zip(a,b))


def rotations(d):
    """All rational proper rotations with least common denominator d in orthogonal axes."""
    sphere = [v for v in product(range(-d,d+1),repeat=3) if dot(v,v) == d*d]
    for x,y in product(sphere,repeat=2):
        if dot(x,y):
            continue
        z = tuple(x[i-2]*y[i-1]-x[i-1]*y[i-2] for i in range(3))
        if any(t%d for t in z):
            continue
        z = tuple(t//d for t in z)
        if gcd(d,*x,*y,*z) == 1:
            yield x,y,z


def project(v,p):
    factor = pow(next(x for x in v if x%p), -1, p)
    return tuple(x*factor%p for x in v)


def conic(p):
    return sorted({project(v,p) for v in product(range(p),repeat=3)
                   if any(v) and dot(v,v)%p==0})


def action(M,points,p):
    columns = list(zip(*M))
    return tuple(points.index(project([dot(x,c) for c in columns], p)) for x in points)


def generated(gens):
    start = tuple(range(len(gens[0])))
    group, todo = {start}, [start]
    while todo:
        g = todo.pop()
        for m in gens:
            h = mul(g,m)
            if h not in group:
                group.add(h)
                todo.append(h)
    return group


def transform(frame, g):
    return tuple(sorted(tuple(sorted((g[x],g[y]))) for x,y in frame))


def axis(a,b,i):
    """Numerator of the row action of conjugation by a+b*e_i."""
    j,k = (i+1)%3,(i+2)%3
    M = [[0]*3 for _ in range(3)]
    M[i][i] = a*a + b*b
    M[j][j] = M[k][k] = a*a - b*b
    M[j][k], M[k][j] = 2*a*b, -2*a*b
    return tuple(map(tuple,M))


def reconstruct():
    # For the projected lattice J, det J=4. At odd p its reduction is the
    # whole ternary space. Its six norm-four vectors determine orthogonal axes.
    integral = list(rotations(1))
    assert len(integral) == 24
    for p,expected in [(3,[4]),(5,[6]),(7,[8]),(11,[12]),(13,[6,8])]:
        pts = conic(p)
        root = {action(M,pts,p) for M in integral}
        orbits = {frozenset(g[i] for g in root) for i in range(len(pts))}
        assert sorted(map(len,orbits)) == expected
    # 13 is an explicit input. Now use the conic over F_13 only.
    octet = max(orbits,key=len)
    pairs = set()
    for x in octet:
        pair = tuple(sorted(y for y in octet if all(g[y]==y for g in root if g[x]==x)))
        assert len(pair) == 2
        pairs.add(pair)
    first = tuple(sorted(pairs))
    assert len(first) == 4

    # Generate the ambient orthogonal action using all integral and denominator-3
    # rotations. Denominator 5 is withheld until after selection of the six moves.
    levels = {d:list(rotations(d)) for d in range(1,4)}
    group = generated([action(m,pts,13) for d in (1,3) for m in levels[d]])
    print("ambient order", len(group))
    frames = sorted({transform(first,g) for g in group})
    assert len(frames) == 91
    index = {f:i for i,f in enumerate(frames)}
    lifted = {tuple(index[transform(f,g)] for f in frames):g for g in group}
    assert len(lifted) == len(group) == 2184
    stabilizer = [g for g in lifted if g[index[first]] == index[first]]
    assert {lifted[g] for g in stabilizer} == root
    chosen = {lifted[g] for g in move_set(set(lifted),stabilizer)}
    spaces = []
    for frame in frames:
        w = {0}
        for a,b in frame:
            w |= {x^(1<<a)^(1<<b) for x in w}
        spaces.append(w-{0})
    adj = [{j for j,y in enumerate(spaces) if i!=j and x&y} for i,x in enumerate(spaces)]
    aut, _, _, _ = recover(adj)
    assert aut == set(lifted)
    print("PASS conic-derived frame action equals the full graph group")

    levels.update({d:list(rotations(d)) for d in (4,5)})
    assert [len(ms) for ms in levels.values()] == [24,0,96,0,144]
    matches = {d:[M for M in ms if action(M,pts,13) in chosen] for d,ms in levels.items()}
    assert [len(ms) for ms in matches.values()] == [0,0,0,0,6]
    assert {action(M,pts,13) for M in matches[5]} == chosen
    assert set(matches[5]) == {axis(1,b,i) for b in (-2,2) for i in range(3)}
    print("PASS 264 rotations checked, unique least-denominator lifts of all six moves at 5")
    return pts, first, frames, chosen


def ambiguity(pts, chosen):
    # Restrict to primitive, positive-real axial elements of the order O0.
    candidates = []
    for a in range(1,12,2):
        for b in range(2,12,2):
            n = a*a+b*b
            if n > 137 or n%13 == 0 or gcd(a,b) != 1:
                continue
            if {action(axis(a,s*b,i),pts,13) for s in (-1,1) for i in range(3)} == chosen:
                candidates.append((n,a,b))
    assert sorted(candidates) == [(5,1,2),(137,11,4)]
    assert (11*11+4*4) == 137
    for p in (13,17,29):
        points = conic(p)
        left = [action(axis(1,b,i),points,p) for b in (-2,2) for i in range(3)]
        right = [action(axis(11,-2*b,i),points,p) for b in (-2,2) for i in range(3)]
        assert (left == right) == (p==13)
        expected = {13:((1,1,12),(1,1,12)), 17:((1,1,16),(1,1,8,8)),
                    29:((1,1,14,14),(1,1,28))}
        assert all((cycles(x),cycles(y)) == expected[p] for x,y in zip(left,right))
        print("Prime",p,"cycle types",cycles(left[0]), cycles(right[0]))
    print("PASS two primitive axis shells through norm 137 with identical mod-13 moves")


def marked_bounds():
    # b = 2a mod 2m for one simultaneous orientation on each prime.
    # For nontrivial multiples, 5N >= (b-2a)^2. At |b-2a| = 2m
    # enumerate the entire interval a <= sqrt(N_witness).
    from math import isqrt
    for primes,a0,b0,n0 in [((13,),11,-4,137), ((13,17),177,-88,39073),
                             ((13,17,29),5127,-2564,32860225)]:
        m = 1
        for p in primes:
            m *= p
            pts = conic(p)
            for i,s in product(range(3),(-1,1)):
                assert action(axis(1,2*s,i),pts,p) == action(axis(a0,b0*s,i),pts,p)
        assert 5*n0 < (4*m)**2
        options = []
        for a in range(1,isqrt(n0)+1,2):
            for b in (2*a-2*m,2*a+2*m):
                if gcd(a,b)==1 and a*a+b*b <= n0:
                    options.append((a,b,a*a+b*b))
        assert options == [(a0,b0,n0)]
        print("PASS primitive axial alternative", primes, a0,b0,n0)


if __name__ == "__main__":
    pts, first, frames, chosen = reconstruct()
    ambiguity(pts,chosen)
    marked_bounds()
