"""Exact inputs to the compact completion proof in OBSERVABLE-COMPLETION.md."""
from sympy import Poly, expand, gcd_list, minimal_polynomial, sqrt, symbols, simplify

from discover import sub
from flat_holonomy import family, norm, primitive, reconstruct, word
from free_deck import identity, project, tree_map
from six_directions import loops, reversal

if not __debug__:
    raise SystemExit("Run with assertions enabled")

t,z = symbols("t z")
q = family(reconstruct()[0],t)
X,Y,Z = loops
assert [word(q,w) for w in loops]==[(1-t*t,0,0,2*t),(1-t*t,-2*t,0,0),(1-t*t,0,2*t,0)]
assert expand(word(q,X+Y)[0]-(1-t*t)**2)==0
assert all(project(w)==() for w in loops+[reversal])
p = word(q,tree_map[12])
assert tree_map[12]==[-3,12]
assert expand(4*p[0]**2*(1+t*t)*(3*t*t+2*t+1)-4*(t+1)**2*norm(p))==0
squared_trace = 4*(t+1)**2/((1+t*t)*(3*t*t+2*t+1))
exceptional = [e+f*sqrt(2) for e in (-1,1) for f in (-1,1)]
assert len(set(exceptional))==4
for a in exceptional:
    assert expand(2*(1-a*a)**2-(1+a*a)**2)==0
    val = simplify(squared_trace.subs(t,a))
    expected = 4*z**2-12*z+1 if expand(a**2+2*a-1)==0 else 2*z**2-4*z+1
    assert Poly(minimal_polynomial(val,z),z)==Poly(expected,z)
    print("PASS exceptional t",a,"primitive minimal polynomial",expected)
p = word(q,sub(tree_map,reversal))
assert primitive(tuple(int(x.subs(t,2)) for x in p))==identity
assert expand(Poly(gcd_list([expand(x) for x in p[1:]]),t).monic().as_expr()
              - t**2*(t-2)*(t+1)**2)==0
print("PASS orthogonal loops, based generator 12, K witness and projective zeros")
