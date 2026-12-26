"""Classify complete exchanges on disjoint unions of unoriented edge orbits."""
from functools import lru_cache
from itertools import product
from math import gcd

from sympy import Poly, gcd_list

from flat_holonomy import (SEEDS, T, conjugate, family, minors, multiply, norm, primitive,
                           projective, reconstruct)

if not __debug__:
    raise SystemExit("Run without -O")


def main():
    axes, _ = reconstruct()
    # Retain one signed edge per distinct axis vector in each seed orbit.
    parts = [sorted({v:x for x,(e,v) in axes.items() if e==seed}.values())
             for seed in SEEDS]
    assert list(map(len,parts)) == [8,12,6,6]
    labels = {m:[x for i,part in enumerate(parts) if (m>>i)&1 for x in part]
              for m in range(1,16)}
    sym = family(axes,T)

    @lru_cache(None)
    def pair(i,j):
        return multiply(sym[i],sym[j])

    @lru_cache(None)
    def candidates(x,y,i,j):
        p = Poly(gcd_list(minors(pair(x,y),pair(i,j)),T),T,domain='QQ')
        return None if p.is_zero else set(p.ground_roots())

    def bound(left,right):
        # One required forward product without a universal reverse identity
        # suffices for a finite superset of all possible rational solutions.
        for x,y in product(left,right):
            roots = set()
            for i,j in product(right,left):
                possible = candidates(x,y,i,j)
                if possible is None:
                    break
                roots.update(possible)
            else:
                return roots
        raise AssertionError("No finite bound for this pair")

    @lru_cache(None)
    def values(t):
        return {x:primitive([int(z*t.q**2) for z in v])
                for x,v in family(axes,t).items()}

    def products(q,left,right):
        return {projective(multiply(q[i],q[j])) for i,j in product(left,right)}

    count = 0
    solutions = set()
    collisions = {}
    admissible = set()
    for a,b in product(labels,repeat=2):
        if a>=b or a&b:
            continue
        count += 1
        left,right = labels[a],labels[b]
        for t in sorted(bound(left,right)):
            q = values(t)
            forward = products(q,left,right)
            if len(forward)!=len(left)*len(right) or forward!=products(q,right,left):
                continue
            solutions.add((a,b,str(t)))
            # Different directions in one seed orbit should not cancel a
            # common integer factor unless we retrace the very same edge value.
            bad = []
            for part in parts:
                for x,y in product(part,repeat=2):
                    if x==y:
                        continue
                    content = gcd(*multiply(conjugate(q[x]),q[y]))
                    if content!=1:
                        bad.append((x,y,content))
            collisions[str(t)] = len(bad)
            norms = sorted({norm(q[x]) for x in labels[15]})
            print("masks",a,b,"slope",t,"norms",norms,
                  "nonprimitive pairs",len(bad),"first",bad[:1])
            if not bad:
                admissible.add((a,b,t))
    assert count==25
    assert solutions=={(2,4,"-3"),(2,4,"-2"),(4,9,"-1/2"),(4,9,"2"),(4,9,"3")}
    assert collisions=={"-3":98,"-2":24,"-1/2":24,"2":0,"3":98}
    assert admissible=={(4,9,2)}
    print("PASS 25 orbit pairs, five rational solutions, only t=2 with primitive nonreturn products")


if __name__=="__main__":
    main()
