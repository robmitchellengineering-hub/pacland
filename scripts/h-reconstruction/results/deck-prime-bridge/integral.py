"""Optional integral computation with SymPy 1.14. Use --direct to skip Tietze elimination."""
from discover import data, fil, inv, collections
import sys
from sympy import Matrix, ZZ
from sympy.matrices.normalforms import smith_normal_decomp, smith_normal_form
from itertools import combinations

def reduce_relators(g):
    W = fil(g)
    G = g['generators'][:]
    while True:

        def choose():
            for w in W:
                for i, x in enumerate(w):
                    if sum((abs(y) == abs(x) for y in w)) == 1:
                        yield (len(w), sum((v.count(x) + v.count(-x) for v in W)), abs(x), w, i)
        if not list(choose()):
            break
        _, _, t, w, i = min(choose())
        z = w[i + 1:] + w[:i]
        if w[i] > 0:
            z = inv(z)
        W.remove(w)
        G.remove(t)

        def red(w):
            a = []
            for x in w:
                for y in z if x == t else inv(z) if x == -t else [x]:
                    if a and a[-1] == -y:
                        a.pop()
                    else:
                        a.append(y)
            while a and a[0] == -a[-1]:
                a = a[1:-1]
            return a
        W = [red(w) for w in W]
    return (G, W)

def calculate(g):
    """Collect class-two words. Add commutators with relators and all integral syzygies."""
    G, W = (g['generators'], fil(g)) if '--direct' in sys.argv else reduce_relators(g)
    n = len(G)
    pairs = list(combinations(range(n), 2))

    def cross(a, b):
        return [a[j] * b[i] for i, j in pairs]

    def mul(x, y):
        a, c = x
        b, d = y
        return ([u + v for u, v in zip(a, b)], [u + v + w for u, v, w in zip(c, d, cross(a, b))])

    def power(x, k):
        a, c = x
        return ([k * v for v in a], [k * v + k * (k - 1) // 2 * w for v, w in zip(c, cross(a, a))])
    unit = ([0] * n, [0] * len(pairs))

    def collect(w):
        z = unit
        for x in w:
            b = [0] * n
            b[G.index(abs(x))] = 1 if x > 0 else -1
            z = mul(z, (b, unit[1]))
        return z
    rel = [collect(w) for w in W]
    A = Matrix([a for a, c in rel])
    D, U, V = smith_normal_decomp(A, domain=ZZ)
    assert U * A * V == D and abs(U.det()) == abs(V.det()) == 1
    if n == 7:
        # P2/P3 of the free group has 7 squares and 21 commutators.
        # All relators already lie in P2, central and elementary abelian mod P3.
        pivots = {}
        for a, c in rel:
            assert all(x % 2 == 0 for x in a)
            vector = [x // 2 for x in a] + c
            row = sum((int(x) % 2) << k for k, x in enumerate(vector))
            while row:
                pivot = row.bit_length() - 1
                if pivot not in pivots:
                    pivots[pivot] = row
                    break
                row ^= pivots[pivot]
        assert len(pivots) == 7
        print("PASS", g["index"], "P2/P3 dimension 21, G/P3 order 2^28")
    rows = []
    for a, c in rel:
        for i in range(n):
            b = [0] * n
            b[i] = 1
            rows.append([u - v for u, v in zip(cross(a, b), cross(b, a))])
    for coeff in U[A.rank():, :].tolist():
        z = unit
        for k, r in zip(coeff, rel):
            z = mul(z, power(r, k))
        assert not any(z[0])
        rows.append(z[1])
    C = smith_normal_form(Matrix(rows), domain=ZZ)
    assert [abs(x) for x in D.diagonal() if abs(x) != 1] == [2] * 3 + [0] * 4
    assert [abs(x) for x in C.diagonal() if abs(x) != 1] == [2] * 14 + [0] * 3
    print(g['index'], n, len(W), max(map(len, W)), list(D.diagonal()), collections.Counter(C.diagonal()))
if __name__ == '__main__':
    from verify import indices
    assert [g["index"] for g in data] == indices
    for g in data:
        calculate(g)
    print("PASS all five integral Smith profiles")
