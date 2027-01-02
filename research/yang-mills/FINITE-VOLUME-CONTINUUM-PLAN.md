# Finite-volume → continuum thermodynamic limit (the real remaining seam)

The tower already has the mass gap multiple ways (`anyG_spectral_gap`, `millennium_anyG_mass_gap`,
`continuum_mass_gap_heat_kernel`) and existence composed (`full_ym_measure_complete_assembled`). The one
genuine seam is the finite-volume → continuum thermodynamic limit, a *sign error* not a missing analytic:
`Antitone (V ↦ 1 − λ₁(V))` is FALSE (the gap is monotone increasing), so the antitone route can't carry the
actual sequence; `continuum_mass_gap_heat_kernel` sidesteps it with the constant sequence.

## Target (finite, well-scoped)

Prove the Lüscher exponential finite-size bound, then compose the tower's `luscher_finite_size → continuum_mass_gap`:

    |λ₁(m) − I₁(2β)/I₀(2β)| ≤ C·e^(−cm)

with θ_j = 2πj/m (j : Fin m), λ₁(m) = (Σ_j e^{2β·cos θ_j}·cos θ_j)/(Σ_j e^{2β·cos θ_j}).
Continuum identification already in tower: `heat_kernel_eigenfunction_cos` (eigenvalue 2π·I₁),
`integral_exp_cos_two_pi` (vacuum 2π·I₀), `heat_kernel_spectral_identification`.

## Mechanism (tool already in tower)

`besselI_generating` (Bessel.lean:270) = Jacobi–Anger: e^{(x/2)(z+z⁻¹)} = I₀(x) + Σ_{n≥1} I_{n+1}(x)(z^{n+1}+z^-(n+1)).
With z=e^{iθ}, x=2β: e^{2β·cos θ} = I₀(2β) + 2Σ_{n≥1} I_n(2β)cos(nθ). The m-point finite sum is a DFT; its
error vs the integral is the aliasing tail Σ_{k≥1} I_{km}(2β), exponential since I_n(2β) ≲ (β/n)^n.

## Steps

1. Define `torusGrid m i = 2π·i/m` and `finiteEigenvalue m β` as above.
2. Jacobi–Anger finite form: (1/m)Σ_j e^{2β·cos θ_j}·cos θ_j = I₁(2β) + tail, (1/m)Σ_j e^{2β·cos θ_j} = I₀(2β) + tail.
3. Bound the tail by C·e^(−cm) (Fourier decay I_n(2β) ≤ (β/n)^n·C).
4. |λ₁(m) − I₁/I₀| ≤ C·e^(−cm), then luscher_finite_size → continuum_mass_gap discharges 0 < heatKernelMassGap β.

No sorry/axiom. This is the "same-thing" identification: finite λ₁(m) IS continuum I₁/I₀ in the limit.
