"""Exact finite-scope gluing and costed active measurement, independent of primes.

Complete source candidates are assumptions/input. Retained probe labels are
observations to be collected from generating candidates, not invented readings.
"""
from collections import defaultdict
from dataclasses import dataclass
from heapq import heappush, heappop


def freeze(x):
    if type(x) in (int,str):
        return x
    if isinstance(x,(list,tuple)):
        return tuple(map(freeze,x))
    raise ValueError("observations must be exact integers, strings or arrays")


def partition(values):
    groups=defaultdict(int)
    for i,v in enumerate(values):
        groups[freeze(v)] |= 1<<i
    return tuple(sorted(groups.values()))


def refine(a,b):
    return tuple(sorted(x&y for x in a for y in b if x&y))


@dataclass
class FibreModel:
    variables: tuple
    ids: tuple
    rows: tuple
    scopes: tuple
    probes: dict
    genuine: dict
    false: dict
    fibres: dict

    def residual(self, blocks):
        return tuple(row for row,fibres in self.false.items()
                     if any(all(block&f for f in fibres) for block in blocks))

    def labelled_residual(self, blocks):
        # A globally genuine row may still be false under a particular label.
        return tuple((row,block) for row,fs in self.fibres.items() for block in blocks
                     if not block&self.genuine.get(row,0) and all(block&f for f in fs))

    def ambiguities(self, blocks):
        return tuple((row,block&f) for row,f in self.genuine.items()
                     for block in blocks if (block&f).bit_count()>1)


def compile_model(variables,candidates,scopes,candidate_limit=100000):
    """Join arbitrary covering scopes on supplied finite observations."""
    if (not isinstance(variables,(tuple,list)) or not variables
            or any(type(v)!=str or not v for v in variables)
            or len(set(variables))!=len(variables)):
        raise ValueError("provide distinct named observation variables")
    if not isinstance(candidates,dict) or not candidates or len(candidates)>256:
        raise ValueError("provide 1 to 256 named finite candidates")
    if type(candidate_limit) is not int or not 1<=candidate_limit<=1000000:
        raise ValueError("invalid join candidate limit")
    if any(type(c)!=str or not c for c in candidates):
        raise ValueError("candidate ids must be nonempty strings")
    ids=tuple(sorted(candidates))
    rows=[]
    all_values=set(variables)
    for c in ids:
        if not isinstance(candidates[c],dict):
            raise ValueError("each candidate needs observations and optional probes")
        obs=candidates[c].get("observations")
        if not isinstance(obs,dict) or set(obs)!=all_values:
            raise ValueError("candidate observation names must match variables")
        rows.append(tuple(freeze(obs[v]) for v in variables))
    if not isinstance(scopes,(tuple,list)) or not scopes:
        raise ValueError("provide nonempty covering scopes")
    indices=[]
    for scope in scopes:
        if (not isinstance(scope,(tuple,list)) or not scope
                or any(type(v)!=str or v not in all_values for v in scope)
                or len(set(scope))!=len(scope)):
            raise ValueError("scope names must be distinct known variables")
        ix=tuple(sorted(variables.index(v) for v in scope))
        if ix in indices:
            raise ValueError("duplicate scope")
        indices.append(ix)
    if set().union(*map(set,indices))!=set(range(len(variables))):
        raise ValueError("scopes must cover all observation variables")
    tables=[]
    for ix in indices:
        table=defaultdict(int)
        for d,row in enumerate(rows):
            table[tuple(row[i] for i in ix)] |= 1<<d
        tables.append(table)
    genuine=defaultdict(int)
    for d,row in enumerate(rows):
        genuine[row] |= 1<<d
    # Prefix extend on each scope independently, including unequal scope sizes.
    levels=[[] for _ in variables]
    for ix,tab in zip(indices,tables):
        for k,i in enumerate(ix):
            prefix=defaultdict(set)
            for value in tab:
                prefix[value[:k]].add(value[k])
            levels[i].append((ix[:k],prefix))
    false={}
    fibres={}
    count=0
    def visit(prefix):
        nonlocal count
        i=len(prefix)
        if i==len(variables):
            count+=1
            if count>candidate_limit:
                raise ValueError("finite join exceeds candidate limit; narrow input")
            fs=tuple(tab[tuple(prefix[j] for j in ix)] for ix,tab in zip(indices,tables))
            fibres[prefix]=fs
            if prefix not in genuine:
                false[prefix]=fs
            return
        options=None
        for prev,tab in levels[i]:
            values=tab.get(tuple(prefix[j] for j in prev),set())
            options=values if options is None else options&values
            if not options:
                return
        for value in sorted(options,key=repr):
            visit(prefix+(value,))
    visit(())
    probe_maps=[candidates[c].get("probes",{}) for c in ids]
    if any(not isinstance(p,dict) for p in probe_maps):
        raise ValueError("probes must be named prediction tables")
    names=set(probe_maps[0])
    if any(set(p)!=names for p in probe_maps) or any(type(n)!=str or not n for n in names):
        raise ValueError("candidate probe names must agree")
    probes={name:partition([p[name] for p in probe_maps]) for name in sorted(names)}
    return FibreModel(tuple(variables),ids,tuple(rows),tuple(indices),probes,dict(genuine),false,fibres)


def plan(model,costs=None,base_probes=(),identify=False,state_limit=100000):
    """Exact minimum total positive integer cost in named probe bank.

    The state is the partition of source candidates by retained labels.
    Shortest-path search quotients equivalent measurement sets. Budget
    exhaustion and bank insufficiency are distinct from achieved optimality.
    """
    if costs is None:costs={}
    if (not isinstance(costs,dict) or not costs.keys()<=model.probes.keys()
            or any(type(v)!=int or v<=0 for v in costs.values())):
        raise ValueError("costs must be positive integers for known probes")
    if (not isinstance(base_probes,(list,tuple)) or any(n not in model.probes for n in base_probes)
            or len(set(base_probes))!=len(base_probes)):
        raise ValueError("base probes must be distinct known probes")
    if type(identify)!=bool or type(state_limit)!=int or not 1<=state_limit<=1000000:
        raise ValueError("invalid objective or state limit")
    full=(1<<len(model.ids))-1
    start=(full,)
    for p in base_probes:
        start=refine(start,model.probes[p])
    # Equal partitions have equal effects at every later step. Keep cheapest.
    bank={}
    for name,part in model.probes.items():
        if name in base_probes or refine(start,part)==start:
            continue
        entry=(costs.get(name,1),name)
        if part not in bank or entry<bank[part]:
            bank[part]=entry
    moves=sorted((cost,name,part) for part,(cost,name) in bank.items())
    def score(part):
        return (len(model.residual(part)),len(model.labelled_residual(part)),
                len(model.ambiguities(part)) if identify else 0)
    def solved(part):
        return score(part)==(0,0,0)
    def names(mask):
        return [c for i,c in enumerate(model.ids) if mask>>i&1]
    def witness(row,common):
        fs=model.fibres[row]
        return dict(observations=dict(zip(model.variables,row)),
                    common_label_candidate_ids=names(common),
                    fibres=[dict(scope=[model.variables[i] for i in ix],candidate_ids=names(f&common))
                            for ix,f in zip(model.scopes,fs)])
    def summary(status,part,chosen,cost,visited):
        false=model.residual(part)
        labelled=model.labelled_residual(part)
        return dict(status=status,optimal=status=="optimal",objective="gluing+identification" if identify else "gluing",
                    candidates=len(model.ids),genuine=len(model.genuine),unlabelled_extra=len(model.false),
                    base_extra=len(model.residual(start)),remaining_extra=len(false),
                    base_labelled_extra=len(model.labelled_residual(start)),
                    remaining_labelled_extra=len(labelled),
                    selected_probes=list(chosen),total_cost=cost,
                    effective_probe_partitions=len(moves),explored_states=visited,
                    remaining_ambiguities=[dict(observations=dict(zip(model.variables,row)),candidate_ids=names(f))
                                           for row,f in model.ambiguities(part)],
                    example_extra=witness(false[0],next(b for b in part if all(b&f for f in model.false[false[0]]))) if false else None,
                    example_labelled_extra=witness(*labelled[0]) if labelled else None,
                    scope="Complete only in supplied finite candidate universe and probe bank; "
                          "retain measured labels on each generating observation scope.")
    if solved(start):
        return summary("optimal",start,(),0,1)
    finest=start
    for _,_,part in moves:
        finest=refine(finest,part)
    # These two obstructions are monotone under refinement. Labelled extras
    # alone need not be: a finer partition may create a false label on a row
    # that was genuine at a coarser label. Do not prune on that basis.
    if model.residual(finest) or (identify and model.ambiguities(finest)):
        out=summary("insufficient_probe_bank",finest,tuple(n for _,n,_ in moves),
                    sum(c for c,_,_ in moves),1)
        out["bank_limit_note"]="Remaining obstructions survive even all available probes."
        return out
    # Find a feasible incumbent by greedy refinement. This is only an upper bound;
    # Dijkstra below certifies optimum or reports state-limit uncertainty.
    cur=start
    chosen=[]
    cost=0
    while not solved(cur):
        options=[]
        for c,n,p in moves:
            q=refine(cur,p)
            if q!=cur:
                options.append((score(q),c,n,q))
        if not options:break
        _,c,n,cur=min(options)
        chosen.append(n)
        cost+=c
    best=(cost,tuple(chosen),cur) if solved(cur) else None
    def limited(visited):
        if best is not None:
            return summary("feasible_not_certified_optimal",best[2],best[1],best[0],visited)
        return summary("unresolved_state_limit",start,(),0,visited)
    # Nonnegative edge lengths; only paths strictly below an incumbent matter.
    heap=[(0,(),start)]
    distance={start:0}
    visited=0
    while heap:
        cost,chosen,part=heappop(heap)
        if cost!=distance.get(part):continue
        if best is not None and cost>=best[0]:break
        visited+=1
        if visited>state_limit:
            return limited(visited)
        for c,n,p in moves:
            new_cost=cost+c
            if best is not None and new_cost>=best[0]:continue
            q=refine(part,p)
            if q==part or new_cost>=distance.get(q,float("inf")):continue
            new_chosen=chosen+(n,)
            if solved(q):
                best=(new_cost,new_chosen,q)
            else:
                distance[q]=new_cost
                if len(distance)>state_limit:
                    return limited(visited)
                heappush(heap,(new_cost,new_chosen,q))
    if best is None:
        out=summary("insufficient_probe_bank",finest,tuple(n for _,n,_ in moves),
                    sum(c for c,_,_ in moves),visited)
        out["bank_limit_note"]="All reachable measurement partitions exhausted without a solution."
        return out
    return summary("optimal",best[2],best[1],best[0],visited)


def deck_demo_payload(path=None,arity=2,identify=False):
    """Source: stored 16 integral actions on the actual rank-35 deck module."""
    import json
    from pathlib import Path
    from itertools import combinations
    if type(arity)!=int or not 2<=arity<=4:
        raise ValueError("deck projection arity must be 2, 3 or 4")
    from .h_primes.conics import rank2
    if path is None:
        path=Path(__file__).resolve().parents[2]/"docs/research/H-INFINITY-DECK-INTEGRAL-ACTIONS.json"
    matrices=json.loads(Path(path).read_text())["actions"]
    if len(matrices)!=16 or any(len(m)!=35 or any(len(row)!=35 for row in m) for m in matrices):
        raise ValueError("unexpected source action dimensions")
    A=[[sum((int(row[j])%2)<<i for i,row in enumerate(m)) for j in range(35)] for m in matrices]
    anchors=[0]+[d for d in range(1,16) if rank2([x^y for x,y in zip(A[0],A[d])])==10]
    if len(anchors)!=5:
        raise ValueError("source no longer has four low-rank deck generators")
    variables=[f"rank_difference_{d}" for d in anchors]
    candidates={}
    for d,a in enumerate(A):
        obs=dict(zip(variables,[rank2([x^y for x,y in zip(a,A[i])]) for i in anchors]))
        probes={f"entry_{i:02d}_{j:02d}":(a[j]>>i)&1 for i in range(35) for j in range(35)}
        candidates[f"deck_{d:02d}"]=dict(observations=obs,probes=probes)
    return dict(variables=variables,candidates=candidates,scopes=list(combinations(variables,arity)),identify=identify)



def observe_fibres(variables,candidates,scopes,costs=None,base_probes=(),identify=False,
                   candidate_limit=100000,state_limit=100000):
    """Public compiler + active measurement workflow shared by Sextant routes."""
    from .h_constraint_compiler import compile_finite_fibres
    from .h_active_measurement import recommend_fibre_measurements
    model=compile_finite_fibres(variables,candidates,scopes,candidate_limit)
    return recommend_fibre_measurements(model,costs,base_probes,identify,state_limit)
