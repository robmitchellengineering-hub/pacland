"""Second, disjoint test of a fixed curve family, chosen after the first experiment."""
import json
import os

if __name__=="__main__":
    os.environ["OPENBLAS_NUM_THREADS"] = "1"

from nonlinear_trial import DATA, SNAPSHOT, inputs
from pacland.h_curve import evaluate, prepare, solve
import numpy as np

LOW = dict(Fe=26,Ni=28,Zn=30,Ge=32,Se=34,Rb=37,Sr=38,Y=39,Nb=41)
LOW_SNAPSHOT = DATA/"h-curve-low-forecasts.json"
POWERS = (0,1,2,4,6,8)


def continuation(rows,fields,basis,powers=POWERS):
    """Weighted least squares, denominator 1 - (Z/92)^2 / 2."""
    scale = max(rows)
    def f(x):
        t = x/scale
        return np.asarray([t**j for j in powers])/(1-t*t/2)
    entries = [(x,fields.index(k),float(y),float(u)) for x,row in rows.items()
               for k,(y,u) in row.items()]
    X = np.array([np.outer(basis[j],f(x)).ravel() for x,j,_,_ in entries])
    y = np.array([e[2] for e in entries])
    u = np.array([e[3] for e in entries])
    w = 1/np.maximum(u,np.quantile(u[u>0],0.25))
    beta,_,rank,_ = np.linalg.lstsq(X*w[:,None],y*w,rcond=1e-11)
    if rank!=X.shape[1]:
        raise ArithmeticError("unidentified continuation")
    C = basis@beta.reshape(basis.shape[1],-1)
    return dict(powers=list(powers),scale=scale,coefficients=dict(zip(fields,C.tolist())))


def extend(model,x):
    t = x/model["scale"]
    if not 0<t<=1:
        raise ValueError("outside supported positive range")
    v = np.asarray([t**j for j in model["powers"]])/(1-t*t/2)
    return {k:float(v@c) for k,c in model["coefficients"].items()}


def frozen_models():
    data = inputs()
    rows,fields,_,basis = prepare(data["examples"],data["relations"],data["selection"])
    independent = np.eye(len(fields))
    original = json.loads(SNAPSHOT.read_text())
    models = {}
    for name,B in [("constrained",basis),("independent",independent)]:
        r = original[name]
        models[name] = solve(rows,fields,B,r["degree"],r["bend"],r["weight"])
    models["revised"] = continuation(rows,fields,basis)
    models["revised_independent"] = continuation(rows,fields,independent)
    models["dense"] = continuation(rows,fields,basis,tuple(range(6)))
    return models


def at(models,z):
    return {k:extend(m,z) if "powers" in m else evaluate(m,[z])[0] for k,m in models.items()}


def forecasts():
    models = frozen_models()
    out = {}
    for e,z in LOW.items():
        results = at(models,z)
        out[e] = dict(x=z,extrapolated=True,forecasts={
            k:{name:round(table[k],6) for name,table in results.items()}
            for k in results["revised"]})
    return dict(predictions=out)


if __name__=="__main__":
    print(json.dumps(forecasts(),indent=2))
