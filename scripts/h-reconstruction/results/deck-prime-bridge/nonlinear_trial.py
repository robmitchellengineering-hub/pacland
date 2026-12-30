"""Commit numerical predictions before fetching new target spectra."""
import json
import math
import os
from pathlib import Path
import sys

if __name__=="__main__":
    os.environ["OPENBLAS_NUM_THREADS"] = "1"

from xray_trial import DATA, TEST, load, train
from pacland.h_curve import curve, evaluate, prepare, select, solve

DEVELOPMENT = dict(Mo=42,Ag=47,Sn=50,Xe=54,Ba=56,Gd=64,Dy=66,Ta=73,
                   W=74,Pt=78,Au=79,Pb=82,Th=90,U=92)
NEW = dict(Kr=36,Zr=40,Ru=44,Pd=46,Cd=48,Te=52,Cs=55,Ce=58,Sm=62,
           Er=68,Yb=70,Hf=72,Re=75,Ir=77,Hg=80,Bi=83)
METHODS = ("constrained","independent","same_settings","sqrt_linear","local_linear")
SNAPSHOT = DATA/"h-curve-forecasts.json"


def inputs():
    ids,_,model = train()
    key = {v:k for k,v in ids.items()}
    raw = {**load("train"),**load("targets")}
    examples = [dict(x=z,values={k:v for k,v in raw[e]["values"].items()
                                 if ids.get(k) in model["fields"]}) for e,z in DEVELOPMENT.items()]
    relations = [{key[k]:c for k,c in r["coefficients"].items()} for r in model["rules"]]
    return dict(examples=examples,relations=relations,selection=[DEVELOPMENT[e] for e in TEST],
                queries=list(NEW.values()))


def simple(rows,field,q):
    pts = sorted((x,float(row[field][0])) for x,row in rows.items() if field in row)
    mx = sum(x for x,_ in pts)/len(pts)
    my = sum(math.sqrt(y) for _,y in pts)/len(pts)
    b = sum((x-mx)*(math.sqrt(y)-my) for x,y in pts)/sum((x-mx)**2 for x,_ in pts)
    j = min(len(pts)-1,max(1,sum(x<q for x,_ in pts)))
    (a1,b1),(a2,b2) = pts[j-1:j+1]
    return (my+b*(q-mx))**2, b1+(q-a1)*(b2-b1)/(a2-a1)


def forecasts():
    params = inputs()
    examples = params["examples"]
    queries = params["queries"]
    h = curve(**params)
    rows,fields,folds,ind = prepare(examples,[],params["selection"])
    control = select(rows,fields,folds,ind)
    m = h["model"]
    identical = solve(rows,fields,ind,m["degree"],m["bend"],m["weight"])
    independent = evaluate(control,queries)
    settings = evaluate(identical,queries)
    out = {}
    for i,(e,x) in enumerate(NEW.items()):
        tables = {}
        for k in fields:
            direct = h["predictions"][i]["values"][k]
            values = [direct,independent[i][k],settings[i][k],*simple(rows,k,x)]
            tables[k] = {name:round(v,6) for name,v in zip(METHODS,values,strict=True)}
        out[e] = dict(x=x,extrapolated=h["predictions"][i]["extrapolated"],forecasts=tables)
    def config(m):
        return dict(degree=m["degree"],bend=m["bend"],weight=m["weight"],
                    selection_loss=round(m["selection_loss"],6),valid_candidates=m["valid_candidates"])
    return dict(constrained=config(m),independent=config(control),predictions=out)


if __name__=="__main__":
    print(json.dumps(forecasts(),indent=2))
