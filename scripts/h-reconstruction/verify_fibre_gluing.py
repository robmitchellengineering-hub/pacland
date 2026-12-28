"""Source integral deck action replay and independent finite gluing controls."""
import hashlib,json
from collections import defaultdict
from itertools import combinations,product
from pathlib import Path
import sys

ROOT=Path(__file__).resolve().parents[2]
sys.path.insert(0,str(ROOT/"src"))
from pacland.h_fibre_gluing import deck_demo_payload,observe_fibres
from pacland.h_constraint_compiler import compile_finite_fibres
from pacland.h_active_measurement import recommend_fibre_measurements
from pacland.h_tools import run
from pacland.h_observe import discover_structure

SOURCE=ROOT/"docs/research/H-INFINITY-DECK-INTEGRAL-ACTIONS.json"
ARCHIVE=ROOT/"docs/research/prime-observations/fibre-gluing.json"


def check(ok,why):
    if not ok:raise ValueError(why)


def rank_rows(raw):
    """Independent row elimination, rather than source bit-packed columns."""
    a=[[x%2 for x in r] for r in raw]
    i=0
    for j in range(len(a[0])):
        pivot=next((k for k in range(i,len(a)) if a[k][j]),None)
        if pivot is None:continue
        a[i],a[pivot]=a[pivot],a[i]
        for k in range(i+1,len(a)):
            if a[k][j]:a[k]=[u^v for u,v in zip(a[k],a[i])]
        i+=1
    return i


def source_controls():
    obj=json.loads(SOURCE.read_text())
    A=obj["actions"]
    check(len(A)==16 and all(len(m)==35 and all(len(r)==35 and all(type(x)==str and str(int(x))==x for x in r)
          for r in m) for m in A),"invalid source format")
    A=[[[int(x) for x in r] for r in m] for m in A]
    check(A[0]==[[int(i==j) for j in range(35)] for i in range(35)],"bad source identity")
    # Full integer group law, not just binary reductions.
    sparse=[[[ (j,x) for j,x in enumerate(r) if x] for r in m] for m in A]
    for x,y in product(range(16),repeat=2):
        ab=[[sum(a*A[y][j][k] for j,a in r) for k in range(35)] for r in sparse[x]]
        check(ab==A[x^y],"integral group product mismatch")
    anchors=[0,1,2,4,8]
    obs=[[rank_rows([[a-b for a,b in zip(r,s)] for r,s in zip(A[d],A[i])])
          for i in anchors] for d in range(16)]
    b=SOURCE.read_bytes()
    sha=hashlib.sha1(("blob %d\0"%len(b)).encode()+b).hexdigest()
    check(sha=="ee5acdb250bf5822d31fc89c07579bbf93a56cfc","source blob changed")
    return A,obs,sha


def independent(payload,selected):
    """Brute force coordinate products within directly read tag groups."""
    vs=payload["variables"]
    ix=[tuple(vs.index(v) for v in s) for s in payload["scopes"]]
    groups=defaultdict(set)
    identities=defaultdict(list)
    genuine=set()
    for key,c in payload["candidates"].items():
        row=tuple(c["observations"][v] for v in vs)
        label=tuple(c["probes"][p] for p in selected)
        groups[label].add(row)
        genuine.add(row)
        identities[row,label].append(key)
    accepted=set()
    labelled_extra=0
    for group in groups.values():
        tables=[{tuple(row[i] for i in s) for row in group} for s in ix]
        for row in product(*(set(col) for col in zip(*group))):
            if all(tuple(row[i] for i in s) in t for s,t in zip(ix,tables)):
                accepted.add(row)
                labelled_extra+=row not in group
    check(genuine<=accepted,"genuine row lost")
    return accepted-genuine,[x for x in identities.values() if len(x)>1],labelled_extra


def replay():
    A,obs,sha=source_controls()
    results=[]
    for ar,extra,cost in ((2,10,2),(3,10,1),(4,1,1)):
        p=deck_demo_payload(arity=ar)
        for d,c in enumerate(p["candidates"].values()):
            check(list(c["observations"].values())==obs[d],"rank observation mismatch")
            check(all(c["probes"][f"entry_{i:02d}_{j:02d}"]==A[d][i][j]%2
                      for i,j in product(range(35),repeat=2)),"raw entry mismatch")
        r=observe_fibres(**p)
        check(r["status"]=="optimal" and r["genuine"]==12 and r["unlabelled_extra"]==extra
              and r["total_cost"]==cost and r["remaining_extra"]==0,"deck optimum changed")
        f,amb,tagged=independent(p,r["selected_probes"])
        check(not f and tagged==0 and len(amb)==len(r["remaining_ambiguities"]),"independent join mismatch")
        f0,_,_=independent(p,[])
        check(len(f0)==extra,"untagged count mismatch")
        results.append(r)
    p4=deck_demo_payload(arity=4)
    p4["candidates"]={k:{**v,"probes":{}} for k,v in p4["candidates"].items()}
    source_obstruction=observe_fibres(**p4)
    check(source_obstruction["remaining_extra"]==1 and
          list(source_obstruction["example_extra"]["observations"].values())==[10,16,16,16,16],
          "explicit proper-facet deck obstruction changed")
    # All 1225 raw binary entries, independent direct tag joins. No one-bit repair.
    p=deck_demo_payload(arity=2)
    best=min(len(independent(p,[name])[0]) for name in p["candidates"]["deck_00"]["probes"])
    check(best==2,"one-bit bound changed")
    p["identify"]=True
    exact=observe_fibres(**p)
    f,amb,tagged=independent(p,exact["selected_probes"])
    check(exact["status"]=="optimal" and exact["total_cost"]==3 and not f and not amb and tagged==0,
          "deck identification check failed")
    check(max(map(len,independent(p,[])[1]))==5,"two-bit counting obstruction changed")
    # Actual compiler and active-measurement interfaces; CLI/router agree.
    check(run("deck-gluing",{"arity":2,"identify":True})==exact,"deck dispatch mismatch")
    # Unequal scopes and nonuniform costs: compare with exhaustive subset search.
    mvars=["a","b","c","d"]
    mc={}
    for a,b,c in product((0,1),repeat=3):
        d=a^b^c
        mc[f"{a}{b}{c}"]=dict(observations=dict(zip(mvars,(a,b,c,d))),
                          probes={"a":a,"b":b,"all":(a,b,c,d),"constant":0})
    mixed=dict(variables=mvars,candidates=mc,scopes=[["a","b","c"],["b","c","d"],["a","d"]])
    costs={"a":2,"b":2,"all":7,"constant":1}
    mixed["costs"]=costs
    mixed["identify"]=True
    r=observe_fibres(**mixed)
    possible=[]
    names=list(costs)
    for n in range(len(names)+1):
        for ss in combinations(names,n):
            f,amb,tagged=independent(mixed,ss)
            if not f and not amb and tagged==0:possible.append(sum(costs[x] for x in ss))
    check(possible and r["status"]=="optimal" and r["total_cost"]==min(possible),
          "weighted mixed-scope minimum mismatch")
    check(discover_structure({"type":"finite_fibres","data":mixed})["result"]==r
          and run("fibre-gluing",mixed)==r,"unified discovery route mismatch")
    # Insufficient bank, finite-budget and existing-base control.
    bad={**mixed,"candidates":{k:{**v,"probes":{"constant":0}} for k,v in mc.items()},
         "costs":{}}
    q=observe_fibres(**bad)
    check(q["status"]=="insufficient_probe_bank" and q["example_extra"] is not None,
          "unobservable obstruction misclassified")
    model=compile_finite_fibres(p["variables"],p["candidates"],p["scopes"])
    partial=recommend_fibre_measurements(model,identify=True,state_limit=1)
    check(partial["status"]=="feasible_not_certified_optimal" and partial["remaining_extra"]==0,
          "budget exhaustion mislabeled")
    known=recommend_fibre_measurements(model,base_probes=exact["selected_probes"],identify=True)
    check(known["status"]=="optimal" and known["total_cost"]==0,"base probe handling changed")
    # A refining label can make a globally genuine row false under that label.
    # Full binary cube initially glues; a parity bit retained on pairs creates
    # four false rows in each of its two label classes.
    cube={f"{a}{b}{c}":dict(observations=dict(a=a,b=b,c=c),probes={"parity":a^b^c})
          for a,b,c in product((0,1),repeat=3)}
    cube_payload=dict(variables=["a","b","c"],candidates=cube,
                      scopes=[["a","b"],["a","c"],["b","c"]],base_probes=["parity"])
    labelled_wall=observe_fibres(**cube_payload)
    check(labelled_wall["status"]=="insufficient_probe_bank" and labelled_wall["remaining_extra"]==0
          and labelled_wall["remaining_labelled_extra"]==8
          and independent(cube_payload,["parity"])[2]==8,"false label control failed")
    # Reuse new arbitrary scope compiler on previous prime experiment.
    from pacland.h_primes import joint
    from pacland.h_primes.compatibility import primitive,projective_label
    from pacland.h_primes.twins import project
    ps=(17,19,23)
    n,_=joint.minimum(ps)
    pc={}
    for idx,v in enumerate(joint.directions(n)):
        row=tuple(project(v,p) for p in ps)
        if None in row:continue
        pc[str(idx)]=dict(observations=dict(zip(("p","q","r"),row)),
                          probes={f"mod{m}":projective_label(primitive(v),m) for m in (2,3,5,7)})
    prime_payload=dict(variables=["p","q","r"],candidates=pc,scopes=[["p","q"],["p","r"],["q","r"]])
    pr=observe_fibres(**prime_payload)
    # Use previous exact direction-label engine as independent replay (not raw products
    # over modular point tuples, which are hashable but not scalar).
    check(pr["genuine"]==240 and pr["unlabelled_extra"]==432 and pr["total_cost"]==1
          and pr["remaining_extra"]==0,"prime transfer disagreement")
    mods=[int(s[3:]) for s in pr["selected_probes"]]
    check(joint.retained_directions(ps,n,mods)["extra"]==0,"prime independent replay mismatch")
    return dict(source_blob=sha,deck_gluing=results,deck_identification=exact,
                best_single_entry_false=best,rank_profiles=obs,source_obstruction=source_obstruction,mixed_scope=r,
                insufficient_bank=q,budget_control=partial,labelled_wall=labelled_wall,prime_transfer=pr)


if __name__=="__main__":
    data=replay()
    if "--generate" in sys.argv:
        ARCHIVE.write_text(json.dumps(data,indent=2)+"\n")
    check(json.loads(json.dumps(data))==json.loads(ARCHIVE.read_text()),"archive mismatch")
    print("PASS finite fibre gluing: integral deck rank profiles repaired with 2 bits, all 16 identified with 3; prime and mixed-scope controls")
