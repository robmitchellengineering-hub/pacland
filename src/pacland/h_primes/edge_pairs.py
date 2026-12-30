"""Twelve-point comparison for the 17 -> 19 residue classes, modulo 24."""
from .twins import prime, project, lines, prediction, shell, write, require
from collections import defaultdict
from math import isqrt
from itertools import combinations, product

def tag(v, p):
    return tuple(((i, j, s) for i, j in combinations(range(3), 2) for s in (1, -1) if (v[i] - s * v[j]) % p == 0))

def links(p, q):
    n = p * q
    out = set()
    for y in range(1, isqrt(n // 2) + 1, 2):
        x = isqrt(n - 2 * y * y)
        if x * x + 2 * y * y == n:
            for v in lines((x, y, y)):
                a, b = (project(v, p), project(v, q))
                out.add((a, b))
    return out

def test(p, q):
    E = links(p, q)
    blocks = defaultdict(set)
    for a, b in E:
        k = tag(a, p)
        require(len(k) == 1 and k == tag(b, q))
        blocks[k].add((a, b))
    require(len(blocks) == 6)
    for block in blocks.values():
        A = {a for a, b in block}
        B = {b for a, b in block}
        require(len(A) == len(B) == 2 and block == set(product(A, B)))
    if p <= 2000:
        M = shell(p, q, p * q)
        require(E == {(a, b) for a, b in M if tag(a, p) or tag(b, q)})
    return E

def generate(output):
    pairs = [(p, p + 2) for p in range(17, 100001, 24) if prime(p) and prime(p + 2)]
    out = []
    for p, q in pairs:
        E = test(p, q)
        out.append(dict(p=p, q=q, matched_edges=len(E), blocks=6, cube_edges=24 if prediction(p, q) else 0))
    write(output, 'six_blocks.csv', out)
