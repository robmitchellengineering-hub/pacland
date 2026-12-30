"""Finite certificate for the all-order rational splitting with a noncentral action.

Python 3.10+ and SymPy. Use uncollapsed squares for the identities and
presentation 0 with the tree deleted for the matrices. Run with assertions.
"""
import json
from itertools import product
from sympy import Matrix, eye, zeros
from central_lift_exact import (E, G, GEN, WORDS, bracket, dense, eliminate,
                                ideal_rows, quotient)

FREE = (19, 26, 27, 28)
PIVOTS = [i for i, a in enumerate(GEN) if a not in FREE]


def rules():
    rewrite = {}
    for i, w in enumerate(G['words'], 1):
        for sign, face in [(1, w), (-1, [-x for x in w[::-1]])]:
            for j in range(4):
                a, b, c, d = face[j:] + face[:j]
                assert (a, b) not in rewrite
                rewrite[a, b] = ((-d, -c), sign*i)
    assert len(rewrite) == 288
    return rewrite


def route(w, start, rewrite):
    faces = []
    for j in (start, 1-start, start):
        rule = rewrite.get(w[j:j+2])
        if rule is None:
            return None, None
        pair, face = rule
        w = w[:j]+pair+w[j+2:]
        faces.append(face)
    return w, faces


def identities():
    rewrite = rules()
    found = {}
    for a, b in rewrite:
        for first, c in rewrite:
            if b != first:
                continue
            w = (a, b, c)
            end, left = route(w, 0, rewrite)
            other, right = route(w, 1, rewrite)
            if end is None or end != other:
                continue
            terms = left + [-i for i in right]
            row = tuple(terms.count(i)-terms.count(-i) for i in range(1, 37))
            if row > tuple(-x for x in row):
                assert len({abs(i) for i in terms}) == 6
                found.setdefault(row, dict(start=w, left=left, right=right, end=end))
    assert len(found) == 12
    B = Matrix(list(found))
    assert B*E == zeros(12, 25)
    assert abs(B[:, 24:].det()) == 16
    return B, list(found.values())


def coordinates():
    ids = [GEN.index(a) for a in FREE]
    N = Matrix.hstack(*E.nullspace())
    V = N*N[ids, :].inv()
    assert V[ids, :] == eye(4) and all(x.is_Integer for x in V)
    return {a: tuple(map(int, v)) for a, v in zip(GEN, V.tolist())}


def linearization():
    """Coefficient of a change in the three conjugation images."""
    v = coordinates()
    rows = []
    for w in WORDS:
        t = 0
        z = zeros(1, 3)
        for a in w:
            c, *xyz = v[abs(a)]
            if a < 0:
                t -= c
            z += (1 if a > 0 else -1)*t*Matrix([xyz])
            if a > 0:
                t += c
        assert t == 0
        rows.append(list(z))
    return E[:, PIVOTS].row_join(Matrix(rows))


def quadratic_and_cubic():
    images, residuals, selected = eliminate(3, FREE)
    assert selected == list(range(21))
    cols = list(product(FREE, repeat=2))+list(product(FREE, repeat=3))
    leading = dense(residuals[21:24], cols[:16])
    C, *axes = [images[a] for a in FREE]
    comm = dense([bracket(C, x, 3) for x in axes], cols)
    sub = [cols.index((19, a)) for a in FREE[1:]]
    L = leading[:, sub]
    assert leading == L*comm[:, :16] and abs(L.det()) == 2
    # Extract the actual cubic action by two independent projections.
    R = dense(list(ideal_rows(residuals, FREE, 3)), cols)
    q, piv, keep = quotient(R)
    assert len(piv) == 27
    # Basis XXY, XXZ, YXY, YXZ, ZXY, ZXZ, YYZ, ZYZ denotes [a,[b,c]].
    names = ['XXY', 'XXZ', 'YXY', 'YXZ', 'ZXY', 'ZXZ', 'YYZ', 'ZYZ']
    X = dict(zip('XYZ', axes))
    polynomials = [bracket(X[a], bracket(X[b], X[c], 3), 3) for a,b,c in names]
    W = dense(polynomials, cols)
    projection = W*q
    assert len(projection.rref()[1]) == 8
    action = projection.T.gauss_jordan_solve((comm*q).T)[0].T
    assert action*projection == comm*q
    assert action.rank() == 2
    diff = comm - L.inv()*dense(residuals[21:24], cols) - action*W
    assert diff[:, :16].is_zero_matrix
    pure = [i for i,w in enumerate(cols) if 19 not in w]
    assert diff[:, pure].is_zero_matrix
    assert action[1, 1] == 1
    return L, names, action


def certify():
    B, cubes = identities()
    M = linearization()
    assert M[:24, :].det() == -64
    assert B*M == zeros(12, 24)
    assert E[:21, PIVOTS].det() == -32
    L, names, D = quadratic_and_cubic()
    schur = M[21:24, 21:] - M[21:24, :21]*M[:21, :21].inv()*M[:21, 21:]
    assert L == schur
    return dict(free=FREE, faces_one_based=True, cubes=cubes,
                det_last_12=int(B[:, 24:].det()), det_first_21=-32,
                det_first_24=-64, quadratic_matrix=L.tolist(),
                nested_brackets=names, cubic_rows_XYZ=D.tolist(),
                cubic_kernel=[list(v) for v in D.T.nullspace()])


if __name__ == '__main__':
    print(json.dumps(certify(), indent=2, default=lambda x: int(x) if x.is_Integer else str(x)))
