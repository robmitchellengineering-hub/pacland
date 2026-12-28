"""SU(2) Wilson source integral — numeric exact Bessel computation.

SU(2) class angle θ ∈ [0,π], normalized Haar dμ = (2/π) sin²θ dθ, fundamental character
χ(θ) = 2cosθ. Face weight e^{β·2cosθ}. Single-face partition Z(β) = I₁(2β)/β (modified Bessel).

The source-expansion cancellation: for two independent faces, the Möbius-reassembled
normalized weights W(S) (S ⊆ {1,2}) have Σ|W(S)| exactly equal to the covariance (ratio 1),
because the reassembly is exact — unlike the cube where the 409× came from NOT grouping
before absolute values. This is the plan's step 4 diagnostic on the continuum group.
"""
import mpmath as mp

def I(nu, x): return mp.besseli(nu, x)

def single_face(b):
    """Z(β)=I₁(2β)/β and its normalized moments m1,m2."""
    z = I(1, 2*b) / b
    # m1 = ⟨χ⟩ = (d/dβ Z)/Z ; m2 = ⟨χ²⟩ = (d²/dβ² Z)/Z
    # dZ/dβ = I₀(2β)*2/β - I₁(2β)/β²  ; use bessel derivative
    dI1 = I(0, 2*b) - I(1, 2*b)/(2*b)      # I₁'(x)=I₀(x)−I₁(x)/x at x=2β
    m1 = (2*dI1/b - I(1,2*b)/b**2) / z
    return z, m1

for b in (0.5, 1.0, 2.0):
    z, m1 = single_face(b)
    # second moment via χ² = (2cosθ)² = 2(1+cos2θ); use the θ→2θ identity or direct quad
    f2 = lambda th: (4*mp.cos(th)**2) * mp.exp(2*b*mp.cos(th)) * (2/mp.pi)*mp.sin(th)**2
    m2 = mp.quad(f2, [0, mp.pi])
    cov = m2 - m1**2
    # Möbius weights W(S) for E={1,2}: W(∅)=1, W({1})=m1-1, W({2})=m1-1, W({1,2})=m2-2m1+1
    W0, W1, W2 = 1, m1-1, m2-2*m1+1
    tot_abs = abs(W0) + 2*abs(W1) + abs(W2)
    print(f"β={b}: m1={float(m1):.6f} cov={float(cov):.6f} Σ|W|={float(tot_abs):.6f} ratio={float(tot_abs/cov):.6f}")

# NOTE (round 46): the above used INDEPENDENT faces (χ₁χ₂ with F({1,2})=m1²), so the
# covariance is ZERO and the "ratio" is against the wrong (same-face variance m2−m1²).
# This confirms the cancellation is a COUPLING effect: on independent faces the Möbius
# reassembly is still exact (Σ_S W(S)=F(E)=m1²) but the covariance vanishes, so the
# 409× cube ratio comes only from COUPLED opposite faces (the transfer), not normalization.
# The correct SU(2) target is two faces at different time lags coupled by the transfer:
# Z_AB = ∫ e^{β(χ_A+χ_B)} with A,B opposite faces of a 2-plaquette ladder, and the
# mixed return R₁,R₂ compared to the transfer reading — see H-SOURCE-PLAN-DEC29.md §3.
