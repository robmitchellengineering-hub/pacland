"""Exact unlabelled graph search, standard library."""

def automorphisms(graph, limit=None):
    n = len(graph)
    adj = [sum((1 << j for j in row)) for row in graph]
    parts = [(1 << n) - 1] * n
    perm = [-1] * n
    count = 0

    def search(rest, masks):
        nonlocal count
        if not rest:
            count += 1
            yield tuple(perm)
            return
        i = min(rest, key=lambda j: masks[j].bit_count())
        todo = masks[i]
        left = rest - {i}
        while todo and (limit is None or count < limit):
            bit = todo & -todo
            todo -= bit
            j = bit.bit_length() - 1
            sub = masks.copy()
            for k in left:
                sub[k] &= adj[j] if k in graph[i] else ~(adj[j] | bit)
                if not sub[k]:
                    break
            else:
                perm[i] = j
                yield from search(left, sub)
    yield from search(set(range(n)), parts)
