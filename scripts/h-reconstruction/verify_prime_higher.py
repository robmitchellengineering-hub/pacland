"""Independent higher-order gluing controls; exact integer certificates."""
import json
from collections import defaultdict
from itertools import combinations, product
from math import gcd
from pathlib import Path
from random import Random
import sys

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0,str(ROOT/"src"))
from pacland.h_primes import higher_compatibility as h, run
from pacland.h_primes.compatibility import cross, projective_label
from pacland.h_primes.twins import project

ARCHIVE=ROOT/"docs/research/prime-observations/higher.json"


def check(ok, why):
    if not ok:
        raise ValueError(why)


def all_minors(witnesses):
    return gcd(*(x for u,v in combinations(witnesses,2) for x in cross(u,v)))


def check_dp():
    rng=Random(29)
    for _ in range(100):
        fibres=[]
        for _ in range(5):
            f=set()
            while len(f)<3:
                v=tuple(rng.randrange(-4,5) for _ in range(3))
                if gcd(*v)==1:
                    f.add(v)
            fibres.append(f)
        for base in (1,2,3,6):
            raw={all_minors(vs) for vs in product(*fibres)}
            raw={d for d in raw if d%base==0}
            got=h.witness_divisors(fibres,base)
            # Compare maximal elements by a separately expressed criterion.
            expect={d for d in raw if not any(e!=d and (d!=0 and e%d==0) for e in raw)}
            check(got==expect,"anchor gcd or antichain lost an obstruction")
    # Deliberate shared witness (all D=0 possible) and mixed prime-power factors.
    a=(1,2,3)
    check(h.witness_divisors([{a,(1,0,0)},{a},{a,(0,1,0)}],15)=={0},
          "common-lift control failed")


def facet_join(rows,k):
    """Join the two complementary facets then check all other facets.
    Independent of the engine's recursive prefix-constraint algorithm."""
    tables=[{r[:i]+r[i+1:] for r in rows} for i in range(k)]
    left=defaultdict(set)
    right=defaultdict(set)
    for r in rows:
        left[r[2:]].add(r[0])
        right[r[2:]].add(r[1])
    accepted=set()
    for tail in left:
        for a,b in product(left[tail],right[tail]):
            row=(a,b)+tail
            if all(row[:i]+row[i+1:] in tables[i] for i in range(k)):
                accepted.add(row)
    return accepted-set(rows)


def cartesian_tagged(rows,k,arity,m):
    """Direct CRT grouping and exhaustive coordinate-product membership."""
    groups=defaultdict(set)
    for row,us in rows.items():
        for u in us:
            groups[projective_label(u,m)].add(row)
    ix=list(combinations(range(k),arity))
    false=set()
    for group in groups.values():
        tabs=[{tuple(r[i] for i in ind) for r in group} for ind in ix]
        # Independent relational join: start with disjoint scope blocks,
        # rather than the engine's sequential prefix pruning. Every valid
        # candidate must restrict to a real row on each such block.
        blocks=[{r[i:i+arity] for r in group} for i in range(0,k,arity)]
        for parts in product(*blocks):
            row=sum(parts,())
            if row not in rows and all(tuple(row[i] for i in ind) in t for ind,t in zip(ix,tabs)):
                false.add(row)
    return false


def replay():
    check_dp()
    windows=[
        [3,5,7,11],[5,7,11,13],[7,11,13,17],[11,13,17,19],
        [13,17,19,23],[17,19,23,29],[19,23,29,31],[23,29,31,37],
        [3,5,7,11,13],[5,7,11,13,17],[7,11,13,17,19],[11,13,17,19,23],
        [3,5,7,11,13,17],[5,7,11,13,17,19],
    ]
    reports=[]
    repairs=[]
    for ps in windows:
        k=len(ps)
        report=h.hierarchy(ps)
        reports.append(report)
        n,rows=h.lifts(ps)
        check(n==report["squared_norm"] and len(rows)==report["genuine"],"shell mismatch")
        final=facet_join(rows,k)
        check(len(final)==report["levels"][-1]["extra"],"independent facet join mismatch")
        for level in report["levels"]:
            example=level["example"]
            if example is None:
                check(level["extra"]==0,"missing counterexample")
                continue
            check(example not in rows,"false tuple actually genuine")
            # Every listed proper projection is carried by a genuine common-shell lift.
            for wit in level["witnesses"]:
                u,ix=wit["primitive_lift"],wit["indices"]
                r=tuple(project(u,p) for p in ps)
                check(r in rows and u in rows[r] and all(r[i]==example[i] for i in ix),
                      "invalid local witness")
        direct=cartesian_tagged(rows,k,2,45)
        check(direct==h.extras(rows,k,2,45),"independent mod-45 join mismatch")
        if direct:
            d=h.analyse(ps,2,45)
            check(d["base_extra"]==len(direct),"false count inconsistent")
            check(d["chosen_modulus"]==135 and not cartesian_tagged(rows,k,2,135),
                  "adaptive repair failed")
            for rejected in d["rejected"]:
                f=cartesian_tagged(rows,k,2,rejected["modulus"])
                check(len(f)==rejected["extra"] and rejected["example"] in f,
                      "minimality failure")
            repairs.append(d)
    check([(r["primes"],r["base_extra"]) for r in repairs]==[
          ([23,29,31,37],24),([3,5,7,11,13,17],624),([5,7,11,13,17,19],720)],
          "unexpected mod-45 failures")
    check(reports[1]["levels"][-1]["extra"]==24 and reports[11]["levels"][-1]["extra"]==48,
          "proper maximal projection counterexamples changed")
    high=[h.analyse([5,7,11,13],3,1),h.analyse([11,13,17,19,23],4,1)]
    check([d["chosen_modulus"] for d in high]==[2,3],"minimal proper-facet repairs changed")
    for d in high:
        ps=d["primes"]
        _,rows=h.lifts(ps)
        check(not cartesian_tagged(rows,len(ps),d["arity"],d["chosen_modulus"]),
              "independent proper-facet repair failed")
    # General bounded-norm guarantee, independently inspect returned tree weights.
    ps=[5,7,11,13]
    scopes=list(combinations(range(4),3))
    guaranteed=h.overlap_certificate(ps,scopes,997,5000)
    check(guaranteed["guaranteed"] and len(guaranteed["tree"])==len(scopes)-1,
          "scope-tree guarantee failed")
    check(not h.overlap_certificate(ps,scopes,1,5000)["guaranteed"],"weak bound promoted")
    check(run("prime-higher",{"primes":[23,29,31,37],"arity":2,"base_modulus":45})==repairs[0],
          "dispatcher mismatch")
    return dict(hierarchies=reports,mod45_repairs=repairs,maximal_projection_repairs=high)


if __name__=="__main__":
    results=replay()
    if "--generate" in sys.argv:
        ARCHIVE.write_text(json.dumps(results,indent=2)+"\n")
    check(json.loads(json.dumps(results))==json.loads(ARCHIVE.read_text()),"archive mismatch")
    print("PASS higher compatibility: 4/5/6-prime obstructions, adaptive 135, antichain and joins replayed")
