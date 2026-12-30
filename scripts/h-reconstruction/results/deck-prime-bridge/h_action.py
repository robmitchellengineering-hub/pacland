"""Exact rational filtered action in the C,X,Y,Z chart of ALL-ORDER-ACTION.md."""
from fractions import Fraction
from functools import lru_cache
from math import factorial, gcd, lcm

from cube_action import GEN, PIVOTS, WORDS, certify, coordinates, linearization


class Series:
    """Sparse tensor polynomial without constant term. One positive denominator."""

    def __init__(self, terms, den=1):
        if den <= 0:
            raise ValueError("expected a positive denominator")
        terms = {w:a for w,a in terms.items() if a}
        g = gcd(den,*terms.values())
        self.den = den//g
        self.terms = {w:a//g for w,a in terms.items()} if g!=1 else terms

    def __bool__(self):
        return bool(self.terms)

    def __eq__(self, other):
        return isinstance(other,Series) and self.den==other.den and self.terms==other.terms

    def part(self,n):
        return Series({w:a for w,a in self.terms.items() if len(w)==n},self.den)

    def rational(self):
        return {w:str(Fraction(a,self.den)) for w,a in sorted(
            self.terms.items(),key=lambda item:(len(item[0]),item[0]))}

    def inverse_group(self):
        # The antipode sends exp(L) to exp(-L) for a Lie polynomial L.
        return Series({w[::-1]:a*(-1)**len(w) for w,a in self.terms.items()},self.den)

    def mul(self,other,n):
        out,buckets = {},{}
        for v,b in other.terms.items():
            buckets.setdefault(len(v),[]).append((v,b))
        for w,a in self.terms.items():
            for size,items in buckets.items():
                if len(w)+size<=n:
                    for v,b in items:
                        out[w+v] = out.get(w+v,0)+a*b
        return Series(out,self.den*other.den)

    def exp(self,n):
        p,parts = self,[]
        for i in range(1,n+1):
            if not p:
                break
            parts.append((p,1,factorial(i)))
            p = p.mul(self,n)
        return linear(parts)

    def derive(self,D,n):
        den = lcm(*(v.den for v in D.values()))
        lookup = {(x,size):[(v,a*(den//p.den)) for v,a in p.terms.items()
                           if len(v)+size-1<=n]
                  for x,p in D.items() for size in {len(w) for w in self.terms} if size+2<=n}
        out = {}
        for w,a in self.terms.items():
            if len(w)+2>n:
                continue
            for i,x in enumerate(w):
                for v,b in lookup[x,len(w)]:
                    key = w[:i]+v+w[i+1:]
                    out[key] = out.get(key,0)+a*b
        return Series(out,self.den*den)

    def flow(self,k,D,n):
        if not k:
            return self
        parts = [(self,1,1)]
        p = self
        for i in range(1,(n-1)//2+1):
            p = p.derive(D,n)
            if not p:
                break
            parts.append((p,k**i,factorial(i)))
        return linear(parts)


def linear(parts):
    terms = [(v,int(a),v.den*int(b)) for v,a,b in parts if v and a]
    den = lcm(*(b for _,_,b in terms))
    out = {}
    for v,a,b in terms:
        c = a*(den//b)
        for w,x in v.terms.items():
            out[w] = out.get(w,0)+x*c
    return Series(out,den)


def plus(*args):
    return linear((v,1,1) for v in args)


ZERO = Series({})


@lru_cache(maxsize=10000)
def dyn(w):
    """Left-nested commutator of the letters of w."""
    if len(w)==1:
        return {w:1}
    out = {}
    for u,a in dyn(w[:-1]).items():
        for v,c in ((u+w[-1],a),(w[-1]+u,-a)):
            out[v] = out.get(v,0)+c
    return {v:c for v,c in out.items() if c}


def check_lie(p,n):
    out = {}
    for w,a in p.terms.items():
        for v,b in dyn(w).items():
            out[v] = out.get(v,0)+a*b
    if {w:a for w,a in out.items() if a}!={w:n*a for w,a in p.terms.items()}:
        raise ArithmeticError("non-Lie correction")


class Action:
    """Each element is represented by (exp(L)-1,k), with exp(kC) on the right."""

    def __init__(self,degree):
        if not __debug__:
            raise RuntimeError("assertions required for the cube certificate")
        if type(degree)!=int or degree<1:
            raise ValueError("degree must be a positive integer")
        self.certificate = certify()
        coords = coordinates()
        self.powers = {g:v[0] for g,v in coords.items()}
        self.logs = {g:Series(dict(zip("XYZ",v[1:]))) for g,v in coords.items()}
        self.D = dict.fromkeys("XYZ",ZERO)
        targets = [GEN[i] for i in PIVOTS]+list("XYZ")
        solve = -linearization()[:24,:].inv()
        for n in range(2,degree+1):
            # A degree-n correction enters the 24 equations through the same
            # linear matrix at each step. All higher products are discarded.
            self.prepare(n)
            error = [self.evaluate(w)[0].part(n) for w in WORDS[:24]]
            for i,key in enumerate(targets):
                p = linear((e,solve[i,j].p,solve[i,j].q) for j,e in enumerate(error))
                if p:
                    check_lie(p,n)
                    if type(key)==int:
                        self.logs[key] = plus(self.logs[key],p)
                    else:
                        if n<3:
                            raise ArithmeticError("quadratic action")
                        self.D[key] = plus(self.D[key],p)
        self.prepare(degree)
        for i,w in enumerate(WORDS,1):
            if self.evaluate(w)!=(ZERO,0):
                raise ArithmeticError(f"relator {i} failed at degree {degree}")
        if degree>=3 and self.D["Y"].part(3).rational().get("XXZ")!="1":
            raise ArithmeticError("cubic witness failed")

    def prepare(self,n):
        self.degree = n
        self.image = {g:p.exp(n) for g,p in self.logs.items()}
        self.cache = {}

    def evaluate(self,word):
        a,k = ZERO,0
        for x in word:
            if type(x)!=int or abs(x) not in self.image:
                raise ValueError(f"invalid generator {x!r}")
            m = self.powers[abs(x)]
            if x<0:
                k -= m
            if (x,k) not in self.cache:
                b = self.image[abs(x)]
                if x<0:
                    b = b.inverse_group()
                self.cache[x,k] = b.flow(k,self.D,self.degree)
            b = self.cache[x,k]
            a = plus(a,b,a.mul(b,self.degree))
            if x>0:
                k += m
        return a,k
