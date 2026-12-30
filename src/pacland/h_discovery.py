"""Learn short group relations, plan direct observations and test a new instance.

This module takes only the supplied tables. It has no dependency on a PACLAND
presentation, calibrated images, a particular generating set or a prime model.
"""
from collections import defaultdict, deque
from fractions import Fraction
from itertools import product
from math import gcd


class Group:
    """Products act on the rightmost argument first. All operations are exact."""

    def __init__(self, kind, size):
        self.kind = kind
        if kind == "permutation":
            if type(size) is not int or size < 2:
                raise ValueError("permutations need an integer size of at least two")
            self.one = tuple(range(size))
        elif kind == "affine":
            self.one = (Fraction(1), Fraction(0))
        elif kind == "quaternion":
            self.one = (1, 0, 0, 0)
        else:
            raise ValueError("kind must be permutation, affine or quaternion")
        if kind != "permutation" and size is not None:
            raise ValueError("size applies only to permutations")

    def read(self, v):
        if not isinstance(v, list) or len(v) != len(self.one):
            raise ValueError(f"expected an array of length {len(self.one)}")
        if self.kind == "affine":
            if not all(type(x) in (int, str) for x in v):
                raise ValueError("use integers or quoted fractions")
            a, b = map(Fraction, v)
            if not a:
                raise ValueError("affine scale must be nonzero")
            return a, b
        if not all(type(x) is int for x in v):
            raise ValueError("expected integer coordinates")
        if self.kind == "permutation":
            if tuple(sorted(v)) != self.one:
                raise ValueError("expected a zero-based permutation")
            return tuple(v)
        if not any(v):
            raise ValueError("zero quaternion")
        return self.primitive(v)

    def dump(self, v):
        return list(map(str, v)) if self.kind == "affine" else list(v)

    @staticmethod
    def primitive(v):
        d = gcd(*v)
        return tuple(x//d for x in v)

    def inverse(self, v):
        if self.kind == "permutation":
            result = [0]*len(v)
            for i, j in enumerate(v):
                result[j] = i
            return tuple(result)
        if self.kind == "affine":
            a, b = v
            return 1/a, -b/a
        a, b, c, d = v
        return a, -b, -c, -d

    def mul(self, v, w):
        if self.kind == "permutation":
            return tuple(v[i] for i in w)
        if self.kind == "affine":
            a, b = v
            c, d = w
            return a*c, a*d+b
        a, b, c, d = v
        e, f, g, h = w
        return self.primitive((a*e-b*f-c*g-d*h, a*f+b*e+c*h-d*g,
                               a*g-b*h+c*e+d*f, a*h+b*g-c*f+d*e))

    def evaluate(self, values, w):
        result = self.one
        for x in w:
            v = values[abs(x)]
            result = self.mul(result, v if x > 0 else self.inverse(v))
        return result


def inverse_word(w):
    return tuple(-x for x in reversed(w))


def canonical(w):
    return min(v[j:]+v[:j] for v in (w, inverse_word(w)) for j in range(len(w)))


def learn(group, labels, examples, max_length):
    """Match one- and two-letter products across all training tables."""
    if not examples:
        return set()
    signed = {}
    for x in labels:
        signed[x] = tuple(row[x] for row in examples)
        signed[-x] = tuple(map(group.inverse, signed[x]))
    seen = defaultdict(list)
    rules = set()
    joins = 0

    def add(w, values):
        nonlocal joins
        joins += len(seen[values])
        if joins > 200_000:
            raise ValueError("too many coincident products, add diverse examples or restrict labels")
        for other in seen[values]:
            if len(other)+len(w) > max_length:
                continue
            if set(map(abs, other)).isdisjoint(map(abs, w)):
                rules.add(canonical(other+inverse_word(w)))
        seen[values].append(w)

    for x in signed:
        add((x,), signed[x])
    if max_length >= 3:
        for x, y in product(signed, repeat=2):
            if abs(x) != abs(y):
                values = tuple(group.mul(a,b) for a,b in zip(signed[x],signed[y]))
                add((x,y), values)
    return rules


def binary_kernel(bits, masks):
    basis = {}
    for x in masks:
        while x:
            b = x & -x
            if b not in basis:
                basis[b] = x
                break
            x ^= basis[b]
    supports = []
    for bit in bits.values():
        if bit in basis:
            continue
        v = bit
        for b in sorted(basis, reverse=True):
            if (v & basis[b]).bit_count() % 2:
                v |= b
        supports.append([label for label,b in bits.items() if b & v])
    return supports


def closure(known, masks):
    while True:
        before = known
        for mask in masks:
            missing = mask & ~known
            if missing.bit_count() == 1:
                known |= missing
        if before == known:
            return known


def plan(labels, rules, observed, budget):
    """A rank bound, a constructive upper bound, then bounded breadth-first search."""
    bits = {x:1 << j for j,x in enumerate(labels)}
    masks = sorted({sum(bits[abs(x)] for x in w) for w in rules})
    full = (1 << len(labels))-1
    fixed = [bits[x] for x in observed]
    start = closure(sum(fixed), masks)
    supports = binary_kernel(bits, masks+fixed)
    lower = len(supports)

    def options(state):
        for x,b in bits.items():
            if not state & b:
                yield x, closure(state|b, masks)

    state = start
    best = []
    while state != full:
        x, state = max(options(state), key=lambda pair:pair[1].bit_count())
        best.append(x)

    explored = 0
    if lower < len(best):
        queue = deque([(start, [])])
        visited = {start}
        while queue and explored < budget:
            state, prefix = queue.popleft()
            explored += 1
            if len(prefix)+1 >= len(best):
                lower = len(best)
                break
            for x, nxt in options(state):
                if nxt == full:
                    best = prefix+[x]
                    lower = len(best)
                    queue.clear()
                    break
                if nxt not in visited:
                    visited.add(nxt)
                    queue.append((nxt, prefix+[x]))
        if not queue:
            lower = len(best)
    return dict(measure=best, next_observation=best[0] if best else None,
                binary_lower_bound=len(supports), binary_ambiguity_basis=supports,
                sufficient_count=len(best), minimum_for_elimination=lower==len(best),
                states_explored=explored)


def propagate(group, rules, observed):
    values = dict(observed)
    derivation = []
    while True:
        start = len(values)
        for i,w in enumerate(rules,1):
            missing = [j for j,g in enumerate(w) if abs(g) not in values]
            if len(missing) == 1:
                j = missing[0]
                x = abs(w[j])
                rest = w[j+1:]+w[:j]
                recipe = inverse_word(rest) if w[j] > 0 else rest
                values[x] = group.evaluate(values,recipe)
                derivation.append(dict(label=x,relation=i,word=list(recipe)))
        if len(values) == start:
            break
    checked = [i for i,w in enumerate(rules,1) if all(abs(x) in values for x in w)]
    failed = [i for i in checked if group.evaluate(values,rules[i-1]) != group.one]
    return values,derivation,checked,failed


def discover(kind, labels, examples=None, relations=None, observed=None, validation=None,
             size=None, max_length=4, search_budget=2000, binary_characters=None,
             training_kind=None, training_size=None):
    """Each relation is a product equal to the identity, with signed labels."""
    if (not isinstance(labels,list) or not labels or
            any(type(x) is not int or x <= 0 for x in labels) or len(set(labels)) != len(labels)):
        raise ValueError("labels must be distinct positive integers")
    if type(max_length) is not int or max_length not in (2,3,4):
        raise ValueError("max_length must be 2, 3 or 4")
    if type(search_budget) is not int or not 0 <= search_budget <= 100000:
        raise ValueError("search_budget must be an integer from 0 to 100000")
    group = Group(kind,size)
    if training_size is not None and training_kind is None:
        raise ValueError("training_size requires training_kind")
    training = group if training_kind is None else Group(training_kind,training_size)
    keys = {str(x) for x in labels}

    def read(table, domain=group):
        if not isinstance(table,dict) or not set(table) <= keys:
            raise ValueError("tables must have string keys drawn from labels")
        return {int(k):domain.read(v) for k,v in table.items()}

    known = read({} if observed is None else observed)
    given = set()
    if relations is not None:
        if not isinstance(relations,list):
            raise ValueError("relations must be a list")
        for w in relations:
            if (not isinstance(w,list) or not w or
                    any(type(x) is not int or abs(x) not in labels for x in w)
                    or len(set(map(abs,w))) != len(w)):
                raise ValueError("use nonempty relations with each label at most once")
            given.add(canonical(tuple(w)))
    rows = []
    if examples is not None:
        if not isinstance(examples,list) or not examples:
            raise ValueError("examples must be a nonempty list of complete tables")
        for j,row in enumerate(examples,1):
            values = read(row, training)
            if len(values) != len(labels):
                raise ValueError(f"incomplete example {j}")
            if any(training.evaluate(values,w)!=training.one for w in given):
                raise ValueError(f"example {j} contradicts a supplied relation")
            rows.append(values)
    if not rows and not given:
        raise ValueError("supply examples or relations")
    candidates = learn(training,labels,rows,max_length)-given
    excluded = []
    if binary_characters is not None:
        if not isinstance(binary_characters,list):
            raise ValueError("binary_characters must be an array of complete maps")
        for j,table in enumerate(binary_characters,1):
            if (not isinstance(table,dict) or set(table)!=keys or
                    any(type(x) is not int or x not in (0,1) for x in table.values())):
                raise ValueError("each character needs a 0 or 1 per label")
            odd = {w for w in given|candidates if sum(table[str(abs(x))] for x in w)%2}
            if odd & given:
                raise ValueError(f"character {j} contradicts a supplied relation")
            excluded.extend(dict(word=list(w),character=j) for w in sorted(odd))
            candidates -= odd
    learned = candidates
    rules = sorted(given|learned, key=lambda w:(len(w),w))
    values,steps,checked,failed = propagate(group,rules,known)
    predictions = {} if failed else {str(k):group.dump(v) for k,v in values.items() if k not in known}
    result = dict(status="inconsistent" if failed else
                  "complete" if len(values)==len(labels) else "partial",
                  training_kind=training.kind, target_kind=kind, training_examples=len(rows),
                  inferred_count=len(learned), excluded=excluded,
                  relations=[list(w) for w in rules],
                  inferred_ids=[i for i,w in enumerate(rules,1) if w in learned],
                  checked_count=len(checked), failed_relations=failed,
                  plan=None if failed else plan(labels,rules,known,search_budget),
                  predictions=predictions, derivation=steps if not failed else [],
                  scope="conditional on the relations, inferred rules are hypotheses")
    # Score only after freezing the learned rules, inputs, plan and predictions.
    if validation is not None:
        expected = read(validation)
        if expected.keys() & known.keys():
            raise ValueError("validation must be disjoint from observed")
        untested = sorted(x for x in expected if str(x) not in predictions)
        wrong = sorted(x for x,v in expected.items()
                       if str(x) in predictions and v!=values[x])
        tested = len(expected)-len(untested)
        result["validation"] = dict(status="contradicted" if wrong else
                                    "not_scored" if not tested else
                                    "partial" if untested else "matched",
                                    tested=tested, failed=wrong, untested=untested)
    return result
