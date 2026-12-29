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
