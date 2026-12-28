"""Score two fixed measurement plans against archived CODATA editions."""
from fractions import Fraction
from pathlib import Path
import json
import sys

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[3]
sys.path.insert(0,str(ROOT/"src"))
from pacland.h_network_audit import power_laws, diagnose
from pacland.h_network import fit, intersect, parse, predict, feasible

DATA = ROOT/"docs/examples"


def require(ok,message):
    if not ok:
        raise ArithmeticError(message)


def check_names(arcs,key):
    # Names are used only in this final check.
    require(set(key)==set(map(str,arcs)),"wrong label set")
    for reverse in (False,True):
        names = {}
        for x,ends in arcs.items():
            for i,label in zip(ends,key[str(x)][::-1] if reverse else key[str(x)],strict=True):
                if i not in names:
                    names[i] = label
        if len(set(names.values()))==len(names) and all(
                [names[i] for i in ends]==(key[str(x)][::-1] if reverse else key[str(x)])
                for x,ends in arcs.items()):
            return names,reverse
    raise ArithmeticError("no global alignment of reconstructed vertices")


def score(model,target,baseline):
    seeds = model["measure"]
    known = parse({str(i):target[str(i)] for i in seeds},seeds)
    predictions = {i:predict(w,known) for i,w in model["recipes"].items() if i not in known}
    expected = parse(target,model["arcs"])
    require(len(expected)==len(model["arcs"]),"incomplete validation table")
    bad = sorted(i for i,v in predictions.items() if not intersect(v,expected[i]))
    previous = parse(baseline,model["arcs"])
    carried = sum(bool(intersect(previous[i],expected[i])) for i in predictions)
    width = max(hi/lo-1 for lo,hi in predictions.values())
    joint = feasible(model["nodes"],model["arcs"],expected,
                     model["extra"] if model["use_extra"] else [])
    return dict(predicted=len(predictions),failed=bad,joint=joint,
                max_relative_width=str(width),carry_overlaps=carried)


def verify():
    examples = json.loads((DATA/"h-codata-train.json").read_text())["examples"]
    models = [fit(examples,use_extra=b) for b in (False,True)]
    require([m["measure"] for m in models]==[[1,2,4,3,6,7,5],[1,2,4,3,17,5]],
            "the frozen plans changed")
    for m in models:
        require(len(m["triangles"])==56 and len(m["reciprocal_pairs"])==28
                and m["extra"]==[(20,-28,42)],"changed incidence or surplus relation")
    holdout = json.loads((DATA/"h-codata-test.json").read_text())
    results = {}
    for year in ("2018","2022"):
        for m in models:
            results[year+"-"+str(len(m["measure"]))] = score(
                m,holdout["targets"][year],examples[-1])
    names,reverse = check_names(models[0]["arcs"],holdout["key"])
    key = holdout["key"]
    require(power_laws(models[1])==[dict(label=46,base=28,exponent=2)]
            and key["46"]==["kilogram","joule"] and key["28"]==["inverse meter","hertz"],
            "unexpected power law")
    for case,r in results.items():
        seven = case.endswith("-7")
        require(r["predicted"]==(49 if seven else 50) and not r["failed"] and r["joint"],
                "failed joint or individual compatibility")
        require(r["carry_overlaps"]==(3 if seven else 4),"changed carry-forward score")
        require(Fraction(r["max_relative_width"])<Fraction(2 if seven else 3,10**9),
                "interval widths changed")
    # Inject one factor-of-ten transcription error at a time after scoring.
    original = holdout["targets"]["2022"]
    for k,value in original.items():
        mantissa,_,exponent = value.partition("e")
        fault = mantissa+"e"+str(int(exponent or 0)+1)
        diagnosis = diagnose(models[1],{**original,k:fault})
        require(diagnosis.get("single_deletions")==[int(k)],"fault isolation failed")
    return dict(nodes=names,reversed=reverse,scores=results,single_faults=56)


if __name__=="__main__":
    report = verify()
    if "--json" in sys.argv:
        print(json.dumps(report,indent=2))
    else:
        for case,r in report["scores"].items():
            print(case,r["predicted"],"compatible, carry-forward",r["carry_overlaps"],
                  "max width (ppb)",round(1e9*float(Fraction(r["max_relative_width"])),5))
        print("PASS 8 nodes, 56 directed labels, 98 structural and 100 augmented checks, 56 isolated faults")
