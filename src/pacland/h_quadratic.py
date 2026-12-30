"""Quadratic-ring structure recovery from a 2x2 interaction (multiplication) matrix.

Given a 2x2 integer matrix M, recover the underlying quadratic ring structure:
- trace t = tr(M), determinant d = det(M);
- minimal polynomial x^2 - t x + d = 0;
- discriminant D = t^2 - 4d;
- norm form N(a,b) = a^2 + t ab + d b^2;
- the (primitive) cube-root-of-unity / Eisenstein case: t = -1, d = 1, D = -3, x^2+x+1=0.

Blinded experiment B: recover the Eisenstein structure from the interaction matrix alone.
"""
from __future__ import annotations
import sympy as sp


def recover_quadratic_structure(M, scale_den=None):
    """M: 2x2 integer matrix (the multiplication matrix). scale_den: optional denominator to divide out first."""
    if scale_den is not None:
        M = [[sp.Rational(M[r][c], scale_den) for c in range(2)] for r in range(2)]
    else:
        M = [[sp.Rational(x) for x in row] for row in M]
    m = sp.Matrix(M)
    t = sp.simplify(m.trace())
    d = sp.simplify(m.det())
    D = sp.simplify(t**2 - 4 * d)
    # minimal polynomial check: M^2 - t M + d I = 0 (Cayley-Hamilton, but verify)
    ch = m**2 - t * m + d * sp.eye(2)
    satisfies_char = all(sp.simplify(x) == 0 for x in ch)
    return {
        "trace": t, "determinant": d, "discriminant": D,
        "minimal_polynomial": f"x^2 - ({t})x + ({d})",
        "norm_form": f"a^2 + ({t})ab + ({d})b^2",
        "satisfies_characteristic": satisfies_char,
        "is_eisenstein": (t == -1 and d == 1 and D == -3),
        "eisenstein": {"omega": "primitive cube root of unity, x^2+x+1=0", "norm": "a^2 - ab + b^2",
                       "units": "±1, ±ω, ±ω²  (hexagonal symmetry, order 6)", "discriminant": -3}
        if (t == -1 and d == 1) else None,
        "scope": "quadratic-ring structure recovered from the interaction matrix; NOT an identification of H",
    }
