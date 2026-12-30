"""Exact graded dimensions via sparse degree-lex echelon reduction."""
from itertools import product
from sympy import QQ
from central_lift_exact import FREE, bracket, eliminate, ideal_rows


def insert(row, basis, index):
    vector = {index[w]: QQ.convert(a) for w, a in row.items() if a}
    while vector:
        j = min(vector)
        scalar = vector[j]
        if j not in basis:
            basis[j] = {col: value/scalar for col, value in vector.items()}
            return 1
        for col, value in basis[j].items():
            v = vector.get(col, 0) - scalar*value
            if v:
                vector[col] = v
            else:
                vector.pop(col, None)
    return 0


def check(free, reverse, d):
    _, residuals, _ = eliminate(d, free, reverse)
    cols = [w for n in range(2, d+1) for w in product(free, repeat=n)]
    index = {w: j for j, w in enumerate(cols)}
    basis = {}
    count = 0
    for row in ideal_rows(residuals, free, d):
        insert(row, basis, index)
        count += 1
    lengths = [len(cols[j]) for j in basis]
    ranks = [sum(k <= n for k in lengths) for n in range(2, d+1)]
    dims = [4**n-lengths.count(n) for n in range(2, d+1)]
    axes = [{(a,): 1} for a in free[1:]]
    lie = axes
    bracket_dims = []
    for n in range(2, d+1):
        lie = [bracket(a, b, n) for a in axes for b in lie]
        cutoff = sum(4**k for k in range(2, n+1))
        truncated = {j: {k: v for k, v in row.items() if k < cutoff}
                     for j, row in basis.items() if j < cutoff}
        bracket_dims.append(sum(insert(row, truncated, index) for row in lie))
    print(free, (count, len(cols)), ranks, dims, bracket_dims)
    return ranks, dims, bracket_dims


if __name__ == '__main__':
    target = ([3, 27, 162, 822], [13, 40, 121, 364], [3, 8, 18, 48])
    for free, reverse in [(FREE, False), ((19, 4, 6, 7), False)]:
        result = check(free, reverse, 4)
        assert result == tuple(row[:3] for row in target)
    result = check((19, 26, 27, 28), True, 5)
    assert result == target
