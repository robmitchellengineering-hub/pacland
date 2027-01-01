"""Exact bounded-degree vanishing relations on a synchronously marked matrix group.

No finite sample assumption: saturate evaluation vectors under right multiplication.
Over Q or prime fields. Output describes the given representation, not universal H.
"""
from fractions import Fraction
from itertools import combinations_with_replacement
from math import comb, isqrt

def envelope(generators, degree=2, prime=None, max_features=1000):
    """generators: name -> list of square matrices (one per aligned shadow)."""
    if type(degree) is not int or degree < 0:
        raise ValueError("degree must be nonnegative integer")
    if prime is not None and (type(prime) is not int or prime < 2 or
        any(prime % i == 0 for i in range(2, isqrt(prime)+1))):
        raise ValueError("prime field required")
    if not generators:
        raise ValueError("marked generators required")
    def field(x):
        if type(x) not in (int,str,Fraction):
            raise ValueError("exact integers or fraction strings required")
        x = Fraction(x)
        return x if prime is None else x.numerator * pow(x.denominator,-1,prime) % prime
    def norm(x):
        return x if prime is None else x % prime
    def div(a,b):
        return a/b if prime is None else a*pow(b,-1,prime)%prime
    zero,one = field(0),field(1)
    def matrix(m):
        if not m or any(len(r)!=len(m) for r in m):
            raise ValueError("nonempty square matrix required")
        return tuple(tuple(field(x) for x in r) for r in m)
    def inverse(m):
        n=len(m)
        rows=[list(r)+[one if i==j else zero for j in range(n)] for i,r in enumerate(m)]
        for j in range(n):
            k=next((k for k in range(j,n) if rows[k][j]),None)
            if k is None:
                raise ValueError("singular generator")
            rows[j],rows[k]=rows[k],rows[j]
            rows[j]=[div(x,rows[j][j]) for x in rows[j]]
            for i in range(n):
                if i!=j:
                    c=rows[i][j]
                    rows[i]=[norm(x-c*y) for x,y in zip(rows[i],rows[j])]
        return tuple(tuple(r[n:]) for r in rows)
    gens={str(k):tuple(matrix(m) for m in v) for k,v in generators.items()}
    sizes=tuple(map(len,next(iter(gens.values()))))
    if not sizes or any(tuple(map(len,v))!=sizes for v in gens.values()):
        raise ValueError("inconsistent shadow dimensions")
    for v in gens.values():
        for m in v: inverse(m)  # validate invertibility; positive words suffice by linear invariance
    coords=[(b,i,j) for b,n in enumerate(sizes) for i in range(n) for j in range(n)]
    n=len(coords)
    count=comb(n+degree,degree)
    if count>max_features:
        raise ValueError("feature budget exceeded; choose smaller degree or coordinate representation")
    monomials=[t for d in range(degree+1) for t in combinations_with_replacement(range(n),d)]
    def values(ms):
        flat=[ms[b][i][j] for b,i,j in coords]
        out=[]
        for terms in monomials:
            z=one
            for i in terms: z=norm(z*flat[i])
            out.append(z)
        return out
    def multiply(a,b):
        return tuple(tuple(tuple(norm(sum((x[i][k]*y[k][j] for k in range(s)),zero))
            for j in range(s)) for i in range(s)) for x,y,s in zip(a,b,sizes))
    identity=tuple(tuple(tuple(one if i==j else zero for j in range(s)) for i in range(s)) for s in sizes)
    basis=[]; pivots=[]; states=[]; words=[]
    def add(state,word):
        v=values(state)
        for p,r in zip(pivots,basis):
            c=v[p]
            if c: v=[norm(x-c*y) for x,y in zip(v,r)]
        p=next((i for i,x in enumerate(v) if x),None)
        if p is None: return False
        basis.append([div(x,v[p]) for x in v]); pivots.append(p)
        states.append(state); words.append(word)
        return True
    add(identity,[])
    i=0; checks=0
    while i<len(states):
        for lab,g in gens.items():
            add(multiply(states[i],g),words[i]+[lab])
            checks+=1
        i+=1
    free=[j for j in range(count) if j not in pivots]
    relations=[]
    for j in free:
        v=[zero]*count; v[j]=one
        for p,r in reversed(list(zip(pivots,basis))):
            v[p]=norm(-sum((a*b for a,b in zip(r,v)),zero))
        relations.append([[k,str(x)] for k,x in enumerate(v) if x])
    return dict(field="Q" if prime is None else f"F{prime}",degree=degree,
        coordinates=coords,monomials=monomials,features=count,rank=len(basis),
        deficit=len(free),basis_words=words,closure_checks=checks,relations=relations,
        scope="all words in the supplied aligned matrix generators; bounded degree only")
