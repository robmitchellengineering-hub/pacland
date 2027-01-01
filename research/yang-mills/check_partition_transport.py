"""Exact noncommutative controls for tree and slab Haar coordinate maps.
The all-L compact-group proofs are in WILSON-PARTITION-TRANSPORT-JAN02.md.
"""
from itertools import product, permutations, combinations
from random import Random

G = tuple(permutations(range(3)))  # noncommuting S3
ONE = (0, 1, 2)
def mul(a,b): return tuple(a[b[i]] for i in range(3))
def inv(a): return tuple(a.index(i) for i in range(3))
def prod(*xs):
    v=ONE
    for x in xs: v=mul(v,x)
    return v
def need(ok, msg):
    if not ok: raise ArithmeticError(msg)
def step(x,a,k,L):
    y=list(x); y[a]=(y[a]+k)%L; return tuple(y)
def face(U,x,a,b,L):
    return prod(U[x,a],U[step(x,a,1,L),b],
                inv(U[step(x,b,1,L),a]),inv(U[x,b]))
def tree(U,vs,L):
    root=(0,)*4
    h={root: ONE}
    T=set()
    for x in sorted(vs,key=sum):
        if x==root: continue
        a=next(i for i in range(4) if x[i]>0)
        p=step(x,a,-1,L)
        T.add((p,a))
        h[x]=mul(h[p],U[p,a])
    W={(x,a):prod(h[x],U[x,a],inv(h[step(x,a,1,L)])) for x,a in U}
    need(len(T)==L**4-1,"tree size")
    need(all(W[e]==ONE for e in T),"tree gauge")
    need(len(U)-len(T)==3*L**4+1,"chord count")
    Urec={(x,a):prod(inv(h[x]),W[x,a],h[step(x,a,1,L)]) for x,a in U}
    need(Urec==U,"tree inverse")
    for x in vs:
        for a,b in combinations(range(4),2):
            need(face(W,x,a,b,L)==prod(h[x],face(U,x,a,b,L),inv(h[x])),"face conjugacy")
    return len(T),len(U)-len(T)
def slab(U,vs,L):
    # Keep normal axis 0, drop wrap temporal faces.
    P={(x,a):face(U,x,0,a,L) for x in vs if x[0]<L-1 for a in range(1,4)}
    R={(x,a):v for (x,a),v in U.items() if a==0 or x[0]==0}
    for t in range(L-1):
        for x in vs:
            if x[0]!=t: continue
            for a in range(1,4):
                y=step(x,a,1,L)
                z=step(x,0,1,L)
                R[z,a]=prod(inv(R[x,0]),P[x,a],R[x,a],R[y,0])
    need(R==U,"slab inverse")
    need(len(P)==3*(L**4-L**3),"retained face count")
    # Check exact pivot ownership for backwards integration.
    pending=set(P)
    for t in range(L-1,0,-1):
        for x in vs:
            if x[0]!=t: continue
            for a in range(1,4):
                before=(step(x,0,-1,L),a)
                after=(x,a)
                need(before in pending and after not in pending,"bad pivot")
                pending.remove(before)
    need(not pending,"nonempty residual")
    return len(P)
def finite_chain():
    # V_t = T_x[t] S[t+1] T_y[t]^-1 S[t]^-1;
    # fixed two time slices, all 6^3 spatial sequences.
    tx=(G[1],G[2]);ty=(G[4],G[5])
    image=set()
    for s in product(G,repeat=3):
        p=tuple(prod(tx[t],s[t+1],inv(ty[t]),inv(s[t])) for t in range(2))
        image.add((s[0],*p))
    need(len(image)==len(G)**3,"chain is not bijective")
    return len(image)
if __name__=='__main__':
    rng=Random(17)
    for L in (2,4,8):
        vs=list(product(range(L),repeat=4))
        U={(x,a):rng.choice(G) for x in vs for a in range(4)}
        t,c=tree(U,vs,L)
        p=slab(U,vs,L)
        print(f"L={L}: tree={t}, chords={c}, retained slab faces={p}; exact inverse & face conjugacy PASS")
    print(f"S3 chain: {finite_chain()} distinct outputs of 216; uniform product preserved")
