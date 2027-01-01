"""Exact incidence certificate for WilsonFold, not a Lean or analytic proof."""
from itertools import product, combinations

def require(test):
    if not test: raise ArithmeticError("site-fold incidence check failed")

def step(x,j,k,L):
    y=list(x); y[j]=(y[j]+k)%L; return tuple(y)

def mirror(x,j,p,L):
    y=list(x); y[j]=(2*p-y[j])%L; return tuple(y)

def word(x,a,b,L):
    # positive plaquette at x, with edge (origin, direction, orientation)
    return ((x,a,1),(step(x,a,1,L),b,1),
            (step(x,b,1,L),a,-1),(x,b,-1))

def reflect_edge(e,j,p,L):
    x,a,s=e; y=mirror(x,j,p,L)
    return (step(y,j,-1,L),a,-s) if a==j else (y,a,s)

def inverse(w):
    return tuple((x,a,-s) for x,a,s in reversed(w))

def cyclic(w,v):
    return any(w==v[k:]+v[:k] for k in range(len(v)))

def owner(x,a,j,p,L):
    d=(p-x[j])%L
    if a!=j and d in (0,L//2): return 0
    return 1 if 0<d<=L//2 else -1

def check(L):
    require(L%4==0)
    vertices=list(product(range(L),repeat=4))
    n=0
    # Translation reduces every plane p to p=0.
    p=0
    for j in range(4):
        for x in vertices:
            for a in range(4):
                y,b,_=reflect_edge((x,a,1),j,p,L)
                require(owner(y,b,j,p,L)==-owner(x,a,j,p,L))
            for a,b in combinations(range(4),2):
                w=word(x,a,b,L)
                y=mirror(x,j,p,L)
                if j in (a,b): y=step(y,j,-1,L)
                v=word(y,a,b,L)
                rw=tuple(reflect_edge(e,j,p,L) for e in w)
                require(cyclic(rw,v) or cyclic(rw,inverse(v)))
                d=(p-x[j])%L
                keep=0<d<=L//2
                dy=(p-y[j])%L
                keep_y=0<dy<=L//2
                os={owner(z,c,j,p,L) for z,c,_ in w}
                require(not ({-1,1}<=os))
                if os=={0}:
                    require(x==y and j not in (a,b))
                    # Boundary mark is copied unchanged regardless of the keep flag.
                else:
                    require((1 in os)==keep)
                    require(keep!=keep_y)
                n+=1
    print(f"L={L}: {n} face checks; all 4 axes; all planes by translation")
if __name__=='__main__':
    for L in (4,8,12): check(L)
