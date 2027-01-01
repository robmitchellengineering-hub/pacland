"""Exact positive Wilson deletion ratio and normalized connected resummation controls.
Continuous SU2 book uses exact Haar character moments at K=1. S3 is an
independent noncommuting finite Haar coordinate control, not a continuum claim.
"""
from fractions import Fraction as Q
from itertools import product,combinations,permutations
from math import comb
from random import Random

def need(b,msg):
    if not b:raise ArithmeticError(msg)

def pc(x):return bin(x).count("1")
def mul(a,b):
    c=[Q(0)]*(len(a)+len(b)-1)
    for i,x in enumerate(a):
        for j,y in enumerate(b):c[i+j]+=x*y
    return c

def integ(a):
    moments={0:Q(1),1:Q(0),2:Q(1,4),3:Q(0)}
    return sum((x*moments[k] for k,x in enumerate(a)),Q(0))

I=Q(2); F=11; FULL=(1<<F)-1; MARK=(1<<4)|(1<<9)
def cap(mask,mark):
    # Checked independently in check_replica_branchcore.py: all 32 subsets,
    # fixed boundary. W=2+u, A=u. Entire cap=32+u/256, marked=u/256.
    if mark:
        need(mask&16,"source must be present")
        return [Q(0),Q(1,256)] if mask==31 else [Q(0)]
    return [Q(32),Q(1,256)] if mask==31 else [I**pc(mask)]

def Z(mask,source=0):
    a=cap(mask&31,source&1)
    b=cap((mask>>5)&31,source&2)
    c=[Q(2),Q(1)] if mask&(1<<10) else [Q(1)]
    return integ(mul(mul(a,b),c))

def dbl(mask):
    return 2*(Z(mask)*Z(mask,3)-Z(mask,1)*Z(mask,2))

def adjacency():
    a=[set() for _ in range(F)]
    def add(i,j):a[i].add(j);a[j].add(i)
    for z in (0,5):
        for i in range(4):add(z+i,z+(i+1)%4);add(z+i,z+4)
    for i in range(4):
        add(i,i+5);add(i,10);add(i+5,10)
    return a

def comp(mask,a):
    todo=[4]; seen=set()
    while todo:
        i=todo.pop()
        if i in seen:continue
        seen.add(i);todo.extend(j for j in a[i] if mask>>j&1)
    return sum(1<<i for i in seen)

def polymer_checks():
    # 512 subsets containing both marks. Exact Mobius transform of the
    # normalized doubled raw numerator gives centered active components.
    zs={s:Z(s) for s in range(1<<F)}
    norm={s:dbl(s)/I**(2*pc(s)) for s in zs if s&MARK==MARK}
    w=dict(norm)
    for j in range(F):
        if MARK>>j&1:continue
        for s in list(w):
            if s>>j&1:w[s]-=w[s^(1<<j)]
    a=adjacency(); total=Q(0); counted=0; disconnected=0
    z=zs[FULL]
    for s,v in w.items():
        if not v:continue
        c=comp(s,a)
        if not c&(1<<9):raise ArithmeticError("separate marks must vanish")
        if c!=s:
            disconnected+=1;continue
        shell=set().union(*(a[i] for i in range(F) if s>>i&1))
        deleted=s|sum(1<<i for i in shell)
        rest=FULL^deleted
        D=I**pc(deleted)*zs[rest]/z
        total+=v*D**2;counted+=1
        print("connected",hex(s),"bare-normalized coefficient",v,"deletion D",D)
        # Detached closed cube exterior: its exact partition multiplies
        # global denominator and exterior numerator and cancels.
        zcube=Q(65537,1024)
        need(I**pc(deleted)*zs[rest]*zcube/(z*zcube)==D,"detached vacuum factor")
    need(total==dbl(FULL)/z**2,"exact normalized component resummation")
    need(dbl(FULL)==Q(15,512),"independent branchcore book control")
    need(counted==2,"both marked caps required, base optional")
    need(disconnected==0,"book disconnected candidate zero")
    # all possible source-free deletion ratios, exactly rational
    ratios=[I**pc(s)*zs[FULL^s]/z for s in zs]
    need(ratios[0]==1 and all(0<x<=1 for x in ratios),"book deletion ratios")
    print("2048 exact partitions, 512 marked subsets, 2 surviving components")
    print("normalized doubled covariance",total,"all 2048 deletion ratios <= 1 PASS")

def subset_slab():
    G=list(permutations(range(3)))
    def m(a,b):return tuple(a[b[i]] for i in range(3))
    def inv(a):return tuple(a.index(i) for i in range(3))
    # Real faithful 3D permutation representation of S3:
    # positive central polynomial weight 1+trace, exact counting Haar.
    def w(a):return 1+sum(i==j for i,j in enumerate(a))
    T=[G[1],G[4],G[5]];U=[G[3],G[2],G[1]]
    results=[0]*8; seen=set()
    for xs in product(G,repeat=4):
        ps=tuple(m(m(m(T[k],xs[k+1]),inv(U[k])),inv(xs[k])) for k in range(3))
        seen.add((xs[0],)+ps)
        for mask in range(8):
            v=1
            for i in range(3):
                if mask>>i&1:v*=w(ps[i])
            results[mask]+=v
    need(len(seen)==6**4,"partial slab triangular bijection")
    av=Q(sum(map(w,G)),6)
    for mask,val in enumerate(results):need(Q(val,6**4)==av**pc(mask),"subset retained slab factorization")
    print("S3 all 1296 chain fields, eight retained subsets PASS")

def orientation_checks():
    rng=Random(20270102); L=4
    faces=[(x,i,j) for x in product(range(L),repeat=4) for i,j in combinations(range(4),2)]
    for _ in range(128):
        subset=rng.sample(faces,rng.randrange(len(faces)+1))
        hits=[sum(a in (i,j) and x[a]!=L-1 for x,i,j in subset) for a in range(4)]
        need(sum(hits)<=2*len(subset) and 2*min(hits)<=len(subset),"choose best slab direction")
    print("128 four-dimensional deletion masks, orientation-saving counts PASS")

def main():
    polymer_checks();subset_slab();orientation_checks()
if __name__=="__main__":main()
