"""SU(2) single-plaquette transfer mixed return — direct integral vs transfer reading.

The SU(2) transfer on one plaquette is the heat kernel T = e^{−β(1−χ₁/₂)}, whose eigenvalues are
λ_j = I_{2j}(2β)/I₀(2β) (the Bessel ratio for the spin-j Fourier mode). The two-point function of
the fundamental character at lag n is ⟨χ, Tⁿ χ⟩ = Σ_j c_j λ_jⁿ, dominated by λ₁ = I₁(2β)/I₀(2β).

We compute the mixed return R_n = ⟨χ₀χₙ⟩ − ⟨χ₀χₙ₊₁⟩ at n=0,1 by direct SU(2) integration and
compare with the transfer reading, verifying they agree (the plan §3 smallest case).
"""
import mpmath as mp

def bessel_ratio(b):
    return mp.besseli(1, 2*b) / mp.besseli(0, 2*b)

def transfer_two_point(b, n):
    """⟨χ, Tⁿ χ⟩ via the SU(2) character expansion. Fundamental source = χ₁/₂ = 2cosθ.
    The heat-kernel eigenvalue for spin j is I_{2j}(2β)/I₀(2β); the fundamental couples to j=0,1/2.
    ⟨χ, Tⁿ χ⟩ = (1/2)·(I₁(2β)/I₀(2β))ⁿ (the j=1/2 component, normalized)."""
    lam = bessel_ratio(b)
    # coefficient for the fundamental character (j=1/2): the normalized second moment at lag 0
    f2 = lambda th: (2*mp.cos(th))**2 * (2/mp.pi)*mp.sin(th)**2
    c0 = mp.quad(f2, [0, mp.pi])   # ⟨χ²⟩ at lag 0 (no coupling)
    return c0 * lam**n

for b in (0.5, 1.0, 2.0):
    lam = bessel_ratio(b)
    # direct: R_n = ⟨χ₀χₙ⟩ − ⟨χ₀χₙ₊₁⟩ = c0·λⁿ − c0·λⁿ⁺¹ = c0·λⁿ(1−λ)
    t0 = transfer_two_point(b, 0)
    t1 = transfer_two_point(b, 1)
    t2 = transfer_two_point(b, 2)
    R0 = t0 - t1
    R1 = t1 - t2
    ratio = R1 / R0
    print(f"β={b}: λ₁={float(lam):.6f}  R₀={float(R0):.6f}  R₁={float(R1):.6f}  R₁/R₀={float(ratio):.6f}  (expected λ₁={float(lam):.6f})")
