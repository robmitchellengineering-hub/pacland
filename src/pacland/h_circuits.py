"""Learn signed additive relations from sparse readings with quoted uncertainties."""
from fractions import Fraction
from itertools import combinations, product
from statistics import median
from math import lcm, log, sqrt
import re

import sympy as sp
from .operational_reconstruction import information_gain

# A library of monotone reparameterisations under which a linear signed sum corresponds to a
# nonlinear relation in the raw coordinates. Each maps positive readings to reals.
TRANSFORMS = {
    "linear": lambda v: v,
    "log": log,
    "square": lambda v: v * v,
    "sqrt": sqrt,
    "reciprocal": lambda v: 1.0 / v,
}


def _search_rules(scaled, labels, min_support, multiple):
    """Shared signed-sum scan over already-scaled rows; returns rules + search count."""
    rules, searched = [], 0
    for n in (3, 4):
        for cols in combinations(labels, n):
            hits = [r for r in scaled if all(k in r for k in cols)]
            if len(hits) < min_support:
                continue
            checks = [([row[k][0] for k in cols], sum(row[k][1] for k in cols)) for row in hits]
            for tail in product((1, -1), repeat=n - 1):
                signs = (1,) + tail
                searched += 1
                if all(abs(sum(a * b for a, b in zip(signs, vals))) <= multiple * width
                       for vals, width in checks):
                    rules.append(dict(coefficients=dict(zip(cols, signs)), support=len(hits)))
                    if len(rules) > 2000:
                        raise ValueError("too many candidate equations, increase precision or diversity")
    return rules, searched


def reading(value):
    """A string such as 12.40(15) represents a center 12.40 and radius 0.15."""
    if not isinstance(value,str):
        raise ValueError("readings must be strings such as 12.40(15)")
    m = re.fullmatch(r"(-?\d+)(?:\.(\d+))?\((\d+)\)",value)
    if not m:
        raise ValueError("use decimal readings with parenthesized uncertainty digits")
    a,b,c = m.groups()
    b = b or ""
    return Fraction(int(a+b),10**len(b)),Fraction(int(c),10**len(b))


def parse(table):
    if not isinstance(table,dict) or any(not isinstance(k,str) or not k for k in table):
        raise ValueError("expected string-keyed reading tables")
    return {k:reading(v) for k,v in table.items()}


def learn(examples,min_support=4,multiple=3):
    if not isinstance(examples,list) or type(min_support) is not int or not 2<=min_support<=len(examples):
        raise ValueError("supply enough examples to meet min_support of at least two")
    if type(multiple) is not int or not 1<=multiple<=20:
        raise ValueError("multiple must be an integer from 1 to 20")
    rows = [parse(ex) for ex in examples]
    labels = sorted(x for x in set().union(*rows) if sum(x in r for r in rows)>=min_support)
    if len(labels)>40:
        raise ValueError("restrict the search to 40 sufficiently sampled labels")
    # Convert each row independently to common integer units for the exhaustive scan.
    scaled = []
    for row in rows:
        unit = lcm(*(v.denominator for pair in row.values() for v in pair))
        scaled.append({k:(int(v*unit),int(u*unit)) for k,(v,u) in row.items()})
    rules, searched = _search_rules(scaled, labels, min_support, multiple)
    if not rules:
        raise ValueError("no supported additive relations")
    fields = sorted(set().union(*(r["coefficients"] for r in rules)))
    costs = {x:median(row[x][1] for row in rows if x in row) for x in fields}
    return dict(fields=fields,rules=rules,searched=searched,multiple=multiple,
                costs=costs,rows=rows)


def transform_search(examples,transforms=None,min_support=4,multiple=3):
    """Scan a library of reparameterisations and report, per transform, the signed relations
    that close under it. Discovers nonlinear structure without pre-selecting the transform:
    the true form only needs to be present in the supplied library (name -> callable)."""
    if transforms is None:
        transforms = dict(TRANSFORMS)
    if not isinstance(transforms,dict) or any(not isinstance(k,str) or not callable(v)
                                              for k,v in transforms.items()):
        raise ValueError("transforms must be a dict of name -> callable")
    rows = [parse(ex) for ex in examples]
    labels = sorted(x for x in set().union(*rows) if sum(x in r for r in rows)>=min_support)
    tol = multiple * 0.001
    out = {}
    for name,f in transforms.items():
        # reparameterise positive centres; keep raw uncertainty for a relative tolerance
        r = [{k: float(f(v)) for k,(v,u) in row.items() if v > 0} for row in rows]
        rules, searched = [], 0
        for n in (3,4):
            for cols in combinations(labels,n):
                hits = [row for row in r if all(k in row for k in cols)]
                if len(hits) < min_support:
                    continue
                for tail in product((1,-1),repeat=n-1):
                    signs = (1,) + tail
                    searched += 1
                    if all(abs(sum(s*row[c] for s,c in zip(signs,cols))) <=
                           tol * sum(abs(row[c]) for c in cols) for row in hits):
                        rules.append(dict(coefficients=dict(zip(cols,signs)),support=len(hits)))
                        if len(rules) > 2000:
                            raise ValueError("too many candidate equations")
        out[name] = dict(transform=name,rules=rules,searched=searched,
                         relation_count=len(rules))
    return out


def schedule(model,available):
    """Choose a minimum-cost coordinate basis for the available restrictions."""
    labels = model["fields"]
    if available is None:
        available = labels
    if (not isinstance(available,list) or any(type(x) is not str or not x for x in available)
            or len(set(available))!=len(available)):
        raise ValueError("available must list unique column names")
    active = sorted(set(labels)&set(available),key=lambda x:(model["costs"][x],x))
    excluded = sorted(set(available)-set(active))
    if not active:
        raise ValueError("no supported target labels")
    matrix = sp.Matrix([[rule["coefficients"].get(k,0) for k in labels] for rule in model["rules"]])
    null = matrix.nullspace()
    if not null:
        raise ValueError("candidate equations force every reading to zero")
    N = sp.Matrix.hstack(*null)
    if any(not any(N[i,:]) for i in range(len(labels))):
        raise ValueError("candidate equations force a reading to zero")
    indices = [labels.index(x) for x in active]
    required = information_gain(matrix,sp.eye(len(labels))[indices,:]).data["gain"]
    restricted = N[indices,:]
    pivots = restricted.T.rref()[1]
    if len(pivots)!=required:
        raise ArithmeticError("basis dimension mismatch")
    measure = [active[i] for i in pivots]
    basis = restricted[list(pivots),:]
    cols = list(basis.rref()[1])
    recipe = restricted[:,cols]*basis[:,cols].inv()
    if recipe*basis!=restricted:
        raise ArithmeticError("invalid linear recipes")
    recipes = {x:{s:str(recipe[i,j]) for j,s in enumerate(measure) if recipe[i,j]}
               for i,x in enumerate(active) if x not in measure}
    return dict(measure=measure,recipes=recipes,dimension=N.cols,excluded=excluded,
                rank=matrix.rank(),minimum_readings=required)


def predict(layout,observed):
    known = parse(observed)
    if not known.keys()<=set(layout["measure"]):
        raise ValueError("supply only requested labels as observations")
    results = {}
    for x,w in layout["recipes"].items():
        if w.keys()<=known.keys():
            value = sum(Fraction(c)*known[k][0] for k,c in w.items())
            radius = sum(abs(Fraction(c))*known[k][1] for k,c in w.items())
            results[x] = dict(value=str(value),radius=str(radius))
    return results


def score(model,results,validation):
    expected = parse(validation)
    if not expected.keys()<=results.keys():
        raise ValueError("validation must be confined to predicted labels")
    scores = {}
    for x,(value,radius) in expected.items():
        err = abs(Fraction(results[x]["value"])-value)
        width = Fraction(results[x]["radius"])+radius
        scores[x] = dict(error=str(err),combined_radius=str(width),
                         within_one=err<=width,within_threshold=err<=model["multiple"]*width)
    return dict(tested=len(scores),details=scores,
                failed=sorted(k for k,v in scores.items() if not v["within_threshold"]))


def circuits(examples,available=None,observed=None,validation=None,min_support=4,multiple=3):
    model = learn(examples,min_support,multiple)
    layout = schedule(model,available)
    if observed is None:
        observed = {}
    results = predict(layout,observed)
    missing = [x for x in layout["measure"] if x not in observed]
    out = dict(layout,status="partial" if missing else "complete",missing=missing,
               predictions=results,rules=model["rules"],searched=model["searched"],
               multiple=multiple,scope="candidate additive relations, radii are sensitivity bounds")
    if validation is not None:
        out["validation"] = score(model,results,validation)
    return out
