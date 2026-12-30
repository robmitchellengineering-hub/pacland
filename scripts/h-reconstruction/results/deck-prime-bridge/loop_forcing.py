"""Exact symbolic classification for regular isotropic loop data on presentation 0.
Python 3.10+, SymPy. Run verify.py first. This imports no exchange table.
"""
from itertools import permutations, product

from sympy import Matrix, Poly, Symbol, expand, factor, gcd_list

from deck_origin import basis
from discover import extend, inv, sub, tree
from flat_holonomy import family, reconstruct
from six_directions import (A, B, C, G, H, I, action, conjugate, get, links, loops,
                            multiply, norm, orient, reversal, word)

if not __debug__:
    raise SystemExit("Run with assertions enabled")

t = Symbol("t")
U = 1+t*t
F = (1+t-t*t)**2+3*t*t
V = (1+t)**2+2*t*t


def exponent(w):
    r = 0
    for x in w:
        r ^= 1<<abs(x)
    return r


def signs():
    # Every even pattern on the three loops extends to a flat sign assignment.
    rows = [exponent(w) for w in G["words"]]
    assert len(basis(rows))==18
    for bits in product((0,1),repeat=3):
        extra = [exponent(w)^b for w,b in zip(loops,bits,strict=True)]
        assert (0 not in basis(rows+extra)) == (sum(bits)%2==0)
    # Common sign on each whole opposite-edge class is independently free.
    for X in [C,*B]:
        mask = sum(1<<x for x in X)
        assert all((r & mask).bit_count()%2==0 for r in rows)


def loop_action(actions):
    signed = {tuple(w):i for i,w in enumerate(loops,1)}
    signed.update({tuple(inv(w)):-i for i,w in enumerate(loops,1)})
    images = {tuple(signed[tuple(sub(extend(f),w))] for w in loops)
              for _,f,_,_ in actions}
    expected = set()
    for p in permutations((1,2,3)):
        det = (-1)**sum(p[i]>p[j] for i in range(3) for j in range(i+1,3))
        for a,b in product((-1,1),repeat=2):
            expected.add((a*p[0],b*p[1],a*b*det*p[2]))
    assert images==expected and len(images)==24
    vertices = links(G)
    assert set(H)<=vertices[-1]
    assert {next(i for i,v in enumerate(vertices) if -w[0] in v and w[1] in v)
            for w in loops}=={0,1,2}
    assert all(sub(tree(G),w)==w for w in loops)


def system(known, X):
    # Each transport between signed UNIT unknowns is T/d with d>0.
    edges = []
    for w in G["words"]:
        if not any(abs(x) in X for x in w):
            continue
        if not all(abs(x) in known or abs(x) in X for x in w):
            continue
        if abs(w[0]) in known:
            w = w[1:]+w[:1]
        x,a,y,b = w
        assert abs(x) in X and abs(y) in X
        u,v = get(known,-a),get(known,-b)
        d = norm(u)
        assert expand(d-norm(v))==0
        T = orient(y)*action(lambda z: multiply(multiply(u,conjugate(z)),v))*orient(x)
        assert (T.T*T-d**2*I).applyfunc(expand).is_zero_matrix
        edges.append((abs(x),abs(y),T,d))
    assert len(edges)==(12 if X==C else 6)
    paths = {min(X):(I,1)}
    while True:
        for i,(x,y,T,d) in enumerate(edges):
            if (x in paths)!=(y in paths):
                if x not in paths:
                    x,y,T = y,x,T.T
                p,q = paths[x]
                paths[y] = ((T*p).applyfunc(expand),d*q)
                edges.pop(i)
                break
        else:
            break
    assert set(paths)==set(X)
    rows = []
    for x,y,T,d in edges:
        p,q = paths[x]
        r,s = paths[y]
        rows.append((s*T*p-d*q*r).applyfunc(expand))
    return Matrix.vstack(*rows)


def check():
    signs()
    axes,actions = reconstruct()
    loop_action(actions)
    q = family(axes,t)
    expected = [(1-t*t,0,0,2*t), (1-t*t,-2*t,0,0), (1-t*t,0,2*t,0)]
    assert [word(q,w) for w in loops]==expected
    colors = {x:U if x in A else F if x in C else V for x in range(1,29)}
    assert all(expand(norm(q[x])-d)==0 for x,d in colors.items())
    for w in G["words"]:
        n = [colors[abs(x)] for x in w]
        assert n[:2]==n[2:] and n[0]!=n[1]
        assert tuple(map(expand,word(q,w)))==(expand(n[0]*n[1]),0,0,0)
    print("PASS loop action, even sign patterns and 36 signed faces")
    coeff = 8*t**2*U**2
    checks = [
        (C, [4,5,10], [0,1,2], -256*t**5*(t-1)**3*(t+1)**3*U**14),
        (B[0], [4,5,6], [0,1,2], -coeff*F**2),
        (B[1], [4,5,6], [0,1,2], -coeff*F**2),
        (B[2], [4,5,7], [0,1,3], -coeff*F**2),
        (B[3], [4,5,7], [0,1,2], coeff*F**8),
    ]
    for X,rows,cols,det in checks:
        known = {i:q[i] for i in (A if X==C else A|C)}
        M = system(known,set(X))
        assert (M*Matrix(q[min(X)])).applyfunc(expand).is_zero_matrix
        assert expand(M[rows,cols].det(method="domain-ge")-det)==0
        print("PASS root",min(X),"minor",factor(det))
    raw = sub(tree(G),reversal)
    assert raw==[10,-3,12,14,-10,-12,3,-14]
    p = word(q,raw)
    g = Poly(gcd_list([expand(z) for z in p[1:]]),t).monic()
    assert expand(g.as_expr()-t**2*(t-2)*(t+1)**2)==0 and p[0].subs(t,2)>0
    print("PASS projective reversal",factor(g.as_expr()))


if __name__=="__main__":
    check()
