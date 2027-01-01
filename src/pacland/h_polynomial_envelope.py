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

def integral_envelope(generators, degree=1, max_features=200):
    """Exact Z-span of bounded evaluation rows for unimodular marked matrices.

    Noetherian saturation retains a word iff it enlarges the lattice, not just
    the Q-span. Integral right actions and inverse actions preserve the final
    lattice: positive closure alone is insufficient for Z, so include inverses.
    """
    import sympy as sp
    from sympy.matrices.normalforms import hermite_normal_form, smith_normal_form
    from sympy.polys.domains import ZZ
    if type(degree) is not int or degree<0 or not generators:
        raise ValueError("nonnegative degree and generators required")
    def parse(x):
        if type(x) not in (int,str): raise ValueError("integer entry required")
        v=Fraction(x)
        if v.denominator!=1: raise ValueError("integer entry required")
        return v.numerator
    gens={str(k):tuple(sp.Matrix([[parse(x) for x in row] for row in m]) for m in v)
          for k,v in generators.items()}
    sizes=tuple(m.rows for m in next(iter(gens.values())))
    if not sizes or any(tuple(m.shape for m in v)!=tuple((n,n) for n in sizes) or
                        any(m.det() not in (-1,1) for m in v) for v in gens.values()):
        raise ValueError("consistent unimodular square shadows required")
    coords=[(b,i,j) for b,n in enumerate(sizes) for i in range(n) for j in range(n)]
    count=comb(len(coords)+degree,degree)
    if count>max_features: raise ValueError("integral feature budget exceeded")
    mons=[t for d in range(degree+1) for t in combinations_with_replacement(range(len(coords)),d)]
    from math import prod
    def col(ms):
        v=[ms[b][i,j] for b,i,j in coords]
        return sp.Matrix([prod(v[i] for i in t) for t in mons])
    actions=[((k,sign),tuple(m if sign==1 else m.inv() for m in v))
             for k,v in gens.items() for sign in (1,-1)]
    H=sp.zeros(count,0); states=[]; words=[]
    def add(ms,w):
        nonlocal H
        K=hermite_normal_form(H.row_join(col(ms)))
        if K==H: return
        H=K; states.append(ms); words.append(w)
    add(tuple(sp.eye(n) for n in sizes),[])
    i=0
    while i<len(states):
        for label,g in actions:
            add(tuple(m*a for m,a in zip(states[i],g)),words[i]+[label])
        i+=1
    S=smith_normal_form(H,domain=ZZ)
    diagonal=[abs(int(S[i,i])) for i in range(min(S.shape)) if S[i,i]]
    return dict(degree=degree,coordinates=coords,monomials=mons,features=count,
                rank=H.cols,smith=diagonal,saturation_index=prod(diagonal),
                column_hnf=[[int(x) for x in row] for row in H.tolist()],
                basis_words=words,closure_checks=len(states)*len(actions),
                scope="integral span of all bounded-degree evaluation vectors; unimodular generators")

def finite_coordinate_ring(points, degree=2, selectors=False, max_points=64):
    """Integral functions on a finite set of integer observations.

    Compress in the point index, not the ambient monomial bank: retain actual
    monomials generating the column lattice in Z^number_of_points.
    """
    import sympy as sp
    from sympy.matrices.normalforms import hermite_normal_form, smith_normal_form
    from sympy.polys.domains import ZZ
    from math import prod
    if not points or len(points)>max_points or type(degree) is not int or degree<0:
        raise ValueError("finite point budget or degree")
    n=len(points); width=len(points[0])
    def parse(x):
        if type(x) not in (int,str): raise ValueError("integer entry required")
        v=Fraction(x)
        if v.denominator!=1: raise ValueError("integer entry required")
        return v.numerator
    if any(len(p)!=width for p in points): raise ValueError("coordinate widths")
    raw=[sp.ones(n,1)]+[sp.Matrix([parse(p[i]) for p in points]) for i in range(width)]
    def retain(candidates):
        H=sp.zeros(n,0); kept=[]
        for c,m in candidates:
            K=hermite_normal_form(H.row_join(c))
            if H!=K: H=K;kept.append((c,m))
            if H==sp.eye(n): break
        return H,kept
    _,linear=retain((c,() if i==0 else (i-1,)) for i,c in enumerate(raw))
    H=sp.ones(n,1); kept=[(H,())]; history=[]
    for d in range(degree+1):
        if d:
            H,kept=retain((c.multiply_elementwise(v),tuple(sorted(m+w)))
                          for c,m in kept for v,w in linear)
        S=smith_normal_form(H,domain=ZZ)
        diag=[abs(int(S[i,i])) for i in range(min(S.shape)) if S[i,i]]
        history.append(dict(degree=d,rank=H.cols,smith=diag,index=prod(diag),
                            monomials_retained=len(kept)))
    result=dict(history=history,monomials=[m for c,m in kept],
                hnf=[[int(x) for x in row] for row in H.tolist()],
                scope="integer polynomial functions on exactly the supplied finite point set")
    if selectors and H==sp.eye(n):
        from sympy.matrices.normalforms import smith_normal_decomp
        M=sp.Matrix.hstack(*(c for c,m in kept))
        D,S,T=smith_normal_decomp(M)
        C=T[:,:n]*sp.diag(*(1/D[i,i] for i in range(n)))*S
        # The Smith right inverse can be enormous; shorten within its exact
        # integer kernel cosets (LLL + nearest plane), then independently check.
        if T.cols>n:
            K=T[:,n:].T.lll()
            orth=[]
            for row in K.tolist():
                v=sp.Matrix([row]); u=v
                for z in orth:
                    u=u-(u.dot(z)/z.dot(z))*z
                orth.append(u)
            for i in range(n):
                v=C[:,i].T
                for j in reversed(range(K.rows)):
                    q=sp.floor(v.dot(orth[j])/orth[j].dot(orth[j])+sp.Rational(1,2))
                    v=v-q*K[j,:]
                C[:,i]=v.T
        if M*C!=sp.eye(n) or any(x.q!=1 for x in C):
            raise ValueError("selector certificate failed")
        result["selectors"]=[[[list(m),int(C[j,i])] for j,(_,m) in enumerate(kept)
                               if C[j,i]] for i in range(n)]
    return result
