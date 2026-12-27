"""Exact signed quaternion reconstruction from seven presentation readings.

No calibrated images, slope or sign convention are used as a source of values.
See SEVEN-READING-RECOVERY.md for the error model and distance proof.
"""
from functools import lru_cache
import json
from pathlib import Path

from discover import data, fil, inv
from flat_holonomy import conjugate, multiply, primitive

PRESENTATIONS = {g["index"]:g for g in data}
SEEDS = (1,4,6,7,11,20,26)
# Order within these products matters for the distance-four guarantee.
CHECKS = ((7,4,1,11), (1,20,6,7), (4,26,6,7), (20,26,11), (4,1,20,6,26,11))
MODES = {"exact":(), "detect":(SEEDS,), "correct":CHECKS[:4], "guarded":CHECKS}
IDENTITY = (1,0,0,0)


def plan(mode):
    if not isinstance(mode,str) or mode not in MODES:
        raise ValueError("choose exact, detect, correct or guarded")
    return {**{str(g):[g] for g in SEEDS},
            **{f"check{i}":list(w) for i,w in enumerate(MODES[mode],1)}}


def normalize(q):
    if not isinstance(q,(list,tuple)) or len(q)!=4 or any(type(x)!=int for x in q) or not any(q):
        raise ValueError("each reading needs four integers, at least one nonzero")
    return primitive(q)


def evaluate(values, word):
    q = IDENTITY
    for x in word:
        v = values[abs(x)]
        q = primitive(multiply(q, v if x>0 else conjugate(v)))
    return q


@lru_cache(None)
def schedule(presentation):
    # Rotate a face to start with the unknown signed letter. If its
    # exponent is +1, invert the remaining word. Otherwise use it as is.
    relations = fil(PRESENTATIONS[presentation])
    known = set(SEEDS)
    steps = []
    while len(known)<len(PRESENTATIONS[presentation]['generators']):
        before = len(known)
        for i,w in enumerate(relations,1):
            missing = [j for j,x in enumerate(w) if abs(x) not in known]
            if len(missing)!=1:
                continue
            j = missing[0]
            tail = w[j+1:]+w[:j]
            steps.append((abs(w[j]),i,tuple(inv(tail) if w[j]>0 else tail)))
            known.add(abs(w[j]))
        if len(known)==before:
            raise ArithmeticError("seven-label schedule stalled")
    return tuple(steps)


def complete(presentation, seeds):
    values = dict(seeds)
    for g,_,w in schedule(presentation):
        values[g] = evaluate(values,w)
    failures = [i for i,w in enumerate(fil(PRESENTATIONS[presentation]),1)
                if evaluate(values,w)!=IDENTITY]
    return values,failures


@lru_cache(maxsize=1)
def transports():
    certificate = json.loads(Path(__file__).with_name("certificate.json").read_text())
    if certificate["source"]!=0 or set(map(int,certificate["maps"]))!=set(PRESENTATIONS):
        raise ArithmeticError("unexpected presentation maps")
    return certificate["maps"]


def transport(source, values):
    """Pull back along 0 -> source, then along each target -> 0."""
    maps = transports()
    def apply(words, table, target):
        return {g:evaluate(table,w) for g,w in
                zip(PRESENTATIONS[target]["generators"],words,strict=True)}
    base = apply(maps[str(source)]["forward"],values,0)
    result = {}
    for i,g in PRESENTATIONS.items():
        table = apply(maps[str(i)]["backward"],base,i)
        if apply(maps[str(i)]["forward"],table,0)!=base:
            raise ArithmeticError("transport round trip failed")
        if any(evaluate(table,w)!=IDENTITY for w in fil(g)):
            raise ArithmeticError("transported relator failed")
        result[i] = table
    if result[source]!=values:
        raise ArithmeticError("source round trip failed")
    return result


def decode(layout, readings, repair):
    """Enumerate all measurement vectors within the allowed Hamming radius."""
    data_values = {g:readings[str(g)] for g in SEEDS}
    checked = {name:w for name,w in layout.items() if name.startswith("check")}
    failed = [name for name,w in checked.items() if evaluate(data_values,w)!=readings[name]]
    if not failed:
        return data_values,failed,None
    if not repair:
        return None,failed,None

    # A single substitution violates exactly the checks containing it.
    # Distinct nonzero incidence columns identify the possible location.
    possible = [name for name,w in layout.items() if
                ([name] if name in checked else [k for k,v in checked.items() if w[0] in v])==failed]
    if len(possible)!=1:
        return None,failed,None
    name = possible[0]
    if name not in checked:
        g = int(name)
        w = checked[failed[0]]
        j = w.index(g)
        q = multiply(evaluate(data_values,inv(w[:j])),readings[failed[0]])
        data_values[g] = primitive(multiply(q,evaluate(data_values,inv(w[j+1:]))))
    predicted = {k:evaluate(data_values,w) for k,w in layout.items()}
    if [k for k in layout if predicted[k]!=readings[k]] != [name]:
        return None,failed,None
    return data_values,failed,dict(key=name,received=readings[name],replacement=predicted[name])


def annotate(images, answers):
    # Downstream only. The slope-2 reference never participates in inference.
    from gate_paths import decode as gate_decode
    from gate_signs import signs
    matches = signs(observations=[{"word":[g],"quaternion":list(v)}
                                  for g,v in images[0].items()])
    gates = {}
    for name,q in answers.items():
        result = gate_decode(q)
        if result is not None:
            gates[name] = dict(word=result[0], central_sign=result[1])
    return dict(slope_2_equivariant_lifts=matches["survivors"],
                squared_axis_quaternions=gates)


def recover(presentation=0,mode="exact",readings=None,queries=None,all_images=False,analyze=False):
    """Plan measurements, recover images, verify all faces and answer path queries."""
    if type(presentation)!=int or presentation not in PRESENTATIONS:
        raise ValueError("presentation must be -1, 0, 2, 8 or 10")
    if type(all_images)!=bool or type(analyze)!=bool:
        raise ValueError("all_images and analyze must be boolean")
    layout = plan(mode)
    if readings is None:
        readings = {}
    if not isinstance(readings,dict) or any(k not in layout for k in readings):
        raise ValueError("unknown reading key, request the plan with empty readings")
    readings = {k:normalize(q) for k,q in readings.items()}
    if queries is None:
        queries = {}
    if not isinstance(queries,dict):
        raise ValueError("queries must be a named object")
    for name,q in queries.items():
        if not isinstance(name,str) or not name or not isinstance(q,dict) or set(q)!={"presentation","word"}:
            raise ValueError("each named query requires presentation and word")
        i = q["presentation"]
        if type(i)!=int or i not in PRESENTATIONS or not isinstance(q["word"],list) or any(
                type(x)!=int or abs(x) not in PRESENTATIONS[i]["generators"] for x in q["word"]):
            raise ValueError("invalid query presentation or word")
    missing = [k for k in layout if k not in readings]
    out = dict(presentation=presentation,mode=mode,measurement_words=layout,
               missing=missing,next_observation=missing[0] if missing else None)
    if missing:
        return dict(out,status="incomplete")
    seeds,failed,fix = decode(layout,readings,mode in ("correct","guarded"))
    out["failed_checks"] = failed
    if seeds is None:
        return dict(out,status="inconsistent")
    values,failures = complete(presentation,seeds)
    if failures:
        return dict(out,status="inconsistent",failed_relations=failures)
    images = transport(presentation,values)
    answers = {k:evaluate(images[q["presentation"]],q["word"]) for k,q in queries.items()}
    out.update(status="corrected" if fix else "recovered",correction=fix,
               images=images if all_images else {presentation:values},predictions=answers,
               relators_checked=sum(len(g["words"]) for g in PRESENTATIONS.values()),
               derivation=[dict(generator=g,face=f,word=w) for g,f,w in schedule(presentation)])
    if analyze:
        out["analysis"] = annotate(images,answers)
    return out
