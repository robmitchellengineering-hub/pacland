"""Finite checks of the mask geometry. Run with Python 3, no dependencies."""
from collections import Counter
from itertools import combinations, product


def require(test, msg):
    if not test:
        raise ValueError(msg)


def torus(L):
    axes = range(4)
    sites = list(product(range(L), repeat=4))

    def shift(x, i):
        y = list(x)
        y[i] = (y[i] + 1) % L
        return tuple(y)

    edges, cells = {}, {}
    by_link = Counter()
    for x in sites:
        for i, j in combinations(axes, 2):
            face = x, i, j
            edges[face] = {(x, i), (x, j), (shift(x, i), j), (shift(x, j), i)}
            by_link.update(edges[face])
    require(len(by_link) == 4 * L**4 and set(by_link.values()) == {6}, "link degree")
    incidence = Counter()
    for x in sites:
        faces = set()
        for i, j in combinations(axes, 2):
            k, m = sorted(set(axes) - {i, j})
            faces.update((y, i, j) for y in (x, shift(x, k), shift(x, m), shift(shift(x, k), m)))
        require(len(faces) == 24, "cell face count")
        incidence.update(faces)
        cells[x] = faces
        component = {next(iter(faces))}
        while component != faces:
            old = len(component)
            links = set.union(*(edges[f] for f in component))
            component.update(f for f in faces if links & edges[f])
            require(len(component) > old, "cell disconnected")
        # The four time faces above the (1,2) square project onto its edges.
        for y, a in edges[x, 1, 2]:
            require((y, 0, a) in faces, "missing cycle")
        for i in axes:
            require(any((x, i) in edges[f] for f in faces), "missing anchor")
    require(incidence == Counter(dict.fromkeys(edges, 4)), "cell incidence")
    for x in sites:
        for i in axes:
            require(len(cells[x] & cells[shift(x, i)]) == 6, "shared cell boundary")
    print(f"L={L}: checked {len(edges)} faces and {len(cells)} cells")


def strips(k, height):
    # Only the initial row must be full. Retain all patterns satisfying the
    # window test and check actual nearest-neighbour reachability by search.
    full = (1 << k) - 1
    total = 0
    for tail in product(range(1 << k), repeat=height - 1):
        rows = (full,) + tail
        if any(sum(k - r.bit_count() for r in rows[max(0, t-k):t+1]) >= k
               for t in range(height)):
            continue
        total += 1
        seen = {(0, 0)}
        todo = list(seen)
        while todo:
            t, j = todo.pop()
            for a, b in [(t-1, j), (t+1, j), (t, j-1), (t, j+1)]:
                if (0 <= a < height and 0 <= b < k and rows[a] >> b & 1
                        and (a, b) not in seen):
                    seen.add((a, b))
                    todo.append((a, b))
        require(len({t for t, _ in seen}) == height, "missed row")
        if rows[-1] == full:
            require((height-1, 0) in seen, "endpoint")
    print(f"K={k}, height={height}: checked {total} admissible strips of {2**(k*(height-1))}")


if __name__ == "__main__":
    for side in (4, 5):
        torus(side)
    for width, length in ((2, 8), (3, 7), (4, 5)):
        strips(width, length)
