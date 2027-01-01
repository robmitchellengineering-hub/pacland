"""Exact matrix heat-moment localization for common preparations.

The input is an observed/externally certified return bank, not generated evidence
of a continuum gap. Rational arithmetic; finite tests and flatness are distinct.
"""
from fractions import Fraction
import sympy as sp


def _q(x):
    if type(x) not in (int, str):
        raise ValueError("use integers or quoted rational numbers")
    try:
        f = Fraction(x)
    except (ValueError, ZeroDivisionError) as exc:
        raise ValueError("invalid rational") from exc
    return sp.Rational(f.numerator, f.denominator)


def _returns(data):
    if not isinstance(data, list) or len(data) < 3:
        raise ValueError("need at least three return matrices R_0,R_1,R_2")
    m = len(data[0])
    if not m:
        raise ValueError("empty preparation bank")
    complex_data = any(isinstance(x, list) for mat in data for row in mat for x in row)
    out = []
    for mat in data:
        if len(mat) != m or any(len(row) != m for row in mat):
            raise ValueError("all returns must have the same square shape")
        def parts(x):
            if isinstance(x, list):
                if len(x) != 2:
                    raise ValueError("complex entries are [real,imag]")
                return _q(x[0]), _q(x[1])
            return _q(x), sp.S.Zero
        r = sp.Matrix([[parts(x)[0] for x in row] for row in mat])
        i = sp.Matrix([[parts(x)[1] for x in row] for row in mat])
        if r != r.T or i != -i.T:
            raise ValueError("return matrices must be Hermitian")
        # c=u+iv: c*R c = (u,v)^T [[Re R,-Im R],[Im R,Re R]] (u,v).
        out.append(r.row_join(-i).col_join(i.row_join(r)) if complex_data else r)
    return out, m, complex_data


def _psd(A):
    """Rational congruence elimination; return (rank, None) or (None, v)
    with v^T A v < 0. Handles singular matrices and zero-diagonal pivots.
    """
    n = A.rows
    if A.cols != n or A != A.T:
        raise ValueError("expected a symmetric matrix")
    B = A.copy()
    C = sp.eye(n)
    rank = 0
    while B.rows:
        k = next((j for j in range(B.rows) if B[j, j] < 0), None)
        if k is not None:
            return None, C[:, k]
        k = next((j for j in range(B.rows) if B[j, j] > 0), None)
        if k is None:
            for i in range(B.rows):
                for j in range(i+1, B.rows):
                    if B[i, j]:
                        return None, C[:, i] - sp.sign(B[i, j])*C[:, j]
            return rank, None
        keep = [j for j in range(B.rows) if j != k]
        if not keep:
            return rank + 1, None
        row = B.extract([k], keep)
        col = row.T
        pivot = B[k, k]
        C = C[:, keep] - C[:, k] * row / pivot
        B = B.extract(keep, keep) - col * row / pivot
        rank += 1
    return rank, None


def _block(n, f):
    return sp.Matrix.vstack(*(sp.Matrix.hstack(*(f(i,j) for j in range(n)))
                               for i in range(n)))


def _err_norm(E):
    # For symmetric E >= 0 entrywise, |actual A - center A| <= E implies
    # |v^T Delta v| <= max_row_sum(E) * ||v||².
    return max(sum(E[i,j] for j in range(E.cols)) for i in range(E.rows))


def _check(A, E, witness):
    radius = _err_norm(E)
    I = sp.eye(A.rows)
    rank, v = _psd(A + radius*I)
    if v is not None:
        value = (v.T*A*v)[0]
        upper = value + radius*(v.T*v)[0]
        if upper >= 0:
            raise ArithmeticError("internal witness disagreement")
        return dict(status="negative", witness=witness(v),
                    center_form=str(value), upper_form=str(upper),
                    error_norm=str(radius))
    rank, v = _psd(A - radius*I)
    if v is None:
        return dict(status="nonnegative", rank=rank if radius == 0 else None,
                    error_norm=str(radius))
    return dict(status="unresolved", error_norm=str(radius))


def audit(returns, q, depth=None, error=0):
    """Check q*D_n-D_(n+1) on a block Krylov preparation bank.

    D_n=R_n-R_(n+1). With actual positive-contraction heat moments D_n
    = X* T^n X, H=[D_(i+j)] and S=[D_(i+j+1)] are Gram forms.
    qH-S tests all finite polynomials in T applied to X.
    error: nonnegative rational bound for every realified matrix entry of
    R, or a list of one bound per lag. No uncertainty is inferred.
    """
    R, m, cx = _returns(returns)
    q = _q(q)
    if not 0 < q < 1:
        raise ValueError("q must lie strictly between zero and one")
    if depth is None:
        depth = (len(R)-3)//2
    if type(depth) is not int or depth < 0 or len(R) < 2*depth+3:
        raise ValueError("depth k requires R_0 through R_(2k+2)")
    d = R[0].rows
    n = depth+1
    if d*n > 256:
        raise ValueError("block matrix exceeds the 256-row exact-work limit")
    radii = [_q(x) for x in error] if isinstance(error, list) else [_q(error)]*len(R)
    if len(radii) != len(R) or any(x < 0 for x in radii):
        raise ValueError("need a nonnegative error radius per lag")
    D = [a-b for a,b in zip(R,R[1:])]
    E = [a+b for a,b in zip(radii,radii[1:])]
    H = _block(n, lambda i,j:D[i+j])
    S = _block(n, lambda i,j:D[i+j+1])
    EH = _block(n, lambda i,j:E[i+j]*sp.ones(d))
    ES = _block(n, lambda i,j:E[i+j+1]*sp.ones(d))
    def coeff(v):
        rows = []
        for i in range(n):
            a = list(v[i*d:i*d+m])
            if cx:
                b = list(v[i*d+m:(i+1)*d])
                rows.append([[str(x),str(y)] for x,y in zip(a,b)])
            else:
                rows.append([str(x) for x in a])
        return rows

    checks = {name:_check(A,B,coeff) for name,A,B in (
        ("gram",H,EH), ("positive",S,ES), ("contraction",H-S,EH+ES),
        ("requested_rate",q*H-S,q*EH+ES))}
    exact = not any(radii[:2*depth+3])
    admissibility = [checks[k]["status"] for k in ("gram","positive","contraction")]
    if "negative" in admissibility:
        status = "incompatible_heat_moments"
    elif checks["requested_rate"]["status"] == "negative":
        status = "rate_violation_on_test_bank"
    elif checks["requested_rate"]["status"] == "unresolved":
        status = "uncertainty_prevents_decision"
    else:
        status = "finite_bank_pass"
    # No claim of actual representation existence from these necessary tests.
    # Flatness is exact: Gram rank is the dimension of the generated subspace
    # IF the supplied moments arise from a common positive contraction.
    flat = False
    ranks = None
    if exact and all(s=="nonnegative" for s in admissibility):
        r = checks["gram"]["rank"]
        prev = _psd(H[:d*depth,:d*depth])[0] if depth else None
        ranks = [prev,r]
        flat = r == 0 or (depth > 0 and prev == r)
        if flat and status == "finite_bank_pass":
            status = "flat_bank_rate_certificate"
    return dict(status=status,q=str(q),depth=depth,preparations=m,
                complex_entries=cx,rank_pair=ranks,flat=flat,checks=checks,
                used_return_lags=[0,2*depth+2],
                next_return_lags=[2*depth+3,2*depth+4] if not flat else [],
                scope="conditional on same-bank positive-contraction heat moments; "
                      "flatness covers their generated span, not unseen preparations "
                      "or mesh/volume limits",
                universal_certified=False)
