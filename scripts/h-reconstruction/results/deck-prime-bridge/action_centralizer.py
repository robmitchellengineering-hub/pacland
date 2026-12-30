"""Finite checks for the centralizer proof. Uses the cubic action of cube_action."""
from collections import defaultdict
from itertools import product
from sympy import Rational, zeros
from central_lift_exact import WORDS, add, bracket
from cube_action import coordinates, quadratic_and_cubic


def substitute(word, table):
    result = []
    for a in word:
        seq = table.get(abs(a), [abs(a)])
        for b in (seq if a > 0 else [-x for x in reversed(seq)]):
            if result and result[-1] == -b:
                result.pop()
            else:
                result.append(b)
    return result


def check_commuting_pair():
    # Solve the five indicated words for 1, 9, 18, 22, 14 successively.
    table = {}
    for label, i, value in [(1, 33, [-24, -19]), (9, 4, [19, 24]),
                            (18, 30, [11, 24]), (22, 6, [-17, 19, -11]),
                            (14, 10, [-17, 19, -11])]:
        word = substitute(WORDS[i-1], table)
        assert word.count(label) + word.count(-label) == 1
        table[label] = value
        assert not substitute(word, table)
    assert substitute(WORDS[25], table) == [-19, -17, 19, 17]
    assert coordinates()[17] == (4, -1, 1, -2)


def derivation():
    _, names, D = quadratic_and_cubic()
    X, U, Z = [{(a,): 1} for a in 'xuz']
    # U = X - Y + 2Z. Compute twice the degree-two derivation.
    v = dict(X=X, Y={('x',): 1, ('u',): -1, ('z',): 2}, Z=Z)
    assert D[0, :] - D[1, :] + 2*D[2, :] == zeros(1, 8)
    result = {'u': {}}
    k = bracket(X, Z, 2)
    for i, letter in [(0, 'x'), (2, 'z')]:
        p = {}
        for (a, b, c), value in zip(names, D.row(i)):
            p = add(p, bracket(v[a], bracket(v[b], v[c], 3), 3), 2*value)
        assert all(w.count('u') <= 1 for w in p)
        assert {w: t for w, t in p.items() if 'u' not in w} == bracket(k, v[letter.upper()], 3)
        result[letter] = p
    return result, k


def apply(delta, w):
    out = {}
    for i, a in enumerate(w):
        out = add(out, {w[:i]+v+w[i+1:]: b for v, b in delta[a].items()})
    return out


def verify():
    check_commuting_pair()
    delta, k = derivation()
    dk = {}
    for w, t in k.items():
        dk = add(dk, apply(delta, w), t)
    split = defaultdict(int)
    for w, t in dk.items():
        assert w.count('u') == 1
        left, right = ''.join(w).split('u')
        split[''.join(sorted(left)), ''.join(sorted(right))] += t
    # Top x,z-degree in the two adjoining Heisenberg blocks.
    assert split['x', 'zz'] == -1
    print('g17 and g19 commute. Cubic fixed direction X-Y+2Z.')
    print('Coefficient of x | zz in twice the action on [x,z] = -1.')
    # Independent bounded check on the associative algebra over Q.
    for n in range(1, 6):
        pivots = {}
        for w in product('xuz', repeat=n):
            row = apply(delta, w)
            while row:
                j = min(row)
                if j not in pivots:
                    pivots[j] = {v: Rational(t, row[j]) for v, t in row.items()}
                    break
                row = add(row, pivots[j], -row[j])
        assert len(pivots) == 3**n-1
        assert not apply(delta, ('u',)*n)
        print('degree', n, 'rank', len(pivots), 'nullity 1')


if __name__ == '__main__':
    verify()
