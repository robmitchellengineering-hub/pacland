"""Additional positive and negative controls for the unlabelled graph."""
from geometry import snapshot, conjugate, recover
from random import Random

adj, group, induced, frames, moves, loops = snapshot()
for seed in (13, 17, 29):
    perm = list(range(91))
    Random(seed).shuffle(perm)
    rows = [set() for _ in adj]
    for i,row in enumerate(adj):
        rows[perm[i]] = {perm[j] for j in row}
    # Root the comparison at the new vertex 0 via an old automorphism.
    change = next(g for g in group if perm[g[0]] == 0)
    change = tuple(perm[j] for j in change)
    other, _, _, other_moves = recover(rows)
    assert {conjugate(g,change) for g in group} == other
    assert {conjugate(g,change) for g in moves} == set(other_moves)
    print("PASS relabelling", seed)

# A symmetric edge switch keeps all 91 degrees equal to 24.
for root in (0,1,2):
    a = root
    b,c,d = next((b,c,d) for b in sorted(adj[a]) for c in range(91)
                 if c != a and c not in adj[a] for d in sorted(adj[c])
                 if d != b and d not in adj[b])
    rows = [row.copy() for row in adj]
    for x,y,z in ((a,b,c),(b,a,d),(c,d,a),(d,c,b)):
        rows[x].remove(y)
        rows[x].add(z)
    assert all(len(row)==24 and all(i in rows[j] for j in row) for i,row in enumerate(rows))
    try:
        recover(rows)
    except AssertionError:
        print("PASS corrupted graph rejected", root)
    else:
        raise RuntimeError("Accepted switched edges")
