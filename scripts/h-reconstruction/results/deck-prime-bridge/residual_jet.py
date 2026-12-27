"""Exact first derivatives on K = ker(pi,rho_2) and separation of other slopes.
Python 3.10+, SymPy. No floating point, numerical derivatives or oracle tables.
Run verify.py and free_deck.py first for the underlying deck assertions.
"""
from fractions import Fraction as F
from math import gcd
from sympy import Matrix, Poly, eye, symbols, zeros
from discover import extend, sub, inv, fil
from flat_holonomy import (conjugate, family, multiply, norm, primitive,
                           reconstruct, word)
from free_deck import G, labels, project, tree_map, identity, seed

if not __debug__:
    raise SystemExit("Run without -O")
zero = (0,0,0,0)
basis = [(0,1,0,0),(0,0,1,0),(0,0,0,1)]


def add(a,b):
    return tuple(x+y for x,y in zip(a,b,strict=True))


def jetmul(A,B):
    a,v = A
    b,w = B
    return multiply(a,b),add(multiply(v,b),multiply(a,w))


def jetword(Q,w):
    p = identity,zero
    for i in w:
        x,y = Q[abs(i)]
        if i<0:
            x,y = conjugate(x),conjugate(y)
        p = jetmul(p,(x,y))
    return p


def bare_jet(axes):
    # Each unnormalised entry is quadratic, so this centred difference is exact.
    a,b,c = (family(axes,i) for i in (1,2,3))
    result = {}
    for x in range(1,29):
        delta = tuple(u-v for u,v in zip(c[x],a[x],strict=True))
        assert not any(k%2 for k in delta)
        result[x] = b[x],tuple(k//2 for k in delta)
    return result


def velocity(J):
    q,dq = J
    # Normalisation cancels the scalar part of the right logarithmic derivative.
    return Matrix([F(x,norm(q)) for x in multiply(dq,conjugate(q))[1:]])


def rotation(a):
    cols = []
    for e in basis:
        x = multiply(multiply(a,e),conjugate(a))
        assert x[0]==0
        cols.append(Matrix([F(y,norm(a)) for y in x[1:]]))
    return Matrix.hstack(*cols)


def comm(a,b):
    return a+b+inv(a)+inv(b)


def main():
    axes,actions = reconstruct()
    Q = bare_jet(axes)
    jets = {x:jetword(Q,tree_map[x]) for x in labels}
    b = {x:primitive(p) for x,(p,_) in jets.items()}
    for x in Q:
        assert norm(Q[x][0]) in (5,13,17)
    for r in fil(G):
        j = jetword(jets,r)
        assert primitive(j[0])==identity and velocity(j)==zeros(3,1)
    print("PASS 36 based relators at order zero and one")
    z = comm(seed,[1])
    assert not project(z) and primitive(word(b,z))==identity
    v = velocity(jetword(jets,z))
    assert 3757*v == Matrix([-1872,2304,4176])
    a = rotation(b[1])
    assert v==(eye(3)-a)*velocity(jetword(jets,seed))
    assert b[11]==(-7,20,20,16) and norm(b[11])==1105
    # Two explicit rows used in the standalone Lean reduction.
    pair = ([11],[-15,-13,-27])
    assert all(any(f[11]==w for _,f,_,_ in actions) for w in pair)
    Ra,Rb = [rotation(word(b,w)) for w in pair]
    assert 1105*Ra[1,:] == Matrix([[576,-207,920]])
    assert 1105*Rb[1,:] == Matrix([[-576,-207,-920]])
    assert -414*371 + 139*1105 == 1
    print("PASS both Lean rows, 371*(-414)+139*1105 = 1")
    orbit = []
    summed = zeros(3)
    check = zeros(3,1)
    for _,f,_,_ in actions:
        w = sub(extend(f),z)
        assert not project(w) and primitive(word(b,w))==identity
        orbit.append(velocity(jetword(jets,w)))
        g = f[11]
        R = rotation(word(b,g))
        assert R.T*R==eye(3) and R.det()==1
        summed += R
        j = jetword(jets,g+z+inv(g))
        assert primitive(j[0])==identity and velocity(j)==R*v
        check += velocity(j)
    assert len(orbit)==len(set(map(tuple,orbit)))==24
    assert Matrix.hstack(*orbit).rank()==3
    assert 1105*summed==-7272*eye(3)
    assert check==summed*v
    assert (-463)*(-7272)-3047*1105==1
    assert -463*summed -3047*eye(3) == eye(3)/1105
    print("PASS z=[w,g1] in K, 3757 D(z) =",list(3757*v))
    print("PASS rank-three orbit and 24 direct conjugation derivatives")
    print("PASS 1105 sum Ad = -7272 I, Bezout division operator = I/1105")

    # Independent polynomial check of the real family on the 36 uncollapsed faces.
    t = symbols("t")
    edges = family(axes,t)
    for face in G["words"]:
        val = word(edges,face)
        assert all(Poly(c,t).is_zero for c in val[1:])
        assert val[0].subs(t,0)==1
    vec = word(edges,sub(tree_map,seed))
    h = 2*t*(t-2)*(t+1)**2*(5*t**4+2*t**3-12*t**2-6*t-1)
    assert Poly(vec[1]+vec[2]-h,t).is_zero
    assert all(a>0 for a in Poly(h.subs(t,t+3),t).all_coeffs())
    for i,sgn in [(1,(1,-1,1)),(10,(-1,-1,1))]:
        assert tree_map[i]==[i] and edges[i]==(1+t-t*t,*(t*x for x in sgn))
    print("PASS all 36 symbolic face identities and positive separating polynomial for t>=3")
    # Test representative integer specializations independently of the proof for all t.
    for n in range(3,31):
        family_n = family(axes,n)
        val = word(family_n,sub(tree_map,z))
        assert val[1:]!=(0,0,0)
        a = family_n[1]
        assert gcd(a[0],n)==1 and 4*a[0]**2 % norm(a) != 0
    print("PASS noncentral z and nonintegral squared trace at 28 integer slopes")


if __name__=="__main__":
    main()
