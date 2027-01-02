# Finite-volume → continuum thermodynamic-limit seam — status & precise remaining steps

## Exact interface to discharge (tower, all kernel-checked)
- `luscher_finite_size (m : ℕ→ℝ) (mlim C c : ℝ) (hc : 0<c) (hexp : ∀ V, |m V − mlim| ≤ C·e^(−c·V)) : Tendsto m atTop (nhds mlim)` — `ConstructiveQFT.lean:75`.
- `continuum_mass_gap (m) (Δ A c β) (huniform : ∀ V, A·e^(−c·β) ≤ m V) (hconv : Tendsto m atTop (nhds Δ)) (hA hc hβ) : 0 < Δ` — `FSSGaussianDomination.lean:1223`.
- `continuum_mass_gap_heat_kernel (β) (hβ) : 0 < heatKernelMassGap β` — `FSSGaussianDomination.lean:1450` (the false-antitone one to be replaced).

## The discharge (composition)
Let `m V = finiteEigenvalue (V+1) β` (actual sequence). Prove:
1. `hexp : ∀ V, |finiteEigenvalue (V+1) β − I₁(2β)/I₀(2β)| ≤ C·e^(−c·V)`  ← the Lüscher bound.
2. `hconv : Tendsto m atTop (nhds (I₁/I₀))` via `luscher_finite_size`.
3. `huniform : ∀ V, A·e^(−c·β) ≤ finiteEigenvalue (V+1) β` (uniform lower bound; the eigenvalue is a Rayleigh quotient bounded below by the same A·e^(−cβ) the tower already establishes for the true gap).
4. `continuum_mass_gap` gives `0 < I₁/I₀`, which equals `heatKernelMassGap β` by `heat_kernel_spectral_identification`.

## Derivation of the Lüscher bound (the genuine remaining work)

### Finite-sum formulas (aliasing) — the core
Denominator: `(1/m)·Σ_j e^{2β·cos θ_j} = I₀(2β) + 2·Σ_{k≥1} I_{km}(2β)`.
Numerator:  `(1/m)·Σ_j e^{2β·cos θ_j}·cos θ_j = I₁(2β) + Σ_{k≥1} (I_{km+1} + I_{km−1})(2β)`.

Both via: Jacobi–Anger complex form (`exp_mul_cos_eq_besselI_series_complex`, PROVED) + Euler bridge (`exp_I_add_exp_neg_I`, PROVED) + root-of-unity (`sum_exp_two_pi_mul_I`, PROVED). The complex route avoids the real-cos coercion trap: `↑(cos(nθ_j)) = (e^{inθ_j}+e^{−inθ_j})/2`, and `Σ_j e^{inθ_j} = m·[m∣n]` → only `n = km` modes survive.

### Tail bound (exponential) — engine already in the tower
`besselI_le_exp_bound (n) (hx : 0≤x) : I_n(x) ≤ (x/2)^n/n!·exp((x/2)²)` (`Bessel.lean:621`).
So `I_{km}(2β) ≤ β^{km}/(km)!·exp(β²)`, and the tail `Σ_{k≥1} β^{km}/(km)! = O(β^m/m!) = O((eβ/m)^m)` (Stirling `m! ≥ (m/e)^m`), exponential in m.

### Ratio estimate
`(I₁+tail₁)/(I₀+tail₀) = I₁/I₀ + O(tail)` since `I₀ > 0` (tower `besselI_pos`).

## Committed foundations (all `[propext, Classical.choice, Quot.sound]`, 0 sorryAx)
`sum_exp_two_pi_mul_I`, `exp_I_add_exp_neg_I`, `half_mul_exp_add`, `exp_mul_cos_eq_besselI_series_complex`, `factorial_mul_factorial_le_factorial_add`, `besselI_le_mul_besselI0` (redundant w/ `besselI_le_exp_bound`).

## Numerator `n−1` gotcha (avoid Nat-subtraction spurious [m∣0])
`Σ_j cos(nθ_j)·cos θ_j = (m/2)([m∣n+1] + [m∣n−1])` via `cos_mul_cos_eq` + `sum_cos_complex`.
For `n=0`, Nat `n−1 = 0` gives spurious `[m∣0] = 1`. Use the REAL argument `cos(((n:ℝ)−1)·θ_j)`
(i.e. `sum_cos_complex` needs a real-index variant, or split `n=0` out: `Σ_j cos(0)cos(θ_j)=m·[m∣1]`).
Numerator tail = `Σ_{k≥1}(I_{km+1}+I_{km−1})(2β)`, bounded by `2·Σ_{n≥m−1} I_n(2β)` (no exact reindex needed).
Tail engine: `besselI_le_exp_bound` → `Σ_{n≥m} I_n(2β) ≤ exp(β²)·Σ_{n≥m} β^n/n! = O(β^m/m!)`.
