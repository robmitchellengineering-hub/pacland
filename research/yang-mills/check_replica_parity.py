"""Exact swap-Fourier expansion on doubled Wilson plaquette weights.
Z2 periodic 2x2 control (not continuum); Q8 noncommutative pointwise control.
"""
from itertools import product
from fractions import Fraction as Q
from random import Random
from collections import defaultdict

def need(ok,msg):
    if not ok: raise ArithmeticError(msg)
def walsh(edges,evaluate):
    # unnormalized transform: integer, denominator 2^len(edges)
    n=len(edges); xs=[evaluate(sum(((m>>i)&1)<<e for i,e in enumerate(edges))) for m in range(1<<n)]
    for i in range(n):
        for m in range(1<<n):
            if not (m>>i)&1:
                a,b=xs[m],xs[m|(1<<i)]
                xs[m],xs[m|(1<<i)]=a+b,a-b
    return {sum(((m>>i)&1)<<e for i,e in enumerate(edges)):v for m,v in enumerate(xs) if v}
def mult(A,B):
    C=defaultdict(int)
    for a,x in A.items():
        for b,y in B.items(): C[a^b]+=x*y
    return {m:x for m,x in C.items() if x}
def connected(a,b,sets):
    # parity-selected hyperedges, not whole plaquette supports
    reached=a
    while True:
        r=reached
        for s in sets:
            if s&reached: reached|=s
        if r==reached: return bool(reached&b)
def forest_connection(factors, F, G):
    count=0
    # source Fourier characters have odd size; weight characters even
    for terms in product(*[list(x.items()) for x in factors],list(F.items()),list(G.items())):
        masks=[m for m,c in terms]
        xor=0;v=1
        for m,c in terms: xor^=m;v*=c
        if xor==0 and v:
            need(connected(masks[-2],masks[-1],masks[:-2]),"disconnected parity term")
            count+=1
    return count
def evaluate_pair(U,V,faces,edgeword,weight,edges,Fidx,Gidx,check_connection=True):
    def swapped(m):
        return tuple(V[e] if m>>e&1 else U[e] for e in range(edges)),tuple(U[e] if m>>e&1 else V[e] for e in range(edges))
    def w(m,face):
        a,b=swapped(m);return weight(edgeword(a,face))*weight(edgeword(b,face))
    def diff(m,face):
        a,b=swapped(m);return edgeword(a,face)-edgeword(b,face)
    ff=[walsh(tuple(e for e,s in f),lambda m,f=f:w(m,f)) for f in faces]
    xx=walsh(tuple(e for e,s in faces[Fidx]),lambda m:diff(m,faces[Fidx]))
    yy=walsh(tuple(e for e,s in faces[Gidx]),lambda m:diff(m,faces[Gidx]))
    need(all(m.bit_count()%2==0 for f in ff for m in f),"odd weight")
    need(all(m.bit_count()%2==1 for f in (xx,yy) for m in f),"even source")
    A={0:1}
    for f in ff+[xx,yy]: A=mult(A,f)
    cnt=forest_connection(ff,xx,yy) if check_connection and xx and yy else 0
    return A.get(0,0),cnt
def torus():
    L=2
    edge=lambda x,y,a: (2*(x%L*L+y%L)+a)
    faces=[((edge(x,y,0),1),(edge(x+1,y,1),1),(edge(x,y+1,0),-1),(edge(x,y,1),-1)) for x,y in product(range(L),repeat=2)]
    return faces
def zword(u,face):
    v=1
    for e,s in face: v*=u[e]
    return v
def zw(v): return 4 if v==1 else 1
def z2():
    faces=torus();F,G=0,3
    need(not ({e for e,s in faces[F]}&{e for e,s in faces[G]}),"overlap")
    Z=EF=EG=EFG=0
    for U in product((-1,1),repeat=8):
        w=1
        for f in faces:w*=zw(zword(U,f))
        a,b=zword(U,faces[F]),zword(U,faces[G]);Z+=w;EF+=w*a;EG+=w*b;EFG+=w*a*b
    direct=Q(EFG,Z)-Q(EF*EG,Z*Z)
    total=0; count=0
    # A representative for each independent link swap orbit.
    for pairs in product(((-1,-1),(1,1),(-1,1)),repeat=8):
        U,V=zip(*pairs)
        val,c=evaluate_pair(U,V,faces,zword,zw,8,F,G)
        total+=val*(1<<sum(a!=b for a,b in pairs));count+=c
    recon=Q(total,(16**6)*2*Z*Z)
    need(recon==direct,"normalized covariance mismatch")
    print("Z2 periodic 2x2: Z",Z,"covariance",direct,"parity terms",count,"PASS")
# Quaternion signed basis, encode ±1,±i,±j,±k as ±1,±2,±3,±4
def qm(a,b):
    sign=(1 if a*b>0 else -1); x,y=abs(a),abs(b)
    if x==1:return sign*y
    if y==1:return sign*x
    if x==y:return -sign
    if (x,y) in ((2,3),(3,4),(4,2)):return sign*(9-x-y)
    return -sign*(9-x-y)
def qi(a):return a if abs(a)==1 else -a
def qtrace(u,f):
    v=1
    for e,s in f:v=qm(v,u[e] if s==1 else qi(u[e]))
    return (1 if v==1 else -1 if v==-1 else 0)
def qw(v):return {1:4,0:2,-1:1}[v]
def q8():
    faces=torus();rng=Random(93);G=(-4,-3,-2,-1,1,2,3,4);cnt=0
    for _ in range(80):
        U=tuple(rng.choice(G) for i in range(8));V=tuple(rng.choice(G) for i in range(8))
        val,c=evaluate_pair(U,V,faces,qtrace,qw,8,0,3);cnt+=c
        brute=0
        for m in range(256):
            a=tuple(V[e] if m>>e&1 else U[e] for e in range(8));b=tuple(U[e] if m>>e&1 else V[e] for e in range(8))
            w=1
            for f in faces:w*=qw(qtrace(a,f))*qw(qtrace(b,f))
            brute+=w*(qtrace(a,faces[0])-qtrace(b,faces[0]))*(qtrace(a,faces[3])-qtrace(b,faces[3]))
        need(val*256==brute*16**6,"Q8 Fourier mismatch")
    print("Q8: 80 noncommuting doubled configs, 20480 swap masks; parity terms",cnt,"PASS")
def flat_obstruction():
    faces=torus()
    # U=identity, V pure gauge with -1 at one vertex. Every plaquette is flat.
    U=(1,)*8
    h={(x,y):(-1 if (x,y)==(0,0) else 1) for x,y in product(range(2),repeat=2)}
    V=tuple(h[x,y]*h[(x+(a==0))%2,(y+(a==1))%2] for x,y,a in product(range(2),range(2),range(2)))
    need(all(qtrace(V,f)==1 for f in faces),"not flat")
    f=faces[0]
    def w(m):
        a=tuple(V[e] if m>>e&1 else U[e] for e in range(8))
        b=tuple(U[e] if m>>e&1 else V[e] for e in range(8))
        return qw(qtrace(a,f))*qw(qtrace(b,f))
    C=walsh(tuple(e for e,s in f),w)
    ratios=[Q(abs(v),C[0]) for k,v in C.items() if k]
    need(ratios==[Q(15,17)],"coefficient not sharp")
    print("Flat SU2 central pair: all original face prices zero; nonconstant/constant Walsh ratio = 15/17 (beta=log 2) PASS")
if __name__=='__main__':z2();q8();flat_obstruction()
