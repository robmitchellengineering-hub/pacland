"""General cubic-tensor infinitesimal-stabiliser engine.

Given an arbitrary cubic tensor T (an n×n×n array of exact rationals), compute the Lie-algebra
stabiliser: the subspace of gl(n) matrices X with X·T = 0, where gl(n) acts on each tensor factor,
(X·T)[i,j,k] = Σ_a X[i,a]T[a,j,k] + X[j,a]T[i,a,k] + X[k,a]T[i,j,a].

General-purpose: accepts any tensor; the H cubic tensor is a regression case, not a hardcoded
answer. Exact rational arithmetic (sympy). Boundary: the stabiliser of a tensor is NOT an
identification of the tensor's source.
"""
from __future__ import annotations
import sympy as sp


def stabilizer_of_cubic_tensor(T):
    """Return the infinitesimal stabiliser {X ∈ gl(n) : X·T = 0} as a list of n×n basis matrices.

    T: an n×n×n nested list of exact rationals (int/str/Fraction) over a common n.
    """
    n = len(T)
    if not all(len(row) == n and all(len(sl) == n for sl in row) for row in T):
        raise ValueError("T must be an n×n×n cube")
    # flatten T to a vector, index [i,j,k] -> i*n^2 + j*n + k
    def idx(i, j, k): return i * n * n + j * n + k

    # for each basis matrix E[ab] (a,b in 0..n-1), compute its action on T
    columns = []
    for a in range(n):
        for b in range(n):
            col = [0] * (n ** 3)
            for i in range(n):
                for j in range(n):
                    for k in range(n):
                        v = 0
                        if i == a:  # X[i,a]T[a,j,k] with X[i,a]=1 -> i==a, a==b
                            v += T[b][j][k] if b < n else 0
                        if j == a:
                            v += T[i][b][k]
                        if k == a:
                            v += T[i][j][b]
                        col[idx(i, j, k)] = v
            columns.append(col)

    M = sp.Matrix([[sp.Rational(x) for x in col] for col in columns]).T  # n^3 × n^2
    null = M.nullspace()
    # each nullspace vector is an n^2-vector (the entries of X in row-major order)
    basis = []
    for v in null:
        X = [[sp.Rational(v[r * n + c]) for c in range(n)] for r in range(n)]
        basis.append(X)
    return {"dimension": len(basis), "basis": basis, "n": n,
            "scope": "infinitesimal stabiliser of the supplied cubic tensor; NOT an identification of its source"}
