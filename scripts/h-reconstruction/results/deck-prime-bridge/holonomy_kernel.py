"""Determine the deck projection of the kernel and a separating closed word."""
from sympy import Matrix, Poly, gcd_list

from discover import extend, sub
from flat_holonomy import (G, T, deck, family, fil, multiply, primitive, reconstruct,
                           source, tree, word)

if not __debug__:
    raise SystemExit("Run without -O")

WITNESS = [-7,-14,20,1]


def main():
    _, by_index = source()
    q = by_index["0"]
    labels = G["generators"]
    masks = dict(zip(labels,deck[1]["deck_images"],strict=True))

    def exponent_vector(w):
        return [w.count(x)-w.count(-x) for x in labels]

    def mask(w):
        result = 0
        for x in w:
            result ^= masks[abs(x)]
        return result

    rel = Matrix([exponent_vector(w) for w in fil(G)])
    dual = Matrix.hstack(*rel.nullspace())
    assert dual.shape == (25,4) and rel*dual == Matrix.zeros(36,4)
    assert mask(WITNESS)==5
    assert primitive(word(q,[-7,-14])) == primitive(word(q,[-1,-20])) == (-49,10,34,-10)
    assert primitive(word(q,WITNESS)) == (1,0,0,0)
    assert (Matrix([exponent_vector(WITNESS)])*dual).rank()==1
    axes,actions = reconstruct()
    orbit = [sub(extend(f),WITNESS) for _,f,_,_ in actions]
    assert all(primitive(word(q,w))==(1,0,0,0) for w in orbit)
    assert set(map(mask,orbit)) == {3,5,6,9,10,12}
    span = {0}
    for w in orbit:
        span |= {v^mask(w) for v in span}
    assert span == {v for v in range(16) if v.bit_count()%2==0}
    assert (Matrix([exponent_vector(w) for w in orbit])*dual).rank()==3
    print("PASS infinite-order kernel witness, rank-three projection and all eight even masks")

    # Exhaust all freely reduced words through length three for nonzero deck displacement.
    alphabet = labels+[-x for x in labels]
    states = [((),(1,0,0,0),0)]
    for _ in range(3):
        states = [(w+(x,),multiply(v,word(q,[x])),m^masks[abs(x)])
                  for w,v,m in states for x in alphabet if not w or x!=-w[-1]]
        assert all(v[1:]!=(0,0,0) or not m for _,v,m in states)
    assert len(states)==50*49**2
    print("PASS no shorter projectively trivial word with nonzero deck displacement")

    # Work over Z[t], expanding after each step to bound expression size.
    edges = family(axes,T)
    path = sub(tree(G),WITNESS)
    assert path==[-7,3,-14,20,3,1]
    v = (1,0,0,0)
    for e in path:
        v = tuple(Poly(x,T).as_expr() for x in multiply(v,edges[e]))
    assert Poly(gcd_list(v[1:],T),T).monic() == Poly(T*(T-2)*(T+1)**2,T,domain='QQ')
    assert v[0].subs(T,2)>0
    print("PASS separating loop in the finite-slope chart gives t=0 or t=2")


if __name__=="__main__":
    main()
