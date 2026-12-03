"""SU(N) heat-kernel character expansion — the Weyl ladder's first rung.

Computes ``exp(β·Re Tr U) = Σ_λ c_λ(β)·χ_λ(U)`` for SU(N), where ``χ_λ`` is the Weyl
character (det/det ratio) and ``c_λ(β)`` is the heat-kernel coefficient from the Weyl
integration formula::

    ∫_{SU(N)} f(U) dU = (1/N!) ∫_{SU(N)-torus} f(diag(θ)) · ∏_{j<k} |e^{iθ_j}−e^{iθ_k}|² dθ

with the **special** unitary torus ``Σθ_j = 0`` (det = 1), the N−1 free angles being
``θ_1…θ_{N−1}`` and ``θ_N = −Σθ_j``. This is the numerical anchor for the Lean Weyl ladder:
it reproduces the SU(2) Bessel seed (``c_j = (2j+1)·I_{2j+1}(2β)/β``) to machine precision,
the known SU(N) character dimensions, and the false-lift negative — the torus kernel
``exp(βΣcos)`` is NOT the full SU(N) kernel ``exp(β Re Tr U)``.
"""
from __future__ import annotations

from math import factorial

import numpy as np
from scipy.special import iv  # modified Bessel I_n (the SU(2) coefficients)


def weyl_character(lam, theta):
    """SU(N) Weyl character ``χ_λ(θ) = det(e^{i(λ_j+N−j)θ_k}) / det(e^{i(N−j)θ_k})``.

    ``lam`` is the (N−1)-part partition; ``theta`` the N torus angles. ``λ_N`` is appended 0.
    """
    lam_full = np.array(list(lam) + [0], dtype=float)
    N = len(lam_full)
    idx = np.arange(N)
    num = np.exp(1j * np.outer(lam_full + N - 1 - idx, theta))   # (λ_j + N − j − 1)·θ_k
    den = np.exp(1j * np.outer(N - 1 - idx, theta))              # (N − j − 1)·θ_k
    return np.linalg.det(num) / np.linalg.det(den)


def weyl_dimension(lam):
    """Weyl dimension formula ``dim(λ) = ∏_{j<k} (λ_j − λ_k + k − j)/(k − j)``."""
    lam_full = list(lam) + [0]
    N = len(lam_full)
    dim = 1.0
    for j in range(N):
        for k in range(j + 1, N):
            dim *= (lam_full[j] - lam_full[k] + k - j) / (k - j)
    return dim


def vandermonde_sq(theta):
    """``∏_{j<k} |e^{iθ_j} − e^{iθ_k}|² = ∏_{j<k} 4 sin²((θ_j−θ_k)/2)``."""
    N = len(theta)
    prod = 1.0
    for j in range(N):
        for k in range(j + 1, N):
            prod *= 4.0 * np.sin((theta[j] - theta[k]) / 2.0) ** 2
    return prod


def weyl_integral(f, N, n=64):
    """``∫_{SU(N)} f(θ) dU = (1/N!) ∫_{Σθ=0} f(θ)·|Δ(θ)|² dθ/(2π)^(N−1)``.

    The general Weyl integration formula over the *special* unitary torus (``Σθ_j = 0``).
    `f` is a class function on the N torus angles. Singular fibres (where the Vandermonde
    weight vanishes) contribute 0.
    """
    M = N - 1                                   # free angles (det = 1 kills one)
    grid = np.linspace(0, 2 * np.pi, n, endpoint=False)
    mesh = np.meshgrid(*([grid] * M), indexing="ij")
    free = np.stack([m.ravel() for m in mesh], axis=-1)   # (n^M, M)
    val = np.zeros(free.shape[0], dtype=complex)
    for t in range(free.shape[0]):
        th_free = free[t]
        th = np.append(th_free, (-th_free.sum()) % (2 * np.pi))   # θ_N = −Σθ_j
        vand = vandermonde_sq(th)
        if vand < 1e-10:
            continue
        val[t] = f(th) * vand
    integral = val.sum() * (2 * np.pi / n) ** M             # ≈ ∫ f|Δ|² dθ over [0,2π]^(N−1)
    return np.real(integral) / factorial(N) / (2 * np.pi) ** M


def heat_kernel_coeff(lam, beta, n=64):
    """``c_λ(β) = (1/N!) ∫ exp(β Σ cos θ_j)·conj(χ_λ(θ))·|Δ(θ)|² dθ/(2π)^(N−1)``.

    Grid integration over the SU(N) torus (``Σθ_j = 0``). Singular fibres (where the
    Vandermonde weight vanishes) contribute 0.
    """
    N = len(lam) + 1
    return weyl_integral(
        lambda th: np.exp(beta * np.sum(np.cos(th))) * np.conj(weyl_character(lam, th)), N, n
    )


def character_orthogonality(lam, mu, n=48):
    """``∫_{SU(N)} χ_λ(U)·conj(χ_μ(U)) dU = δ_{λμ}`` — the Peter–Weyl orthogonality.

    The SU(N) analog of the SU(2) Bessel orthogonality. Returns the numerical value of the
    overlap (≈ 1 if λ = μ, ≈ 0 otherwise), as a check on the measure + the characters together.
    """
    N = len(lam) + 1
    return weyl_integral(
        lambda th: weyl_character(lam, th) * np.conj(weyl_character(mu, th)), N, n
    )


def bessel_coeff(j, beta):
    """The known SU(2) coefficient ``c_j(β) = (2j+1)·I_{2j+1}(2β)/β``."""
    return (2 * j + 1) * iv(2 * j + 1, 2 * beta) / beta


def verify_su2_seed(beta=1.0, n=48, tol=1e-9):
    """Does the Weyl integral reproduce the SU(2) Bessel coefficients? Returns max abs error."""
    worst = 0.0
    for j in range(4):
        err = abs(heat_kernel_coeff([2 * j], beta, n=n) - bessel_coeff(j, beta))
        worst = max(worst, err)
    return worst


def verify_false_lift(beta=1.0, n=40):
    """Is the torus kernel ``exp(βΣcos)`` different from the full SU(N) kernel? Returns a dict."""
    out = {}
    for N in [2, 3]:
        full = heat_kernel_coeff([0] * (N - 1), beta, n=n)      # trivial-irrep coefficient
        grid = np.linspace(0, 2 * np.pi, n, endpoint=False)
        mesh = np.meshgrid(*([grid] * N), indexing="ij")
        th = np.stack([m.ravel() for m in mesh], axis=-1)
        torus = np.exp(beta * np.sum(np.cos(th), axis=1)).mean()  # naive (no Weyl weight)
        out[N] = (full, torus)
    return out


def verify_su3_orthogonality(n=48, tol=1e-3):
    """``∫ χ_λ χ̄_μ dU = δ_{λμ}`` for SU(3) — the Peter–Weyl seed at N = 3.

    The first non-trivial SU(N) check: if the Weyl measure and the det/det characters are both
    right, every overlap is 1 on the diagonal and 0 off it. Returns the max abs deviation.
    """
    irreps = [([0, 0], "triv"), ([1, 0], "fund"), ([1, 1], "anti"), ([2, 1], "adj"), ([2, 0], "sym")]
    worst = 0.0
    for lam, _ in irreps:
        for mu, _ in irreps:
            val = character_orthogonality(lam, mu, n=n)
            expected = 1.0 if lam == mu else 0.0
            worst = max(worst, abs(val - expected))
    return worst


if __name__ == "__main__":
    print("=" * 72)
    print("SU(N) character expansion — Weyl integration formula")
    print("=" * 72)
    print(f"\n(a) SU(2) seed max error: {verify_su2_seed():.2e}")
    print("\n(b) Weyl dimensions:")
    for N, lam, name, known in [
        (2, [1], "SU(2) fundamental", 2),
        (2, [2], "SU(2) spin-1", 3),
        (3, [1, 0], "SU(3) fundamental (3)", 3),
        (3, [1, 1], "SU(3) anti-fundamental (3̄)", 3),
        (3, [2, 1], "SU(3) adjoint (8)", 8),
        (3, [2, 0], "SU(3) symmetric (6)", 6),
    ]:
        d = weyl_dimension(lam)
        print(f"    {name:<28} dim={d:.0f}  known={known}  {'OK' if abs(d - known) < 1e-9 else 'MISMATCH'}")
    print("\n(c) false-lift check (torus ≠ full SU(N) kernel):")
    for N, (full, torus) in verify_false_lift().items():
        print(f"    SU({N}): full {full:.6f}  torus {torus:.6f}  "
              f"{'DIFFER (lift false)' if abs(full - torus) > 1e-3 else 'same'}")
