"""Fixed-complement unipotent transporter.
Solve for integer u (len m) with C0 + sum_j u_j Cj integral and det ±1.
Method: direct integer-linear-system solve of the N = n^2 integrality congruences in m variables."""
import sympy as s

def solve_transporter(C0, Cs):
    n = C0.rows
    assert C0.cols == n and all(C.shape == (n, n) for C in Cs)
    m = len(Cs)
    if m == 0:
        if all(v.q == 1 for v in C0) and abs(C0.det()) == 1:
            return {"status": "witness", "parameters": [], "matrix": C0}
        return {"status": "integrality_obstruction"}

    b = s.Matrix([C0[r, c] for r in range(n) for c in range(n)])       # N vector
    A = s.Matrix.hstack(*[s.Matrix([Cj[r, c] for r in range(n) for c in range(n)]) for Cj in Cs])  # N×m
    N = n * n

    # Build integer congruences: for each row k, Σ_j Aint[k,j] u_j ≡ rhs_k (mod d_k)
    congruences = []
    for k in range(N):
        den = s.ilcm(*[v.q for v in [b[k]] + [A[k, j] for j in range(m)]])
        if den == 0:
            continue
        Aint = [int(den * A[k, j]) for j in range(m)]
        rhs = (-int(den * b[k])) % den
        # skip trivial mod-1 congruence
        if den == 1:
            if rhs != 0:
                return {"status": "obstruction", "row": k}
            continue
        congruences.append((Aint, den, rhs))

    if not congruences:
        # no integrality constraints: any integer u works; try u=0
        return _build_witness(C0, Cs, [0]*m, n)

    # Solve system of congruences Σ_j Aint[j] u_j ≡ rhs (mod den) simultaneously for u ∈ Z^m.
    # Convert to an integer linear system: Σ_j Aint[j] u_j - den q = rhs.
    K = len(congruences)
    M = s.zeros(K, m + K)
    r = s.zeros(K, 1)
    for i, (Aint, den, rhs) in enumerate(congruences):
        for j in range(m):
            M[i, j] = Aint[j]
        M[i, m + i] = -den
        r[i] = rhs

    # Solve M [u; q] = r over the integers via Smith normal form.
    sol = _smith_solve(M, r)
    if sol is None:
        return {"status": "obstruction"}
    u = sol[:m, 0]
    # u is a particular integer solution; also need the homogeneous nullspace (integer kernel) for det.
    params = [int(v) for v in u]
    res = _build_witness(C0, Cs, params, n)
    if res["status"] == "witness":
        return res
    # particular solution fails det; search the integer nullspace of M (small offsets).
    ker = _integer_kernel(M)
    # try small combinations of the nullspace basis
    for coeffs in _small_coeffs(ker.cols, radius=1):
        u2 = u + ker * s.Matrix(coeffs)
        res2 = _build_witness(C0, Cs, [int(v) for v in u2[:m,0]], n)
        if res2["status"] == "witness":
            return res2
    return res  # det_failed with best params

def _build_witness(C0, Cs, params, n):
    u = s.Matrix(params)
    P = C0 + sum((params[j] * Cs[j] for j in range(len(Cs))), s.zeros(n))
    integral = all(v.q == 1 for v in P)
    det = P.det() if integral else None
    if integral and abs(det) == 1:
        return {"status": "witness", "parameters": params, "matrix": P}
    return {"status": "det_failed", "parameters": params, "matrix": P,
            "integral": bool(integral), "det": str(det)}

def _smith_solve(M, r):
    from sympy.polys.matrices import DomainMatrix
    from sympy.polys.matrices.normalforms import smith_normal_decomp
    try:
        D, U, V = smith_normal_decomp(DomainMatrix.from_Matrix(M).convert_to(s.ZZ))
    except Exception as e:
        # fallback: sympy Matrix smith via hermite? just return None
        return None
    D, U, V = [x.to_Matrix() for x in (D, U, V)]
    y = U * r
    w = s.zeros(M.cols, 1)
    for i in range(min(D.rows, D.cols)):
        d = D[i, i]
        if d == 0:
            if y[i] != 0:
                return None
        else:
            if y[i] % d != 0:
                return None
            w[i] = y[i] / d
    return V * w

def _integer_kernel(M):
    from sympy.polys.matrices import DomainMatrix
    from sympy.polys.matrices.normalforms import smith_normal_decomp
    try:
        D, U, V = smith_normal_decomp(DomainMatrix.from_Matrix(M).convert_to(s.ZZ))
    except Exception:
        return s.zeros(M.cols, 0)
    D, U, V = [x.to_Matrix() for x in (D, U, V)]
    # integer kernel basis: columns of V with D[i,i]=0 (or i beyond rank)
    cols = []
    rank = D.rank()
    for j in range(V.cols):
        v = V[:, j]
        if all(M * v == 0 for _ in [0]):
            # check M v == 0
            if M * v == s.zeros(M.rows, 1):
                cols.append(v)
    if not cols:
        return s.zeros(M.cols, 0)
    # reduce to a basis
    basis = []
    for v in cols:
        if s.Matrix.hstack(*(basis + [v])).rank() > len(basis):
            basis.append(v)
    return s.Matrix.hstack(*basis) if basis else s.zeros(M.cols, 0)

def _small_coeffs(k, radius):
    import itertools
    if k == 0:
        yield []
        return
    for c in itertools.product(range(-radius, radius+1), repeat=k):
        yield list(c)
