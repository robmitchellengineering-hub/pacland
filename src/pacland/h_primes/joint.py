"""Compare a common minimum-norm lift with the join of its three binary projections."""
from itertools import combinations, permutations, product
from collections import defaultdict
from math import isqrt, prod
from .twins import project, shapes, lines


def directions(n):
    """All v in L of squared norm n, modulo simultaneous sign."""
    if n % 8 == 3:
        for shape in shapes(n):
            yield from lines(shape)
    elif n % 4 == 0:
        # An even vector may have zeros. Enumerate its half without parity restrictions.
        m = n // 4
        for x in range(isqrt(m // 3) + 1):
            for y in range(x, isqrt((m - x*x) // 2) + 1):
                z = isqrt(m - x*x - y*y)
                if x*x + y*y + z*z != m:
                    continue
                for u in sorted(set(permutations((x,y,z)))):
                    for signs in product(*[(-2,2) if a else (0,) for a in u]):
                        w = tuple(a*b for a,b in zip(u,signs))
                        if next(a for a in w if a) > 0:
                            yield w


def minimum(primes):
    """One representative per observed tuple. A finite failure is inconclusive."""
    base = prod(primes)
    for k in range(1, 6):
        witnesses = {}
        for v in directions(k * base):
            obs = tuple(project(v, p) for p in primes)
            if None not in obs:
                witnesses.setdefault(obs, v)
        if witnesses:
            return k * base, witnesses
    raise ValueError("No admissible lift through five times the product")


def compare(primes):
    """Pair shadows here are projections of the same shell, not pairwise minima."""
    n, lifts = minimum(primes)
    ab, ac, bc = (defaultdict(set) for _ in range(3))
    for a,b,c in lifts:
        ab[a].add(b)
        ac[a].add(c)
        bc[b].add(c)
    total = 0
    missing = None
    for a in sorted(ab):
        for b in sorted(ab[a]):
            allowed = ac[a] & bc[b]
            total += len(allowed)
            if missing is None:
                for c in sorted(allowed):
                    if (a,b,c) not in lifts:
                        missing = (a,b,c)
                        break
    example = None
    if missing is not None:
        example = {"points":missing, "pair_witnesses":[]}
        for i,j in combinations(range(3),2):
            v = next(v for obs,v in lifts.items()
                     if (obs[i],obs[j]) == (missing[i],missing[j]))
            example["pair_witnesses"].append({"indices":[i,j],"vector":v})
    return dict(primes=primes, squared_norm=n, common_tuples=len(lifts),
                pair_counts=[sum(map(len,t.values())) for t in (ab,ac,bc)],
                joined_tuples=total, extra_tuples=total-len(lifts),
                pairwise_sufficient=(total==len(lifts)), counterexample=example,
                scope="Three projections of the same minimum shell in the marked integral frame")


def joined(rows):
    """Natural join of three pair tables, with duplicate output triples removed."""
    ab, ac, bc = set(), defaultdict(set), defaultdict(set)
    for a, b, c in rows:
        ab.add((a, b))
        ac[a].add(c)
        bc[b].add(c)
    return {(a,b,c) for a,b in ab for c in ac[a] & bc[b]}


def tag_experiment():
    """Finite optimisation on the ten signed-permutation orbits for (17,19,23)."""
    from functools import lru_cache
    primes = (17, 19, 23)
    n, lifts = minimum(primes)
    rows = set(lifts)
    if len(list(directions(n))) != len(rows):
        raise ValueError("this experiment requires a unique lift up to sign per tuple")

    def extra(tag):
        groups = defaultdict(set)
        for row,v in lifts.items():
            groups[tag(v)].add(row)
        recovered = set().union(*(joined(g) for g in groups.values()))
        if not rows <= recovered:
            raise ValueError("lost a true tuple")
        return dict(labels=len(groups), extra=len(recovered - rows))

    by_shape = defaultdict(set)
    for row,v in lifts.items():
        by_shape[tuple(sorted(map(abs, v)))].add(row)
    shapes = sorted(by_shape)
    size = len(shapes)
    if size != 10:
        raise ValueError("unexpected number of signed-permutation orbits")
    full = (1 << size) - 1

    @lru_cache(None)
    def errors(mask):
        subset = set().union(*(by_shape[s] for i,s in enumerate(shapes) if mask >> i & 1))
        return joined(subset) - rows

    # Every partition has exactly one block containing the lowest remaining bit.
    # A block may recover a true triple carried by a different label. We score
    # the projection after dropping labels, so only globally extra triples count.
    @lru_cache(None)
    def best(mask):
        if not mask:
            return ()
        block, solution = mask, None
        while block:
            if block & (mask & -mask) and not errors(block):
                candidate = (block,) + best(mask ^ block)
                if solution is None or len(candidate) < len(solution):
                    solution = candidate
            block = (block - 1) & mask
        if solution is None:
            raise ValueError("no valid partition")
        return solution

    # A four-shape certificate of the lower bound. If a centre cannot
    # share a label with any leaf, two labels force all leaves together.
    for centre in range(size):
        others = [i for i in range(size) if i != centre and errors((1 << i) | (1 << centre))]
        leaves = next((group for group in combinations(others, 3)
                       if errors(sum(1 << i for i in group))), None)
        if leaves:
            break
    else:
        raise ValueError("missing two-label obstruction")
    obstruction = dict(centre=shapes[centre], leaves=[shapes[i] for i in leaves],
                       pair_extras=[len(errors((1 << i) | (1 << centre))) for i in leaves],
                       together_extra=len(errors(sum(1 << i for i in leaves))))
    partition = [[s for i,s in enumerate(shapes) if mask >> i & 1] for mask in best(full)]
    return dict(primes=primes, squared_norm=n, genuine=len(rows), untagged_extra=len(errors(full)),
                projective_tags={str(r):extra(lambda v:project([x//2 for x in v],r))
                                 for r in (2,3,5,7,11,13)},
                best_two_label_extra=min(len(errors(m) | errors(full ^ m)) for m in range(1 << (size-1))),
                minimum_shape_labels=len(partition), partition=partition,
                two_label_obstruction=obstruction,
                scope="Fixed shell only. Each pair retains the same tag of the generating lift. "
                      "Minimality applies only to tags constant on absolute sorted shapes.")


def retained_directions(primes, n, tags):
    """Keep all lifts, even when two underlying directions share a triple."""
    from math import gcd
    groups = defaultdict(set)
    genuine = set()
    for v in directions(n):
        triple = tuple(project(v,p) for p in primes)
        if None in triple:
            continue
        primitive = [x // gcd(*v) for x in v]
        label = tuple(project(primitive,r) for r in tags)
        groups[label].add(triple)
        genuine.add(triple)
    accepted = set()
    for rows in groups.values():
        accepted.update(joined(rows))
    if not genuine or not genuine <= accepted:
        raise ValueError("lost a genuine triple")
    return dict(tags=tags, distinct_labels=len(groups), genuine=len(genuine),
                extra=len(accepted-genuine), overlaps_input=sorted(set(primes) & set(tags)),
                example_extra=min(accepted-genuine,default=None))


def transfer_controls():
    """Sliding windows over the odd primes through 73, with fixed auxiliary directions."""
    from .twins import prime
    sequence = [p for p in range(3,74,2) if prime(p)]
    rows = []
    for ps in zip(sequence,sequence[1:],sequence[2:]):
        result = compare(ps)
        row = dict(primes=ps, norm=result["squared_norm"], genuine=result["common_tuples"],
                   untagged=result["extra_tuples"])
        for tags in ((2,), (3,), (5,), (2,3), (2,5), (3,5)):
            d = retained_directions(ps,row["norm"],tags)
            if d["genuine"] != row["genuine"] or d["extra"] > row["untagged"]:
                raise ValueError("tag does not refine the pair observations")
            row["+".join(map(str,tags))] = d["extra"]
        rows.append(row)
    return rows
