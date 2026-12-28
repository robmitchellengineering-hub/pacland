"""Compare adjacency-only recovery against PACLAND after fixing the recovered action."""
from geometry import snapshot, mul, conjugate, cycles

adj, group, induced, frames, moves, loops = snapshot()

# Import the calibrated research only after graph recovery.
from exchange import shell, table, H, rotation_map
from verify import actions
from math import lcm

points = shell(13)
raw = [tuple(points.index(table[g,b][0]) for b in points) for g in shell(5)]
axes = [tuple(v) for v in H[:,1:].tolist()]
base = [tuple(sorted(points.index((1, *(s*2*u for u in v))) for s in (-1,1))) for v in axes]


def transport(f, p):
    return tuple(sorted(tuple(sorted((p[a],p[b]))) for a,b in f))


def key(f):
    return tuple(sorted((1 << a) | (1 << b) for a,b in f))


def closure(generators):
    identity = tuple(range(len(generators[0])))
    seen, todo = {identity}, [identity]
    while todo:
        g = todo.pop()
        for h in generators:
            u = mul(g,h)
            if u not in seen:
                seen.add(u)
                todo.append(u)
    return seen


arithmetic = closure(raw)
family = sorted({transport(base, g) for g in arithmetic}, key=key)
family.remove(tuple(sorted(base)))
family.insert(0, tuple(sorted(base)))
lookup = {f:i for i,f in enumerate(family)}


def on_frames(g):
    return tuple(lookup[transport(f,g)] for f in family)


assert len(lookup) == 91 and {on_frames(g) for g in arithmetic} == group
assert {on_frames(g) for g in raw} == set(moves)
# A generator of each abstract point subgroup fixes its original shell point.
generators = [next(g for g,p in induced.items() if p[j] == j and cycles(p) == (1,13))
              for j in range(14)]
mapping = {on_frames(g):g for g in arithmetic}
def fixed_point(p):
    [x] = [i for i in range(14) if p[i] == i]
    return x

alignment = tuple(fixed_point(mapping[g]) for g in generators)
assert len(set(alignment)) == 14
assert all(conjugate(p,alignment) == mapping[g] for g,p in induced.items())
assert all(transport(f,alignment) == original for f,original in zip(frames,family))
directions = tuple(base.index(transport([pair],alignment)[0]) for pair in frames[0])
rotations = {tuple(points.index(rot[x]) for x in points):p
             for p,rot in rotation_map(points).items()}
for perm,word in loops.items():
    g = tuple(range(14))
    for k in word:
        g = mul(g, mapping[moves[k]])
    columns = tuple(1 << i for i in conjugate(perm,directions))
    assert rotations[g] == columns and columns in actions
print("PASS six recovered moves and 24 closed paths agree with the word action")


def order(g):
    return lcm(*cycles(g))


def power(g,n):
    out = tuple(range(len(g)))
    for _ in range(n):
        out = mul(out,g)
    return out


primes = [13,17,29]
targets = {p:shell(p) for p in primes}
projections = {p:[tuple(xs.index(table[a,b][0]) for b in xs) for a in shell(5)]
               for p,xs in targets.items()}
for p, expected in zip(primes, (12,16,14)):
    assert {order(g) for g in projections[p]} == {expected}

# Explicit words supported on one prime. Certificates for the direct product
# of the three PSL factors without enumerating the 65 billion joint elements.
size = 2
for p in primes:
    n = lcm(*(order(projections[q][0]) for q in primes if q != p))
    assert all(order(power(m,n)) == 1 for q in primes if q != p for m in projections[q])
    selected = projections[p][:3]  # one orientation per imaginary axis
    isolated = [power(g,n) for g in selected]
    assert {order(g) for g in isolated} == { {13: 3, 17: 4, 29: 7}[p] }
    generators = isolated + [conjugate(g,h) for g in isolated for h in selected]
    count = len(closure(generators))
    assert count == p*(p*p-1)//2
    size *= count
    print("PASS supported on",p,"exponent",n,"subgroup order",count)
assert size == 65119541760
print("PASS joint projective image 65119541760, kernel at 13 of size 29816640")
