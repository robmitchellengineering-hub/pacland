"""Finite candidate observation selection; no claim of candidate completeness."""
from collections import defaultdict
from math import log2

def partition(candidates, observe):
    buckets = defaultdict(list)
    for candidate in candidates:
        buckets[observe(candidate)].append(candidate)
    return dict(buckets)

def rank(candidates, channels):
    """channels maps name to (deterministic observation function, positive cost).
    Uniform candidate prior; costs supplied by caller, not inferred.
    """
    candidates = list(candidates)
    n = len(candidates)
    if not n:
        return []
    results = []
    for name, (observe, cost) in channels.items():
        if not cost > 0:
            raise ValueError("positive cost required")
        groups = partition(candidates, observe)
        sizes = [len(g) for g in groups.values()]
        gain = log2(n) - sum(k*log2(k) for k in sizes)/n
        results.append(dict(name=name, gain=gain, cost=cost,
            score=gain/cost, worst_remaining=max(sizes),
            separated_pairs=(n*n-sum(k*k for k in sizes))//2))
    return sorted(results,key=lambda r:(-r["score"],r["worst_remaining"],r["name"]))

def next_observation(candidates, channels):
    ranked = rank(candidates, channels)
    return ranked[0] if ranked and ranked[0]["separated_pairs"] else None

def condition(candidates, observe, observed):
    return [c for c in candidates if observe(c)==observed]

if __name__ == "__main__":
    c=list(range(8))
    channels={"parity":(lambda x:x%2,1),"full":(lambda x:x,4)}
    assert next_observation(c,channels)["name"]=="parity"
    assert condition(c,channels["parity"][0],1)==[1,3,5,7]
    assert next_observation([1,3],{"parity":channels["parity"]}) is None
    assert condition(c,lambda x:x,9)==[]


def plan(candidates, channels, max_states=100000):
    """Exact finite decision tree under uniform prior and supplied costs.
    Budget exhaustion is explicit; no optimality claim on exhaustion.
    Candidate indices preserve duplicates. Costs use caller numeric type.
    """
    from functools import lru_cache
    candidates = list(candidates)
    names = tuple(sorted(channels))
    costs = tuple(channels[n][1] for n in names)
    if any(not c > 0 for c in costs):
        raise ValueError("positive cost required")
    if max_states < 1:
        raise ValueError("positive state budget required")
    tags = tuple(tuple(channels[n][0](c) for c in candidates) for n in names)
    states = 0
    class Budget(Exception):
        pass
    @lru_cache(None)
    def solve(ids, available):
        nonlocal states
        states += 1
        if states > max_states:
            raise Budget()
        if len(ids) <= 1:
            return 0, {"candidates": ids}
        best = None
        for i in available:
            buckets = defaultdict(list)
            for j in ids:
                buckets[tags[i][j]].append(j)
            if len(buckets) <= 1:
                continue
            remaining = tuple(k for k in available if k != i)
            total = costs[i]*len(ids)
            children = {}
            for tag, group in buckets.items():
                cost, tree = solve(tuple(group), remaining)
                if cost is None:
                    break
                total += cost
                if best is not None and total >= best[0]:
                    break
                children[tag] = tree
            else:
                best = total, {"channel": names[i], "children": children}
        return best if best is not None else (None, None)
    try:
        cost, tree = solve(tuple(range(len(candidates))), tuple(range(len(names))))
    except Budget:
        return {"status": "budget_exhausted", "states": states}
    if cost is None:
        groups = partition(range(len(candidates)), lambda j: tuple(t[j] for t in tags))
        return {"status": "indistinguishable", "fibers": [g for g in groups.values() if len(g)>1], "states": states}
    return {"status": "optimal", "total_cost": cost, "mean_cost": cost/len(candidates) if candidates else 0, "tree": tree, "states": states}
