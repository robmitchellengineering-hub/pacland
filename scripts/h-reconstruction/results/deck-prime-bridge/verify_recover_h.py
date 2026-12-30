"""Seven-generator certificate, withheld image checks and fault injections."""
from itertools import combinations
import json
from random import Random
from pathlib import Path

from discover import fil, tree
from flat_holonomy import G, conjugate, family, multiply, primitive, reconstruct, word
from recover_h import PRESENTATIONS, SEEDS, plan, recover, schedule


def require(condition, message):
    if not condition:
        raise ArithmeticError(message)


def binary_rank(rows):
    pivots = {}
    for w in rows:
        x = 0
        for a in w:
            x ^= 1<<abs(a)
        while x:
            b = x & -x
            if b not in pivots:
                pivots[b] = x
                break
            x ^= pivots[b]
    return len(pivots)


def generation():
    for i,g in PRESENTATIONS.items():
        rows = fil(g)
        require(len(rows)==36 and len(g["generators"])==25,"changed presentation")
        require(binary_rank(rows)==18,"binary lower bound")
        require(binary_rank(rows+[[x] for x in SEEDS])==25,"seed rank")
        known = set(SEEDS)
        for x,j,recipe in schedule(i):
            face = rows[j-1]
            require(x not in known and all(abs(v) in known for v in recipe),"dependency")
            # Check g^-1 times its recipe is a cyclic relator up to inversion.
            witness = [-x]+list(recipe)
            reverse = [-a for a in reversed(face)]
            require(any(witness==v[k:]+v[:k] for v in (face,reverse)
                        for k in range(len(v))),"word certificate")
            known.add(x)
        require(known==set(g["generators"]),"missing label")


def distance(mode, minimum):
    # Include the output of each check as its own coordinate.
    layout = plan(mode)
    rows = [[str(x) for x in w]+[key] for key,w in layout.items() if key.startswith("check")]
    pairs = 0
    for n in range(1,minimum):
        for diff in combinations(layout,n):
            support = set(diff)
            if any(len(set(row)&support)==1 for row in rows):
                continue
            # In a triple with no singleton, two adjacent factors are shared
            # in the same order. Equality on the pair forces the third value.
            require(n==3 and all(x.isdecimal() for x in diff),"bad check support")
            valid = False
            for triple in rows:
                if not support.issubset(triple):
                    continue
                for a,b in zip(triple,triple[1:]):
                    if {a,b}<=support and any(set(pair)&support=={a,b}
                            and (a,b) in zip(pair,pair[1:]) for pair in rows):
                        valid = True
            require(valid,"insufficient ordered-pair check")
            pairs += 1
    require(pairs==(7 if mode=="guarded" else 0),"unexpected special triples")


def sample(values,mode):
    # Independent full quaternion product, with normalization only at the end.
    return {k:primitive(word(values,w)) for k,w in plan(mode).items()}


def check_archive():
    archive = json.loads(Path(__file__).with_name("flat_holonomy.json").read_text())["images"]
    reference = {int(i):{int(g):tuple(q) for g,q in v.items()} for i,v in archive.items()}
    require(set(reference)==set(PRESENTATIONS),"missing marking")
    compared = corrected = detected = doubles = 0
    for i,v in reference.items():
        # The prediction function receives exactly seven numerators. No held-out
        # value participates in inference, path selection or error correction.
        r = recover(i,readings={str(g):v[g] for g in SEEDS},all_images=True)
        require(r["status"]=="recovered" and r["relators_checked"]==180,"recovery failed")
        for j,table in reference.items():
            for g,q in table.items():
                if j==i and g in SEEDS:
                    continue
                require(r["images"][j][g]==q,"archived mismatch")
                compared += 1
        for mode in ("detect","correct","guarded"):
            clean = sample(v,mode)
            for k,q in clean.items():
                # A noncentral perturbation, deliberately not a simple sign flip.
                bad = dict(clean)
                bad[k] = primitive(multiply(q,(1,1,2,-1)))
                result = recover(i,mode,bad)
                if mode=="detect":
                    require(result["status"]=="inconsistent","missed error")
                    detected += 1
                else:
                    require(result["status"]=="corrected" and result["correction"]["key"]==k
                            and result["images"][i]==v,"single correction failed")
                    corrected += 1
            if mode=="guarded":
                for a,b in combinations(clean,2):
                    bad = dict(clean)
                    bad[a] = tuple(-x for x in clean[a])
                    bad[b] = primitive(multiply(clean[b],(3,1,-1,2)))
                    require(recover(i,mode,bad)["status"]=="inconsistent","missed double")
                    doubles += 1
    require((compared,detected,corrected,doubles)==(590,40,115,330),"coverage mismatch")


def fresh_cases():
    # Construct active tests from raw edge products at other parameter values.
    axes,_ = reconstruct()
    for slope,rotation in ((3,(1,3,2,1)),(-2,(2,-5,3,1)),(7,(4,1,-3,2))):
        raw = family(axes,slope)
        expected = {g:primitive(multiply(multiply(rotation,word(raw,w)),conjugate(rotation)))
                    for g,w in tree(G).items()}
        readings = {str(x):expected[x] for x in SEEDS}
        images = recover(readings=readings)["images"][0]
        for g,q in expected.items():
            require(primitive(word(images,[g]))==q,"rotated family mismatch")


def rotated_faults():
    # Seed retained from a separate run after the layouts were fixed.
    from gate_signs import BITS, lifts
    rng = Random(14500734749136272365)
    axes,_ = reconstruct()
    choices = lifts(False)
    for _ in range(40):
        raw = family(axes,rng.randrange(4,100))
        h = tuple(rng.randint(1,400) for _ in range(4))
        twist = rng.choice(choices)
        expected = {}
        for g,w in tree(G).items():
            if g>0:
                q = primitive(multiply(multiply(h,word(raw,w)),conjugate(h)))
                expected[g] = tuple(-x for x in q) if BITS[g]&twist else q
        readings = sample(expected,"guarded")
        bad = rng.choice(list(readings))
        readings[bad] = primitive(multiply(readings[bad],(1,3,-4,5)))
        r = recover(mode="guarded",readings=readings)
        require(r["status"]=="corrected" and r["correction"]["key"]==bad
                and r["images"][0]==expected,"rotated sign-twisted repair failed")


def main():
    generation()
    for mode,d in (("detect",2),("correct",3),("guarded",4)):
        distance(mode,d)
    check_archive()
    fresh_cases()
    rotated_faults()
    print("PASS 40 rotated, sign-twisted synthetic repairs")
    print("PASS 5 schedules, 590 withheld comparisons, 3 rotated cases, 40 single detections, 115 corrections, 330 double detections")


if __name__=="__main__":
    main()
