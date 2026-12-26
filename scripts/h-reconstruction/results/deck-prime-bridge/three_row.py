"""Projective exchange test for the real tetrahedral family, without prime inputs."""
from collections import Counter
from functools import lru_cache
from itertools import permutations, product
import json

from sympy import QQ, Poly
from sympy.polys.agca.extensions import FiniteExtension

from discover import rot
from row_probe import find_patterns, scan
from flat_holonomy import (G, HERE, T, classify, conjugate, family, minors,
                           multiply, reconstruct)

if not __debug__:
    raise SystemExit("Run without -O")


def symbolic(axes,actions,X,Y):
    K = QQ.poly_ring(T)
    z = {i:tuple(K.convert(s) for s in q) for i,q in family(axes,T).items()}

    @lru_cache(None)
    def w(*indices):
        if len(indices)==1:
            return z[indices[0]]
        return multiply(w(*indices[:-1]),z[indices[-1]])

    def common(f,p,q):
        for val in minors(p,q):
            f = K.gcd(f,val)
            if f==K.one:
                break
        return f

    def excluded(f):
        # Zero polynomial imposes no constraint. Strip only proven degeneracies.
        for h in (T,T+1,T-1,T*T-T-1):
            p = K.convert(h)
            while f and not f%p:
                f = f//p
        return f==K.one

    # Two orbits of ordered distinct pairs, opposite and perpendicular.
    x = -21
    for u,size in ((-15,24),(21,6)):
        orbit = {(axes[m[x]],axes[m[u]]) for _,_,_,m in actions}
        target = {(axes[i],axes[j]) for i,j in permutations(X,2) if (i==-j)==(u==-x)}
        assert orbit==target and len(orbit)==size
    hit = []
    for u in (-15,21):
        for v in set(X)-{x,u}:
            for y in Y:
                # u y = a v, x a = b v, x b = y u imply x x u y = y u v v.
                f = common(K.zero,w(x,x,u,y),w(y,u,v,v))
                if excluded(f):
                    continue
                for a in set(Y)-{y}:
                    h = common(f,w(u,y),w(a,v))
                    if excluded(h):
                        continue
                    for b in set(Y)-{a,y}:
                        k = common(common(h,w(x,a),w(b,v)),w(x,b),w(y,u))
                        if not excluded(k):
                            hit.append((x,u,v,y,a,b,k))
    factor = K.convert(T*(T-2)*(T+1))
    assert hit==[(-21,-15,21,17,-1,-10,factor)]
    assert w(-15,17)==w(-1,21) and w(-21,-10)==w(17,-15)
    assert common(K.zero,w(-21,-1),w(-10,21))==factor
    def face(i,letters):
        return any([axes[e] for e in r]==[axes[e] for e in letters] for r in rot(G["words"][i]))
    assert face(27,[-15,17,-21,1]) and face(24,[-21,-10,15,-17])
    assert not any(face(i,[-21,-1,-21,10]) for i in range(36))
    print("PASS three rows over real slopes, two face identities and one extra constraint")

    # Separate exhaustion for complete 6 by 14 exchange. Every possible
    # reverse of one required product gives a nonzero polynomial gcd.
    factors = set()
    for j,i in product(Y,X):
        f = common(K.zero,w(11,1),w(j,i))
        assert f
        for h,_ in Poly(K.to_sympy(f),T,domain=QQ).factor_list()[1]:
            if h.count_roots("-oo","oo"):
                factors.add(h.monic().as_expr())
    assert factors=={T,T-1,T+1,T-2,T-3,T+QQ(1,2),T*T-3,T*T-2*T-1,T*T-T-1}
    return factors


def pair_patterns(rows):
    def code(items):
        return tuple(items.index(i) for i in items)
    return {(code([x,v,u,w]),code([y,a,b,c]))
            for (x,y,a,v),(u,b,c,w) in permutations(rows,2)}


def exchange(axes,X,Y,Z,factor):
    # Work in the exact quotient field for each irreducible factor. A quadratic
    # checks both conjugate roots since all comparisons are rational identities.
    K = FiniteExtension(Poly(factor,T,domain=QQ))
    def key(q):
        a = next(s for s in q if s!=K.zero)
        return tuple(s/a for s in q)
    def mul(a,b):
        return key(multiply(a,b))
    q = {x:key(tuple(K(s) for s in v)) for x,v in family(axes,K.generator).items()}
    A,B,C = [{q[x] for x in group} for group in (X,Y,Z)]
    def table(U,V):
        forward = {mul(a,b):(a,b) for a,b in product(U,V)}
        reverse = {mul(b,a):(b,a) for a,b in product(U,V)}
        if len(forward)!=len(U)*len(V) or forward.keys()!=reverse.keys():
            return None
        return {(a,b):reverse[p] for p,(a,b) in forward.items()}
    if list(map(len,(A,B,C)))!=[6,14,12]:
        return None
    core = table(A,B)
    if core is None:
        return None
    labels = {v:i for i,v in enumerate([*A,*B])}
    rows = [(labels[a],labels[b],labels[c],labels[d]) for (a,b),(c,d) in core.items()]
    # No new direction assumed in advance. Each missing product m needs
    # some added direction m*d^(-1). Count how many m each one can cover.
    missing = {mul(a,c) for a,c in product(A,C)}-{mul(c,a) for a,c in product(A,C)}
    assert len(missing)==24
    hits = Counter(mul(m,conjugate(d)) for m,d in product(missing,A))
    assert not C.intersection(hits)
    usable = {v:n for v,n in hits.items() if v[0]!=K.zero}
    if max(usable.values())==4:
        extra = {v for v,n in usable.items() if n==4}
        assert len(extra)==6
        completed = C|extra
        assert not (completed & (A|B))
        assert all(key(conjugate(z))!=z for z in A|B|completed)
        assert {key(conjugate(z)) for z in completed}==completed
        assert len(table(A,completed))==108 and len(table(B,completed))==252
    else:
        assert max(usable.values())==1
    return rows, max(usable.values())


def main():
    axes,actions = reconstruct()
    classify(axes)
    def labels(seeds):
        return sorted({axes[i]:i for i in axes if axes[i][0] in seeds}.values())
    X,Y,Z = labels([11]),labels([1,4]),labels([2])
    assert list(map(len,(X,Y,Z)))==[6,14,12] and set(X)==set(-i for i in X)
    factors = symbolic(axes,actions,X,Y)
    survivors = {}
    for f in factors:
        result = exchange(axes,X,Y,Z,f)
        if result:
            survivors[f] = result
    assert {f:n for f,(_,n) in survivors.items()}=={T-2:4,T-3:4,T+QQ(1,2):1,T*T-3:1}
    print("PASS five real core slopes including both roots of t^2=3, two full completions")
    patterns = {f:pair_patterns(rows) for f,(rows,_) in survivors.items()}
    assert len(patterns[T-2])==40
    swap = ((0,1,1,0),(0,1,1,0))
    assert patterns[T-2]-patterns[T-3]=={swap}
    def singles(f):
        return {(x==v,y==a) for x,y,a,v in survivors[f][0]}
    assert singles(T-2)==singles(T-3)=={(True,True),(False,False)}
    print("PASS two rows suffice when a full completion is independently guaranteed")
    assert patterns[T-2] <= patterns[T-3] | patterns[T+QQ(1,2)]
    assert {f:len(list(find_patterns(rows))) for f,(rows,_) in survivors.items()}=={
        T-2:24,T-3:0,T+QQ(1,2):0,T*T-3:0}
    print("PASS all 40 two-row equality patterns have rivals in the core family")
    # Only this final consistency check reads PACLAND's calibrated table.
    raw = json.loads((HERE/"marked_exchanges.json").read_text())["rows"]
    core = [r for r in raw if r[0]<6 and 6<=r[1]<20]
    assert len(core)==84 and pair_patterns(core)==patterns[T-2]
    swaps = scan(core)["swap_rows_requiring_full_completion"]
    assert len(swaps)==24 and (0,18,14,1) in swaps and (1,14,18,0) in swaps
    assert not scan(survivors[T-3][0])["swap_rows_requiring_full_completion"]
    assert scan(survivors[T+QQ(1,2)][0])["swap_rows_requiring_full_completion"]
    examples = set(find_patterns(core))
    assert len(examples)==24 and (0,2,1,10,18,14) in examples
    assert scan([[2,10,18,1],[0,18,14,1],[0,14,10,2]])["witnesses"]==[(0,2,1,10,18,14)]
    assert not list(find_patterns([(2,10,18,1),(0,18,14,1),(0,14,10,3)]))
    print("PASS 24 calibrated witnesses, three unsigned exchange rows select t=2")


if __name__=="__main__":
    main()
