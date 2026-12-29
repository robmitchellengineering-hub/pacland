"""Exact finite observations in PACLAND's marked rotation lattice."""
from math import prod
from . import conics, edge_pairs, joint, twins

DEMOS = {
    "prime-orbits": {"p": 19},
    "prime-pair": {"p": 17, "q": 19},
    "prime-triple": {"primes": [17, 19, 23]},
    "prime-tags": {},
    "prime-compatibility": {"primes": [29, 31, 37], "base_modulus": 15},
    "prime-higher": {"primes": [23, 29, 31, 37], "arity": 2, "base_modulus": 45},
    "prime-hierarchy": {"primes": [11, 13, 17, 19, 23]},
    "prime23": {"pairs": [
        [[1,20,6],[1,6,20]], [[1,6,20],[1,4,12]], [[1,4,12],[1,15,2]]
    ]},
}


def validate(p):
    if type(p) is not int or not 3 <= p <= 100003 or not twins.prime(p):
        raise ValueError("expected an odd prime from 3 through 100003")


def orbits(p):
    validate(p)
    hist, axes, body = conics.measure(p)
    out = dict(p=p, residue=p % 24, family=conics.labels(p), points=p+1,
               orbits=dict(sorted(hist.items())), edge_axes=axes, body_axes=body)
    if axes:
        ranks, _ = conics.binary()
        out["binary_matches"] = len(conics.alignments(ranks, conics.ranks3(axes, p)))
        if body:
            out["cross_product"] = conics.bridge(body, axes, p, ranks)
    return out


def pair(p, q):
    validate(p)
    validate(q)
    if not p < q < 2*p:
        raise ValueError("expected p < q < 2p")
    edges = twins.scan_direct(p, q)
    count = twins.record(p, q, edges)
    out = dict(p=p, q=q, gap=q-p, face_vertex_norm=p*q, cube_edges=count,
               incidence=sorted(edges), cube_parameters=twins.prediction(p,q))
    if q-p == 2:
        out["twin_minimum_squared_norm"] = p*q*(1 if p%4 == 1 else 5)
        if p % 24 == 17:
            out["shared_edge_pairs"] = sorted(edge_pairs.test(p,q))
    if p*q <= 4_000_000:
        n, witnesses = joint.minimum([p,q])
        out["minimum_shell"] = dict(squared_norm=n, distinct_pairs=len(witnesses),
                                    example=next(iter(witnesses.values())))
    else:
        out["minimum_shell"] = None
    return out


def validate_triple(primes):
    if not isinstance(primes, list) or len(primes) != 3:
        raise ValueError("provide three increasing odd primes")
    for p in primes:
        validate(p)
    if sorted(set(primes)) != primes or prod(primes) > 1_000_000:
        raise ValueError("use increasing distinct primes with product at most 1000000")


def triple(primes, tags=None):
    validate_triple(primes)
    result = joint.compare(primes)
    if tags is not None:
        if not isinstance(tags,list) or not 1 <= len(tags) <= 4:
            raise ValueError("provide one to four distinct direction primes")
        for r in tags:
            if type(r) is not int or r != 2:
                validate(r)
        if len(set(tags)) != len(tags):
            raise ValueError("direction primes must be distinct")
        result["retained_directions"] = joint.retained_directions(primes,result["squared_norm"],tags)
    return result


def discover_compatibility(primes, base_modulus=15):
    from .compatibility import discover
    validate_triple(primes)
    return discover(primes, base_modulus)


def higher(primes, arity=2, base_modulus=15):
    from .higher_compatibility import analyse
    return analyse(primes, arity, base_modulus)


def hierarchy(primes):
    from .higher_compatibility import hierarchy as audit
    return audit(primes)


def decode23(pairs):
    from .decode import decode
    if not isinstance(pairs,list):
        raise ValueError("pairs must be an array of observed edges")
    for e in pairs:
        if not isinstance(e,list) or len(e)!=2:
            raise ValueError("an edge needs two conic points")
        for v in e:
            if (not isinstance(v,list) or len(v)!=3 or any(type(x) is not int for x in v)
                    or not any(x%23 for x in v) or sum(x*x for x in v)%23):
                raise ValueError("expected a nonzero projective point on the conic modulo 23")
    result = decode(pairs)
    result["status"] = ("inconsistent" if not result["placements"] else
                        "ambiguous" if result["placements"]>1 else "unique within template")
    return result


def run(task, payload):
    handlers = {"prime-orbits":orbits, "prime-pair":pair, "prime-triple":triple,
                "prime-tags":joint.tag_experiment, "prime23":decode23,
                "prime-compatibility":discover_compatibility,
                "prime-higher":higher, "prime-hierarchy":hierarchy}
    return handlers[task](**payload)

