"""Certify short relations found from values, then test transfer to other groups."""
from collections import defaultdict
from itertools import combinations, permutations, product
import json
from operator import xor
from functools import reduce as fold
from pathlib import Path
import sys

from discover import canon, data, deck, fil, inv, reduce, rot, tree
from flat_holonomy import G, family, primitive, reconstruct, word
from free_deck import project
from six_readings import SIX

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parents[3]/"src"))
from pacland.h_discovery import discover


def require(test, msg):
    if not test:
        raise ArithmeticError(msg)


def exhaustive(values):
    """Separate check using the least label first with positive orientation."""
    symbols = list(values)+[-x for x in values]
    pairs = {(a,b):primitive(word(values,[a,b])) for a,b in product(symbols,repeat=2)}
    found = set()
    for size in (2,3,4):
        for a,*tail in combinations(sorted(values),size):
            for order in permutations(tail):
                for signed in product(*[(x,-x) for x in order]):
                    b = signed[0]
                    if size == 2:
                        ok = pairs[a,b] == (1,0,0,0)
                    elif size == 3:
                        ok = pairs[a,b] == primitive(word(values,[-signed[1]]))
                    else:
                        ok = pairs[a,b] == pairs[-signed[2],-signed[1]]
                    if ok:
                        found.add(canon([a,*signed]))
    return found


def prove(roots, targets):
    """From A B = A D = 1 derive B D^-1 = 1. Retain each witness."""
    known = set(roots)
    proof = []
    while not targets <= known:
        by_prefix = defaultdict(set)
        new = {}
        for w in sorted(known):
            for v in rot(list(w)):
                for j in range(1,len(v)):
                    a,b = v[:j],v[j:]
                    for d in sorted(by_prefix[a]):
                        m = reduce(list(b)+inv(list(d)))
                        if m and len(m)<=4:
                            r = canon(m)
                            if r not in known:
                                new.setdefault(r,(a,b,d))
                    by_prefix[a].add(b)
        require(new, "cannot derive discovered relations")
        for r,(a,b,d) in sorted(new.items()):
            require(canon(list(a+b)) in known and canon(list(a+d)) in known,"unknown premise")
            require(canon(reduce(list(b)+inv(list(d))))==r,"bad consequence")
            proof.append(dict(prefix=a,left=b,right=d,result=r))
        known.update(new)
    return proof


def one_extra_equation(roots, rejected):
    # Eliminate the length-two aliases, keeping the smaller label.
    rename = {}
    for a,b in sorted(w for w in roots if len(w)==2):
        if abs(a)<abs(b):
            a,b = b,a
        rename[a],rename[-a] = -b,b
    reduced = {canon([rename.get(x,x) for x in w]) for w in rejected}
    require(len(reduced)==1,"excluded rules do not collapse to one")
    return reduced.pop()


def sign_witness(inputs, calibration, six, faces, rejected):
    values = {str(x):calibration[str(x)] for x in six}
    result = discover("quaternion",**inputs,observed=values)
    basis = result["plan"]["binary_ambiguity_basis"]
    require(len(basis)==1 and len(basis[0])==3,"unexpected missing direction")
    support = set(basis[0])
    alternate = {int(x):tuple(-a for a in q) if int(x) in support else tuple(q)
                 for x,q in calibration.items()}
    require(not support.intersection(six),"twist changes a measured value")
    require(all(primitive(word(alternate,w))==(1,0,0,0) for w in faces),"twist fails a face")
    require(all(primitive(word(alternate,w))==(-1,0,0,0) for w in rejected),
            "twist does not separate the excluded rules")
    return sorted(support)


def other_tables(g,back,base):
    """Create target readings independently of learned rules and planned seeds."""
    q = {}
    p = {}
    for label,w in zip(g["generators"],back,strict=True):
        q[str(label)] = list(primitive(word(base,w)))
        # Free product of four involutions -> adjacent swaps in S5.
        swaps = project(w)
        v = list(range(5))
        for i in swaps:
            v[i],v[i+1] = v[i+1],v[i]
        p[str(label)] = v
    for z in fil(g):
        require(primitive(word({int(k):tuple(v) for k,v in q.items()},z))==(1,0,0,0),
                "quaternion target violates a face")
        for initial in range(5):
            x = initial
            for a in reversed(z):
                perm = p[str(abs(a))]
                x = perm[x] if a>0 else perm.index(x)
            require(x==initial,"permutation target violates a face")
    return q,p


def verify():
    reference = json.loads((HERE/"flat_holonomy.json").read_text())["images"]
    maps = json.loads((HERE/"certificate.json").read_text())["maps"]
    axes,_ = reconstruct()
    raw = family(axes,3)
    base = {x:primitive(word(raw,w)) for x,w in tree(G).items() if x>0}
    report = {}
    totals = [0,0,0,0]
    for g,record in zip(data,deck,strict=True):
        idx = str(g["index"])
        labels = g["generators"]
        require(record["index"]==g["index"],"wrong deck table")
        masks = dict(zip(labels,record["deck_images"],strict=True))
        calibration = reference[idx]
        inputs = dict(labels=labels,training_kind="quaternion",examples=[calibration])
        # No relation list or seed labels supplied to either discovery call.
        lone = discover("quaternion",**inputs)
        candidates = set(map(tuple,lone["relations"]))
        require(candidates==exhaustive({int(k):tuple(v) for k,v in calibration.items()}),
                "short-word enumeration mismatch")
        character = {str(k):v&1 for k,v in masks.items()}
        inputs["binary_characters"] = [character]
        result = discover("quaternion",**inputs)
        inferred = set(map(tuple,result["relations"]))
        rejected = candidates-inferred
        require(lone["plan"]["sufficient_count"]==6 and
                lone["plan"]["binary_lower_bound"]==6,"expected deceptive six-readout plan")
        require(len(inferred)==(54 if idx in ("8","10") else 113),"unexpected relation count")
        require(len(rejected)==(1 if idx in ("8","10") else 4),"unexpected exclusion count")
        seeds = result["plan"]["measure"]
        require(len(seeds)==result["plan"]["binary_lower_bound"]==7,"seed count")

        # Only now use the presentation as an audit of the frozen learned rules.
        roots = {canon(w) for w in fil(g)}
        require(len(roots)==36 and roots<=inferred,"lost an original face")
        def deck_value(w):
            return fold(xor,(masks[abs(x)] for x in w),0)
        require(all(deck_value(w)==0 for w in roots),"invalid deck assignment")
        require(all(deck_value(w)&1 for w in rejected),"invalid exclusion")
        proof = prove(roots,inferred)
        alias = one_extra_equation(roots,rejected)
        six = lone["plan"]["measure"]
        require(tuple(six)==SIX[int(idx)],"six-reading plan changed")
        witness = sign_witness(inputs,calibration,six,roots,rejected)
        require(any({x for x in labels if masks[x]&bit}==set(witness)
                    for bit in (1,2,4,8)),"missing direction is not a deck coordinate")

        q,p = other_tables(g,maps[idx]["backward"],base)
        alt = discover("quaternion",labels,examples=[calibration,q])
        require(alt["relations"]==result["relations"],"second slope disagrees with parity")
        for j,(kind,values,size) in enumerate([("quaternion",q,None),("permutation",p,5)]):
            seen = {str(x):values[str(x)] for x in seeds}
            held = {k:v for k,v in values.items() if k not in seen}
            r = discover(kind,**inputs,size=size,observed=seen,validation=held)
            require(r["relations"]==result["relations"] and r["status"]=="complete",
                    "transfer changed rules or left gaps")
            require(r["predictions"]==held and len(held)==18,"holdout mismatch")
            totals[2+j] += len(held)
        totals[0] += len(inferred)
        totals[1] += len(rejected)
        report[idx] = dict(measure=seeds,faces=sorted(roots),relations=sorted(inferred),
                           unsafe_plan=six, extra_equation=alias, alternate_signs=witness,
                           excluded=sorted(rejected),proof=proof)
    require(totals==[447,14,90,90],"incomplete coverage")
    return report


if __name__=="__main__":
    report = verify()
    if "--export" in sys.argv:
        print(json.dumps(report,indent=2))
    else:
        for i,r in report.items():
            print(i,len(r["relations"]),"relations, excluded",len(r["excluded"]),"measure",r["measure"],
                  "six-reading ambiguity",r["alternate_signs"])
        print("PASS 5 presentations, 447 certified relations, 14 exclusions, 90 quaternion and 90 permutation predictions")
