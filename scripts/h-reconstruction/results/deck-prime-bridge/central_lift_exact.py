"""Replay the presentation-0 rational augmentation and central lift tests.

Run with Python 3.10+ and SymPy. All algebra operations use exact coefficients.
Sparse polynomials have tuple keys in the actual free generator labels.
"""
import json
from itertools import combinations, product
from pathlib import Path
from sympy import Matrix, zeros

HERE = Path(__file__).resolve().parent
SOURCE = HERE.parent / 'class2-quotient' / 'PACLAND-recovered-presentations.json'
G = next(g for g in json.loads(SOURCE.read_text()) if g['index'] == 0)
GEN = G['generators']
assert {abs(a) for w in G['words'] for a in w} - set(GEN) == {3, 8, 23}
WORDS = [[a for a in w if abs(a) in GEN] for w in G['words']]
E = Matrix([[w.count(a) - w.count(-a) for a in GEN] for w in WORDS])
FREE = (24, 26, 27, 28)


def add(p, q, scale=1):
    out = p.copy()
    for w, a in q.items():
        b = out.get(w, 0) + scale*a
        if b:
            out[w] = b
        else:
            out.pop(w, None)
    return out


def mul(p, q, d):
    out = {}
    for u, a in p.items():
        for v, b in q.items():
            if len(u) + len(v) <= d:
                out[u+v] = out.get(u+v, 0) + a*b
    return {w: a for w, a in out.items() if a}


def bracket(p, q, d):
    return add(mul(p, q, d), mul(q, p, d), -1)


def evaluate(images, d):
    # All images store g-1. Compute g^(-1)-1 by geometric series.
    factors = images.copy()
    for a, p in images.items():
        inv = {}
        for _ in range(d):
            inv = add({}, add(p, mul(p, inv, d)), -1)
        factors[-a] = inv
        assert not add(add(p, inv), mul(p, inv, d))
    residuals = []
    for word in WORDS:
        r = {}
        for a in word:
            r = add(add(r, factors[a]), mul(r, factors[a], d))
        residuals.append(r)
    return residuals


def dense(rows, cols):
    return Matrix([[r.get(w, 0) for w in cols] for r in rows])


def eliminate(d, free=FREE, reverse=False):
    piv = [i for i, a in enumerate(GEN) if a not in free]
    order = list(range(E.rows))
    if reverse:
        order.reverse()
    selected = [order[i] for i in E[order, :].T.rref()[1]]
    assert len(piv) == len(selected) == 21
    solve = -E.extract(selected, piv).inv()
    images = {a: {(a,): 1} if a in free else {} for a in GEN}
    for n in range(1, d+1):
        mon = list(product(free, repeat=n))
        r = evaluate(images, n)
        coeff = solve * dense([r[i] for i in selected], mon)
        for j, i in enumerate(piv):
            images[GEN[i]].update({w: v for w, v in zip(mon, coeff.row(j)) if v})
    r = evaluate(images, d)
    assert not any(r[i] for i in selected)
    assert all(len(w) >= 2 for p in r for w in p)
    return images, r, selected


def fox_check(images, residuals, free):
    # Ordered second Fox coefficients: prefix tensor signed letter,
    # plus the diagonal contribution for each inverse letter.
    v = dense([images[a] for a in GEN], [(a,) for a in free])
    assert E*v == zeros(E.rows, 4)
    raw = []
    for word in WORDS:
        prefix, q = zeros(4, 1), zeros(4)
        for a in word:
            x = v[GEN.index(abs(a)), :].T * (1 if a > 0 else -1)
            q += prefix*x.T
            if a < 0:
                q += x*x.T
            prefix += x
        assert prefix.is_zero_matrix
        raw.append(list(q))
    raw = Matrix(raw)
    k = Matrix.hstack(*E.T.nullspace()).T
    pairs = list(product(free, repeat=2))
    corrected = raw + E*dense([images[a] for a in GEN], pairs)
    assert corrected == dense(residuals, pairs)
    fox = k*raw
    assert fox.rref()[0][:3, :] == corrected.rref()[0][:3, :]
    assert all(Matrix(4, 4, list(row)).is_anti_symmetric() for row in fox.tolist())
    return [len(m.rref()[1]) for m in (raw, fox, corrected, fox.col_join(corrected))]


def ideal_rows(residuals, free, d):
    for p in residuals:
        for length in range(d-1):
            for left in range(length, -1, -1):
                for t in product(free, repeat=length):
                    yield {t[:left]+w+t[left:]: a for w, a in p.items()
                           if len(w)+length <= d}


def quotient(rows):
    rr, piv = rows.rref()
    keep = [i for i in range(rows.cols) if i not in piv]
    proj = zeros(rows.cols, len(keep))
    for j, i in enumerate(keep):
        proj[i, j] = 1
    for j, i in enumerate(piv):
        proj[i, :] = -rr[j, keep]
    assert (rows*proj).is_zero_matrix
    return proj, list(piv), keep


def cubic(free=FREE, reverse=False):
    images, r, selected = eliminate(3, free, reverse)
    fox = fox_check(images, r, free)
    cols = list(product(free, repeat=2)) + list(product(free, repeat=3))
    R = dense(list(ideal_rows(r, free, 3)), cols)
    assert R.shape == (324, 80)
    q2, piv2, _ = quotient(R[:, :16])
    q, piv, keep = quotient(R)
    X = [{(a,): 1} for a in free]

    def action(p, degree=3):
        blocks = [bracket(p, x, degree) for x in X]
        return (dense(blocks, cols[:16])*q2 if degree == 2
                else dense(blocks, cols)*q).reshape(1, 4*(q2.cols if degree == 2 else q.cols)).T

    radical, = Matrix.hstack(*(action(x, 2) for x in X)).nullspace()
    c = {(a,): v for a, v in zip(free, radical) if v}
    assert c == {w: v for w, v in images[19].items() if len(w) == 1}
    log_c = c.copy()
    for a, v in zip(free, radical):
        log_c = add(log_c, {(a, a): -v/2})
    lie = [bracket(x, y, 2) for x, y in combinations(X[1:], 2)]

    def solve(p, basis):
        A = Matrix.hstack(*(action(b) for b in basis))
        rhs = -action(p)
        aug = A.row_join(rhs)
        rank, full = len(A.rref()[1]), len(aug.rref()[1])
        ans = {'ranks': [rank, full]}
        if rank == full:
            sol, par = A.gauss_jordan_solve(rhs)
            sol = sol.subs({t: 0 for t in par})
            assert A*sol == rhs
            ans['solution'] = list(map(str, sol))
        else:
            idx = list(aug.T.rref()[1])
            square = aug[idx, :]
            witness, = square[:, :-1].T.nullspace()
            assert witness.dot(rhs[idx, :])
            ans.update(rows=idx, witness=list(map(str, witness)),
                       pairing=str(witness.dot(rhs[idx, :])))
        return ans

    return dict(free=free, selected_relators_0_based=selected,
                fox_ranks_raw_projected_eliminated_joint=fox,
                ranks=[len(piv2), len(piv)], radical=list(map(int, radical)),
                associative=solve(c, [{w: 1} for w in cols[:16]]),
                primitive=solve(log_c, lie), log_g19_central=action(images[19]).is_zero_matrix,
                columns=cols, quotient_columns=keep, R=R.tolist())


def obstruction():
    """One functional on degrees 2+3 detecting [19,27] but no [quadratic,27]."""
    free = (19, 26, 27, 28)
    images, r, _ = eliminate(3, free, True)
    pairs = list(product(free, repeat=2))
    cols = pairs + list(product(free, repeat=3))
    R = dense(list(ideal_rows(r, free, 3)), cols)
    q, _, keep = quotient(R)
    functional = q[:, keep.index(cols.index((26, 26, 28)))]
    A = dense([bracket({w: 1}, images[27], 3) for w in pairs], cols)
    value = dense([bracket(images[19], images[27], 3)], cols)*functional
    assert (R*functional).is_zero_matrix and (A*functional).is_zero_matrix
    assert value[0] == 1
    return [[w, a] for w, a in zip(cols, functional) if a]


def report():
    data = cubic()
    data['alternate_checks'] = []
    for free, rev in [(FREE, True), ((19, 4, 6, 7), False), ((19, 26, 27, 28), True)]:
        alt = cubic(free, rev)
        for k in ('associative', 'primitive'):
            assert alt[k]['ranks'] == data[k]['ranks']
        assert alt['ranks'] == data['ranks']
        assert alt['fox_ranks_raw_projected_eliminated_joint'] == [16, 3, 3, 3]
        data['alternate_checks'].append(dict(free=free, reverse=rev, ranks=alt['ranks'],
                                             associative=alt['associative']['ranks'],
                                             primitive=alt['primitive']['ranks']))
    assert data['ranks'] == [3, 27] and data['radical'] == [1, 1, 0, 1]
    assert data['fox_ranks_raw_projected_eliminated_joint'] == [16, 3, 3, 3]
    assert data['associative']['ranks'] == [12, 13] and data['primitive']['ranks'] == [3, 4]
    data['functional_in_19_26_27_28'] = obstruction()
    return data


def encode(x):
    return int(x) if x.is_Integer else str(x)


if __name__ == '__main__':
    # Keep one matrix row per line, with every coefficient exact.
    data = report()
    rows = data.pop('R')
    print(json.dumps(data, default=encode)[:-1] + ', "R": [')
    print(',\n'.join(json.dumps(r, separators=(',', ':'), default=encode) for r in rows))
    print(']}')
