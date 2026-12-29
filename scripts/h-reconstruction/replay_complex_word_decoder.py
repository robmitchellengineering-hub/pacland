"""Exact bounded benchmark, not a representation of H."""
from collections import defaultdict
from math import gcd
from functools import reduce

def add(x,y): return (x[0]+y[0],x[1]+y[1])
def mul(x,y): return (x[0]*y[0]-38*x[1]*y[1],x[0]*y[1]+x[1]*y[0])
def mm(a,b):
    return tuple(add(mul(a[2*i],b[j]),mul(a[2*i+1],b[2+j])) for i in range(2) for j in range(2))
I,Z=(1,0),(0,0)
G=((I,I,Z,I),(I,Z,(0,1),I),(I,(-1,0),Z,I),(I,Z,(0,-1),I))
def words(depth):
    layer=[("",(I,Z,Z,I),-1)]
    yield from layer
    for _ in range(depth):
        layer=[(w+"ABab"[i],mm(m,g),i) for w,m,last in layer for i,g in enumerate(G) if last<0 or (last+2)%4!=i]
        yield from layer
def tag(m,p):
    v=tuple(x%p for z in m for x in z)
    return min(v,tuple(-x%p for x in v))
def refine(groups,p):
    out=[]
    for group in groups:
        if len(group)==1:
            out.append(group)
            continue
        buckets=defaultdict(list)
        for w,m in group: buckets[tag(m,p)].append((w,m))
        out.extend(buckets.values())
    return out
def run(depth=10):
    groups=[[(w,m) for w,m,_ in words(depth)]]
    n=len(groups[0])
    assert n==2*3**depth-1
    for p in (23,4,5):
        queried=sum(len(g) for g in groups if len(g)>1)
        groups=refine(groups,p)
        single=sum(len(g)==1 for g in groups)
        print(p,queried,single)
        if depth==10:
            assert single=={23:104921,4:117817,5:118097}[p]
    assert all(len(g)==1 for g in groups) if depth<=10 else True
if __name__=="__main__":
    import sys
    run(int(sys.argv[1]) if len(sys.argv)>1 else 10)
