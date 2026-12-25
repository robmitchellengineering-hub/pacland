"""Corrected transporter: rational affine coset (not integer-only).
U = {u : C0 + Σ u_j Cj ∈ M_n(Z)} = u0 + L, full coset preserved; det is a separate condition."""
import sympy as s
from sympy.polys.matrices import DomainMatrix
from sympy.polys.matrices.normalforms import smith_normal_decomp

def transporter_coset(C0, Cs):
    n = C0.rows; m = len(Cs)
    b = s.Matrix([C0[r,c] for r in range(n) for c in range(n)])
    A = s.Matrix.hstack(*[s.Matrix([Cj[r,c] for r in range(n) for c in range(n)]) for Cj in Cs])
    N = n*n
    # particular solution u0: A u0 = -b (so A u0 + b = 0 ∈ Z^N)
    try:
        u0, params = A.gauss_jordan_solve(-b)
    except ValueError:
        return {"status": "empty_coset", "reason": "-b not in rational image of A"}
    u0 = u0.subs({v: 0 for v in params})
    # lattice L = {u : A u ∈ Z^N}. Clear denominators, Smith normal form.
    if m == 0:
        L = s.zeros(0, 0)
    else:
        den = s.ilcm(*[s.Rational(x).q for x in A])
        Aint = (A*den).applyfunc(int)
        D, U, V = smith_normal_decomp(DomainMatrix.from_Matrix(Aint).convert_to(s.ZZ))
        D, U, V = [x.to_Matrix() for x in (D, U, V)]
        diag = [D[i,i] for i in range(m)]
        Vinv = V.inv()
        # L = {Vinv w : d_i w_i ∈ Z} = Vinv diag(1/d_i) Z^m  (d_i>0; d_i=0 -> free rational dir)
        cols = []
        rank_ok = True
        for j in range(m):
            dj = diag[j]
            if dj == 0:
                rank_ok = False  # free rational direction: not a lattice
            w = s.zeros(m,1); w[j] = s.Rational(1, dj)
            cols.append(Vinv * w)
        L = s.Matrix.hstack(*cols) if cols else s.zeros(m,0)
    # verify: A*(u0 + L e) + b should be integral for any integer e
    # check u0 itself gives integral (A u0 + b = 0)
    assert s.simplify(A*u0 + b) == s.zeros(N,1), "u0 not exact"
    # verify L: A*L columns are integral
    if m > 0:
        AL = A*L
        integral = all(s.Rational(x).q == 1 for x in AL)
    else:
        integral = True
    return {"status": "coset", "u0": u0, "L": L, "L_integral": bool(integral),
            "rank_ok": rank_ok, "params": m}

if __name__ == "__main__":
    I2 = s.eye(2)
    # diag(1/2,1/2)+uI: rational u=-1/2 works (integer solver would miss it)
    r = transporter_coset(s.Matrix([[s.Rational(1,2),0],[0,s.Rational(1,2)]]), [I2])
    print("diag(1/2,1/2)+uI:", r["status"], "u0=", list(r["u0"]), "L=", r["L"].tolist() if r["params"]>0 else "[]", "L_integral", r["L_integral"])
    # diag(1/2, 2)+uI: (1/2+u)(2+u)=±1 -> u=-1/2 or -3/2, but (1/2+u) integral needs u=1/2+Z, (2+u) integral auto. u=1/2: det=(1)(5/2)=5/2≠±1. No solution.
    r2 = transporter_coset(s.Matrix([[s.Rational(1,2),0],[0,2]]), [I2])
    print("diag(1/2,2)+uI:", r2["status"], "u0=", list(r2["u0"]))
