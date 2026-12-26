"""Recover the action from plain adjacency, then compare with the quaternion model.

Python 3.10+, standard library only for standalone graph replay. All permutations
act on the right. No point labels, field elements or generators enter recover().
"""
from collections import Counter, deque
from itertools import combinations
from pathlib import Path
import json

if not __debug__:
    raise SystemExit("Run without -O. The certificate requires assertions.")


def mul(g, h):
    return tuple(h[i] for i in g)


def inverse(g):
    result = [0] * len(g)
    for i, j in enumerate(g):
        result[j] = i
    return tuple(result)


def conjugate(g, h):
    return mul(mul(inverse(h), g), h)


def cycles(g):
    seen = set()
    lengths = []
    for i in range(len(g)):
        if i in seen:
            continue
        j, n = i, 0
        while j not in seen:
            seen.add(j)
            j, n = g[j], n+1
        lengths.append(n)
    return tuple(sorted(lengths))


def refine(adj, anchors):
    """Canonical colour refinement, with ordered anchors initially distinguished."""
    colors = [0]*len(adj)
    for k, a in enumerate(anchors, 1):
        colors[a] = k
    while True:
        bits = [1 << (5*c) for c in colors]  # degree 24, so no carry between bins
        signatures = [(colors[i], sum(bits[v] for v in row)) for i,row in enumerate(adj)]
        palette = {s:k for k,s in enumerate(sorted(set(signatures)))}
        new = [palette[s] for s in signatures]
        if len(palette) == len(set(colors)):
            return new
        colors = new


def automorphisms(adj):
    """A rooted colour class bounds the second anchor. A discrete pair fixes all vertices."""
    n = len(adj)
    V = range(n)
    root_colors = refine(adj, [0])
    second = next(j for j in V if j and len(set(refine(adj, [0,j]))) == n)
    pair = refine(adj, [0,second])
    group = set()
    bound = 0
    for a in V:
        colors = refine(adj, [a])
        for b in V:
            if colors[b] != root_colors[second]:
                continue
            bound += 1
            target = refine(adj, [a,b])
            if len(set(target)) != n:
                continue
            by_color = inverse(target)
            g = mul(pair, by_color)
            if g[0] == a and g[second] == b and all(
                    all(g[j] in adj[g[i]] for j in adj[i]) for i in V):
                group.add(g)
    assert len(group) == bound == 2184
    assert sorted(Counter(root_colors).values()) == [1,4,6,8,12,12,24,24]
    return group


def move_set(group, stabilizer):
    """Inspect every small stabilizer orbit, including potential unions of orbits."""
    unseen = set(group)
    small = []
    while unseen:
        g = next(iter(unseen))
        orbit = frozenset(conjugate(g,h) for h in stabilizer)
        unseen -= orbit
        if len(orbit) <= 6:
            small.append(orbit)
    assert sorted(map(len, small)) == [1,3,4,6,6,6,6,6,6]
    free = []
    for orbit in small:
        if all(len({g[i] for g in orbit} - {i}) == len(orbit) for i in range(91)):
            free.append(orbit)
    # Every invariant set is a union of orbits. A collision inside one is permanent.
    assert len(free) == 1 and len(free[0]) == 6
    moves = sorted(free[0])
    assert set(map(inverse,moves)) == set(moves)
    return moves


def recover_points(group):
    """The 14 Sylow 13-subgroups are the points. Use conjugation on cyclic subgroups."""
    identity = tuple(range(91))
    unassigned = {g for g in group if cycles(g) == (13,)*7}
    points = []
    while unassigned:
        g = min(unassigned)
        h = g
        powers = set()
        while h != identity:
            powers.add(h)
            h = mul(h,g)
        assert len(powers) == 12 and powers <= unassigned
        unassigned -= powers
        points.append(powers)
    assert len(points) == 14
    index = {p:i for i,pt in enumerate(points) for p in pt}
    reps = [min(pt) for pt in points]
    induced = {}
    for g in group:
        back = inverse(g)
        induced[g] = tuple(index[mul(mul(back,r),g)] for r in reps)
    assert len(set(induced.values())) == 2184
    assert len({p[:3] for p in induced.values()}) == 14*13*12
    # Put one point at infinity. A generator fixing it translates the remaining 13.
    translation = induced[reps[0]]
    coord, x = {0:13}, 1
    for k in range(13):
        assert x not in coord
        coord[x] = k
        x = translation[x]
    assert x == 1
    relabel = tuple(coord[i] for i in range(14))
    perms = {conjugate(p,relabel) for p in induced.values()}
    # Compare every permutation with all normalized fractional linear maps.
    def mobius(a,b,c,d):
        def point(u,v):
            return u*pow(v,-1,13)%13 if v%13 else 13
        return tuple(point(a*i+b,c*i+d) for i in range(13)) + (point(a,c),)
    from itertools import product
    matrices = [(1,b,c,d) for b,c,d in product(range(13), repeat=3) if d != b*c%13]
    matrices += [(0,1,c,d) for c in range(1,13) for d in range(13)]
    assert perms == {mobius(*m) for m in matrices}
    return induced


def recover_frames(group, induced):
    frames = []
    for i in range(91):
        stab = [induced[g] for g in group if g[i] == i]
        orbits = {frozenset(g[x] for g in stab) for x in range(14)}
        assert sorted(map(len,orbits)) == [6,8]
        octet = max(orbits,key=len)
        pairs = set()
        for x in octet:
            fixed = [g for g in stab if g[x] == x]
            pair = tuple(sorted(y for y in octet if all(g[y]==y for g in fixed)))
            assert len(pair) == 2
            pairs.add(pair)
        assert len(pairs) == 4
        frames.append(tuple(sorted(pairs)))
    assert len(set(frames)) == 91
    return frames


def recover(adj):
    assert len(adj) == 91 and all(len(row) == 24 for row in adj)
    assert all(i not in row and all(i in adj[j] for j in row) for i,row in enumerate(adj))
    group = automorphisms(adj)
    stabilizer = [g for g in group if g[0] == 0]
    assert len(stabilizer) == 24
    print("PASS graph automorphisms 2184, stabilizer 24")
    moves = move_set(group, stabilizer)
    induced = recover_points(group)
    frames = recover_frames(group, induced)
    spaces = []
    for frame in frames:
        words = {0}
        for a,b in frame:
            words |= {w ^ (1<<a) ^ (1<<b) for w in words}
        spaces.append(words - {0})
    weights = Counter()
    for i,j in combinations(range(91),2):
        shared = spaces[i] & spaces[j]
        assert len(shared) == int(j in adj[i])
        weights[next(iter(shared),0).bit_count()] += 1
    assert weights == {0:3003, 2:546, 6:546}
    print("PASS recovered PGL2(13), 14 points, 91 frames, 4095 intersection checks")
    return group, induced, frames, moves


def shortest_returns(group, induced, frames, moves):
    """BFS on the group, since paths ending at the same vertex can act differently."""
    identity = tuple(range(91))
    queue, words = deque([identity]), {identity: ()}
    while queue:
        g = queue.popleft()
        for i,m in enumerate(moves):
            h = mul(g,m)
            if h not in words:
                words[h] = words[g] + (i,)
                queue.append(h)
    assert words.keys() == group
    loops = {}
    for g, word in words.items():
        if g[0] != 0:
            continue
        p = induced[g]
        f = frames[0]
        perm = tuple(f.index(tuple(sorted((p[x],p[y])))) for x,y in f)
        assert perm not in loops
        loops[perm] = word
    profile = Counter((cycles(p), len(w)) for p,w in loops.items())
    assert profile == {((1,1,1,1),0):1, ((4,),3):6, ((2,2),6):3,
                       ((1,3),6):8, ((1,1,2),7):6}
    assert all((i,i,i) in loops.values() for i in range(6))
    print("PASS all 24 loop permutations, shortest lengths 0/3/6/7")
    return loops


def snapshot():
    rows = json.loads(Path(__file__).with_name('intersections.json').read_text())
    adj = [set(row) for row in rows]
    assert all(row == sorted(s) for row,s in zip(rows,adj))
    group, induced, frames, moves = recover(adj)
    loops = shortest_returns(group, induced, frames, moves)
    return adj, group, induced, frames, moves, loops


if __name__ == '__main__':
    snapshot()
