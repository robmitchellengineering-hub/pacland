"""Compare the standalone ternary construction with all shell-labelled spaces."""
from conic import reconstruct, ambiguity, marked_bounds, transform

points, first, frames, chosen = reconstruct()
ambiguity(points, chosen)
marked_bounds()

from exchange import shell, table, H
from bridge import J
from sympy import Matrix

assert J == Matrix([[2,0,0],[0,2,0],[1,1,1]])
xs = shell(13)


def column(q):
    a,b,c,d = q
    # sqrt(-1) = 5 modulo 13. Take the image of the rank-one matrix.
    v,w = ((a+5*b)%13,(-c+5*d)%13), ((c+5*d)%13,(a-5*b)%13)
    assert (v[0]*w[1]-v[1]*w[0])%13 == 0
    x,y = v if any(v) else w
    assert x or y
    return x*pow(int(y),-1,13)%13 if y else 13


lines = [column(x) for x in xs]
alignment = tuple(lines.index(column((0,*v))) for v in points)
assert len(set(alignment)) == 14
from geometry import conjugate
moves = [tuple(xs.index(table[g,b][0]) for b in xs) for g in shell(5)]
assert {conjugate(g,alignment) for g in chosen} == set(moves)
base = tuple(sorted(tuple(sorted(xs.index((1, *(s*2*x for x in v))) for s in (-1,1)))
                    for v in H[:,1:].tolist()))
assert transform(first,alignment) == base
orbit, todo = {base}, [base]
while todo:
    f = todo.pop()
    for g in moves:
        new = transform(f,g)
        if new not in orbit:
            orbit.add(new)
            todo.append(new)
assert orbit == {transform(f,alignment) for f in frames}
print("PASS conic matches all 91 exchange frames and six moves")
