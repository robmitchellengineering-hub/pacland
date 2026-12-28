"""Nonlinear multi-output curves in the nullspace of declared linear relations."""
from math import isfinite
from statistics import median

import numpy as np
import sympy as sp

from .h_circuits import parse


def coordinate(x):
    if type(x) not in (int,float) or not isfinite(x):
        raise ValueError("x coordinates must be finite numbers")
    return float(x)


def prepare(examples,relations,selection):
    if not isinstance(examples,list) or len(examples)<4:
        raise ValueError("supply at least four rows at distinct x coordinates")
    rows = {}
    for row in examples:
        if not isinstance(row,dict) or set(row)!={"x","values"}:
            raise ValueError("each example needs x and values")
        x = coordinate(row["x"])
        values = parse(row["values"])
        if x in rows or not values:
            raise ValueError("each x must be distinct with at least one reading")
        rows[x] = values
    fields = sorted(set().union(*rows.values()))
    if len(fields)>40:
        raise ValueError("use at most 40 channels")
    if selection is None:
        selection = sorted(rows)
    if not isinstance(selection,list):
        raise ValueError("selection must list training coordinates for validation")
    folds = sorted(coordinate(x) for x in selection)
    if len(set(folds))!=len(folds) or len(folds)<2 or not set(folds)<=rows.keys():
        raise ValueError("selection needs at least two distinct training coordinates")
    if not isinstance(relations,list):
        raise ValueError("relations should be an array of coefficient maps")
    for eq in relations:
        if (not isinstance(eq,dict) or len(eq)<2 or not eq.keys()<=set(fields)
                or any(type(c) is not int or not c for c in eq.values())):
            raise ValueError("each equation needs at least two nonzero integer coefficients")
    if relations:
        A = sp.Matrix([[eq.get(k,0) for k in fields] for eq in relations])
        cols = A.nullspace()
        if not cols:
            raise ValueError("relations force all channels to zero")
        N = sp.Matrix.hstack(*cols)
        if any(not any(N[i,:]) for i in range(len(fields))):
            raise ValueError("relations force a channel to zero")
        basis = np.asarray(N,dtype=float)
    else:
        basis = np.eye(len(fields))
    return rows,fields,folds,basis


def features(x,center,half,degree,bend):
    t = (np.asarray(x,dtype=float)-center)/half
    denom = 1-bend*t
    if not np.all(np.isfinite(denom)) or np.any(denom<0.1):
        raise ValueError("query too near or past a curve pole")
    return np.polynomial.chebyshev.chebvander(t,degree)/denom[:,None]


def solve(rows,fields,basis,degree,bend,weight):
    xs = sorted(rows)
    center,half = (xs[-1]+xs[0])/2,(xs[-1]-xs[0])/2
    mat = features(xs,center,half,degree,bend)
    entries = [(i,j,float(rows[x][k][0]),float(rows[x][k][1]))
               for i,x in enumerate(xs) for j,k in enumerate(fields) if k in rows[x]]
    row,col,y,u = map(np.asarray,zip(*entries))
    if not np.all(np.isfinite(y)) or not np.all(np.isfinite(u)):
        raise ValueError("nonfinite reading")
    if weight=="uniform" or not np.any(u):
        w = np.ones(len(y))
    else:
        w = 1/np.maximum(u,np.quantile(u[u>0],0.25))
        w /= w.max()
    def least(A,b):
        coef,_,rank,s = np.linalg.lstsq(A,b,rcond=1e-11)
        if rank!=A.shape[1] or not np.all(np.isfinite(coef)):
            raise ValueError("unidentified design")
        return coef
    if basis.shape[0]==basis.shape[1]:
        # Separate least squares keeps the independent comparison inexpensive.
        coeff = []
        for j in range(len(fields)):
            mask = col==j
            coeff.append(least(mat[row[mask]]*w[mask,None],(y*w)[mask]))
        coeff = np.asarray(coeff)
    else:
        design = (basis[col,:,None]*mat[row,None,:]).reshape(len(y),-1)
        beta = least(design*w[:,None],y*w)
        coeff = basis@beta.reshape(basis.shape[1],degree+1)
    return dict(center=center,half_range=half,degree=degree,bend=bend,weight=weight,
                coefficients={k:c.tolist() for k,c in zip(fields,coeff)})


def evaluate(model,queries):
    f = features(queries,model["center"],model["half_range"],model["degree"],model["bend"])
    values = f@np.asarray(list(model["coefficients"].values())).T
    if not np.all(np.isfinite(values)):
        raise ValueError("nonfinite prediction")
    return [dict(zip(model["coefficients"],row.tolist())) for row in values]


def candidate_grid():
    for degree in range(1,6):
        for bend in (0.,0.125,0.25,0.375,0.5,0.625,-0.125,-0.25,-0.375,-0.5,-0.625):
            for weight in ("uniform","quoted"):
                yield degree,bend,weight


def select(rows,fields,folds,basis,grid=None):
    valid = []
    for degree,bend,weight in (candidate_grid() if grid is None else grid):
        errors = []
        try:
            for x in folds:
                other = {k:v for k,v in rows.items() if k!=x}
                fit = solve(other,fields,basis,degree,bend,weight)
                forecast, = evaluate(fit,[x])
                errors.append(sum(abs(forecast[k]-float(v)) for k,(v,_) in rows[x].items())
                              /len(rows[x]))
            full = solve(rows,fields,basis,degree,bend,weight)
        except (ValueError,np.linalg.LinAlgError):
            continue
        valid.append((median(errors),degree,abs(bend),bend,weight,full,errors))
    if not valid:
        raise ValueError("no identified model across the requested folds")
    best = min(valid,key=lambda t:t[:5])
    return dict(best[5],selection_loss=best[0],fold_mae=best[6],valid_candidates=len(valid))


def curve(examples,queries,relations=None,selection=None,validation=None):
    """Each selection fold hides an entire input coordinate, across all channels."""
    if not isinstance(queries,list) or not queries:
        raise ValueError("supply a list of query coordinates")
    q = [coordinate(x) for x in queries]
    rows,fields,folds,basis = prepare(examples,[] if relations is None else relations,selection)
    if len(q)!=len(set(q)) or set(q)&rows.keys():
        raise ValueError("queries must be unique and disjoint from training")
    model = select(rows,fields,folds,basis)
    estimates = evaluate(model,q)
    output = dict(model=model,channels=fields,latent_dimension=basis.shape[1],selection=folds,
                  predictions=[dict(x=x,values=v,extrapolated=x<min(rows) or x>max(rows))
                               for x,v in zip(q,estimates)],
                  scope="numerical curve fit, conditional on training support and supplied relations")
    if validation is not None:
        if not isinstance(validation,list) or len(validation)!=len(q):
            raise ValueError("give one validation table per query, in order")
        scores = []
        for v,table in zip(estimates,validation):
            target = parse(table)
            if not target or not target.keys()<=v.keys():
                raise ValueError("supply at least one known validation channel")
            scores.append({k:abs(v[k]-float(y)) for k,(y,_) in target.items()})
        output["absolute_errors"] = scores
    return output
