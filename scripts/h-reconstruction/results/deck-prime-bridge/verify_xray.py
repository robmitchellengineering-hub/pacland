"""Reproduce both spectroscopy tests and the post-hoc joint checks."""
from itertools import combinations
from math import isqrt

from fractions import Fraction
import json
import re
from statistics import median
import sys

from xray_trial import TEST, load, physical_check, train, trial
from pacland.h_balance import balance, check
from pacland.h_circuits import parse


def require(test,why):
    if not test:
        raise ArithmeticError(why)


def combine(peak):
    value,*errors = peak
    require(len(errors)==3,"missing uncertainty term")
    square = sum(Fraction(e)**2 for e in errors)*10000
    n = isqrt(square.numerator//square.denominator)
    if n*n<square:
        n += 1
    a,b = value.split(".")
    require(1<=len(b)<=2,"peak precision")
    return f"{a}.{b.ljust(2,'0')}({n})"


def summary(cases):
    rows = [q for case in cases.values() for q in case["withheld"].values()]
    paired = [q for q in rows if q["baseline_error"] is not None]
    return dict(available=sum(x["total"] for x in cases.values()),
                supported=sum(x["supported"] for x in cases.values()),
                inputs=sum(len(x["read"]) for x in cases.values()),
                predictions=len(rows),one=sum(q["within_one"] for q in rows),
                three=sum(q["within_threshold"] for q in rows),
                paired=len(paired),better=sum(Fraction(q["error"])<Fraction(q["baseline_error"])
                                              for q in paired),
                median_error=str(median(Fraction(q["error"]) for q in paired)),
                baseline_median=str(median(Fraction(q["baseline_error"]) for q in paired)),
                misses=[[e,k] for e,v in cases.items() for k,q in v["withheld"].items()
                        if not q["within_threshold"]])


def endpoints(table):
    return {x:list(re.fullmatch(r"(K|L[1-3])([LMN][1-7])",x).groups()) for x in table}


def verify():
    ids,_,model = train()
    proof = physical_check(ids,model)
    require(model["searched"]==60536 and proof==dict(nodes=10,rules=15,lines=19,
            rank=10,incidence_rank=9,conserved=True,complete=True),"changed training result")
    source = load("targets")
    cases = {e:trial(model,ids,source[e]["values"]) for e in TEST}
    minor = trial(model,ids,source["U"]["other_isotope"]["values"])
    require(minor["total"]==2 and not minor["withheld"],"check the isotope split")
    report = summary(cases)
    require([report[k] for k in ("available","supported","inputs","predictions","one","three",
            "paired","better")]==[191,125,68,57,47,56,57,56] and
            report["misses"]==[["Dy","L2M5"]] and Fraction(report["median_error"])==Fraction("1.002"),
            "changed holdout results")
    peaks = load("peaks")
    transfer = {}
    for e in ("Pr","Nd","Tb","Ho"):
        values = {k:combine(v) for k,v in peaks[e].items() if k!="satellite"}
        transfer[e] = trial(model,ids,values)
    other = summary(transfer)
    require([other[k] for k in ("supported","inputs","predictions","one","three")]==[34,30,4,3,4],
            "changed peak check")

    # The following diagnostics use the endpoint names only after prediction.
    joint = {}
    for e in TEST:
        data = {k:v for k,v in source[e]["values"].items() if ids.get(k) in model["fields"]}
        joint[e] = balance(endpoints(data),data)
    require([e for e in TEST if joint[e]["status"]=="inconsistent"]==["Dy"]
            and set(joint["Dy"]["single_deletions"])=={"L2M5","L3M5"},"joint fit")
    full = source["Dy"]["values"]
    edges = endpoints(full)
    expanded = balance(edges,full)
    values = parse(full)
    brute = [drop for n in (1,2) for drop in combinations(sorted(values),n)
             if check(edges,{k:v for k,v in values.items() if k not in drop},3)[0]]
    require(len(brute)==7 and expanded["pair_deletions"]==brute,"repair cross-check")
    return dict(training=proof,score=report,cases=cases,uranium233=minor,
                study_score=other,study=transfer,joint=joint,expanded_Dy=expanded)


if __name__=="__main__":
    result = verify()
    if "--json" in sys.argv:
        print(json.dumps(result,indent=2))
    else:
        print("SRD 128",result["score"])
        print("Fowler",result["study_score"])
        print("PASS 15 relations, 57 predictions, 56 within 3 radii, Dy L2M5 miss retained, 4 study checks")
