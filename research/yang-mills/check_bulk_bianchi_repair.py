"""Exact combinatorial/noncommutative controls for normalized dense repair.
The compact-group estimates are written proofs, not finite simulation claims.
"""
from fractions import Fraction as Q
from itertools import permutations,combinations,product
from random import Random
from collections import deque
from math import comb

def need(b,msg):
    if not b:raise ArithmeticError(msg)

G=list(permutations(range(3)));one=tuple(range(3))
def mul(a,b):return tuple(a[b[i]] for i in range(3))
def inv(a):return tuple(a.index(i) for i in range(3))
def word(xs):
    v=one
    for x in xs:v=mul(v,x)
    return v
def price(a):return Q(3-sum(i==j for i,j in enumerate(a)),3)
def cube_tests():
    rng=Random(20270102)
    for _ in range(4096):
        # Gauge-fix vertical links to identity, retaining top and bottom loops.
        bottom=[rng.choice(G) for _ in range(4)]
        top=[rng.choice(G) for _ in range(4)]
        v=[rng.choice(G) for _ in range(4)]
        t=[word([v[i],top[i],inv(v[(i+1)%4])]) for i in range(4)]
        old_top=word(top); new_top=word(t)
        need(new_top==word([v[0],old_top,inv(v[0])]),"top conjugacy")
        sides=[word([bottom[i],v[(i+1)%4],inv(top[i]),inv(v[i])]) for i in range(4)]
        need(sides==[mul(bottom[i],inv(t[i])) for i in range(4)],"side identity")
        need(price(word(bottom))<=5*(price(old_top)+sum(map(price,sides))),
             "noncommuting Bianchi chord inequality")
    print("4096 noncommuting S3 cube gauge transports and price bounds PASS")

def shift(x,i,k,L):
    r=list(x);r[i]=(r[i]+k)%L;return tuple(r)
def face(x,i,j):return (x,min(i,j),max(i,j))
def cubes(f,L):
    x,i,j=f
    for k in range(4):
        if k in (i,j):continue
        for a in (0,-1):
            o=shift(x,k,a,L)
            yield {face(o,i,j),face(shift(o,k,1,L),i,j),
                   face(o,i,k),face(shift(o,j,1,L),i,k),
                   face(o,j,k),face(shift(o,i,1,L),j,k)}
def star(f,L):return set().union(*cubes(f,L))
def geometry_tests():
    checks=0
    for L in (4,5,8):
        for x in [(0,0,0,0),(L-1,0,L-1,0),(L-1,)*4]:
            for i,j in combinations(range(4),2):
                f=face(x,i,j);cs=list(cubes(f,L));ss=[c-{f} for c in cs]
                need(len(cs)==4 and all(len(a)==5 for a in ss),"four cube alternatives")
                need(all(not (a&b) for a,b in combinations(ss,2)),"disjoint cube alternatives")
                # Every set of <=4 marked faces containing the root leaves
                # at least one whole alternative shell untouched.
                alln=sorted(set().union(*ss))
                for z in range(4):
                    for others in combinations(alln,z):
                        need(any(not (set(others)&a) for a in ss),"small cluster repair")
                        checks+=1
    # explicit bulk star: six plaquettes containing edge (0,0).
    L=4;x=(0,0,0,0);edge=set()
    for j in range(1,4):
        edge.add(face(x,0,j));edge.add(face(shift(x,j,-1,L),0,j))
    for f in edge:
        need(all((c-{f}) & edge for c in cubes(f,L)),"link star blocks local repair")
    print(checks,"periodic <=4 mark repair checks; six-face star obstruction PASS")

def encode(S,adj,root):
    seen={root};q=deque([root]);bits=[]
    while q:
        a=q.popleft()
        for v in adj[a]:
            if v in seen:continue
            seen.add(v)
            yes=v in S;bits.append(int(yes))
            if yes:q.append(v)
    return seen,tuple(bits)
def decode(bits,adj,root):
    it=iter(bits);seen={root};inside={root};q=deque([root])
    while q:
        a=q.popleft()
        for v in adj[a]:
            if v in seen:continue
            seen.add(v)
            if next(it):inside.add(v);q.append(v)
    need(next(it,None) is None,"code extra bits")
    return inside

def count_tests():
    # 3x4 cylinder graph (not a lattice-law substitution, a graph encoding test).
    n=12;adj=[sorted({(i//4)*4+(i%4+1)%4,(i//4)*4+(i%4-1)%4,
                        *([i-4] if i>=4 else []),*([i+4] if i<8 else [])}) for i in range(n)]
    codes={};counts={};total=0
    for mask in range(1<<(n-1)):
        S={0}|{i+1 for i in range(n-1) if mask>>i&1}
        seen,bits=encode(S,adj,0)
        if decode(bits,adj,0)!=S:continue
        b=len(seen-S);f=len(S)
        need(len(bits)==f+b-1 and sum(bits)==f-1,"binary shell encoding")
        k=(f,b,bits);need(k not in codes,"encoding collision")
        codes[k]=S;counts[f,b]=counts.get((f,b),0)+1;total+=1
    need(all(c<=comb(f+b-1,b) for (f,b),c in counts.items()),"binomial count")
    print(total,"rooted connected sets, exact boundary encoding PASS")

def mixed_orientation_counts():
    rng=Random(49);L=4
    fs=[(x,i,j) for x in product(range(L),repeat=4) for i,j in combinations(range(4),2)]
    for _ in range(96):
        rng.shuffle(fs);d=rng.randrange(len(fs));t=rng.randrange(len(fs)-d)
        D=fs[:d];T=fs[d:d+t]
        hit=[sum(a in (i,j) and x[a]!=L-1 for x,i,j in D) for a in range(4)]
        a=min(range(4),key=lambda i:hit[i]);need(2*hit[a]<=len(D),"mixed tilt best slab")
        # Number of partially tilted retained faces never exceeds K.
        K=3*(L**4-L**3)
        need(sum(a in (i,j) and x[a]!=L-1 for x,i,j in T)<=K,"partial tilt retained count")
    print("96 mixed deletion/partial tilt masks PASS")
if __name__=="__main__":
    cube_tests();geometry_tests();count_tests();mixed_orientation_counts()
