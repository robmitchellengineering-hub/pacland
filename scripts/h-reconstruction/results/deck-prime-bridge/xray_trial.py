"""Frozen out-of-element protocol. Inputs are the experimental direct column in eV."""
from fractions import Fraction
import json
from pathlib import Path
from random import Random
import re
from statistics import median
import sys

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[3]
sys.path.insert(0,str(ROOT/"src"))
from pacland.h_circuits import learn, parse, predict, schedule, score

DATA = ROOT/"docs/examples"
TRAIN = ("Mo","Sn","Gd","W","Au","Th")
TEST = ("Ag","Xe","Ba","Dy","Ta","Pt","Pb","U")


def load(name):
    return json.loads((DATA/f"h-xray-{name}.json").read_text())


def train():
    raw = load("train")
    names = sorted(set().union(*(raw[e]["values"] for e in TRAIN)))
    Random(814).shuffle(names)
    ids = {name:f"x{i:02d}" for i,name in enumerate(names,1)}
    examples = [{ids[k]:v for k,v in raw[e]["values"].items()} for e in TRAIN]
    return ids,examples,learn(examples)


def physical_check(ids,model):
    # The transition names are never used by the numerical learner or planner.
    import sympy as sp
    names = {v:k for k,v in ids.items()}
    pairs = [re.fullmatch(r"(K|L[1-3])([LMN][1-7])",names[k]).groups() for k in model["fields"]]
    nodes = sorted({e for p in pairs for e in p})
    D = sp.Matrix([[int(x==u)-int(x==v) for x in nodes] for u,v in pairs])
    A = sp.Matrix([[r["coefficients"].get(k,0) for k in model["fields"]] for r in model["rules"]])
    return dict(nodes=len(nodes),rules=A.rows,lines=A.cols,rank=A.rank(),incidence_rank=D.rank(),
                conserved=(A*D).is_zero_matrix,complete=A.rank()+D.rank()==A.cols and (A*D).is_zero_matrix)


def baseline(model,known,target):
    # A separate estimate for each training row, scaled by the median
    # target-to-training ratio over nonzero shared seed readings.
    estimates = []
    for row in model["rows"]:
        ratios = [known[k][0]/row[k][0] for k in known.keys()&row.keys() if row[k][0]]
        if target in row and ratios:
            estimates.append(row[target][0]*median(ratios))
    return median(estimates) if estimates else None


def trial(model,ids,raw):
    available = [ids[k] for k in raw if k in ids]
    if not set(available).intersection(model["fields"]):
        return dict(total=len(raw),supported=0,read=[],withheld={})
    layout = schedule(model,available)
    names = {v:k for k,v in ids.items()}
    observed = {x:raw[names[x]] for x in layout["measure"]}
    results = predict(layout,observed)
    known = parse(observed)
    estimates = {x:baseline(model,known,x) for x in results}
    held = {x:raw[names[x]] for x in results}
    checks = score(model,results,held)["details"]
    withheld = {}
    for x,(value,u) in parse(held).items():
        b = estimates[x]
        withheld[names[x]] = dict(**results[x],**checks[x],published=held[x],
            recipe={names[k]:c for k,c in layout["recipes"][x].items()},
            baseline_error=str(abs(value-b)) if b is not None else None)
    return dict(total=len(raw),supported=len(observed)+len(held),
                read=[names[x] for x in observed],withheld=withheld)


def run():
    ids,_,model = train()
    targets = load("targets")
    return {e:trial(model,ids,targets[e]["values"]) for e in TEST}


if __name__=="__main__":
    if "--train" in sys.argv:
        ids,_,model = train()
        print(model["searched"],physical_check(ids,model))
        print(schedule(model,None))
    else:
        print(json.dumps(run(),indent=2))
