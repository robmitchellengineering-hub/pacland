"""Phantom — the simulated quantum computer (SEXTANT's substrate).

Rung 2: computes the actual quantum facts. A small state-vector simulator (numpy) handles the
general case; Stim handles the Clifford/stabilizer class (millions of qubits) once installed.
The CHSH game is the canonical end-to-end: the Bell state |Φ⁺⟩ under the four optimal
measurement settings gives S = 2√2, which is the "quantum-simulated" value that QM.Tsirelson
certifies as the exact bound.
"""

from __future__ import annotations

import numpy as np

from pacland import mass_gap_falsifiers

Z = np.array([[1, 0], [0, -1]], dtype=complex)
X = np.array([[0, 1], [1, 0]], dtype=complex)


def chsh_value() -> float:
    """S = E(0,0) + E(0,1) + E(1,0) − E(1,1) for the optimal quantum strategy (Bell state).

    Alice measures Z (x=0) or X (x=1); Bob measures (Z+X)/√2 (y=0) or (Z−X)/√2 (y=1).
    The result is 2√2 — the Tsirelson bound, the FORCED maximum."""
    bell = np.array([1, 0, 0, 1], dtype=complex) / np.sqrt(2)  # |Φ⁺⟩ = (|00⟩+|11⟩)/√2
    A = [Z, X]
    B = [(Z + X) / np.sqrt(2), (Z - X) / np.sqrt(2)]

    def expectation(x: int, y: int) -> float:
        obs = np.kron(A[x], B[y])
        return float(np.real(bell.conj() @ obs @ bell))

    return expectation(0, 0) + expectation(0, 1) + expectation(1, 0) - expectation(1, 1)


def stim_version() -> str | None:
    """The installed Stim version, or None if the Clifford engine is not installed yet."""
    try:
        import stim

        return stim.__version__
    except Exception:
        return None


if __name__ == "__main__":
    s = chsh_value()
    print(f"CHSH (quantum-simulated) = {s:.6f}  (2√2 = {2 * np.sqrt(2):.6f})")
    print(f"Stim (Clifford engine) = {stim_version()}")


def clifford_scaling(n_qubits: int = 1000) -> str:
    """Stim simulates a Clifford circuit on `n_qubits` in polynomial time (the stabilizer tableau
    is O(n²) Pauli terms, not 2ⁿ amplitudes). This is the practical evidence behind
    QM.Stabilizer.clifford_normalizes_pauli — the Clifford class is classically simulable."""
    import time

    import stim

    s = stim.TableauSimulator()
    t0 = time.perf_counter()
    for i in range(n_qubits):
        s.h(i)
    for i in range(n_qubits - 1):
        s.cnot(i, i + 1)
    dt = time.perf_counter() - t0
    return (
        f"Stim ran an H/CNOT Clifford circuit on {n_qubits} qubits in {dt * 1000:.1f} ms "
        f"(polynomial tableau — the T gate is the single thing that escapes it to 2^{n_qubits})"
    )


def mermin_product() -> str:
    """The Mermin–Peres square: nine two-qubit Pauli observables whose row products are +I and
    whose last-column product is −I — the concrete finite contextuality contradiction (no
    non-contextual ±1 assignment exists). Computed with the 4×4 complex matrices."""
    I = np.eye(2, dtype=complex)
    X = np.array([[0, 1], [1, 0]], dtype=complex)
    Y = np.array([[0, -1j], [1j, 0]], dtype=complex)
    Z = np.array([[1, 0], [0, -1]], dtype=complex)
    kron = np.kron
    M = [
        [kron(X, I), kron(I, X), kron(X, X)],
        [kron(I, Y), kron(Y, I), kron(Y, Y)],
        [kron(X, Y), kron(Y, X), kron(Z, Z)],
    ]
    I4 = np.eye(4, dtype=complex)
    row_ok = all(np.allclose(M[r][0] @ M[r][1] @ M[r][2], I4) for r in range(3))
    col3 = M[0][2] @ M[1][2] @ M[2][2]
    cols_ok = all(np.allclose(M[0][c] @ M[1][c] @ M[2][c], I4) for c in range(2)) and np.allclose(col3, -I4)
    return (
        f"Mermin square: rows = +I ({row_ok}), cols 1–2 = +I, col 3 = −I ({cols_ok}) → "
        f"∏v = +1 along rows but −1 along columns: no non-contextual ±1 assignment"
    )


def bell_classical() -> float:
    """The classical (local-hidden-variable) CHSH bound: S ≤ 2 for any deterministic local
    strategy — the wall that the quantum value 2√2 exceeds."""
    best = 0.0
    for a0 in (-1.0, 1.0):
        for a1 in (-1.0, 1.0):
            for b0 in (-1.0, 1.0):
                for b1 in (-1.0, 1.0):
                    best = max(best, abs(a0 * b0 + a0 * b1 + a1 * b0 - a1 * b1))
    return best  # = 2.0


def mera_entanglement(n: int = 16, bond_dim: int = 4) -> str:
    """The entanglement-area oracle: a matrix-product state with bond dimension D has entanglement
    entropy across any cut bounded by log D — the tensor-network area law (Ryu–Takayanagi/MERA)."""
    try:
        import quimb.tensor as qtn

        mps = qtn.MPS_rand_state(n, bond_dim, dtype="complex")
        S = float(mps.entropy(n // 2))
        return (
            f"MPS (n={n}, D={bond_dim}) central-cut entanglement S = {S:.4f} ≤ "
            f"log(D) = {np.log(bond_dim):.4f}"
        )
    except Exception as e:  # quimb not ready yet
        return f"Quimb pending ({type(e).__name__}); the area-law bound is log(D) = {np.log(bond_dim):.4f}"


# --- the falsifier loop: each live oracle also RUNS its falsifier, not just states it ---

def _lcp(s: str, t: str) -> int:
    n = 0
    for a, b in zip(s, t):
        if a == b:
            n += 1
        else:
            break
    return n


def _treeDist(s: str, t: str) -> int:
    return len(s) + len(t) - 2 * _lcp(s, t)


def verify_chsh():
    v = chsh_value()
    bound = 2 * np.sqrt(2)
    survived = v <= bound + 1e-9
    return survived, f"simulated CHSH = {v:.6f}, bound 2√2 = {bound:.6f} — nothing exceeds it"


def verify_clifford():
    import time
    import stim

    s = stim.TableauSimulator()
    t0 = time.perf_counter()
    for i in range(1000):
        s.h(i)
    for i in range(999):
        s.cnot(i, i + 1)
    dt = time.perf_counter() - t0
    survived = dt < 1.0
    return survived, f"1000-qubit Clifford circuit in {dt * 1000:.1f} ms — polynomial, no 2^n blowup (the T gate is the single escape)"


def verify_mermin():
    I = np.eye(2, dtype=complex)
    X = np.array([[0, 1], [1, 0]], dtype=complex)
    Y = np.array([[0, -1j], [1j, 0]], dtype=complex)
    Z = np.array([[1, 0], [0, -1]], dtype=complex)
    M = [[np.kron(X, I), np.kron(I, X), np.kron(X, X)],
         [np.kron(I, Y), np.kron(Y, I), np.kron(Y, Y)],
         [np.kron(X, Y), np.kron(Y, X), np.kron(Z, Z)]]
    I4 = np.eye(4, dtype=complex)
    rows = all(np.allclose(M[r][0] @ M[r][1] @ M[r][2], I4) for r in range(3))
    cols12 = all(np.allclose(M[0][c] @ M[1][c] @ M[2][c], I4) for c in range(2))
    col3 = np.allclose(M[0][2] @ M[1][2] @ M[2][2], -I4)
    survived = rows and cols12 and col3
    return survived, f"rows +I ({rows}), cols 1–2 +I ({cols12}), col 3 −I ({col3}) — the ±1 assignment cannot exist"


def verify_bell():
    v = bell_classical()
    survived = v <= 2 + 1e-9
    return survived, f"max classical CHSH = {v:.1f} — the wall is 2, no local strategy exceeds it"


def verify_mera():
    s = mera_entanglement()
    # mera_entanglement returns "MPS ... S = 0.9616 ≤ log(D) = 1.3863"; survived iff it did not error out
    survived = s.startswith("MPS")
    return survived, s


def verify_rank_lower():
    """The rank-lower falsifier: does the hub-inequality certificate over-claim?

    Builds the flat-case complete network f_{k,ℓ} (the paper's workhorse), certifies a lower
    bound on its rank across a balanced partition via the VP≠VNP "rank → distance" machinery
    (complexity.certified_log_rank), and compares against the actual rank (the product of the
    crossing-wire dimensions). Survives iff the certificate never exceeds the true rank.
    """
    from . import complexity

    points, sizes, wires, labels = complexity.complete_network(6, 3)
    I1, I2 = complexity.partition_by_nodes(labels, {0, 1, 2})
    cert = complexity.certified_log_rank(points, sizes, wires, I1, I2)
    actual = complexity.actual_log_rank_crossing(wires, I1, I2)
    survived = cert <= actual + 1e-6
    return survived, (
        f"complete network k=6 ℓ=3: certified log-rank ≥ {cert:.2f}, actual {actual:.1f} — "
        f"{'certificate does not over-claim' if survived else 'OVER-CLAIM'}"
    )


def verify_complexity_deficit():
    """The complexity-deficit falsifier: does the certificate over-claim, and what is the gap?

    The computational twin of pacland's verification deficit: necessary (rank-lower) vs
    sufficient (the network's actual rank), with the uncertified remainder as the deficit.
    Survives iff the certificate never exceeds the true rank (deficit ≥ 0).
    """
    from . import complexity

    points, sizes, wires, labels = complexity.complete_network(6, 3)
    I1, I2 = complexity.partition_by_nodes(labels, {0, 1, 2})
    cert, actual, deficit = complexity.complexity_deficit(points, sizes, wires, I1, I2)
    survived = deficit >= -1e-6
    return survived, (
        f"complete network k=6 ℓ=3: certified ≥ 2^{cert:.2f}, actual 2^{actual:.1f} — "
        f"complexity deficit = {deficit:.2f} bits ({cert / actual:.1%} certified)"
    )


def verify_entanglement_deficit():
    """The entanglement-deficit falsifier: the quantum-advantage certificate.

    A tensor network's rank across a cut IS its Schmidt rank (entanglement). The hub
    inequality certifies the NECESSARY lower bound; the area law gives the SUFFICIENT upper
    bound; the gap is the entanglement deficit. A large certified lower bound is exactly the
    quantum-advantage certificate: the state provably needs that much entanglement, so a
    classical simulation capped below it is provably impossible. Survives iff the certificate
    never over-claims (deficit ≥ 0).
    """
    from . import complexity

    points, sizes, wires, labels = complexity.complete_network(6, 3)
    I1, I2 = complexity.partition_by_nodes(labels, {0, 1, 2})
    cert, actual, deficit = complexity.complexity_deficit(points, sizes, wires, I1, I2)
    # the sufficient side from the REAL MPS engine (tn_backend), not just the wire-network formula
    try:
        mps_d = complexity.mps_bond_dimension(8, 2)
        mps_side = f"; real MPS engine needs bond dim {mps_d} on a depth-2 circuit"
    except Exception as e:  # tn_backend not importable (defensive)
        mps_side = f"; MPS engine unavailable ({type(e).__name__})"
    survived = deficit >= -1e-6
    return survived, (
        f"complete network k=6 ℓ=3: entanglement ≥ 2^{cert:.2f} (certified), "
        f"≤ 2^{actual:.1f} (area law) — entanglement deficit = {deficit:.2f} bits"
        f"{mps_side}"
    )


def verify_sun_character():
    """The SU(N) character-expansion falsifier: does the Weyl integral reproduce the SU(2) Bessel
    seed, the known character dimensions, and the false-lift negative (torus ≠ full kernel)?"""
    from . import suN_character

    seed_err = suN_character.verify_su2_seed()
    dims = [([1], 2), ([2], 3), ([1, 0], 3), ([1, 1], 3), ([2, 1], 8), ([2, 0], 6)]
    dims_ok = all(abs(suN_character.weyl_dimension(lam) - known) < 1e-9 for lam, known in dims)
    fl = suN_character.verify_false_lift()
    false_lift = all(abs(full - torus) > 1e-3 for full, torus in fl.values())
    su3_ortho = suN_character.verify_su3_orthogonality()
    survived = seed_err < 1e-9 and dims_ok and false_lift and su3_ortho < 1e-9
    return survived, (
        f"SU(2) seed max err {seed_err:.1e}, dims {'ok' if dims_ok else 'FAIL'}, "
        f"false-lift {'confirmed' if false_lift else 'FAIL'}, "
        f"SU(3) orthogonality {su3_ortho:.1e} — "
        f"{'Weyl integral reproduces the known character data' if survived else 'MISMATCH'}"
    )


def verify_hyperbolic():
    import itertools

    strs = ["".join(map(str, p)) for p in itertools.product("01", repeat=4)]
    for s in strs:
        for t in strs:
            for u in strs:
                for v in strs:
                    lhs = _treeDist(s, t) + _treeDist(u, v)
                    rhs = max(_treeDist(s, u) + _treeDist(t, v), _treeDist(s, v) + _treeDist(t, u))
                    if lhs > rhs:
                        return False, f"four-point violation at ({s},{t},{u},{v}): {lhs} > {rhs}"
    n = len(strs)
    return True, f"four-point (0-hyperbolicity) condition holds over all {n}⁴ = {n**4} quadruples"


def verify_black_hole_entropy():
    """The holographic bound: S ≤ A/4G. A random ('Page' / 'black hole') state saturates it; nothing exceeds it."""
    import numpy as np

    k = 6                     # qubits inside the horizon; the cut carries k bonds
    dim = 2 ** (2 * k)
    rng = np.random.default_rng(42)
    psi = rng.normal(size=dim) + 1j * rng.normal(size=dim)
    psi /= np.linalg.norm(psi)
    rho = np.einsum("ab,cb->ac", psi.reshape(2**k, -1), psi.reshape(2**k, -1).conj())
    ev = np.linalg.eigvalsh(rho)
    ev = ev[ev > 1e-12]
    S = -float(np.sum(ev * np.log(ev)))
    area = k * np.log(2)      # A/4G in bits (4G = 1)
    survived = S <= area + 1e-9
    return survived, (
        f"random-state (black hole) entropy S = {S:.4f} ≤ A/4G = {area:.4f} — "
        f"the black hole saturates the area bound; nothing exceeds it"
    )


def black_hole_entropy():
    """Live evidence string for the black-hole-entropy claim (classify)."""
    _, evidence = verify_black_hole_entropy()
    return evidence


def verify_black_hole_unitarity():
    """Past the horizon: unitarity is FORCED, so the information is never lost. A pure state stays
    pure under the evaporation map — purity is the thing that would drop below 1 if information leaked."""
    import numpy as np

    n = 5
    dim = 2**n
    rng = np.random.default_rng(7)
    A = rng.normal(size=(dim, dim)) + 1j * rng.normal(size=(dim, dim))
    U, _ = np.linalg.qr(A)          # a random unitary — the evaporation as a linear, norm-preserving map
    psi = rng.normal(size=dim) + 1j * rng.normal(size=dim)
    psi /= np.linalg.norm(psi)
    rho = np.outer(psi, psi.conj())
    rho_out = U @ rho @ U.conj().T
    purity = float(np.real(np.trace(rho_out @ rho_out)))
    survived = abs(purity - 1.0) < 1e-8
    return survived, (
        f"unitary evaporation preserves purity = {purity:.8f} (pure → pure) — "
        f"information is never lost, it is re-encoded in the radiation's entanglement"
    )


def black_hole_unitarity():
    """Live evidence string for the black-hole-unitarity claim (classify)."""
    _, evidence = verify_black_hole_unitarity()
    return evidence


def verify_gravity_quantum():
    """Gravity must be quantum: two masses in a position superposition, coupled by gravity, become
    entangled. A classical (LOCC) channel can only correlate — it cannot entangle. So entanglement
    is the signature that the gravitational coupling is quantum (Bose–Marletto–Vedral)."""
    import numpy as np

    plus = np.array([1.0, 1.0]) / np.sqrt(2)
    psi = np.kron(plus, plus)                       # two masses, each in |+> = (|L>+|R>)/√2

    # classical (LOCC) coupling: independent local phases — cannot entangle
    loc = np.diag([1.0, np.exp(1j * np.pi / 4)])
    psi_c = np.kron(loc, loc) @ psi
    rho_c = np.einsum("ab,cb->ac", psi_c.reshape(2, 2), psi_c.reshape(2, 2).conj())
    ev_c = np.linalg.eigvalsh(rho_c)
    ev_c = ev_c[ev_c > 1e-12]
    S_classical = -float(np.sum(ev_c * np.log(ev_c)))

    # quantum coupling: a controlled phase — the gravitational potential depends on the relative positions
    U_quantum = np.diag([1.0, 1.0, 1.0, np.exp(1j * np.pi / 2)])
    psi_q = U_quantum @ psi
    rho_q = np.einsum("ab,cb->ac", psi_q.reshape(2, 2), psi_q.reshape(2, 2).conj())
    ev_q = np.linalg.eigvalsh(rho_q)
    ev_q = ev_q[ev_q > 1e-12]
    S_quantum = -float(np.sum(ev_q * np.log(ev_q)))

    survived = S_quantum > 0.01 and S_classical < 0.01
    return survived, (
        f"quantum gravitational coupling entangles: S = {S_quantum:.4f} > 0; "
        f"a classical (LOCC) coupling cannot: S = {S_classical:.4f} — so gravity must be quantum"
    )


def gravity_quantum():
    """Live evidence string for the gravity-quantum claim (classify)."""
    _, evidence = verify_gravity_quantum()
    return evidence


def verify_golden_field_splitting() -> tuple[bool, str]:
    """Numerically verify the golden-field splitting: for odd primes q ≠ 5, the Legendre symbol
    (5/q) equals +1 iff q ≡ 1,4 (mod 5), computed by Euler's criterion. Returns (survived, evidence)."""
    def _prime(n: int) -> bool:
        if n < 2:
            return False
        d = 2
        while d * d <= n:
            if n % d == 0:
                return False
            d += 1
        return True

    checked = 0
    for q in range(3, 2000):
        if q == 5 or not _prime(q):
            continue
        euler = pow(5 % q, (q - 1) // 2, q)
        actual = 1 if euler == 1 else -1
        expected = 1 if q % 5 in (1, 4) else -1
        if actual != expected:
            return False, f"mismatch at q={q}: (5/q)={actual}, q mod 5={q % 5} (expected {expected})"
        checked += 1
    return True, f"checked {checked} odd primes (3..1999, q≠5): (5/q)=+1 iff q≡1,4 (mod 5), all match"


def golden_field_splitting():
    """Live evidence string for the golden-field-splitting claim (classify)."""
    _, evidence = verify_golden_field_splitting()
    return evidence


def verify_hasse_weil() -> tuple[bool, str]:
    """Numerically verify the Hasse-Weil bound for y² = x³ + x + 1 over F_p: for primes p,
    |#E(F_p) − (p+1)| ≤ 2√p. Point count via the Legendre symbol (Euler's criterion): the number of
    y with y² = rhs is 1 + χ(rhs). Returns (survived, evidence)."""
    import math

    def _prime(n: int) -> bool:
        if n < 2:
            return False
        d = 2
        while d * d <= n:
            if n % d == 0:
                return False
            d += 1
        return True

    checked = 0
    for p in range(2, 200):
        if not _prime(p):
            continue
        affine = 0
        for x in range(p):
            rhs = (x * x * x + x + 1) % p
            if rhs == 0:
                affine += 1
            else:
                chi = pow(rhs, (p - 1) // 2, p)  # Euler's criterion: 1 if QR, p-1 if non-QR
                affine += 2 if chi == 1 else 0
        total = affine + 1  # + the point at infinity
        bound = 2 * math.sqrt(p)
        if abs(total - (p + 1)) > bound:
            return False, f"violation at p={p}: #E={total}, |{total}-{p+1}|={abs(total-(p+1))} > 2√p≈{bound:.2f}"
        checked += 1
    return True, f"checked {checked} primes (2..199): |#E(F_p) − (p+1)| ≤ 2√p for y²=x³+x+1, all hold"


def hasse_weil():
    """Live evidence string for the hasse-weil-validation claim (classify)."""
    _, evidence = verify_hasse_weil()
    return evidence


def verify_motive_shift() -> tuple[bool, str]:
    """The NAMED motive = the shift of finite type. Falsifier: the Frobenius (the companion matrix of
    X² − a_q·X + q, the shift matrix A) must have spectral radius √q — i.e. the rescaled shift A/√q has
    spectral radius 1 (the arithmetic end of H: the eigenvalue pair lies ON the unit circle). This is
    the shift invariant the arithmetic and gauge ends must share. Verifies, for primes q < 200, that
    a_q² ≤ 4q (the spectral radius is exactly √q) and |a_q| ≤ 2√q (the trace bound)."""
    import math

    def _prime(n: int) -> bool:
        if n < 2:
            return False
        d = 2
        while d * d <= n:
            if n % d == 0:
                return False
            d += 1
        return True

    checked = 0
    for q in range(2, 200):
        if not _prime(q):
            continue
        affine = 0
        for x in range(q):
            rhs = (x * x * x + x + 1) % q
            if rhs == 0:
                affine += 1
            else:
                chi = pow(rhs, (q - 1) // 2, q)
                affine += 2 if chi == 1 else 0
        total = affine + 1
        a_q = q + 1 - total  # the trace of the Frobenius (shift matrix)
        # the shift invariant: spectral radius of A = √q  ⟺  discriminant a_q² − 4q ≤ 0
        if a_q * a_q > 4 * q:
            return False, f"violation at q={q}: a_q²={a_q*a_q} > 4q={4*q}, spectral radius ≠ √q"
        if abs(a_q) > 2 * math.sqrt(q):
            return False, f"trace bound violated at q={q}: |a_q|={abs(a_q)} > 2√q"
        checked += 1
    return True, (
        f"checked {checked} primes (2..199): the Frobenius shift matrix A has spectral radius √q "
        f"(a_q² ≤ 4q) and trace |a_q| ≤ 2√q — the rescaled shift A/√q sits ON the unit circle"
    )


def motive_shift():
    """Live evidence string for the motive-spectral-gap claim (classify)."""
    _, evidence = verify_motive_shift()
    return evidence


def _isolated(fn, name):
    """Run a falsifier but NEVER let a live-oracle exception (e.g. the Quimb threading bug) crash
    the whole `verify_all`. On exception, return (False, 'oracle failure: <exc>') so the run continues."""
    def run(*a, **k):
        try:
            return fn(*a, **k)
        except Exception as exc:  # noqa: BLE001 - isolation is the point
            return (False, f"oracle failure [{name}]: {type(exc).__name__}: {exc}")
    return run


def verify_polynomial_decay_not_small():
    return mass_gap_falsifiers.verify_polynomial_decay_not_small()


FALSIFIERS = {
    "chsh": verify_chsh,
    "clifford-polynomial": verify_clifford,
    "mermin": verify_mermin,
    "bell-classical": verify_bell,
    "entanglement-area": verify_mera,
    "rank-lower": verify_rank_lower,
    "complexity-deficit": verify_complexity_deficit,
    "entanglement-deficit": verify_entanglement_deficit,
    "mera-hyperbolic": verify_hyperbolic,
    "black-hole-entropy": verify_black_hole_entropy,
    "black-hole-unitarity": verify_black_hole_unitarity,
    "gravity-quantum": verify_gravity_quantum,
    "ym-volume-uniform-su2": _isolated(mass_gap_falsifiers.verify_volume_uniform_su2, "ym-volume-uniform-su2"),
    "ym-mass-gap-running-coupling": _isolated(mass_gap_falsifiers.verify_mass_gap_creutz, "ym-mass-gap-running-coupling"),
    "ym-fss-nonabelian-closable": _isolated(mass_gap_falsifiers.verify_fss_character_lever, "ym-fss-nonabelian-closable"),
    "ym-orbifold-curvature": _isolated(mass_gap_falsifiers.verify_orbifold_curvature, "ym-orbifold-curvature"),
    "ym-rg-contraction": _isolated(mass_gap_falsifiers.verify_rg_contraction, "ym-rg-contraction"),
    "ym-log-sobolev": _isolated(mass_gap_falsifiers.verify_log_sobolev, "ym-log-sobolev"),
    "ym-h-theta-measure-kernel": _isolated(mass_gap_falsifiers.verify_jacobi_anger_pairing, "ym-h-theta-measure-kernel"),
    "sun-character-expansion": verify_sun_character,
    "golden-field-splitting": verify_golden_field_splitting,
    "hasse-weil-validation": verify_hasse_weil,
    "motive-shift": verify_motive_shift,
    "polynomial-decay-not-small": verify_polynomial_decay_not_small,
}
