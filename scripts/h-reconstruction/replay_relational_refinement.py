#!/usr/bin/env python3
"""Independent shell replay: primitive projective tags and exact pair joins."""
from math import gcd,isqrt,log2
from itertools import permutations,product
from collections import defaultdict,Counter
def tag(v,m):
    a=tuple(x%m for x in v)
    return min(tuple(u*x%m for x in a) for u in range(1,m) if gcd(u,m)==1)
def shell(ps):
    N=ps[0]*ps[1]*ps[2]
    for k in range(1,6):
        n=N*k; V=set()
        for x in range(isqrt(n)+1):
            for y in range(x,isqrt((n-x*x)//2)+1):
                z=isqrt(n-x*x-y*y)
                if z*z!=n-x*x-y*y or (x-y)%2 or (x-z)%2: continue
                for a in set(permutations((x,y,z))):
                    for s,t in product((-1,1),repeat=2):
                        v=(a[0],s*a[1],t*a[2])
                        if any(all(q%p==0 for q in v) for p in ps): continue
                        g=gcd(*v); v=tuple(q//g for q in v)
                        if next(q for q in v if q)<0: v=tuple(-q for q in v)
                        V.add(v)
        if V:return n,V
    raise ValueError(ps)
def join(rows):
    ab=set(); ac=defaultdict(set); bc=defaultdict(set)
    for a,b,c in rows:
        ab.add((a,b)); ac[a].add(c); bc[b].add(c)
    return {(a,b,c) for a,b in ab for c in ac[a]&bc[b]}
def run(ps):
    n,V=shell(ps)
    R=[(v,tuple(tag(v,p) for p in ps)) for v in V]
    T={r for v,r in R}
    print(ps,n,len(V),len(T),len(join(T)))
    for mods in [(8,),(16,),(32,),(8,5),(25,),(27,),(37,),(41,),(49,)]:
        G=defaultdict(list)
        for v,r in R:G[tuple(tag(v,m) for m in mods)].append(r)
        J=set().union(*(join(rs) for rs in G.values()))
        assert T<=J
        H=-sum((len(rs)/len(R))*log2(len(rs)/len(R)) for rs in G.values())
        print(mods,len(G),len(J-T),round(H,9))
if __name__=='__main__':
    for ps in [(17,19,23),(73,79,83),(79,83,89),(83,89,97)]:run(ps)
