"""Recover a complete, directed ratio network from unlabelled decimal columns."""
from collections import Counter
from decimal import Decimal, InvalidOperation
from fractions import Fraction
from itertools import combinations, permutations, product
from math import isqrt
import re

from .h_discovery import plan, propagate


def interval(value):
    """Closed enclosures for rounded, truncated and explicitly exact values."""
    if not isinstance(value,str) or not re.fullmatch(
            r"=?[0-9]+(?:\.[0-9]+)?(?:\.\.\.)?(?:[Ee][+-]?[0-9]+)?",value):
        raise ValueError("expected a positive decimal string, optionally exact (=) or truncated (...)")
    exact = value.startswith("=")
    truncated = "..." in value
    if exact and truncated:
        raise ValueError("cannot mark a truncated decimal exact")
    try:
        d = Decimal(value.lstrip("=").replace("...",""))
    except InvalidOperation as exc:
        raise ValueError("invalid decimal") from exc
    if not d or abs(d.as_tuple().exponent)>1000:
        raise ValueError("expected a positive value within the supported exponent range")
    center = Fraction(d)
    unit = Fraction(10)**d.as_tuple().exponent
    if exact:
        return center,center
    if truncated:
        return center,center+unit
    return center-unit/2,center+unit/2


def inverse(bounds):
    lo,hi = bounds
    return 1/hi,1/lo


def intersect(a,b):
    lo,hi = max(a[0],b[0]),min(a[1],b[1])
    return (lo,hi) if lo<=hi else None


def parse(row, labels):
    if not isinstance(row,dict) or not set(row)<={str(x) for x in labels}:
        raise ValueError("use a table keyed by numeric label strings")
    return {int(x):interval(v) for x,v in row.items()}


def learn(examples):
    if not isinstance(examples,list) or not examples or not isinstance(examples[0],dict):
        raise ValueError("supply complete training tables")
    m = len(examples[0])
    n = (1+isqrt(1+4*m))//2
    if n*(n-1)!=m or not 4<=n<=12:
        raise ValueError("expected all directed pairs between 4 to 12 nodes")
    labels = list(range(1,m+1))
    tables = [parse(row,labels) for row in examples]
    if any(len(row)!=m for row in tables):
        raise ValueError("incomplete training table")

    # An edge and its inverse are separately printed observations.
    pairs = [(x,y) for x,y in combinations(labels,2)
             if all(intersect(row[x],inverse(row[y])) for row in tables)]
    if sorted(x for pair in pairs for x in pair)!=labels:
        raise ValueError("no unique reciprocal pairing across the examples")
    reduced = []
    for row in tables:
        bounds = {}
        for x,y in pairs:
            bounds[x] = intersect(row[x],inverse(row[y]))
            bounds[-x] = inverse(bounds[x])
        reduced.append(bounds)

    def possible(a,b,c):
        for row in reduced:
            x,y = row[a],row[b]
            if not intersect((x[0]*y[0],x[1]*y[1]),row[-c]):
                return False
        return True

    edges = [x for x,_ in pairs]
    triangles = [(a,s*b,t*c) for a,b,c in combinations(edges,3)
                 for s,t in product((1,-1),repeat=2) if possible(a,s*b,t*c)]
    return n,labels,pairs,triangles,tables

def topology(n,pairs,candidates):
    """Find the forced triangles, then reconstruct and orient their stars."""
    degree = Counter(abs(x) for w in candidates for x in w)
    extra = []
    expected = n*(n-1)*(n-2)//6
    if len(candidates)==expected+1:
        extra = [w for w in candidates if all(degree[abs(x)]>n-2 for x in w)]
        if len(extra)!=1:
            raise ValueError("ambiguous surplus relation")
    faces = [w for w in candidates if w not in extra]
    if len(faces)!=expected:
        raise ValueError("need a complete network with at most one surplus relation")
    adj = {x:set() for x,_ in pairs}
    for w in faces:
        for x,y in combinations(map(abs,w),2):
            if y in adj[x]:
                raise ValueError("two edges cannot determine multiple triangles")
            adj[x].add(y)
            adj[y].add(x)
    # The common neighbours of two incident edges are the other edges
    # through their shared node plus their triangle's opposite edge.
    stars = set()
    for w in faces:
        for x,y,z in permutations(map(abs,w)):
            star = {x,y} | ((adj[x]&adj[y])-{z})
            stars.add(tuple(sorted(star)))
    if len(stars)!=n or any(len(s)!=n-1 for s in stars):
        raise ValueError("candidate triangles do not recover the required stars")
    nodes = sorted(stars)
    ends = {x:tuple(j for j,s in enumerate(nodes) if x in s) for x in adj}
    if set(ends.values())!=set(combinations(range(n),2)):
        raise ValueError("missing or duplicated edge")
    # At each shared endpoint the signed edges must point opposite ways.
    direction = {pairs[0][0]:1}
    for _ in range(n):
        for face in faces:
            for a,b in permutations(face,2):
                x,y = abs(a),abs(b)
                if x not in direction:
                    continue
                shared = set(ends[x])&set(ends[y])
                if len(shared)!=1:
                    raise ValueError("nonincident triangle edges")
                same = ends[x].index(min(shared))==ends[y].index(min(shared))
                sign = direction[x]*(-1 if same else 1)*(1 if a*b>0 else -1)
                if direction.setdefault(y,sign)!=sign:
                    raise ValueError("incompatible orientations")
        if len(direction)==len(pairs):
            break
    arcs = {}
    for x,y in pairs:
        arcs[x] = ends[x][::direction[x]]
        arcs[y] = arcs[x][::-1]
    if any(boundary(arcs,w) for w in faces):
        raise ValueError("triangle directions do not close")
    return arcs,faces,extra


def boundary(arcs,word):
    coeff = Counter()
    for a in word:
        u,v = arcs[abs(a)]
        coeff[u] -= 1 if a>0 else -1
        coeff[v] += 1 if a>0 else -1
    return {x:c for x,c in coeff.items() if c}


def feasible(n,arcs,values,extra):
    """Exact multiplicative difference constraints and one extra log equality."""
    # d[u,v] is an upper bound on the ratio of node scales v/u.
    one = Fraction(1)
    d = [[one if i==j else None for j in range(n)] for i in range(n)]

    def relax(i,j,bound):
        if d[i][j] is None or bound<d[i][j]:
            d[i][j] = bound

    for x,(lo,hi) in values.items():
        u,v = arcs[x]
        relax(u,v,hi)
        relax(v,u,1/lo)
    for k in range(n):
        for i in range(n):
            if d[i][k] is not None:
                for j in range(n):
                    if d[k][j] is not None:
                        relax(i,j,d[i][k]*d[k][j])
        if any(d[i][i]<1 for i in range(n)):
            return False
    if not extra:
        return True
    # In log coordinates, the dual for maximizing a balanced linear form
    # is unit transport from negative to positive nodes along shortest paths.
    coeff = boundary(arcs,extra[0])
    pos = [x for x,c in coeff.items() for _ in range(c)]
    neg = [x for x,c in coeff.items() for _ in range(-c)]
    for starts,ends in ((pos,neg),(neg,pos)):
        for targets in permutations(ends):
            bound = one
            for i,j in zip(starts,targets):
                if d[i][j] is None:
                    break
                bound *= d[i][j]
            else:
                if bound<one:
                    return False
    return True


class Powers:
    """Run the H elimination engine on formal monomials, before any readings."""
    one = ()

    @staticmethod
    def evaluate(values,word):
        coeff = Counter()
        for a in word:
            for x,c in values[abs(a)]:
                coeff[x] += c if a>0 else -c
        return tuple(sorted((x,c) for x,c in coeff.items() if c))


def fit(examples,use_extra=False):
    if type(use_extra) is not bool:
        raise ValueError("use_extra must be boolean")
    n,labels,pairs,triangles,tables = learn(examples)
    arcs,faces,extra = topology(n,pairs,triangles)
    if use_extra and not extra:
        raise ValueError("no extra relation found")
    active = extra if use_extra else []
    if not all(feasible(n,arcs,row,active) for row in tables):
        raise ValueError("no joint fit to the training intervals")
    rules = pairs+faces+active
    schedule = plan(labels,rules,{},0)
    seeds = schedule["measure"]
    generators = {x:((x,1),) for x in seeds}
    recipes,_,_,failed = propagate(Powers,rules,generators)
    if failed or len(recipes)!=len(labels) or len(seeds)!=n-1-len(active):
        raise ValueError("could not certify a minimal monomial plan")
    return dict(nodes=n,arcs=arcs,reciprocal_pairs=pairs,triangles=faces,
                extra=extra,use_extra=use_extra,measure=seeds,recipes=recipes)


def predict(recipe,observed):
    lo = hi = Fraction(1)
    for x,c in recipe:
        a,b = observed[x]
        lo *= (a if c>0 else b)**c
        hi *= (b if c>0 else a)**c
    return lo,hi


def network(examples,observed=None,validation=None,use_extra=False):
    """The plans and formulas depend on training values alone."""
    model = fit(examples,use_extra)
    seeds = model["measure"]
    known = parse({} if observed is None else observed,seeds)
    missing = [x for x in seeds if x not in known]
    predictions = {x:predict(w,known) for x,w in model["recipes"].items()
                   if x not in known and all(i in known for i,_ in w)}
    result = dict(model,status="partial" if missing else "complete",missing=missing,
                  predictions={x:list(map(str,b)) for x,b in predictions.items()},
                  scope="conditional on the inferred network and the selected equations")
    if validation is not None:
        expected = parse(validation,model["arcs"])
        if known.keys() & expected.keys():
            raise ValueError("validation and observed must be disjoint")
        checked = expected.keys() & predictions.keys()
        failed = sorted(x for x in checked if not intersect(predictions[x],expected[x]))
        joint = feasible(model["nodes"],model["arcs"],{**known,**expected},
                         model["extra"] if use_extra else [])
        result["validation"] = dict(tested=len(checked),failed=failed,
            untested=sorted(expected.keys()-checked),jointly_feasible=joint,
            status="contradicted" if failed or not joint else
                   "not_scored" if not checked else
                   "partial" if len(checked)<len(expected) else "compatible")
    return result
