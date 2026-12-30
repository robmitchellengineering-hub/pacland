"""Finite certificates for RIGIDITY.md. No prime shell, exchange engine or SymPy input."""
from pathlib import Path
from itertools import product
from hashlib import sha256
import json

if not __debug__:
    raise SystemExit("Assertions are required")

ROOT = Path(__file__).resolve().parent
raw = (ROOT/'marked_exchanges.json').read_bytes()
assert sha256(raw).hexdigest() == '5d2e25e89efc1490c769a6f9123b6811a7b2f0a73e12c80d6e5df07c0f6acf75'
rows = json.loads(raw)['rows']
A,B,C = range(6),range(6,20),range(20,38)
core = [r for r in rows if r[0] in A and r[1] in B]
D = {(a,b):(c,d) for a,b,c,d in rows}
assert len(rows) == len(D) == 444
for I,J in ((A,B),(A,C),(B,C)):
    assert {D[a,b] for a,b in product(I,J)} == set(product(J,I))


def binary_kernel(eqs,n):
    pivots = {}
    for r in eqs:
        x = 0
        for i in r:
            x ^= 1 << i
        while x:
            k = x.bit_length()-1
            if k not in pivots:
                pivots[k] = x
                break
            x ^= pivots[k]
    solutions = [0]
    for i in range(n):
        if i not in pivots:
            x = 1 << i
            for k,r in sorted(pivots.items()):
                x |= ((x&r).bit_count()%2) << k
            solutions += [w^x for w in solutions]
    return solutions


flags = binary_kernel(core,20)


def angle_rows(eqs,flag):
    result = []
    for a,b,c,d in eqs:
        v = [0]*20
        v[a] += 1
        v[b] += 1 - 2*((flag>>a)&1)
        v[c] -= 1
        v[d] -= 1 - 2*((flag>>c)&1)
        result.append(v)
    return result


def difference(i,j,scale):
    v = [0]*20
    v[i],v[j] = scale,-scale
    return v


def exclude_axis():
    cert = json.loads((ROOT/'angle_witnesses.json').read_text())
    assert len(flags) == len(set(flags)) == len(cert) == 32
    for f in flags:
        M = angle_rows(core,f)
        tests = cert[str(f)]
        if not f:
            assert [r[:3] for r in tests] == [[i,6,4] for i in range(7,20)]
        else:
            assert len(tests)==1
            i,j,k,_ = tests[0]
            assert 0 <= i < j < 20 and (i in A)==(j in A) and k==1
            assert (f>>i ^ f>>j)&1 == 0
        for i,j,k,combo in tests:
            assert all(type(t) is int and type(r) is int and 0 <= r < len(core)
                       for r,t in combo)
            value = [sum(t*M[r][col] for r,t in combo) for col in range(20)]
            assert value == difference(i,j,k)
    print("PASS 32 common-line cases excluded by 44 integral witnesses")


def triples(perms,n):
    assert all(sorted(p)==list(range(n)) for p in perms)
    seen = {(0,1,2)}
    todo = list(seen)
    while todo:
        w = todo.pop()
        for p in perms:
            y = tuple(p[i] for i in w)
            if y not in seen:
                seen.add(y)
                todo.append(y)
    assert len(seen)==n*(n-1)*(n-2)


def infer_inverse():
    left = [tuple(D[a,b][0]-6 for b in B) for a in A]
    right = [tuple(D[a,b][1] for a in A) for b in B]
    triples(left,14)
    triples(right,6)
    bar = []
    for perms,offset in [(left,0),(right,6)]:
        assert len(perms)==len(set(perms))
        for g in perms:
            bar.append(offset+perms.index(tuple(g.index(i) for i in range(len(g)))))
    assert all(i!=j and bar[j]==i for i,j in enumerate(bar))
    for a,b,c,d in core:
        assert D[bar[a],c]==(b,bar[d])
        assert D[d,bar[b]]==(bar[c],a)
    print("PASS inverse rectangles and ordered triple orbits 120 and 2184")
    return bar


signs = list(product((1,-1),repeat=3))


def cube(bar):
    assert all(bar[i]==i^1 for i in range(12))
    assert all(bar[12+i]==12+signs.index(tuple(-t for t in v)) for i,v in enumerate(signs))
    for i in range(3):
        assert D[2*i,6+2*i]==(6+2*i,2*i)
        for n,s in enumerate(signs):
            if s[i]==-1:
                t = list(s)
                t[i] = 1
                assert D[2*i,12+n]==(12+signs.index(tuple(t)),2*i+1)
            if s[0]*s[1]*s[2]==1:
                j,k = (i+1)%3,(i+2)%3
                assert D[2*i+int(s[i]>0),6+2*j+int(s[j]<0)] == (12+n,2*k+int(s[k]<0))
    print("PASS three commutations, 12 cube edges and 12 cyclic mixed rows")



from fractions import Fraction
from math import gcd


def mul(q,r):
    a,b,c,d = q
    e,f,g,h = r
    return (a*e-b*f-c*g-d*h, a*f+b*e+c*h-d*g, a*g-b*h+c*e+d*f, a*h+b*g-c*f+d*e)


def conjugate(q):
    return (q[0], *(-x for x in q[1:]))


def primitive(q):
    assert q[0]
    g = gcd(*q)*(1 if q[0]>0 else -1)
    return tuple(t//g for t in q)


def axis(i,r):
    return (r.denominator, *(r.numerator if j==i else 0 for j in range(3)))


def recover_core():
    # RIGIDITY.md proves equal absolute slopes and r² - r - 2 = 0.
    # These are the only two signed common slopes. The negative one has zero pivot.
    roots = [r for r in range(-2,3) if r*r-r-2==0]
    assert roots == [-1,2]
    [x] = [r for r in roots if 1-r*r]
    y = Fraction(x-x*x,1-x*x)
    q = [axis(i,sg*r) for r in (x,y) for i in range(3) for sg in (1,-1)]
    q += [(1, *(x*t for t in v)) for v in signs]
    assert len(set(q)) == 20
    assert all(primitive(mul(q[a],q[b]))==primitive(mul(q[c],q[d])) for a,b,c,d in core)
    print("PASS reconstructed 20 symbols and all 84 rows of the two-colour table")
    return q


def extend(q):
    assert D[0,20] == (20,0)
    v = 20
    P = Q = (1,0,0,0)
    for i in (2,0,2,4):
        v,j = D[i,v]
        P,Q = mul(q[i],P),mul(q[j],Q)
    assert v==20 and P==(-3,2,24,-6) and Q==(-3,2,-24,-6)
    # P(1+ti)=(1+ti)Q. The j component fixes t.
    t = Fraction(Q[2]-P[2],P[3]+Q[3])
    E = axis(0,t)
    assert mul(P,E)==mul(E,Q)
    known = {20:E}
    queue = [20]
    while queue:
        b = queue.pop(0)
        for a in A:
            c,d = D[a,b]
            candidate = primitive(mul(mul(q[a],known[b]),conjugate(q[d])))
            if c in known:
                assert candidate == known[c]
            else:
                known[c] = candidate
                queue.append(c)
    assert set(known)==set(C)
    print("PASS third colour determined by a closed path and 17 propagation edges")
    return q + [known[i] for i in C]


def replay():
    exclude_axis()
    cube(infer_inverse())
    vectors = extend(recover_core())
    norms = [sum(t*t for t in q) for q in vectors]
    assert len(set(vectors)) == 38 and norms == [5]*6 + [13]*14 + [17]*18
    negative = []
    for a,b,c,d in rows:
        L,R = mul(vectors[a],vectors[b]),mul(vectors[c],vectors[d])
        assert L == R or L == tuple(-v for v in R)
        negative.append(int(L!=R))
    assert sum(negative)==144
    inverse_pairs = [[i,vectors.index(conjugate(v))] for i,v in enumerate(vectors)]
    assert len(binary_kernel(rows,38))==64
    assert len(binary_kernel(rows+inverse_pairs,38))==32
    print("PASS 444 projective exchanges including 252 held-out rows, 144 negative signs")
    return vectors, negative


if __name__ == '__main__':
    replay()
