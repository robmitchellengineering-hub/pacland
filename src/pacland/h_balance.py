"""Audit differences of latent levels with exact additive interval constraints."""
from fractions import Fraction

from .h_circuits import parse


def check(edges,values,multiple):
    """Return a negative cycle or a simultaneous assignment (Bellman-Ford)."""
    vertices = sorted({v for x in values for v in edges[x]})
    arcs = []
    for x in sorted(values):
        a,b = edges[x]  # reading x is level(a) - level(b)
        value,r = values[x]
        arcs.extend([(b,a,value+multiple*r,x,1),(a,b,-value+multiple*r,x,-1)])
    z = {v:Fraction(0) for v in vertices}
    via = {}
    for _ in vertices:
        last = None
        for a,b,weight,key,sign in arcs:
            if z[b]>z[a]+weight:
                z[b] = z[a]+weight
                via[b] = (a,weight,key,sign)
                last = b
        if last is None:
            return True,z
    if not vertices:
        return True,z
    for _ in vertices:
        last = via[last][0]
    start = last
    cycle = []
    while True:
        last,bound,key,sign = via[last]
        cycle.append((key,sign,bound))
        if last==start:
            break
    if sum(t[2] for t in cycle)>=0:
        raise ArithmeticError("invalid conflict certificate")
    return False,cycle[::-1]


def bounds(edges,values,multiple,query):
    """Tight range of one difference under all supplied constraints."""
    a,b = edges[query]
    nodes = {a,b}|{v for x in values for v in edges[x]}
    d = {(x,x):Fraction(0) for x in nodes}
    for key,(value,r) in values.items():
        i,j = edges[key]
        for pair,v in [((j,i),value+multiple*r),((i,j),-value+multiple*r)]:
            d[pair] = min(v,d.get(pair,v))
    for k in nodes:
        for i in nodes:
            if (i,k) in d:
                for j in nodes:
                    if (k,j) in d:
                        cost = d[i,k]+d[k,j]
                        d[i,j] = min(cost,d.get((i,j),cost))
    if any(d[x,x]<0 for x in nodes):
        raise ValueError("no feasible range")
    return None if (a,b) not in d else [str(-d[a,b]),str(d[b,a])]


def balance(endpoints,table,multiple=3,query=None):
    if not isinstance(endpoints,dict) or not endpoints or any(
            not isinstance(x,str) or not x or not isinstance(pair,(list,tuple)) or len(pair)!=2
            or any(not isinstance(y,str) or not y for y in pair) or pair[0]==pair[1]
            for x,pair in endpoints.items()):
        raise ValueError("give each label an ordered pair of distinct node names")
    if type(multiple) is not int or not 1<=multiple<=20:
        raise ValueError("multiple must be an integer from 1 to 20")
    values = parse(table)
    if not values or not values.keys()<=endpoints.keys():
        raise ValueError("supply a nonempty table of known labels")
    if query is not None and (not isinstance(query,str) or query not in endpoints or query in values):
        raise ValueError("request an unobserved difference with known endpoints")
    ok,certificate = check(endpoints,values,multiple)
    result = dict(multiple=multiple,checked=len(values),status="compatible" if ok else "inconsistent")
    if ok:
        result["levels"] = {x:str(v) for x,v in certificate.items()}
        if query is not None:
            result["range"] = bounds(endpoints,values,multiple,query)
        return result
    # Any single deletion repair has to hit this inconsistent cycle.
    repairs = {}
    pairs = set()
    for x,_,_ in certificate:
        trial = {k:v for k,v in values.items() if k!=x}
        fixed,second = check(endpoints,trial,multiple)
        if fixed:
            repairs[x] = bounds(endpoints,trial,multiple,x)
        elif not repairs:
            for y,_,_ in second:
                if check(endpoints,{k:v for k,v in trial.items() if k!=y},multiple)[0]:
                    pairs.add(tuple(sorted([x,y])))
    if not repairs:
        result["pair_deletions"] = sorted(pairs)
    result.update(cycle=[[x,s] for x,s,_ in certificate],
                  shortfall=str(-sum(w for _,_,w in certificate)),
                  single_deletions=repairs)
    return result
