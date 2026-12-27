"""Certify the shortest nonidentity elements killed by pi and rho_2.
All rewrite rules are consequences of the 36 relators. No global confluence
or solution to a general word problem is needed. Python 3.10+, SymPy.
"""
import json
import sys
from collections import Counter, defaultdict
from itertools import product
from sympy import Poly, QQ, symbols
from discover import inv, rot, fil, sub
from flat_holonomy import family, primitive, word, multiply, reconstruct
from free_deck import G, labels, tree_map, normal, project, identity
from residual_jet import velocity, jetword, bare_jet

if not __debug__:
    raise SystemExit("Assertions required")

alphabet = labels + [-i for i in labels]


def derive(width=3):
    assert width in (3,4)
    rules = {}

    def put(u,v):
        if u==v:
            return
        if (len(u),u)<(len(v),v):
            u,v = v,u
        rules[u] = v

    for x in alphabet:
        put((x,-x),())
    for r in fil(G):
        for w in rot(r):
            for n in range(len(w)+1):
                put(tuple(w[:n]),tuple(inv(w[n:])))

    def reduce(w):
        while True:
            for n in range(1,5):
                for i in range(len(w)+1-n):
                    s = w[i:i+n]
                    if s in rules:
                        w = w[:i]+rules[s]+w[i+n:]
                        break
                else:
                    continue
                break
            else:
                return w

    # Both reductions start at the same source. Either order is sound even
    # when an existing shortlex rule is replaced by a different valid one.
    for _ in range(4):
        start = defaultdict(list)
        for y in rules:
            if len(y)<=width:
                for a in range(1,len(y)+1):
                    start[y[:a]].append(y)
        for x in list(rules):
            if len(x)>width:
                continue
            for j in range(len(x)):
                for y in start[x[j:]]:
                    if len(y)+j>width+2:
                        continue
                    assert x+y[len(x)-j:]==x[:j]+y
                    p = reduce(rules[x]+y[len(x)-j:])
                    q = reduce(x[:j]+rules[y])
                    if max(len(p),len(q))<=width:
                        put(p,q)
            for i in range(len(x)):
                for j in range(i+1,len(x)):
                    if x[i:j] in rules:
                        put(reduce(rules[x]),reduce(x[:i]+rules[x[i:j]]+x[j:]))
    return rules,reduce


def finite_image(axes,n,limit):
    q = family(axes,n)
    b = {x:primitive(word(q,tree_map[x])) for x in labels}
    assert all(primitive(word(b,r))==identity for r in fil(G))
    seen = {identity}
    todo = [identity]
    while todo:
        u = todo.pop()
        for x in alphabet:
            v = primitive(multiply(u,word(b,[x])))
            if v not in seen:
                seen.add(v)
                assert len(seen)<=limit
                todo.append(v)
    assert len(seen)==limit


def main():
    rules,reduce = derive()
    axes,_ = reconstruct()
    finite_image(axes,0,1)
    finite_image(axes,-1,24)
    first = bare_jet(axes)
    jets = {x:jetword(first,tree_map[x]) for x in labels}
    b = {x:primitive(v[0]) for x,v in jets.items()}
    assert primitive(word(b,[10,12,14]))==primitive(word(b,[14,12,10]))==(3,6,6,2)
    dirs = {x:project([x]) for x in alphabet}
    def key(w):
        r = primitive(word(b,w))
        if next(x for x in r if x)<0:
            r = tuple(-x for x in r)
        return normal(j for i in w for j in dirs[i])[1],r
    assert all(key(x)==key(y) for x,y in rules.items())
    inputs,dist = 0,Counter()
    table = defaultdict(list)
    for n in range(4):
        for w in product(alphabet,repeat=n):
            inputs += 1
            if reduce(w)==w:
                table[key(w)].append(w)
                dist[n] += 1
    assert inputs==127551 and dist=={0:1,1:44,2:1740,3:68370}
    assert Counter(map(len,table.values()))=={1:70131,2:12}
    t = symbols("t")
    raw = {x:tuple(Poly(k,t,domain=QQ) for k in q) for x,q in family(axes,t).items()}
    output = []
    for group in table.values():
        if len(group)<2:
            continue
        u,v = group
        assert len(u)==len(v)==3
        w = list(u)+inv(v)
        assert not project(w)
        jet = jetword(jets,w)
        assert primitive(jet[0])==identity
        d = velocity(jet)
        assert any(d)
        # Prove the entire real projective coincidence set by polynomial gcd.
        raw_path = sub(tree_map,w)
        value = (Poly(1,t,domain=QQ),)+(Poly(0,t,domain=QQ),)*3
        for i in raw_path:
            value = multiply(value,raw[i])
        g = value[1].gcd(value[2]).gcd(value[3]).monic()
        h = t**2*(t-2)*(t+1)**2
        # The second possible factor is strictly positive on the real line.
        extra = (3*t**2+2*t+1)**2/9
        assert g in (Poly(h,t,domain=QQ),Poly(h*extra,t,domain=QQ))
        assert value[0].eval(2)>0
        assert [c.diff().eval(2)/value[0].eval(2) for c in value[1:]]==list(d)
        output.append(dict(left=u,right=v,word=w,raw_path=raw_path,D=list(map(str,d)),
                           gcd=str(g.as_expr().factor()), sign_minus_one=(1 if value[0].eval(-1)>0 else -1)))
    assert sum("3*t**2" in row["gcd"] for row in output)==6
    assert all(row["sign_minus_one"]==1 for row in output)
    if "--export" in sys.argv:
        print(json.dumps(output,indent=2))
    else:
        print("PASS",len(rules),"sound shortlex rules,",inputs,"inputs,",sum(dist.values()),"survivors")
        print("PASS",len(table),"projective keys, 12 doubletons, all splits 3+3")
        print("PASS 12 signed identities, 12 nonzero derivatives, 12 real-root tests")
        print("PASS exceptional signed images have sizes 1 and 24 at t=0,-1")
        print("No shorter nonidentity word in the joint residual kernel.")


if __name__=="__main__":
    main()
