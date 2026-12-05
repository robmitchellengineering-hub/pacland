import Mathlib
import PaclandProof.QM.Su2Character

/-!
# The SU(N) Weyl integration formula — rung 2 of the Weyl ladder

The full 4D SU(N) measure lives on the *group* `SU(N)`; every integral over it reduces to the
maximal torus by the **Weyl integration formula**::

    ∫_{SU(N)} f(U) dU = (1/N!) ∫_{Σθ_j=0} f(diag(θ)) · ∏_{j<k} |e^{iθ_j} − e^{iθ_k}|² dθ

where the weight `∏_{j<k} |e^{iθ_j} − e^{iθ_k}|² = ∏_{j<k} 4·sin²((θ_j−θ_k)/2)` is the squared
Vandermonde determinant (`Mathlib.det_vandermonde`), and `1/N!` is the Weyl-group order.

This file kernel-checks the **SU(2) seed** — the `(2/π)·sin²θ` measure that the rest of the tower
uses — and defines the general `weyl_weight` that the character-expansion tool
(`src/pacland/suN_character.py`) evaluates numerically. The general-N Jacobian
`dU → (1/N!)·|Δ|²·dθ` is Weyl 1926 (cited); the Python tool is its numerical witness, this file
its SU(2) anchor.
-/

open Real intervalIntegral
open scoped BigOperators

noncomputable section

namespace QM

/-- The SU(2) Weyl density `(2/π)·sin²θ` on the conjugacy classes `[0, π]`. This is the reduction
of the normalised Haar measure `dU` on SU(2) to the single torus angle (the `N=2` Vandermonde²). -/
def su2_weyl_density (θ : ℝ) : ℝ :=
  (2 / Real.pi) * (Real.sin θ) ^ 2

/-- **SU(2) Weyl normalisation**: the reduced Haar measure is a probability measure —
`∫_{SU(2)} dU = (2/π)·∫₀^π sin²θ dθ = 1`. This is the measure fact the character-expansion tool
checks (`test_haar_normalization`), and it is what makes the `1/π`-weights normalise correctly
throughout the strong-coupling tower. -/
theorem su2_weyl_normalization :
    (∫ θ in (0 : ℝ)..Real.pi, su2_weyl_density θ) = 1 := by
  unfold su2_weyl_density
  rw [intervalIntegral.integral_const_mul]
  have h_sin_sq : (∫ θ in (0 : ℝ)..Real.pi, (Real.sin θ) ^ 2) = Real.pi / 2 := by
    rw [integral_sin_sq]
    norm_num [Real.sin_zero, Real.cos_zero, Real.sin_pi, Real.cos_pi]
  rw [h_sin_sq]
  field_simp [Real.pi_ne_zero]

/-- The SU(N) Weyl weight `∏_{j<k} 4·sin²((θ_j − θ_k)/2)` — the squared Vandermonde
`|det(vandermonde (e^{iθ}))|²` in real form. `Mathlib.det_vandermonde` gives the determinant as
`∏_{j<k}(v_j − v_i)`; the Weyl weight is that determinant's modulus squared, rewritten via
`|e^{iθ_j} − e^{iθ_k}|² = 4·sin²((θ_j − θ_k)/2)`. -/
def weyl_weight {N : ℕ} (θ : Fin N → ℝ) : ℝ :=
  ∏ i : Fin N, ∏ j ∈ Finset.Ioi i, (4 * (Real.sin ((θ j - θ i) / 2)) ^ 2)

/-- **The N=2 weight is even** — `4·sin²((θ₁−θ₂)/2) = 4·sin²((θ₂−θ₁)/2)`, so the Weyl weight is
well-defined regardless of the ordering of the torus angles (the `sin²` absorbs the sign). -/
theorem weyl_weight_two_even (θ₁ θ₂ : ℝ) :
    4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2 = 4 * (Real.sin ((θ₂ - θ₁) / 2)) ^ 2 := by
  have h : Real.sin ((θ₁ - θ₂) / 2) = -Real.sin ((θ₂ - θ₁) / 2) := by
    rw [show (θ₁ - θ₂) / 2 = -((θ₂ - θ₁) / 2) by ring]
    rw [Real.sin_neg]
  rw [h]
  ring


/-- **The SU(2) trace second moment** — on the torus `Tr U = 2·cos θ`, the normalized Haar integral
`∫ |Tr U|² dU = ∫₀^π (2/π)·sin²θ·(2·cos θ)² dθ = 1`. This is the SU(2) anchor for the general-N
`∫|Tr U|² dU = 1` (the Weyl/Peter–Weyl orthogonality, cited for N ≥ 3). -/
theorem su2_trace_second_moment :
    (∫ θ in (0 : ℝ)..Real.pi, su2_weyl_density θ * (2 * Real.cos θ) ^ 2) = 1 := by
  unfold su2_weyl_density
  have h : (∫ θ in (0 : ℝ)..Real.pi, (Real.sin θ) ^ 2 * (Real.cos θ) ^ 2) = Real.pi / 8 := by
    rw [integral_sin_sq_mul_cos_sq]
    have hsin4 : Real.sin (4 * Real.pi) = 0 := Real.sin_nat_mul_pi 4
    norm_num [Real.sin_zero, hsin4]
  have hpoint : ∀ θ, (2 / Real.pi) * (Real.sin θ) ^ 2 * (2 * Real.cos θ) ^ 2
      = (8 / Real.pi) * ((Real.sin θ) ^ 2 * (Real.cos θ) ^ 2) := by
    intro θ; ring
  calc
    (∫ θ in (0 : ℝ)..Real.pi, (2 / Real.pi) * (Real.sin θ) ^ 2 * (2 * Real.cos θ) ^ 2)
        = (∫ θ in (0 : ℝ)..Real.pi, (8 / Real.pi) * ((Real.sin θ) ^ 2 * (Real.cos θ) ^ 2)) := by
          exact intervalIntegral.integral_congr (fun θ _ => hpoint θ)
    _ = (8 / Real.pi) * (∫ θ in (0 : ℝ)..Real.pi, (Real.sin θ) ^ 2 * (Real.cos θ) ^ 2) := by
          rw [intervalIntegral.integral_const_mul]
    _ = (8 / Real.pi) * (Real.pi / 8) := by rw [h]
    _ = 1 := by field_simp [Real.pi_ne_zero]


/-- **The SU(2) adjoint character is orthogonal to the trivial** — `∫ χ_adj dU = ∫ (|Tr U|² − 1) dU = 0`
(the second moment `∫|Tr U|² = 1` minus the normalized `∫1 = 1`). This is the SU(2) `∫χ = 0` that the
`refereeScalingLaw` coefficient's N=2 instantiation needs (the `ratio(0) = 0` anchor). -/
theorem su2_adjoint_char_orthogonal :
    (∫ θ in (0 : ℝ)..Real.pi, su2_weyl_density θ * ((2 * Real.cos θ) ^ 2 - 1)) = 0 := by
  calc
    (∫ θ in (0 : ℝ)..Real.pi, su2_weyl_density θ * ((2 * Real.cos θ) ^ 2 - 1))
        = (∫ θ in (0 : ℝ)..Real.pi, su2_weyl_density θ * (2 * Real.cos θ) ^ 2 - su2_weyl_density θ) := by
          unfold su2_weyl_density
          exact intervalIntegral.integral_congr (fun θ _ => by ring)
    _ = (∫ θ in (0 : ℝ)..Real.pi, su2_weyl_density θ * (2 * Real.cos θ) ^ 2)
        - (∫ θ in (0 : ℝ)..Real.pi, su2_weyl_density θ) := by
          rw [intervalIntegral.integral_sub]
          · exact (by continuity : Continuous (fun θ : ℝ => 2 / Real.pi * Real.sin θ ^ 2 * (2 * Real.cos θ) ^ 2)).intervalIntegrable _ _
          · exact (by continuity : Continuous (fun θ : ℝ => 2 / Real.pi * Real.sin θ ^ 2)).intervalIntegrable _ _
    _ = 1 - 1 := by rw [su2_trace_second_moment, su2_weyl_normalization]
    _ = 0 := by ring

/-- **The N=2 `weyl_weight` reduces to the single pair** — `∏_{j<k} 4·sin²((θⱼ−θₖ)/2) = 4·sin²((θ₁−θ₀)/2)`
for the two torus angles. This is the general-N weight's N=2 instantiation, matching the SU(2)
`su2_weyl_density`'s `(2/π)·sin²θ` (up to the conjugacy-class normalization). -/
theorem weyl_weight_two (θ : Fin 2 → ℝ) :
    weyl_weight θ = 4 * (Real.sin ((θ 1 - θ 0) / 2)) ^ 2 := by
  unfold weyl_weight
  simp [Fin.sum_univ_two]
  rw [show Finset.Ioi (1 : Fin 2) = ∅ by decide]
  simp


/-- **The `weyl_weight` building block** — `4·sin²((a−b)/2) = |e^{ia} − e^{ib}|²` (the squared difference
of the two circle points). This is the per-pair factor of the squared Vandermonde: the Weyl weight
`∏_{j<k} 4·sin²((θⱼ−θₖ)/2)` equals `∏_{j<k} |e^{iθⱼ} − e^{iθₖ}|² = |det(vandermonde)|²`. -/
theorem four_sin_sq_eq_normSq_sub_exp (a b : ℝ) :
    4 * (Real.sin ((a - b) / 2)) ^ 2 =
      Complex.normSq (Complex.exp (Complex.I * (a : ℂ)) - Complex.exp (Complex.I * (b : ℂ))) := by
  have ha : Complex.exp (Complex.I * (a : ℂ)) = ↑(Real.cos a) + ↑(Real.sin a) * Complex.I := by
    simpa [mul_comm] using Complex.exp_ofReal_mul_I a
  have hb : Complex.exp (Complex.I * (b : ℂ)) = ↑(Real.cos b) + ↑(Real.sin b) * Complex.I := by
    simpa [mul_comm] using Complex.exp_ofReal_mul_I b
  rw [ha, hb]
  rw [Complex.normSq_apply]
  simp [Complex.add_re, Complex.add_im, Complex.sub_re, Complex.sub_im, Complex.ofReal_re, Complex.ofReal_im, Complex.mul_I_re, Complex.mul_I_im, Complex.cos_ofReal_re, Complex.sin_ofReal_re]
  rw [show (Real.cos a - Real.cos b) * (Real.cos a - Real.cos b) + (Real.sin a - Real.sin b) * (Real.sin a - Real.sin b) = 4 * Real.sin ((a - b) / 2) ^ 2 by
    rw [Real.cos_sub_cos, Real.sin_sub_sin]
    ring_nf
    have h : Real.sin (a * (1 / 2) + b * (1 / 2)) ^ 2 + Real.cos (a * (1 / 2) + b * (1 / 2)) ^ 2 = 1 := by
      simpa [add_comm, add_left_comm, add_assoc] using Real.sin_sq_add_cos_sq ((a + b) / 2)
    rw [show Real.sin (a * (1 / 2) + b * (1 / 2)) ^ 2 = 1 - Real.cos (a * (1 / 2) + b * (1 / 2)) ^ 2 by nlinarith [h]]
    ring]


/-- **The `weyl_weight` is the product of the squared pairwise differences** — `∏_{j<k} 4·sin²((θⱼ−θₖ)/2)
= ∏_{j<k} |e^{iθⱼ} − e^{iθₖ}|²`, per pair via `four_sin_sq_eq_normSq_sub_exp`. This is the real form of the
squared Vandermonde `|det(vandermonde (e^{iθ}))|²`. -/
theorem weyl_weight_eq_prod_normSq_sub {N : ℕ} (θ : Fin N → ℝ) :
    weyl_weight θ = ∏ i : Fin N, ∏ j ∈ Finset.Ioi i,
      Complex.normSq (Complex.exp (Complex.I * (θ j : ℂ)) - Complex.exp (Complex.I * (θ i : ℂ))) := by
  unfold weyl_weight
  apply Finset.prod_congr rfl
  intro i hi
  apply Finset.prod_congr rfl
  intro j hj
  rw [four_sin_sq_eq_normSq_sub_exp (θ j) (θ i)]


/-- **The SU(2) off-diagonal Weyl orthogonality** — `∫₀^{2π} cos(2θ)·4·sin²θ dθ = −2π`. This is the
SU(2) seed of the general-N `∫ e^{i(θⱼ−θₖ)}·|Δ|² dθ = −N!·(2π)^{N−1}/N` (the off-diagonal term that
cancels the diagonal `∫|Δ|² = N!·(2π)^{N−1}` to give `∫|Tr U|² dU = 1`). -/
theorem su2_off_diagonal_orthogonality :
    (∫ θ in (0 : ℝ)..(2 * Real.pi), Real.cos (2 * θ) * (4 * (Real.sin θ) ^ 2)) = -2 * Real.pi := by
  rw [show (fun θ : ℝ => Real.cos (2 * θ) * (4 * (Real.sin θ) ^ 2)) = (fun θ => 8 * (Real.sin θ) ^ 2 * (Real.cos θ) ^ 2 - 4 * (Real.sin θ) ^ 2) by
    funext θ
    rw [Real.cos_two_mul']
    nlinarith [Real.sin_sq_add_cos_sq θ]]
  calc
    (∫ θ in (0 : ℝ)..(2 * Real.pi), 8 * (Real.sin θ) ^ 2 * (Real.cos θ) ^ 2 - 4 * (Real.sin θ) ^ 2)
        = -2 * Real.pi := by
      rw [intervalIntegral.integral_sub]
      · rw [show (fun θ : ℝ => 8 * (Real.sin θ) ^ 2 * (Real.cos θ) ^ 2) = (fun θ => 8 * ((Real.sin θ) ^ 2 * (Real.cos θ) ^ 2)) by funext θ; ring]
        rw [intervalIntegral.integral_const_mul]
        rw [show (fun θ : ℝ => 4 * (Real.sin θ) ^ 2) = (fun θ => 4 * ((Real.sin θ) ^ 2)) by funext θ; ring]
        rw [intervalIntegral.integral_const_mul]
        rw [integral_sin_sq_mul_cos_sq, integral_sin_sq]
        ring_nf
        rw [show Real.sin (Real.pi * 8) = 0 by simpa [mul_comm] using Real.sin_nat_mul_pi 8]
        rw [show Real.cos (Real.pi * 2) = 1 by simpa [mul_comm] using Real.cos_nat_mul_pi 2]
        rw [show Real.sin (Real.pi * 2) = 0 by simpa [mul_comm] using Real.sin_nat_mul_pi 2]
        norm_num
      · exact (by fun_prop : Continuous (fun θ : ℝ => 8 * (Real.sin θ) ^ 2 * (Real.cos θ) ^ 2)).intervalIntegrable _ _
      · exact (by fun_prop : Continuous (fun θ : ℝ => 4 * (Real.sin θ) ^ 2)).intervalIntegrable _ _


/-- **The N=3 `weyl_weight` is the product of the three pairwise factors** — `4·sin²((θ₁−θ₀)/2)·4·sin²((θ₂−θ₀)/2)·4·sin²((θ₂−θ₁)/2)`,
the SU(3) squared-Vandermonde weight (the first general-N case). -/
theorem weyl_weight_three (θ : Fin 3 → ℝ) :
    weyl_weight θ = (4 * (Real.sin ((θ 1 - θ 0) / 2)) ^ 2) * (4 * (Real.sin ((θ 2 - θ 0) / 2)) ^ 2) * (4 * (Real.sin ((θ 2 - θ 1) / 2)) ^ 2) := by
  unfold weyl_weight
  rw [Fin.prod_univ_three]
  rw [show Finset.Ioi (0 : Fin 3) = ({1, 2} : Finset (Fin 3)) by decide]
  rw [show Finset.Ioi (1 : Fin 3) = ({2} : Finset (Fin 3)) by decide]
  rw [show Finset.Ioi (2 : Fin 3) = (∅ : Finset (Fin 3)) by decide]
  simp [mul_assoc, mul_left_comm, mul_comm]


/-- **The general-N trace second-moment identity** — `|Tr U|² = |Σ e^{iθⱼ}|² = Σ_{j,k} cos(θⱼ−θₖ)`
(the real form of `Σ_{j,k} e^{i(θⱼ−θₖ)}`, the `sin` part cancels by antisymmetry). This is the input to
`∫|Tr U|² dU = 1` via the Weyl integration formula + the diagonal/off-diagonal orthogonality. -/
theorem normSq_sum_exp_eq_sum_cos {N : ℕ} (θ : Fin N → ℝ) :
    Complex.normSq (∑ j : Fin N, Complex.exp (Complex.I * (θ j : ℂ))) = ∑ j : Fin N, ∑ k : Fin N, Real.cos (θ j - θ k) := by
  rw [Complex.normSq_apply]
  have hre : (∑ j : Fin N, Complex.exp (Complex.I * (θ j : ℂ))).re = ∑ j : Fin N, Real.cos (θ j) := by
    change Complex.reLm (∑ j : Fin N, Complex.exp (Complex.I * (θ j : ℂ))) = ∑ j : Fin N, Real.cos (θ j)
    rw [map_sum]
    apply Finset.sum_congr rfl
    intro j hj
    rw [mul_comm]
    rw [Complex.exp_ofReal_mul_I]
    change Complex.reLm (↑(Real.cos (θ j)) + ↑(Real.sin (θ j)) * Complex.I) = Real.cos (θ j)
    simp [Complex.reLm, Complex.add_re, Complex.ofReal_re, Complex.mul_I_re, Complex.ofReal_im, Complex.cos_ofReal_re, Complex.sin_ofReal_re]
  have him : (∑ j : Fin N, Complex.exp (Complex.I * (θ j : ℂ))).im = ∑ j : Fin N, Real.sin (θ j) := by
    change Complex.imLm (∑ j : Fin N, Complex.exp (Complex.I * (θ j : ℂ))) = ∑ j : Fin N, Real.sin (θ j)
    rw [map_sum]
    apply Finset.sum_congr rfl
    intro j hj
    rw [mul_comm]
    rw [Complex.exp_ofReal_mul_I]
    change Complex.imLm (↑(Real.cos (θ j)) + ↑(Real.sin (θ j)) * Complex.I) = Real.sin (θ j)
    simp [Complex.imLm, Complex.add_im, Complex.ofReal_im, Complex.mul_I_im, Complex.ofReal_re, Complex.sin_ofReal_re, Complex.cos_ofReal_im]
  rw [hre, him]
  simp [Finset.sum_mul_sum, Finset.sum_add_distrib, Real.cos_sub]


/-- **The SU(2) full-torus Weyl normalization** — `∫₀^{2π} 4·sin²θ dθ = 4π = 2!·(2π)¹`, the `N=2` case
of the general-N Selberg normalization `∫|Δ|² = N!·(2π)^{N−1}` (the squared-Vandermonde integral over
the torus). -/
theorem su2_weyl_normalization_full :
    (∫ θ in (0 : ℝ)..(2 * Real.pi), 4 * (Real.sin θ) ^ 2) = 4 * Real.pi := by
  rw [intervalIntegral.integral_const_mul]
  rw [integral_sin_sq]
  ring_nf
  rw [show Real.sin (Real.pi * 2) = 0 by simpa [mul_comm] using Real.sin_nat_mul_pi 2]
  rw [show Real.sin 0 = 0 by norm_num]
  norm_num


/-- **The single-angle Weyl normalization** — `∫₀^{2π} 4·sin²(θ/2) dθ = 4π`, the inner integral of the
Selberg recursion: `∫∏_{j<k} 4·sin²((θⱼ−θₖ)/2) dθ = N!·(2π)^{N−1}` reduces to `N−1` copies of this
`4π` (the shift-invariance of `sin²`). -/
theorem suN_inner_normalization_zero :
    (∫ θ in (0 : ℝ)..(2 * Real.pi), 4 * (Real.sin (θ / 2)) ^ 2) = 4 * Real.pi := by
  rw [show (fun θ : ℝ => 4 * (Real.sin (θ / 2)) ^ 2) = (fun θ => 2 - 2 * Real.cos θ) by
    funext θ
    rw [Real.sin_sq_eq_half_sub]
    ring]
  rw [intervalIntegral.integral_sub]
  · rw [intervalIntegral.integral_const]
    have hcos : (∫ θ in (0 : ℝ)..(2 * Real.pi), (2 * Real.cos θ)) = 0 := by
      rw [intervalIntegral.integral_const_mul]
      rw [integral_cos]
      have hsin2π : Real.sin (2 * Real.pi) = 0 := by simpa using Real.sin_nat_mul_pi 2
      rw [hsin2π]
      norm_num
    rw [hcos]
    ring
  · exact continuous_const.intervalIntegrable _ _
  · exact (by fun_prop : Continuous (fun θ : ℝ => 2 * Real.cos θ)).intervalIntegrable _ _


/-- **The shift-invariant single-angle Weyl normalization** — `∫₀^{2π} 4·sin²((θ−a)/2) dθ = 4π`,
independent of `a`. This is the exact inner integral of the Selberg recursion: integrating the
`∏_{j<k} 4·sin²((θⱼ−θₖ)/2)` over one free torus angle yields `4π` regardless of the other angles, so
`∫|Δ|² dθ = N!·(2π)^{N−1}` follows by iterating. -/
theorem suN_inner_normalization (a : ℝ) :
    (∫ θ in (0 : ℝ)..(2 * Real.pi), 4 * (Real.sin ((θ - a) / 2)) ^ 2) = 4 * Real.pi := by
  rw [show (fun θ : ℝ => 4 * (Real.sin ((θ - a) / 2)) ^ 2) = (fun θ => 2 - 2 * Real.cos (θ - a)) by
    funext θ
    rw [Real.sin_sq_eq_half_sub]
    ring]
  rw [intervalIntegral.integral_sub]
  · rw [intervalIntegral.integral_const]
    have hcos : (∫ θ in (0 : ℝ)..(2 * Real.pi), (2 * Real.cos (θ - a))) = 0 := by
      rw [intervalIntegral.integral_const_mul]
      rw [show (fun θ : ℝ => Real.cos (θ - a)) = (fun θ => Real.cos θ * Real.cos a + Real.sin θ * Real.sin a) by
        funext θ
        rw [Real.cos_sub]]
      simp [intervalIntegral.integral_add, intervalIntegral.integral_mul_const, integral_cos, integral_sin, mul_comm]
      rw [show Real.sin (Real.pi * 2) = 0 by simpa [mul_comm] using Real.sin_nat_mul_pi 2]
      rw [show Real.cos (Real.pi * 2) = 1 by simpa [mul_comm] using Real.cos_nat_mul_pi 2]
      norm_num
    rw [hcos]
    ring
  · exact continuous_const.intervalIntegrable _ _
  · exact (by fun_prop : Continuous (fun θ : ℝ => 2 * Real.cos (θ - a))).intervalIntegrable _ _


/-- **The two-factor recursion seed** — `∫₀^{2π} cos(θ−a)·cos(θ−b) dθ = π·cos(a−b)`, via the
product-to-sum identity. This is the key inner integral of the Selberg recursion toward
`∫|Δ|² = N!·(2π)^{N−1}` and the off-diagonal orthogonality. -/
theorem integral_cos_sub_mul_cos_sub (a b : ℝ) :
    (∫ θ in (0 : ℝ)..(2 * Real.pi), Real.cos (θ - a) * Real.cos (θ - b)) = Real.pi * Real.cos (a - b) := by
  rw [show (fun θ : ℝ => Real.cos (θ - a) * Real.cos (θ - b)) = (fun θ => (Real.cos (b - a) + Real.cos (2 * θ - a - b)) / 2) by
    funext θ
    have h1 : Real.cos ((θ - a) - (θ - b)) = Real.cos (θ - a) * Real.cos (θ - b) + Real.sin (θ - a) * Real.sin (θ - b) := Real.cos_sub (θ - a) (θ - b)
    have h2 : Real.cos ((θ - a) + (θ - b)) = Real.cos (θ - a) * Real.cos (θ - b) - Real.sin (θ - a) * Real.sin (θ - b) := Real.cos_add (θ - a) (θ - b)
    rw [show (θ - a) - (θ - b) = b - a by ring] at h1
    rw [show (θ - a) + (θ - b) = 2 * θ - a - b by ring] at h2
    nlinarith [h1, h2]]
  rw [intervalIntegral.integral_div]
  rw [intervalIntegral.integral_add]
  · rw [intervalIntegral.integral_const]
    have hc : (∫ θ in (0 : ℝ)..(2 * Real.pi), Real.cos (2 * θ - a - b)) = 0 := by
      rw [intervalIntegral.integral_eq_sub_of_hasDerivAt (f := fun θ => Real.sin (2 * θ - a - b) / 2)
        (by
          intro θ hθ
          have hd : HasDerivAt (fun θ : ℝ => 2 * θ - a - b) 2 θ := by
            simpa [sub_eq_add_neg, mul_comm] using ((hasDerivAt_id θ).const_mul 2).sub_const (a + b)
          simpa [div_eq_mul_inv, mul_assoc, mul_comm] using ((Real.hasDerivAt_sin (2 * θ - a - b)).comp θ hd).div_const 2)
        (by exact (by fun_prop : Continuous (fun θ : ℝ => Real.cos (2 * θ - a - b))).intervalIntegrable _ _)]
      have hsin4 : Real.sin (2 * (2 * Real.pi) - a - b) = -Real.sin (a + b) := by
        rw [show 2 * (2 * Real.pi) - a - b = 2 * Real.pi + (2 * Real.pi - (a + b)) by ring]
        rw [Real.sin_add]
        rw [Real.sin_two_pi, Real.cos_two_pi]
        rw [show Real.sin (2 * Real.pi - (a + b)) = -Real.sin (a + b) by
          rw [Real.sin_sub]
          rw [Real.sin_two_pi, Real.cos_two_pi]
          norm_num]
        norm_num
      have hsin0 : Real.sin (2 * (0 : ℝ) - a - b) = -Real.sin (a + b) := by
        rw [show 2 * (0 : ℝ) - a - b = -(a + b) by ring]
        rw [Real.sin_neg]
      rw [hsin4, hsin0]
      ring
    rw [hc]
    norm_num
    rw [show Real.cos (b - a) = Real.cos (a - b) by rw [← Real.cos_neg]; ring]
    ring
  · exact (continuous_const (y := Real.cos (b - a))).intervalIntegrable (0 : ℝ) (2 * Real.pi)
  · exact (by fun_prop : Continuous (fun θ : ℝ => Real.cos (2 * θ - a - b))).intervalIntegrable (0 : ℝ) (2 * Real.pi)


/-- **The torus Weyl-density orthonormality of the SU(2) characters** — the Weyl-density-weighted
inner product `∫₀^π su2_weyl_density·χ_j·χ_k = δ_{jk}` (the `su2_character_orthonormal` in the Weyl-density
notation). This is the torus-side statement the group convolution reduces to. -/
theorem su2_character_weyl_orthonormal {j k : ℕ} :
    (∫ θ in (0 : ℝ)..Real.pi, su2_weyl_density θ * su2_character j θ * su2_character k θ) = if j = k then 1 else 0 := by
  have hpoint : ∀ᵐ θ ∂MeasureTheory.volume, θ ∈ Set.uIoc (0 : ℝ) Real.pi →
      su2_weyl_density θ * su2_character j θ * su2_character k θ
        = (2 / Real.pi) * Real.sin ((2 * (j : ℝ) + 1) * θ) * Real.sin ((2 * (k : ℝ) + 1) * θ) := by
    filter_upwards with θ hθ
    by_cases hπ : θ = Real.pi
    · subst hπ
      dsimp [su2_weyl_density, su2_character]
      have hsinj : Real.sin ((2 * (j : ℝ) + 1) * Real.pi) = 0 := by
        rw [show (2 * (j : ℝ) + 1) * Real.pi = ((2 * j + 1 : ℕ) : ℝ) * Real.pi by norm_num]
        exact Real.sin_nat_mul_pi (2 * j + 1)
      have hsink : Real.sin ((2 * (k : ℝ) + 1) * Real.pi) = 0 := by
        rw [show (2 * (k : ℝ) + 1) * Real.pi = ((2 * k + 1 : ℕ) : ℝ) * Real.pi by norm_num]
        exact Real.sin_nat_mul_pi (2 * k + 1)
      simp [hsinj, hsink]
    · dsimp [su2_weyl_density, su2_character]
      have hIoo : θ ∈ Set.Ioo (0 : ℝ) Real.pi := ⟨by simpa [min_eq_left Real.pi_pos.le] using hθ.1, lt_of_le_of_ne (by simpa [max_eq_right Real.pi_pos.le] using hθ.2) hπ⟩
      have hsin : Real.sin θ ≠ 0 := (Real.sin_pos_of_mem_Ioo hIoo).ne'
      field_simp [hsin]
  rw [intervalIntegral.integral_congr_ae hpoint]
  rw [show (fun x : ℝ => 2 / Real.pi * Real.sin ((2 * (j : ℝ) + 1) * x) * Real.sin ((2 * (k : ℝ) + 1) * x)) = (fun x => (2 / Real.pi) * (Real.sin ((2 * (j : ℝ) + 1) * x) * Real.sin ((2 * (k : ℝ) + 1) * x))) by funext x; ring]
  rw [intervalIntegral.integral_const_mul (2 / Real.pi) (fun x => Real.sin ((2 * (j : ℝ) + 1) * x) * Real.sin ((2 * (k : ℝ) + 1) * x))]
  simpa [Nat.cast_add, Nat.cast_mul, Nat.cast_one] using su2_character_orthonormal (n := 2 * j) (m := 2 * k)

theorem integral_cos_sub_zero (a : ℝ) :
    (∫ θ in (0 : ℝ)..(2 * Real.pi), Real.cos (θ - a)) = 0 := by
  rw [show (fun θ : ℝ => Real.cos (θ - a)) = (fun θ => Real.cos θ * Real.cos a + Real.sin θ * Real.sin a) by
    funext θ
    rw [Real.cos_sub]]
  simp [intervalIntegral.integral_add, intervalIntegral.integral_mul_const, integral_cos, integral_sin, mul_comm]
  rw [show Real.sin (Real.pi * 2) = 0 by simpa [mul_comm] using Real.sin_nat_mul_pi 2]
  rw [show Real.cos (Real.pi * 2) = 1 by simpa [mul_comm] using Real.cos_nat_mul_pi 2]
  norm_num

theorem suN_two_factor_normalization (a b : ℝ) :
    (∫ θ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ - a) / 2)) ^ 2) * (4 * (Real.sin ((θ - b) / 2)) ^ 2)) = 8 * Real.pi + 4 * Real.pi * Real.cos (a - b) := by
  rw [show (fun θ : ℝ => (4 * (Real.sin ((θ - a) / 2)) ^ 2) * (4 * (Real.sin ((θ - b) / 2)) ^ 2)) = (fun θ => 4 - 4 * Real.cos (θ - a) - 4 * Real.cos (θ - b) + 4 * Real.cos (θ - a) * Real.cos (θ - b)) by
    funext θ
    rw [Real.sin_sq_eq_half_sub ((θ - a) / 2), Real.sin_sq_eq_half_sub ((θ - b) / 2)]
    ring]
  have h1 : (∫ θ in (0 : ℝ)..(2 * Real.pi), (4 : ℝ)) = 8 * Real.pi := by
    rw [intervalIntegral.integral_const (4 : ℝ)]
    ring
  have h2 : (∫ θ in (0 : ℝ)..(2 * Real.pi), 4 * Real.cos (θ - a)) = 0 := by
    rw [intervalIntegral.integral_const_mul (4 : ℝ) (fun θ => Real.cos (θ - a))]
    rw [integral_cos_sub_zero]
    norm_num
  have h3 : (∫ θ in (0 : ℝ)..(2 * Real.pi), 4 * Real.cos (θ - b)) = 0 := by
    rw [intervalIntegral.integral_const_mul (4 : ℝ) (fun θ => Real.cos (θ - b))]
    rw [integral_cos_sub_zero]
    norm_num
  have h4 : (∫ θ in (0 : ℝ)..(2 * Real.pi), 4 * Real.cos (θ - a) * Real.cos (θ - b)) = 4 * Real.pi * Real.cos (a - b) := by
    rw [show (fun θ : ℝ => 4 * Real.cos (θ - a) * Real.cos (θ - b)) = (fun θ => 4 * (Real.cos (θ - a) * Real.cos (θ - b))) by funext θ; ring]
    rw [intervalIntegral.integral_const_mul (4 : ℝ) (fun θ => Real.cos (θ - a) * Real.cos (θ - b))]
    rw [integral_cos_sub_mul_cos_sub]
    ring
  have hA : IntervalIntegrable (fun θ : ℝ => 4 - 4 * Real.cos (θ - a) - 4 * Real.cos (θ - b)) MeasureTheory.volume 0 (2 * Real.pi) := by
    exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 4 - 4 * Real.cos (θ - a) - 4 * Real.cos (θ - b)) (by fun_prop) 0 (2 * Real.pi)
  have hB : IntervalIntegrable (fun θ : ℝ => 4 * Real.cos (θ - a) * Real.cos (θ - b)) MeasureTheory.volume 0 (2 * Real.pi) := by
    exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 4 * Real.cos (θ - a) * Real.cos (θ - b)) (by fun_prop) 0 (2 * Real.pi)
  have hC : IntervalIntegrable (fun θ : ℝ => 4 - 4 * Real.cos (θ - a)) MeasureTheory.volume 0 (2 * Real.pi) := by
    exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 4 - 4 * Real.cos (θ - a)) (by fun_prop) 0 (2 * Real.pi)
  have hD : IntervalIntegrable (fun θ : ℝ => 4 * Real.cos (θ - b)) MeasureTheory.volume 0 (2 * Real.pi) := by
    exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 4 * Real.cos (θ - b)) (by fun_prop) 0 (2 * Real.pi)
  have hE : IntervalIntegrable (fun θ : ℝ => (4 : ℝ)) MeasureTheory.volume 0 (2 * Real.pi) := by
    exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => (4 : ℝ)) continuous_const 0 (2 * Real.pi)
  have hF : IntervalIntegrable (fun θ : ℝ => 4 * Real.cos (θ - a)) MeasureTheory.volume 0 (2 * Real.pi) := by
    exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 4 * Real.cos (θ - a)) (by fun_prop) 0 (2 * Real.pi)
  rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) hA hB]
  rw [intervalIntegral.integral_sub (a := (0 : ℝ)) (b := 2 * Real.pi) hC hD]
  rw [intervalIntegral.integral_sub (a := (0 : ℝ)) (b := 2 * Real.pi) hE hF]
  rw [h1, h2, h3, h4]
  ring


/-- **The shift-invariant cos² integral** — `∫₀^{2π} cos²(θ−a) = π`, via the antiderivative
`sin(2θ−2a)/2` (`integral_eq_sub_of_hasDerivAt`) and the `2π`-periodic reduction. The Selberg recursion's
off-diagonal seed. -/
theorem integral_cos_sub_sq (a : ℝ) :
    (∫ θ in (0 : ℝ)..(2 * Real.pi), (Real.cos (θ - a)) ^ 2) = Real.pi := by
  rw [show (fun θ : ℝ => (Real.cos (θ - a)) ^ 2) = (fun θ => 1 / 2 + Real.cos (2 * θ - 2 * a) / 2) by funext θ; rw [Real.cos_sq]; ring]
  have hcos2a : (∫ θ in (0 : ℝ)..(2 * Real.pi), Real.cos (2 * θ - 2 * a)) = 0 := by
    have hderiv : ∀ x ∈ Set.uIcc (0 : ℝ) (2 * Real.pi), HasDerivAt (fun θ => Real.sin (2 * θ - 2 * a) / 2) (Real.cos (2 * x - 2 * a)) x := by
      intro x hx
      have hd : HasDerivAt (fun θ => 2 * θ - 2 * a) 2 x := by
        simpa [sub_eq_add_neg] using ((hasDerivAt_id x).const_mul 2).sub_const (2 * a)
      have hsin := Real.hasDerivAt_sin (2 * x - 2 * a)
      have hcomp := HasDerivAt.comp x hsin hd
      have hdiv := hcomp.div_const 2
      simpa [mul_comm] using hdiv
    have hint : IntervalIntegrable (fun θ => Real.cos (2 * θ - 2 * a)) MeasureTheory.volume 0 (2 * Real.pi) := by
      exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => Real.cos (2 * θ - 2 * a)) (by fun_prop) 0 (2 * Real.pi)
    rw [intervalIntegral.integral_eq_sub_of_hasDerivAt hderiv hint]
    rw [show 2 * (2 * Real.pi) - 2 * a = 2 * Real.pi + (2 * Real.pi - 2 * a) by ring]
    rw [Real.sin_add]
    rw [Real.sin_two_pi, Real.cos_two_pi]
    rw [Real.sin_sub]
    rw [Real.sin_two_pi, Real.cos_two_pi]
    simp
  have hA' : IntervalIntegrable (fun θ : ℝ => (1 / 2 : ℝ)) MeasureTheory.volume 0 (2 * Real.pi) := by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => (1 / 2 : ℝ)) continuous_const 0 (2 * Real.pi)
  have hB' : IntervalIntegrable (fun θ : ℝ => Real.cos (2 * θ - 2 * a) / 2) MeasureTheory.volume 0 (2 * Real.pi) := by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => Real.cos (2 * θ - 2 * a) / 2) (by fun_prop) 0 (2 * Real.pi)
  rw [intervalIntegral.integral_add hA' hB']
  rw [show (∫ θ in (0 : ℝ)..(2 * Real.pi), (1 / 2 : ℝ)) = Real.pi by rw [intervalIntegral.integral_const]; ring]
  rw [show (fun θ : ℝ => Real.cos (2 * θ - 2 * a) / 2) = (fun θ => (1 / 2 : ℝ) * Real.cos (2 * θ - 2 * a)) by funext θ; ring]
  rw [intervalIntegral.integral_const_mul (1 / 2 : ℝ) (fun θ => Real.cos (2 * θ - 2 * a))]
  rw [hcos2a]
  ring


/-- **The SU(N) inner cos-moment** — `∫₀^{2π} 4·sin²((θ−a)/2)·cos(θ−a) = −2π` (the one-factor
off-diagonal seed, `4·sin² = 2−2·cos`). The Selberg recursion's second-moment component. -/
theorem suN_inner_cos_mul (a : ℝ) :
    (∫ θ in (0 : ℝ)..(2 * Real.pi), 4 * (Real.sin ((θ - a) / 2)) ^ 2 * Real.cos (θ - a)) = -2 * Real.pi := by
  rw [show (fun θ : ℝ => 4 * (Real.sin ((θ - a) / 2)) ^ 2 * Real.cos (θ - a)) = (fun θ => 2 * Real.cos (θ - a) - 2 * (Real.cos (θ - a)) ^ 2) by funext θ; rw [Real.sin_sq_eq_half_sub ((θ - a) / 2)]; ring]
  have hA : IntervalIntegrable (fun θ : ℝ => 2 * Real.cos (θ - a)) MeasureTheory.volume 0 (2 * Real.pi) := by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 2 * Real.cos (θ - a)) (by fun_prop) 0 (2 * Real.pi)
  have hB : IntervalIntegrable (fun θ : ℝ => 2 * (Real.cos (θ - a)) ^ 2) MeasureTheory.volume 0 (2 * Real.pi) := by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 2 * (Real.cos (θ - a)) ^ 2) (by fun_prop) 0 (2 * Real.pi)
  rw [intervalIntegral.integral_sub hA hB]
  rw [intervalIntegral.integral_const_mul (2 : ℝ) (fun θ => Real.cos (θ - a))]
  rw [integral_cos_sub_zero]
  rw [intervalIntegral.integral_const_mul (2 : ℝ) (fun θ => (Real.cos (θ - a)) ^ 2)]
  rw [integral_cos_sub_sq]
  ring


/-- **The SU(3) Selberg normalization** — the N=3 squared-Vandermonde integral `∫∏_{j<k} 4·sin²((θⱼ−θₖ)/2) = 48π³`,
via the two-factor seed `suN_two_factor_normalization` (inner θ₃) then `suN_inner_normalization` + `suN_inner_cos_mul`
(outer θ₁,θ₂). The N=3 rung of the general-N Selberg recursion `N!·(2π)ᴺ`. -/
theorem su3_weyl_normalization :
    (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ∫ θ₃ in (0 : ℝ)..(2 * Real.pi),
      (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2))
      = 48 * Real.pi ^ 3 := by
  have hinner : ∀ θ₁ θ₂, (∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2)) = 8 * Real.pi + 4 * Real.pi * Real.cos (θ₁ - θ₂) := by
    intro θ₁ θ₂
    rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2)) = (fun θ₃ => (4 * (Real.sin ((θ₃ - θ₁) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₂) / 2)) ^ 2)) by
      funext θ₃
      rw [show (θ₁ - θ₃) / 2 = -((θ₃ - θ₁) / 2) by ring]
      rw [show (θ₂ - θ₃) / 2 = -((θ₃ - θ₂) / 2) by ring]
      simp [Real.sin_neg]]
    exact suN_two_factor_normalization θ₁ θ₂
  calc
    (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2))
        = ∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (8 * Real.pi + 4 * Real.pi * Real.cos (θ₁ - θ₂)) := by
          congr 1; funext θ₁; congr 1; funext θ₂
          rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2)) = (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * ((4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2))) by funext θ₃; ring]
          rw [intervalIntegral.integral_const_mul (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2))]
          rw [hinner θ₁ θ₂]
    _ = ∫ θ₁ in (0 : ℝ)..(2 * Real.pi), (8 * Real.pi * 4 * Real.pi + 4 * Real.pi * (-2 * Real.pi)) := by
          congr 1; funext θ₁
          rw [show (fun θ₂ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (8 * Real.pi + 4 * Real.pi * Real.cos (θ₁ - θ₂))) = (fun θ₂ => 8 * Real.pi * (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) + 4 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))) by funext θ₂; ring]
          rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ₂ => 8 * Real.pi * (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2)) (g := fun θ₂ => 4 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₂ : ℝ => 8 * Real.pi * (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2)) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₂ : ℝ => 4 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))) (by fun_prop) 0 (2 * Real.pi))]
          rw [intervalIntegral.integral_const_mul (8 * Real.pi) (fun θ₂ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2))]
          rw [intervalIntegral.integral_const_mul (4 * Real.pi) (fun θ₂ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))]
          rw [show (fun x : ℝ => 4 * (Real.sin ((θ₁ - x) / 2)) ^ 2) = (fun x => 4 * (Real.sin ((x - θ₁) / 2)) ^ 2) by funext x; rw [show (θ₁ - x) / 2 = -((x - θ₁) / 2) by ring]; simp [Real.sin_neg]]
          rw [show (fun x : ℝ => (4 * (Real.sin ((θ₁ - x) / 2)) ^ 2) * Real.cos (θ₁ - x)) = (fun x => (4 * (Real.sin ((x - θ₁) / 2)) ^ 2) * Real.cos (x - θ₁)) by funext x; rw [show (θ₁ - x) / 2 = -((x - θ₁) / 2) by ring, show θ₁ - x = -(x - θ₁) by ring, Real.sin_neg, Real.cos_neg]; ring]
          rw [suN_inner_normalization θ₁, suN_inner_cos_mul θ₁]
          ring
    _ = 48 * Real.pi ^ 3 := by
          rw [intervalIntegral.integral_const]
          ring


/-- **The 3θ-moment vanishes** — `∫₀^{2π} cos(3θ−d) = 0`, via the antiderivative `sin(3θ−d)/3`
and the 2π-periodic reduction. The three-cos product seed for the general-N Selberg recursion. -/
theorem integral_cos_three_mul_sub_zero (d : ℝ) :
    (∫ θ in (0 : ℝ)..(2 * Real.pi), Real.cos (3 * θ - d)) = 0 := by
  have hderiv : ∀ x ∈ Set.uIcc (0 : ℝ) (2 * Real.pi), HasDerivAt (fun θ => Real.sin (3 * θ - d) / 3) (Real.cos (3 * x - d)) x := by
    intro x hx
    have hd : HasDerivAt (fun θ => 3 * θ - d) 3 x := by
      simpa [sub_eq_add_neg] using ((hasDerivAt_id x).const_mul 3).sub_const d
    have hsin := Real.hasDerivAt_sin (3 * x - d)
    have hcomp := HasDerivAt.comp x hsin hd
    have hdiv := hcomp.div_const 3
    simpa [mul_comm] using hdiv
  have hint : IntervalIntegrable (fun θ => Real.cos (3 * θ - d)) MeasureTheory.volume 0 (2 * Real.pi) := by
    exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => Real.cos (3 * θ - d)) (by fun_prop) 0 (2 * Real.pi)
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt hderiv hint]
  rw [show 3 * (2 * Real.pi) - d = 2 * Real.pi + (2 * Real.pi + (2 * Real.pi - d)) by ring]
  rw [Real.sin_add]
  rw [Real.sin_two_pi, Real.cos_two_pi]
  rw [Real.sin_add]
  rw [Real.sin_two_pi, Real.cos_two_pi]
  rw [Real.sin_sub]
  rw [Real.sin_two_pi, Real.cos_two_pi]
  rw [show 3 * (0 : ℝ) - d = -d by ring]
  rw [Real.sin_neg]
  ring


/-- **The three-cos product vanishes** — `∫₀^{2π} cos(θ−a)·cos(θ−b)·cos(θ−c) = 0`, via the
product-to-sum `cos(θ−a)cos(θ−b) = (cos(b−a)+cos(2θ−a−b))/2` then `integral_cos_sub_zero` and
`integral_cos_three_mul_sub_zero`. The three-factor seed for the general-N Selberg recursion. -/
theorem integral_cos_sub_mul_cos_sub_mul_cos_sub (a b c : ℝ) :
    (∫ θ in (0 : ℝ)..(2 * Real.pi), Real.cos (θ - a) * Real.cos (θ - b) * Real.cos (θ - c)) = 0 := by
  rw [show (fun θ : ℝ => Real.cos (θ - a) * Real.cos (θ - b) * Real.cos (θ - c)) = (fun θ => (1 / 2) * Real.cos (b - a) * Real.cos (θ - c) + (1 / 4) * (Real.cos (θ - a - b + c) + Real.cos (3 * θ - a - b - c))) by
    funext θ
    have h1 : Real.cos (θ - a) * Real.cos (θ - b) = (Real.cos (b - a) + Real.cos (2 * θ - a - b)) / 2 := by
      have hs := Real.cos_sub (θ - a) (θ - b)
      have ha := Real.cos_add (θ - a) (θ - b)
      rw [show (θ - a) - (θ - b) = b - a by ring] at hs
      rw [show (θ - a) + (θ - b) = 2 * θ - a - b by ring] at ha
      nlinarith [hs, ha]
    rw [h1]
    rw [show ((Real.cos (b - a) + Real.cos (2 * θ - a - b)) / 2) * Real.cos (θ - c) = (Real.cos (b - a) * Real.cos (θ - c) + Real.cos (2 * θ - a - b) * Real.cos (θ - c)) / 2 by ring]
    have h2 : Real.cos (2 * θ - a - b) * Real.cos (θ - c) = (Real.cos (θ - a - b + c) + Real.cos (3 * θ - a - b - c)) / 2 := by
      have hs := Real.cos_sub (2 * θ - a - b) (θ - c)
      have ha := Real.cos_add (2 * θ - a - b) (θ - c)
      rw [show (2 * θ - a - b) - (θ - c) = θ - a - b + c by ring] at hs
      rw [show (2 * θ - a - b) + (θ - c) = 3 * θ - a - b - c by ring] at ha
      nlinarith [hs, ha]
    rw [h2]
    ring]
  have hA : IntervalIntegrable (fun θ : ℝ => (1 / 2) * Real.cos (b - a) * Real.cos (θ - c)) MeasureTheory.volume 0 (2 * Real.pi) := by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => (1 / 2) * Real.cos (b - a) * Real.cos (θ - c)) (by fun_prop) 0 (2 * Real.pi)
  have hB : IntervalIntegrable (fun θ : ℝ => (1 / 4) * (Real.cos (θ - a - b + c) + Real.cos (3 * θ - a - b - c))) MeasureTheory.volume 0 (2 * Real.pi) := by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => (1 / 4) * (Real.cos (θ - a - b + c) + Real.cos (3 * θ - a - b - c))) (by fun_prop) 0 (2 * Real.pi)
  rw [intervalIntegral.integral_add hA hB]
  rw [intervalIntegral.integral_const_mul ((1 / 2) * Real.cos (b - a)) (fun θ => Real.cos (θ - c))]
  rw [integral_cos_sub_zero c]
  rw [intervalIntegral.integral_const_mul (1 / 4 : ℝ) (fun θ => (Real.cos (θ - a - b + c) + Real.cos (3 * θ - a - b - c)))]
  rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => Real.cos (θ - a - b + c)) (g := fun θ => Real.cos (3 * θ - a - b - c)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => Real.cos (θ - a - b + c)) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => Real.cos (3 * θ - a - b - c)) (by fun_prop) 0 (2 * Real.pi))]
  rw [show (fun θ : ℝ => Real.cos (θ - a - b + c)) = (fun θ => Real.cos (θ - (a + b - c))) by funext θ; ring]
  rw [integral_cos_sub_zero (a + b - c)]
  rw [show (fun θ : ℝ => Real.cos (3 * θ - a - b - c)) = (fun θ => Real.cos (3 * θ - (a + b + c))) by funext θ; ring]
  rw [integral_cos_three_mul_sub_zero (a + b + c)]
  ring


/-- **The SU(N) three-factor normalization** — `∫₀^{2π} 4·sin²((θ−a)/2)·4·sin²((θ−b)/2)·4·sin²((θ−c)/2) =
16π + 8π·(cos(a−b)+cos(a−c)+cos(b−c))`, the three-factor seed (N=4) of the Selberg recursion. -/
theorem suN_three_factor_normalization (a b c : ℝ) :
    (∫ θ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ - a) / 2)) ^ 2) * (4 * (Real.sin ((θ - b) / 2)) ^ 2) * (4 * (Real.sin ((θ - c) / 2)) ^ 2)) = 16 * Real.pi + 8 * Real.pi * (Real.cos (a - b) + Real.cos (a - c) + Real.cos (b - c)) := by
  rw [show (fun θ : ℝ => (4 * (Real.sin ((θ - a) / 2)) ^ 2) * (4 * (Real.sin ((θ - b) / 2)) ^ 2) * (4 * (Real.sin ((θ - c) / 2)) ^ 2)) = (fun θ => 8 - 8 * Real.cos (θ - a) - 8 * Real.cos (θ - b) - 8 * Real.cos (θ - c) + 8 * Real.cos (θ - a) * Real.cos (θ - b) + 8 * Real.cos (θ - a) * Real.cos (θ - c) + 8 * Real.cos (θ - b) * Real.cos (θ - c) - 8 * Real.cos (θ - a) * Real.cos (θ - b) * Real.cos (θ - c)) by funext θ; rw [Real.sin_sq_eq_half_sub ((θ - a) / 2), Real.sin_sq_eq_half_sub ((θ - b) / 2), Real.sin_sq_eq_half_sub ((θ - c) / 2)]; ring]
  have hconst : (∫ θ in (0 : ℝ)..(2 * Real.pi), (8 : ℝ)) = 16 * Real.pi := by rw [intervalIntegral.integral_const]; ring
  have h1 : (∫ θ in (0 : ℝ)..(2 * Real.pi), 8 * Real.cos (θ - a)) = 0 := by rw [intervalIntegral.integral_const_mul (8 : ℝ) (fun θ => Real.cos (θ - a))]; rw [integral_cos_sub_zero a]; ring
  have h2 : (∫ θ in (0 : ℝ)..(2 * Real.pi), 8 * Real.cos (θ - b)) = 0 := by rw [intervalIntegral.integral_const_mul (8 : ℝ) (fun θ => Real.cos (θ - b))]; rw [integral_cos_sub_zero b]; ring
  have h3 : (∫ θ in (0 : ℝ)..(2 * Real.pi), 8 * Real.cos (θ - c)) = 0 := by rw [intervalIntegral.integral_const_mul (8 : ℝ) (fun θ => Real.cos (θ - c))]; rw [integral_cos_sub_zero c]; ring
  have h4 : (∫ θ in (0 : ℝ)..(2 * Real.pi), 8 * Real.cos (θ - a) * Real.cos (θ - b)) = 8 * Real.pi * Real.cos (a - b) := by rw [show (fun θ : ℝ => 8 * Real.cos (θ - a) * Real.cos (θ - b)) = (fun θ => 8 * (Real.cos (θ - a) * Real.cos (θ - b))) by funext θ; ring]; rw [intervalIntegral.integral_const_mul (8 : ℝ) (fun θ => Real.cos (θ - a) * Real.cos (θ - b))]; rw [integral_cos_sub_mul_cos_sub a b]; ring
  have h5 : (∫ θ in (0 : ℝ)..(2 * Real.pi), 8 * Real.cos (θ - a) * Real.cos (θ - c)) = 8 * Real.pi * Real.cos (a - c) := by rw [show (fun θ : ℝ => 8 * Real.cos (θ - a) * Real.cos (θ - c)) = (fun θ => 8 * (Real.cos (θ - a) * Real.cos (θ - c))) by funext θ; ring]; rw [intervalIntegral.integral_const_mul (8 : ℝ) (fun θ => Real.cos (θ - a) * Real.cos (θ - c))]; rw [integral_cos_sub_mul_cos_sub a c]; ring
  have h6 : (∫ θ in (0 : ℝ)..(2 * Real.pi), 8 * Real.cos (θ - b) * Real.cos (θ - c)) = 8 * Real.pi * Real.cos (b - c) := by rw [show (fun θ : ℝ => 8 * Real.cos (θ - b) * Real.cos (θ - c)) = (fun θ => 8 * (Real.cos (θ - b) * Real.cos (θ - c))) by funext θ; ring]; rw [intervalIntegral.integral_const_mul (8 : ℝ) (fun θ => Real.cos (θ - b) * Real.cos (θ - c))]; rw [integral_cos_sub_mul_cos_sub b c]; ring
  have h7 : (∫ θ in (0 : ℝ)..(2 * Real.pi), 8 * Real.cos (θ - a) * Real.cos (θ - b) * Real.cos (θ - c)) = 0 := by rw [show (fun θ : ℝ => 8 * Real.cos (θ - a) * Real.cos (θ - b) * Real.cos (θ - c)) = (fun θ => 8 * (Real.cos (θ - a) * Real.cos (θ - b) * Real.cos (θ - c))) by funext θ; ring]; rw [intervalIntegral.integral_const_mul (8 : ℝ) (fun θ => Real.cos (θ - a) * Real.cos (θ - b) * Real.cos (θ - c))]; rw [integral_cos_sub_mul_cos_sub_mul_cos_sub a b c]; ring
  have hA : IntervalIntegrable (fun θ : ℝ => 8 - 8 * Real.cos (θ - a) - 8 * Real.cos (θ - b) - 8 * Real.cos (θ - c) + 8 * Real.cos (θ - a) * Real.cos (θ - b) + 8 * Real.cos (θ - a) * Real.cos (θ - c) + 8 * Real.cos (θ - b) * Real.cos (θ - c)) MeasureTheory.volume 0 (2 * Real.pi) := by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 8 - 8 * Real.cos (θ - a) - 8 * Real.cos (θ - b) - 8 * Real.cos (θ - c) + 8 * Real.cos (θ - a) * Real.cos (θ - b) + 8 * Real.cos (θ - a) * Real.cos (θ - c) + 8 * Real.cos (θ - b) * Real.cos (θ - c)) (by fun_prop) 0 (2 * Real.pi)
  have hB : IntervalIntegrable (fun θ : ℝ => 8 * Real.cos (θ - a) * Real.cos (θ - b) * Real.cos (θ - c)) MeasureTheory.volume 0 (2 * Real.pi) := by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 8 * Real.cos (θ - a) * Real.cos (θ - b) * Real.cos (θ - c)) (by fun_prop) 0 (2 * Real.pi)
  rw [intervalIntegral.integral_sub (a := (0 : ℝ)) (b := 2 * Real.pi) hA hB]
  rw [show (∫ θ in (0 : ℝ)..(2 * Real.pi), 8 - 8 * Real.cos (θ - a) - 8 * Real.cos (θ - b) - 8 * Real.cos (θ - c) + 8 * Real.cos (θ - a) * Real.cos (θ - b) + 8 * Real.cos (θ - a) * Real.cos (θ - c) + 8 * Real.cos (θ - b) * Real.cos (θ - c)) = (∫ θ in (0 : ℝ)..(2 * Real.pi), (8 : ℝ)) - (∫ θ in (0 : ℝ)..(2 * Real.pi), 8 * Real.cos (θ - a)) - (∫ θ in (0 : ℝ)..(2 * Real.pi), 8 * Real.cos (θ - b)) - (∫ θ in (0 : ℝ)..(2 * Real.pi), 8 * Real.cos (θ - c)) + (∫ θ in (0 : ℝ)..(2 * Real.pi), 8 * Real.cos (θ - a) * Real.cos (θ - b)) + (∫ θ in (0 : ℝ)..(2 * Real.pi), 8 * Real.cos (θ - a) * Real.cos (θ - c)) + (∫ θ in (0 : ℝ)..(2 * Real.pi), 8 * Real.cos (θ - b) * Real.cos (θ - c)) by
    rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => 8 - 8 * Real.cos (θ - a) - 8 * Real.cos (θ - b) - 8 * Real.cos (θ - c) + 8 * Real.cos (θ - a) * Real.cos (θ - b) + 8 * Real.cos (θ - a) * Real.cos (θ - c)) (g := fun θ => 8 * Real.cos (θ - b) * Real.cos (θ - c)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 8 - 8 * Real.cos (θ - a) - 8 * Real.cos (θ - b) - 8 * Real.cos (θ - c) + 8 * Real.cos (θ - a) * Real.cos (θ - b) + 8 * Real.cos (θ - a) * Real.cos (θ - c)) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 8 * Real.cos (θ - b) * Real.cos (θ - c)) (by fun_prop) 0 (2 * Real.pi))]
    rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => 8 - 8 * Real.cos (θ - a) - 8 * Real.cos (θ - b) - 8 * Real.cos (θ - c) + 8 * Real.cos (θ - a) * Real.cos (θ - b)) (g := fun θ => 8 * Real.cos (θ - a) * Real.cos (θ - c)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 8 - 8 * Real.cos (θ - a) - 8 * Real.cos (θ - b) - 8 * Real.cos (θ - c) + 8 * Real.cos (θ - a) * Real.cos (θ - b)) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 8 * Real.cos (θ - a) * Real.cos (θ - c)) (by fun_prop) 0 (2 * Real.pi))]
    rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => 8 - 8 * Real.cos (θ - a) - 8 * Real.cos (θ - b) - 8 * Real.cos (θ - c)) (g := fun θ => 8 * Real.cos (θ - a) * Real.cos (θ - b)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 8 - 8 * Real.cos (θ - a) - 8 * Real.cos (θ - b) - 8 * Real.cos (θ - c)) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 8 * Real.cos (θ - a) * Real.cos (θ - b)) (by fun_prop) 0 (2 * Real.pi))]
    rw [intervalIntegral.integral_sub (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => 8 - 8 * Real.cos (θ - a) - 8 * Real.cos (θ - b)) (g := fun θ => 8 * Real.cos (θ - c)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 8 - 8 * Real.cos (θ - a) - 8 * Real.cos (θ - b)) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 8 * Real.cos (θ - c)) (by fun_prop) 0 (2 * Real.pi))]
    rw [intervalIntegral.integral_sub (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => 8 - 8 * Real.cos (θ - a)) (g := fun θ => 8 * Real.cos (θ - b)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 8 - 8 * Real.cos (θ - a)) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 8 * Real.cos (θ - b)) (by fun_prop) 0 (2 * Real.pi))]
    rw [intervalIntegral.integral_sub (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => (8 : ℝ)) (g := fun θ => 8 * Real.cos (θ - a)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => (8 : ℝ)) continuous_const 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 8 * Real.cos (θ - a)) (by fun_prop) 0 (2 * Real.pi))]]
  rw [hconst, h1, h2, h3, h4, h5, h6, h7]
  ring


/-- **The inner cos²-moment** — `∫₀^{2π} 4·sin²((θ−a)/2)·cos²(θ−a) = 2π`, via `4·sin² = 2−2·cos` plus
`integral_cos_sub_sq` and `integral_cos_sub_mul_cos_sub_mul_cos_sub`. The SU(3)-with-cos moment seed. -/
theorem suN_inner_cos_sq_mul (a : ℝ) :
    (∫ θ in (0 : ℝ)..(2 * Real.pi), 4 * (Real.sin ((θ - a) / 2)) ^ 2 * (Real.cos (θ - a)) ^ 2) = 2 * Real.pi := by
  rw [show (fun θ : ℝ => 4 * (Real.sin ((θ - a) / 2)) ^ 2 * (Real.cos (θ - a)) ^ 2) = (fun θ => 2 * (Real.cos (θ - a)) ^ 2 - 2 * (Real.cos (θ - a)) ^ 3) by funext θ; rw [Real.sin_sq_eq_half_sub ((θ - a) / 2)]; ring]
  have hA : IntervalIntegrable (fun θ : ℝ => 2 * (Real.cos (θ - a)) ^ 2) MeasureTheory.volume 0 (2 * Real.pi) := by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 2 * (Real.cos (θ - a)) ^ 2) (by fun_prop) 0 (2 * Real.pi)
  have hB : IntervalIntegrable (fun θ : ℝ => 2 * (Real.cos (θ - a)) ^ 3) MeasureTheory.volume 0 (2 * Real.pi) := by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 2 * (Real.cos (θ - a)) ^ 3) (by fun_prop) 0 (2 * Real.pi)
  rw [intervalIntegral.integral_sub hA hB]
  rw [intervalIntegral.integral_const_mul (2 : ℝ) (fun θ => (Real.cos (θ - a)) ^ 2)]
  rw [integral_cos_sub_sq a]
  rw [intervalIntegral.integral_const_mul (2 : ℝ) (fun θ => (Real.cos (θ - a)) ^ 3)]
  rw [show (fun θ : ℝ => (Real.cos (θ - a)) ^ 3) = (fun θ => Real.cos (θ - a) * Real.cos (θ - a) * Real.cos (θ - a)) by funext θ; ring]
  rw [integral_cos_sub_mul_cos_sub_mul_cos_sub a a a]
  ring


/-- **The SU(3)-with-cos moment** — `∫∏_{j<k≤3} 4·sin²((θⱼ−θₖ)/2)·cos(θ₁−θ₂) = −16π³`, via the
two-factor inner then `suN_inner_cos_mul` and `suN_inner_cos_sq_mul`. The seed for `su4_weyl_normalization`. -/
theorem su3_weyl_normalization_with_cos :
    (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ∫ θ₃ in (0 : ℝ)..(2 * Real.pi),
      (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))
      = -16 * Real.pi ^ 3 := by
  have hinner : ∀ θ₁ θ₂, (∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2)) = 8 * Real.pi + 4 * Real.pi * Real.cos (θ₁ - θ₂) := by
    intro θ₁ θ₂
    rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2)) = (fun θ₃ => (4 * (Real.sin ((θ₃ - θ₁) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₂) / 2)) ^ 2)) by funext θ₃; rw [show (θ₁ - θ₃) / 2 = -((θ₃ - θ₁) / 2) by ring]; rw [show (θ₂ - θ₃) / 2 = -((θ₃ - θ₂) / 2) by ring]; simp [Real.sin_neg]]
    exact suN_two_factor_normalization θ₁ θ₂
  calc
    (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))
        = ∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) * (8 * Real.pi + 4 * Real.pi * Real.cos (θ₁ - θ₂)) := by
          congr 1; funext θ₁; congr 1; funext θ₂
          rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂)) = (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) * ((4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2))) by funext θ₃; ring]
          rw [intervalIntegral.integral_const_mul ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂)) (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2))]
          rw [hinner θ₁ θ₂]
    _ = ∫ θ₁ in (0 : ℝ)..(2 * Real.pi), (8 * Real.pi * (-2 * Real.pi) + 4 * Real.pi * (2 * Real.pi)) := by
          congr 1; funext θ₁
          rw [show (fun θ₂ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) * (8 * Real.pi + 4 * Real.pi * Real.cos (θ₁ - θ₂))) = (fun θ₂ => 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂)) + 4 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 2)) by funext θ₂; ring]
          rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ₂ => 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))) (g := fun θ₂ => 4 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 2)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₂ : ℝ => 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₂ : ℝ => 4 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 2)) (by fun_prop) 0 (2 * Real.pi))]
          rw [intervalIntegral.integral_const_mul (8 * Real.pi) (fun θ₂ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))]
          rw [intervalIntegral.integral_const_mul (4 * Real.pi) (fun θ₂ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 2)]
          rw [show (fun θ₂ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂)) = (fun θ₂ => 4 * (Real.sin ((θ₂ - θ₁) / 2)) ^ 2 * Real.cos (θ₂ - θ₁)) by funext θ₂; rw [show (θ₁ - θ₂) / 2 = -((θ₂ - θ₁) / 2) by ring, show θ₁ - θ₂ = -(θ₂ - θ₁) by ring, Real.sin_neg, Real.cos_neg]; ring]
          rw [suN_inner_cos_mul θ₁]
          rw [show (fun θ₂ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 2) = (fun θ₂ => 4 * (Real.sin ((θ₂ - θ₁) / 2)) ^ 2 * (Real.cos (θ₂ - θ₁)) ^ 2) by funext θ₂; rw [show (θ₁ - θ₂) / 2 = -((θ₂ - θ₁) / 2) by ring, show θ₁ - θ₂ = -(θ₂ - θ₁) by ring, Real.sin_neg, Real.cos_neg]; ring]
          rw [suN_inner_cos_sq_mul θ₁]
    _ = -16 * Real.pi ^ 3 := by
          rw [intervalIntegral.integral_const]
          ring


/-- **The interval Fubini swap** — `∫₀^{2π}∫₀^{2π} f = ∫₀^{2π}∫₀^{2π} (swap f)`, via
`setIntegral_prod` + `setIntegral_prod_swap`. The bridge the SU(N) Selberg recursion needs for its cos-moment
symmetries. -/
theorem intervalIntegral_swap (f : ℝ → ℝ → ℝ)
    (hf : MeasureTheory.IntegrableOn (fun z : ℝ × ℝ => f z.1 z.2) ((Set.Ioc (0 : ℝ) (2 * Real.pi)) ×ˢ (Set.Ioc (0 : ℝ) (2 * Real.pi))) (MeasureTheory.volume.prod MeasureTheory.volume))
    (hf' : MeasureTheory.IntegrableOn (fun z : ℝ × ℝ => f z.2 z.1) ((Set.Ioc (0 : ℝ) (2 * Real.pi)) ×ˢ (Set.Ioc (0 : ℝ) (2 * Real.pi))) (MeasureTheory.volume.prod MeasureTheory.volume)) :
    (∫ x in (0 : ℝ)..(2 * Real.pi), ∫ y in (0 : ℝ)..(2 * Real.pi), f x y) = ∫ y in (0 : ℝ)..(2 * Real.pi), ∫ x in (0 : ℝ)..(2 * Real.pi), f x y := by
  simp_rw [intervalIntegral.integral_of_le (by positivity : (0 : ℝ) ≤ 2 * Real.pi)]
  rw [← MeasureTheory.setIntegral_prod (fun z : ℝ × ℝ => f z.1 z.2) hf]
  rw [← MeasureTheory.setIntegral_prod_swap (Set.Ioc (0 : ℝ) (2 * Real.pi)) (Set.Ioc (0 : ℝ) (2 * Real.pi)) (fun z : ℝ × ℝ => f z.1 z.2)]
  simp_rw [Prod.swap]
  rw [MeasureTheory.setIntegral_prod (fun z : ℝ × ℝ => f z.2 z.1) hf']


/-- **The SU(3)-with-cos (1,3) moment** — `∫∏_{j<k≤3} 4·sin²((θⱼ−θₖ)/2)·cos(θ₁−θ₃) = −16π³`, via the
`intervalIntegral_swap` θ₂↔θ₃ symmetry + `su3_weyl_normalization_with_cos`. -/
theorem su3_weyl_normalization_with_cos_13 :
    (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ∫ θ₃ in (0 : ℝ)..(2 * Real.pi),
      (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃)) = -16 * Real.pi ^ 3 := by
  have hswap : (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃)) = ∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) := by
    apply intervalIntegral.integral_congr
    intro θ₁ hθ₁
    have hf : MeasureTheory.IntegrableOn (fun z : ℝ × ℝ => (4 * (Real.sin ((θ₁ - z.1) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - z.2) / 2)) ^ 2) * (4 * (Real.sin ((z.1 - z.2) / 2)) ^ 2) * Real.cos (θ₁ - z.2)) ((Set.Ioc (0 : ℝ) (2 * Real.pi)) ×ˢ (Set.Ioc (0 : ℝ) (2 * Real.pi))) (MeasureTheory.volume.prod MeasureTheory.volume) := by
      have hcont : Continuous (fun z : ℝ × ℝ => (4 * (Real.sin ((θ₁ - z.1) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - z.2) / 2)) ^ 2) * (4 * (Real.sin ((z.1 - z.2) / 2)) ^ 2) * Real.cos (θ₁ - z.2)) := by fun_prop
      have hIcc : MeasureTheory.IntegrableOn (fun z : ℝ × ℝ => (4 * (Real.sin ((θ₁ - z.1) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - z.2) / 2)) ^ 2) * (4 * (Real.sin ((z.1 - z.2) / 2)) ^ 2) * Real.cos (θ₁ - z.2)) (Set.Icc (0, 0) (2 * Real.pi, 2 * Real.pi)) (MeasureTheory.volume.prod MeasureTheory.volume) := hcont.integrableOn_Icc
      exact hIcc.mono_set (by intro z hz; exact ⟨⟨le_of_lt hz.1.1, le_of_lt hz.2.1⟩, ⟨hz.1.2, hz.2.2⟩⟩)
    have hf' : MeasureTheory.IntegrableOn (fun z : ℝ × ℝ => (4 * (Real.sin ((θ₁ - z.2) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - z.1) / 2)) ^ 2) * (4 * (Real.sin ((z.2 - z.1) / 2)) ^ 2) * Real.cos (θ₁ - z.1)) ((Set.Ioc (0 : ℝ) (2 * Real.pi)) ×ˢ (Set.Ioc (0 : ℝ) (2 * Real.pi))) (MeasureTheory.volume.prod MeasureTheory.volume) := by
      have hcont : Continuous (fun z : ℝ × ℝ => (4 * (Real.sin ((θ₁ - z.2) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - z.1) / 2)) ^ 2) * (4 * (Real.sin ((z.2 - z.1) / 2)) ^ 2) * Real.cos (θ₁ - z.1)) := by fun_prop
      have hIcc : MeasureTheory.IntegrableOn (fun z : ℝ × ℝ => (4 * (Real.sin ((θ₁ - z.2) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - z.1) / 2)) ^ 2) * (4 * (Real.sin ((z.2 - z.1) / 2)) ^ 2) * Real.cos (θ₁ - z.1)) (Set.Icc (0, 0) (2 * Real.pi, 2 * Real.pi)) (MeasureTheory.volume.prod MeasureTheory.volume) := hcont.integrableOn_Icc
      exact hIcc.mono_set (by intro z hz; exact ⟨⟨le_of_lt hz.1.1, le_of_lt hz.2.1⟩, ⟨hz.1.2, hz.2.2⟩⟩)
    change (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃)) = ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂)
    rw [intervalIntegral_swap (fun θ₂ θ₃ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃)) hf hf']
    apply intervalIntegral.integral_congr
    intro θ₂ hθ₂
    change (∫ x_1 in (0 : ℝ)..(2 * Real.pi), 4 * (Real.sin ((θ₁ - x_1) / 2)) ^ 2 * (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((x_1 - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂)) = ∫ x_1 in (0 : ℝ)..(2 * Real.pi), 4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2 * (4 * (Real.sin ((θ₁ - x_1) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - x_1) / 2)) ^ 2) * Real.cos (θ₁ - θ₂)
    apply intervalIntegral.integral_congr
    intro x_1 hx_1
    dsimp only
    rw [show (x_1 - θ₂) / 2 = -((θ₂ - x_1) / 2) by ring, Real.sin_neg]
    ring
  rw [hswap]
  exact su3_weyl_normalization_with_cos


/-- **The cos-weighted two-factor** — `∫₀^{2π} 4·sin²((θ−a)/2)·4·sin²((θ−b)/2)·cos(θ−a) = −4π − 4π·cos(a−b)`,
via `4·sin² = 2−2·cos` + the cos-moment seeds. The inner seed for the SU(3)-with-cos (2,3) moment. -/
theorem suN_two_factor_cos_weighted (a b : ℝ) :
    (∫ θ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ - a) / 2)) ^ 2) * (4 * (Real.sin ((θ - b) / 2)) ^ 2) * Real.cos (θ - a)) = -4 * Real.pi - 4 * Real.pi * Real.cos (a - b) := by
  rw [show (fun θ : ℝ => (4 * (Real.sin ((θ - a) / 2)) ^ 2) * (4 * (Real.sin ((θ - b) / 2)) ^ 2) * Real.cos (θ - a)) = (fun θ => 4 * Real.cos (θ - a) - 4 * (Real.cos (θ - a)) ^ 2 - 4 * Real.cos (θ - a) * Real.cos (θ - b) + 4 * (Real.cos (θ - a)) ^ 2 * Real.cos (θ - b)) by funext θ; rw [Real.sin_sq_eq_half_sub ((θ - a) / 2), Real.sin_sq_eq_half_sub ((θ - b) / 2)]; ring]
  have hA : IntervalIntegrable (fun θ : ℝ => 4 * Real.cos (θ - a)) MeasureTheory.volume 0 (2 * Real.pi) := by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 4 * Real.cos (θ - a)) (by fun_prop) 0 (2 * Real.pi)
  have hB : IntervalIntegrable (fun θ : ℝ => 4 * (Real.cos (θ - a)) ^ 2) MeasureTheory.volume 0 (2 * Real.pi) := by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 4 * (Real.cos (θ - a)) ^ 2) (by fun_prop) 0 (2 * Real.pi)
  have hC : IntervalIntegrable (fun θ : ℝ => 4 * Real.cos (θ - a) * Real.cos (θ - b)) MeasureTheory.volume 0 (2 * Real.pi) := by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 4 * Real.cos (θ - a) * Real.cos (θ - b)) (by fun_prop) 0 (2 * Real.pi)
  have hD : IntervalIntegrable (fun θ : ℝ => 4 * (Real.cos (θ - a)) ^ 2 * Real.cos (θ - b)) MeasureTheory.volume 0 (2 * Real.pi) := by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 4 * (Real.cos (θ - a)) ^ 2 * Real.cos (θ - b)) (by fun_prop) 0 (2 * Real.pi)
  rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => 4 * Real.cos (θ - a) - 4 * (Real.cos (θ - a)) ^ 2 - 4 * Real.cos (θ - a) * Real.cos (θ - b)) (g := fun θ => 4 * (Real.cos (θ - a)) ^ 2 * Real.cos (θ - b)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 4 * Real.cos (θ - a) - 4 * (Real.cos (θ - a)) ^ 2 - 4 * Real.cos (θ - a) * Real.cos (θ - b)) (by fun_prop) 0 (2 * Real.pi)) hD]
  rw [intervalIntegral.integral_sub (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => 4 * Real.cos (θ - a) - 4 * (Real.cos (θ - a)) ^ 2) (g := fun θ => 4 * Real.cos (θ - a) * Real.cos (θ - b)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 4 * Real.cos (θ - a) - 4 * (Real.cos (θ - a)) ^ 2) (by fun_prop) 0 (2 * Real.pi)) hC]
  rw [intervalIntegral.integral_sub (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => 4 * Real.cos (θ - a)) (g := fun θ => 4 * (Real.cos (θ - a)) ^ 2) hA hB]
  rw [intervalIntegral.integral_const_mul (4 : ℝ) (fun θ => Real.cos (θ - a))]
  rw [integral_cos_sub_zero a]
  rw [intervalIntegral.integral_const_mul (4 : ℝ) (fun θ => (Real.cos (θ - a)) ^ 2)]
  rw [integral_cos_sub_sq a]
  rw [show (fun θ : ℝ => 4 * Real.cos (θ - a) * Real.cos (θ - b)) = (fun θ => 4 * (Real.cos (θ - a) * Real.cos (θ - b))) by funext θ; ring]
  rw [intervalIntegral.integral_const_mul (4 : ℝ) (fun θ => Real.cos (θ - a) * Real.cos (θ - b))]
  rw [integral_cos_sub_mul_cos_sub a b]
  rw [show (fun θ : ℝ => 4 * (Real.cos (θ - a)) ^ 2 * Real.cos (θ - b)) = (fun θ => 4 * ((Real.cos (θ - a)) ^ 2 * Real.cos (θ - b))) by funext θ; ring]
  rw [intervalIntegral.integral_const_mul (4 : ℝ) (fun θ => (Real.cos (θ - a)) ^ 2 * Real.cos (θ - b))]
  rw [show (fun θ : ℝ => (Real.cos (θ - a)) ^ 2 * Real.cos (θ - b)) = (fun θ => Real.cos (θ - a) * Real.cos (θ - a) * Real.cos (θ - b)) by funext θ; ring]
  rw [integral_cos_sub_mul_cos_sub_mul_cos_sub a a b]
  ring


/-- **The SU(3)-with-cos (2,3) moment** — `∫∏_{j<k≤3} 4·sin²((θⱼ−θₖ)/2)·cos(θ₂−θ₃) = −16π³`, via the
`suN_two_factor_cos_weighted` inner + `suN_inner_normalization`/`suN_inner_cos_mul` outer. The final seed for
`su4_weyl_normalization`. -/
theorem su3_weyl_normalization_with_cos_23 :
    (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ∫ θ₃ in (0 : ℝ)..(2 * Real.pi),
      (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃)) = -16 * Real.pi ^ 3 := by
  have hinner : ∀ θ₁ θ₂, (∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃)) = -4 * Real.pi - 4 * Real.pi * Real.cos (θ₁ - θ₂) := by
    intro θ₁ θ₂
    rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃)) = (fun θ₃ => (4 * (Real.sin ((θ₃ - θ₁) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₂) / 2)) ^ 2) * Real.cos (θ₃ - θ₂)) by funext θ₃; rw [show (θ₁ - θ₃) / 2 = -((θ₃ - θ₁) / 2) by ring]; rw [show (θ₂ - θ₃) / 2 = -((θ₃ - θ₂) / 2) by ring]; rw [show θ₂ - θ₃ = -(θ₃ - θ₂) by ring]; simp only [Real.sin_neg, Real.cos_neg, neg_sq]]
    rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₃ - θ₁) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₂) / 2)) ^ 2) * Real.cos (θ₃ - θ₂)) = (fun θ₃ => (4 * (Real.sin ((θ₃ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₁) / 2)) ^ 2) * Real.cos (θ₃ - θ₂)) by funext θ₃; ring]
    rw [suN_two_factor_cos_weighted θ₂ θ₁]
    rw [show θ₂ - θ₁ = -(θ₁ - θ₂) by ring, Real.cos_neg]
  calc
    (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃))
        = ∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (-4 * Real.pi - 4 * Real.pi * Real.cos (θ₁ - θ₂)) := by
          congr 1; funext θ₁; congr 1; funext θ₂
          rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃)) = (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * ((4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃))) by funext θ₃; ring]
          rw [intervalIntegral.integral_const_mul (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃))]
          rw [hinner θ₁ θ₂]
    _ = ∫ θ₁ in (0 : ℝ)..(2 * Real.pi), (-4 * Real.pi * (4 * Real.pi) - 4 * Real.pi * (-2 * Real.pi)) := by
          congr 1; funext θ₁
          rw [show (fun θ₂ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (-4 * Real.pi - 4 * Real.pi * Real.cos (θ₁ - θ₂))) = (fun θ₂ => -4 * Real.pi * (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) - 4 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))) by funext θ₂; ring]
          rw [intervalIntegral.integral_sub (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ₂ => -4 * Real.pi * (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2)) (g := fun θ₂ => 4 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₂ : ℝ => -4 * Real.pi * (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2)) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₂ : ℝ => 4 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))) (by fun_prop) 0 (2 * Real.pi))]
          rw [intervalIntegral.integral_const_mul (-4 * Real.pi) (fun θ₂ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2))]
          rw [intervalIntegral.integral_const_mul (4 * Real.pi) (fun θ₂ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))]
          rw [show (fun θ₂ : ℝ => 4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) = (fun θ₂ => 4 * (Real.sin ((θ₂ - θ₁) / 2)) ^ 2) by funext θ₂; rw [show (θ₁ - θ₂) / 2 = -((θ₂ - θ₁) / 2) by ring, Real.sin_neg]; ring]
          rw [suN_inner_normalization θ₁]
          rw [show (fun θ₂ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂)) = (fun θ₂ => 4 * (Real.sin ((θ₂ - θ₁) / 2)) ^ 2 * Real.cos (θ₂ - θ₁)) by funext θ₂; rw [show (θ₁ - θ₂) / 2 = -((θ₂ - θ₁) / 2) by ring, show θ₁ - θ₂ = -(θ₂ - θ₁) by ring, Real.sin_neg, Real.cos_neg]; ring]
          rw [suN_inner_cos_mul θ₁]
    _ = -16 * Real.pi ^ 3 := by
          rw [intervalIntegral.integral_const]
          ring


/-- **The SU(3) θ₁-level seed** — `∫ θ₂ ∫ θ₃ 4·sin²·4·sin²·4·sin² = 24π²` (the θ₁-fiber of the
SU(3) Selberg integral). The seed for `su4_weyl_normalization`'s outer decomposition. -/
theorem su3_weyl_normalization_theta1 (θ₁ : ℝ) :
    (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2)) = 24 * Real.pi ^ 2 := by
  calc
    (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2))
        = ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (8 * Real.pi + 4 * Real.pi * Real.cos (θ₁ - θ₂)) := by
          congr 1; funext θ₂
          rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2)) = (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * ((4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2))) by funext θ₃; ring]
          rw [intervalIntegral.integral_const_mul (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2))]
          rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2)) = (fun θ₃ => (4 * (Real.sin ((θ₃ - θ₁) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₂) / 2)) ^ 2)) by funext θ₃; rw [show (θ₁ - θ₃) / 2 = -((θ₃ - θ₁) / 2) by ring]; rw [show (θ₂ - θ₃) / 2 = -((θ₃ - θ₂) / 2) by ring]; simp only [Real.sin_neg, neg_sq]]
          rw [suN_two_factor_normalization θ₁ θ₂]
    _ = 24 * Real.pi ^ 2 := by
          rw [intervalIntegral.integral_congr (μ := MeasureTheory.volume) (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ₂ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (8 * Real.pi + 4 * Real.pi * Real.cos (θ₁ - θ₂))) (g := fun θ₂ => 8 * Real.pi * (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) + 4 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))) (by intro θ₂ hθ₂; ring)]
          rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ₂ => 8 * Real.pi * (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2)) (g := fun θ₂ => 4 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₂ : ℝ => 8 * Real.pi * (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2)) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₂ : ℝ => 4 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))) (by fun_prop) 0 (2 * Real.pi))]
          rw [intervalIntegral.integral_const_mul (8 * Real.pi) (fun θ₂ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2))]
          rw [intervalIntegral.integral_const_mul (4 * Real.pi) (fun θ₂ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))]
          rw [show (fun x : ℝ => 4 * (Real.sin ((θ₁ - x) / 2)) ^ 2) = (fun x => 4 * (Real.sin ((x - θ₁) / 2)) ^ 2) by funext x; rw [show (θ₁ - x) / 2 = -((x - θ₁) / 2) by ring]; simp [Real.sin_neg]]
          rw [show (fun x : ℝ => (4 * (Real.sin ((θ₁ - x) / 2)) ^ 2) * Real.cos (θ₁ - x)) = (fun x => (4 * (Real.sin ((x - θ₁) / 2)) ^ 2) * Real.cos (x - θ₁)) by funext x; rw [show (θ₁ - x) / 2 = -((x - θ₁) / 2) by ring, show θ₁ - x = -(x - θ₁) by ring, Real.sin_neg, Real.cos_neg]; ring]
          rw [suN_inner_normalization θ₁, suN_inner_cos_mul θ₁]
          ring


/-- **The SU(3)-with-cos θ₁-level seed** — `∫ θ₂ ∫ θ₃ 4·sin²·4·sin²·4·sin²·cos(θ₁−θ₂) = −8π²`, the θ₁-fiber
of the SU(3)-with-cos moment. The seed for `su4_weyl_normalization`'s outer decomposition. -/
theorem su3_weyl_normalization_with_cos_theta1 (θ₁ : ℝ) :
    (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂)) = -8 * Real.pi ^ 2 := by
  calc
    (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))
        = ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) * (8 * Real.pi + 4 * Real.pi * Real.cos (θ₁ - θ₂)) := by
          congr 1; funext θ₂
          rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂)) = (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) * ((4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2))) by funext θ₃; ring]
          rw [intervalIntegral.integral_const_mul ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂)) (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2))]
          rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2)) = (fun θ₃ => (4 * (Real.sin ((θ₃ - θ₁) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₂) / 2)) ^ 2)) by funext θ₃; rw [show (θ₁ - θ₃) / 2 = -((θ₃ - θ₁) / 2) by ring]; rw [show (θ₂ - θ₃) / 2 = -((θ₃ - θ₂) / 2) by ring]; simp only [Real.sin_neg, neg_sq]]
          rw [suN_two_factor_normalization θ₁ θ₂]
    _ = -8 * Real.pi ^ 2 := by
          rw [intervalIntegral.integral_congr (μ := MeasureTheory.volume) (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ₂ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) * (8 * Real.pi + 4 * Real.pi * Real.cos (θ₁ - θ₂))) (g := fun θ₂ => 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂)) + 4 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 2)) (by intro θ₂ hθ₂; ring)]
          rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ₂ => 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))) (g := fun θ₂ => 4 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 2)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₂ : ℝ => 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₂ : ℝ => 4 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 2)) (by fun_prop) 0 (2 * Real.pi))]
          rw [intervalIntegral.integral_const_mul (8 * Real.pi) (fun θ₂ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))]
          rw [intervalIntegral.integral_const_mul (4 * Real.pi) (fun θ₂ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 2)]
          rw [show (fun x : ℝ => (4 * (Real.sin ((θ₁ - x) / 2)) ^ 2) * Real.cos (θ₁ - x)) = (fun x => 4 * (Real.sin ((x - θ₁) / 2)) ^ 2 * Real.cos (x - θ₁)) by funext x; rw [show (θ₁ - x) / 2 = -((x - θ₁) / 2) by ring, show θ₁ - x = -(x - θ₁) by ring, Real.sin_neg, Real.cos_neg]; ring]
          rw [suN_inner_cos_mul θ₁]
          rw [show (fun x : ℝ => (4 * (Real.sin ((θ₁ - x) / 2)) ^ 2) * (Real.cos (θ₁ - x)) ^ 2) = (fun x => 4 * (Real.sin ((x - θ₁) / 2)) ^ 2 * (Real.cos (x - θ₁)) ^ 2) by funext x; rw [show (θ₁ - x) / 2 = -((x - θ₁) / 2) by ring, show θ₁ - x = -(x - θ₁) by ring, Real.sin_neg, Real.cos_neg]; ring]
          rw [suN_inner_cos_sq_mul θ₁]
          ring


/-- **The SU(3)-with-cos (1,3) θ₁-level seed** — `∫ θ₂ ∫ θ₃ 4·sin²·4·sin²·4·sin²·cos(θ₁−θ₃) = −8π²`. The
θ₁-fiber for `su4_weyl_normalization`. -/
theorem su3_weyl_normalization_with_cos_13_theta1 (θ₁ : ℝ) :
    (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃)) = -8 * Real.pi ^ 2 := by
  calc
    (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃))
        = ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (-4 * Real.pi - 4 * Real.pi * Real.cos (θ₁ - θ₂)) := by
          congr 1; funext θ₂
          rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃)) = (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * ((4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃))) by funext θ₃; ring]
          rw [intervalIntegral.integral_const_mul (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃))]
          rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃)) = (fun θ₃ => (4 * (Real.sin ((θ₃ - θ₁) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₂) / 2)) ^ 2) * Real.cos (θ₃ - θ₁)) by funext θ₃; rw [show (θ₁ - θ₃) / 2 = -((θ₃ - θ₁) / 2) by ring]; rw [show (θ₂ - θ₃) / 2 = -((θ₃ - θ₂) / 2) by ring]; rw [show θ₁ - θ₃ = -(θ₃ - θ₁) by ring]; simp only [Real.sin_neg, Real.cos_neg, neg_sq]]
          rw [suN_two_factor_cos_weighted θ₁ θ₂]
    _ = -8 * Real.pi ^ 2 := by
          rw [intervalIntegral.integral_congr (μ := MeasureTheory.volume) (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ₂ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (-4 * Real.pi - 4 * Real.pi * Real.cos (θ₁ - θ₂))) (g := fun θ₂ => -4 * Real.pi * (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) - 4 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))) (by intro θ₂ hθ₂; ring)]
          rw [intervalIntegral.integral_sub (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ₂ => -4 * Real.pi * (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2)) (g := fun θ₂ => 4 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₂ : ℝ => -4 * Real.pi * (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2)) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₂ : ℝ => 4 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))) (by fun_prop) 0 (2 * Real.pi))]
          rw [intervalIntegral.integral_const_mul (-4 * Real.pi) (fun θ₂ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2))]
          rw [intervalIntegral.integral_const_mul (4 * Real.pi) (fun θ₂ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))]
          rw [show (fun x : ℝ => 4 * (Real.sin ((θ₁ - x) / 2)) ^ 2) = (fun x => 4 * (Real.sin ((x - θ₁) / 2)) ^ 2) by funext x; rw [show (θ₁ - x) / 2 = -((x - θ₁) / 2) by ring]; simp [Real.sin_neg]]
          rw [show (fun x : ℝ => (4 * (Real.sin ((θ₁ - x) / 2)) ^ 2) * Real.cos (θ₁ - x)) = (fun x => 4 * (Real.sin ((x - θ₁) / 2)) ^ 2 * Real.cos (x - θ₁)) by funext x; rw [show (θ₁ - x) / 2 = -((x - θ₁) / 2) by ring, show θ₁ - x = -(x - θ₁) by ring, Real.sin_neg, Real.cos_neg]; ring]
          rw [suN_inner_normalization θ₁, suN_inner_cos_mul θ₁]
          ring


/-- **The SU(3)-with-cos (2,3) θ₁-level seed** — `∫ θ₂ ∫ θ₃ 4·sin²·4·sin²·4·sin²·cos(θ₂−θ₃) = −8π²`. The
final θ₁-fiber for `su4_weyl_normalization`. -/
theorem su3_weyl_normalization_with_cos_23_theta1 (θ₁ : ℝ) :
    (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃)) = -8 * Real.pi ^ 2 := by
  calc
    (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃))
        = ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (-4 * Real.pi - 4 * Real.pi * Real.cos (θ₁ - θ₂)) := by
          congr 1; funext θ₂
          rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃)) = (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * ((4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃))) by funext θ₃; ring]
          rw [intervalIntegral.integral_const_mul (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃))]
          rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃)) = (fun θ₃ => (4 * (Real.sin ((θ₃ - θ₁) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₂) / 2)) ^ 2) * Real.cos (θ₃ - θ₂)) by funext θ₃; rw [show (θ₁ - θ₃) / 2 = -((θ₃ - θ₁) / 2) by ring]; rw [show (θ₂ - θ₃) / 2 = -((θ₃ - θ₂) / 2) by ring]; rw [show θ₂ - θ₃ = -(θ₃ - θ₂) by ring]; simp only [Real.sin_neg, Real.cos_neg, neg_sq]]
          rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₃ - θ₁) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₂) / 2)) ^ 2) * Real.cos (θ₃ - θ₂)) = (fun θ₃ => (4 * (Real.sin ((θ₃ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₁) / 2)) ^ 2) * Real.cos (θ₃ - θ₂)) by funext θ₃; ring]
          rw [suN_two_factor_cos_weighted θ₂ θ₁]
          rw [show θ₂ - θ₁ = -(θ₁ - θ₂) by ring, Real.cos_neg]
    _ = -8 * Real.pi ^ 2 := by
          rw [intervalIntegral.integral_congr (μ := MeasureTheory.volume) (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ₂ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (-4 * Real.pi - 4 * Real.pi * Real.cos (θ₁ - θ₂))) (g := fun θ₂ => -4 * Real.pi * (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) - 4 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))) (by intro θ₂ hθ₂; ring)]
          rw [intervalIntegral.integral_sub (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ₂ => -4 * Real.pi * (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2)) (g := fun θ₂ => 4 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₂ : ℝ => -4 * Real.pi * (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2)) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₂ : ℝ => 4 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))) (by fun_prop) 0 (2 * Real.pi))]
          rw [intervalIntegral.integral_const_mul (-4 * Real.pi) (fun θ₂ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2))]
          rw [intervalIntegral.integral_const_mul (4 * Real.pi) (fun θ₂ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))]
          rw [show (fun x : ℝ => 4 * (Real.sin ((θ₁ - x) / 2)) ^ 2) = (fun x => 4 * (Real.sin ((x - θ₁) / 2)) ^ 2) by funext x; rw [show (θ₁ - x) / 2 = -((x - θ₁) / 2) by ring]; simp [Real.sin_neg]]
          rw [show (fun x : ℝ => (4 * (Real.sin ((θ₁ - x) / 2)) ^ 2) * Real.cos (θ₁ - x)) = (fun x => 4 * (Real.sin ((x - θ₁) / 2)) ^ 2 * Real.cos (x - θ₁)) by funext x; rw [show (θ₁ - x) / 2 = -((x - θ₁) / 2) by ring, show θ₁ - x = -(x - θ₁) by ring, Real.sin_neg, Real.cos_neg]; ring]
          rw [suN_inner_normalization θ₁, suN_inner_cos_mul θ₁]
          ring


/-- **The SU(4) θ₁-level sum** — `∫ θ₂ ∫ θ₃ F·(16π + 8π·(cos₁₂+cos₁₃+cos₂₃)) = 192π³`, via the four θ₁-seeds
(`24π²` and three `−8π²`). The θ₁-fiber for `su4_weyl_normalization`. -/
theorem su4_theta1_sum (θ₁ : ℝ) :
    (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * (16 * Real.pi + 8 * Real.pi * (Real.cos (θ₁ - θ₂) + Real.cos (θ₁ - θ₃) + Real.cos (θ₂ - θ₃)))) = 192 * Real.pi ^ 3 := by
  calc
    (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * (16 * Real.pi + 8 * Real.pi * (Real.cos (θ₁ - θ₂) + Real.cos (θ₁ - θ₃) + Real.cos (θ₂ - θ₃))))
        = ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), (16 * Real.pi * (∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2)) + 8 * Real.pi * (∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂)) + 8 * Real.pi * (∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃)) + 8 * Real.pi * (∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃))) := by
          congr 1; funext θ₂
          rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * (16 * Real.pi + 8 * Real.pi * (Real.cos (θ₁ - θ₂) + Real.cos (θ₁ - θ₃) + Real.cos (θ₂ - θ₃)))) = (fun θ₃ => 16 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2)) + 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂)) + 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃)) + 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃))) by funext θ₃; ring]
          rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ₃ => 16 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2)) + 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂)) + 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃))) (g := fun θ₃ => 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃))) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₃ : ℝ => 16 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2)) + 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂)) + 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃))) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₃ : ℝ => 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃))) (by fun_prop) 0 (2 * Real.pi))]
          rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ₃ => 16 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2)) + 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))) (g := fun θ₃ => 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃))) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₃ : ℝ => 16 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2)) + 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₃ : ℝ => 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃))) (by fun_prop) 0 (2 * Real.pi))]
          rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ₃ => 16 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2))) (g := fun θ₃ => 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₃ : ℝ => 16 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2))) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₃ : ℝ => 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))) (by fun_prop) 0 (2 * Real.pi))]
          rw [intervalIntegral.integral_const_mul (16 * Real.pi) (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2))]
          rw [intervalIntegral.integral_const_mul (8 * Real.pi) (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))]
          rw [intervalIntegral.integral_const_mul (8 * Real.pi) (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃))]
          rw [intervalIntegral.integral_const_mul (8 * Real.pi) (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃))]
    _ = 192 * Real.pi ^ 3 := by
          rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ₂ => 16 * Real.pi * (∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2)) + 8 * Real.pi * (∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂)) + 8 * Real.pi * (∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃))) (g := fun θ₂ => 8 * Real.pi * (∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃))) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₂ : ℝ => 16 * Real.pi * (∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2)) + 8 * Real.pi * (∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂)) + 8 * Real.pi * (∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃))) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₂ : ℝ => 8 * Real.pi * (∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃))) (by fun_prop) 0 (2 * Real.pi))]
          rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ₂ => 16 * Real.pi * (∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2)) + 8 * Real.pi * (∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))) (g := fun θ₂ => 8 * Real.pi * (∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃))) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₂ : ℝ => 16 * Real.pi * (∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2)) + 8 * Real.pi * (∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₂ : ℝ => 8 * Real.pi * (∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃))) (by fun_prop) 0 (2 * Real.pi))]
          rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ₂ => 16 * Real.pi * (∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2))) (g := fun θ₂ => 8 * Real.pi * (∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₂ : ℝ => 16 * Real.pi * (∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2))) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₂ : ℝ => 8 * Real.pi * (∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))) (by fun_prop) 0 (2 * Real.pi))]
          rw [intervalIntegral.integral_const_mul (16 * Real.pi) (fun θ₂ => ∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2))]
          rw [intervalIntegral.integral_const_mul (8 * Real.pi) (fun θ₂ => ∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))]
          rw [intervalIntegral.integral_const_mul (8 * Real.pi) (fun θ₂ => ∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃))]
          rw [intervalIntegral.integral_const_mul (8 * Real.pi) (fun θ₂ => ∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃))]
          rw [su3_weyl_normalization_theta1, su3_weyl_normalization_with_cos_theta1, su3_weyl_normalization_with_cos_13_theta1, su3_weyl_normalization_with_cos_23_theta1]
          ring


/-- **The SU(4) Selberg normalization** — the N=4 squared-Vandermonde integral `∫∏_{j<k≤4} 4·sin²((θⱼ−θₖ)/2) =
384π⁴ = 4!·(2π)⁴`, via the three-factor inner `suN_three_factor_normalization` then the θ₁-level sum `su4_theta1_sum`.
The N=4 rung of the general-N Selberg recursion. -/
theorem su4_weyl_normalization :
    (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ∫ θ₃ in (0 : ℝ)..(2 * Real.pi), ∫ θ₄ in (0 : ℝ)..(2 * Real.pi),
      (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₄) / 2)) ^ 2))
      = 384 * Real.pi ^ 4 := by
  have hinner : ∀ θ₁ θ₂ θ₃, (∫ θ₄ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₄) / 2)) ^ 2)) = 16 * Real.pi + 8 * Real.pi * (Real.cos (θ₁ - θ₂) + Real.cos (θ₁ - θ₃) + Real.cos (θ₂ - θ₃)) := by
    intro θ₁ θ₂ θ₃
    rw [show (fun θ₄ : ℝ => (4 * (Real.sin ((θ₁ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₄) / 2)) ^ 2)) = (fun θ₄ => (4 * (Real.sin ((θ₄ - θ₁) / 2)) ^ 2) * (4 * (Real.sin ((θ₄ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₄ - θ₃) / 2)) ^ 2)) by funext θ₄; rw [show (θ₁ - θ₄) / 2 = -((θ₄ - θ₁) / 2) by ring]; rw [show (θ₂ - θ₄) / 2 = -((θ₄ - θ₂) / 2) by ring]; rw [show (θ₃ - θ₄) / 2 = -((θ₄ - θ₃) / 2) by ring]; simp only [Real.sin_neg, neg_sq]]
    exact suN_three_factor_normalization θ₁ θ₂ θ₃
  calc
    (∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ∫ θ₃ in (0 : ℝ)..(2 * Real.pi), ∫ θ₄ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₄) / 2)) ^ 2))
        = ∫ θ₁ in (0 : ℝ)..(2 * Real.pi), ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * (16 * Real.pi + 8 * Real.pi * (Real.cos (θ₁ - θ₂) + Real.cos (θ₁ - θ₃) + Real.cos (θ₂ - θ₃))) := by
          congr 1; funext θ₁; congr 1; funext θ₂; congr 1; funext θ₃
          rw [show (fun θ₄ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₄) / 2)) ^ 2)) = (fun θ₄ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * ((4 * (Real.sin ((θ₁ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₄) / 2)) ^ 2))) by funext θ₄; ring]
          rw [intervalIntegral.integral_const_mul ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2)) (fun θ₄ => (4 * (Real.sin ((θ₁ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₄) / 2)) ^ 2))]
          rw [hinner θ₁ θ₂ θ₃]
    _ = 384 * Real.pi ^ 4 := by
          rw [show 384 * Real.pi ^ 4 = ∫ θ₁ in (0 : ℝ)..(2 * Real.pi), 192 * Real.pi ^ 3 by rw [intervalIntegral.integral_const]; ring]
          apply intervalIntegral.integral_congr
          intro θ₁ hθ₁
          dsimp only
          rw [su4_theta1_sum θ₁]


/-- **The 4θ-moment vanishes** — `∫₀^{2π} cos(4θ−d) = 0`, via the antiderivative `sin(4θ−d)/4`
and the 2π-periodic reduction. The four-cos product seed for the N=5 Selberg recursion. -/
theorem integral_cos_four_mul_sub_zero (d : ℝ) :
    (∫ θ in (0 : ℝ)..(2 * Real.pi), Real.cos (4 * θ - d)) = 0 := by
  have hderiv : ∀ x ∈ Set.uIcc (0 : ℝ) (2 * Real.pi), HasDerivAt (fun θ => Real.sin (4 * θ - d) / 4) (Real.cos (4 * x - d)) x := by
    intro x hx
    have hd : HasDerivAt (fun θ => 4 * θ - d) 4 x := by
      simpa [sub_eq_add_neg] using ((hasDerivAt_id x).const_mul 4).sub_const d
    have hsin := Real.hasDerivAt_sin (4 * x - d)
    have hcomp := HasDerivAt.comp x hsin hd
    have hdiv := hcomp.div_const 4
    simpa [mul_comm] using hdiv
  have hint : IntervalIntegrable (fun θ => Real.cos (4 * θ - d)) MeasureTheory.volume 0 (2 * Real.pi) := by
    exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => Real.cos (4 * θ - d)) (by fun_prop) 0 (2 * Real.pi)
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt hderiv hint]
  rw [show 4 * (2 * Real.pi) - d = 2 * Real.pi + (2 * Real.pi + (2 * Real.pi + (2 * Real.pi - d))) by ring]
  rw [Real.sin_add]
  rw [Real.sin_two_pi, Real.cos_two_pi]
  rw [Real.sin_add]
  rw [Real.sin_two_pi, Real.cos_two_pi]
  rw [Real.sin_add]
  rw [Real.sin_two_pi, Real.cos_two_pi]
  rw [Real.sin_sub]
  rw [Real.sin_two_pi, Real.cos_two_pi]
  rw [show 4 * (0 : ℝ) - d = -d by ring]
  rw [Real.sin_neg]
  ring


/-- **The 2θ-moment vanishes** — `∫₀^{2π} cos(2θ−d) = 0`, via the antiderivative `sin(2θ−d)/2`
and the 2π-periodic reduction. The four-cos product seed for the N=5 Selberg recursion. -/
theorem integral_cos_two_mul_sub_zero (d : ℝ) :
    (∫ θ in (0 : ℝ)..(2 * Real.pi), Real.cos (2 * θ - d)) = 0 := by
  have hderiv : ∀ x ∈ Set.uIcc (0 : ℝ) (2 * Real.pi), HasDerivAt (fun θ => Real.sin (2 * θ - d) / 2) (Real.cos (2 * x - d)) x := by
    intro x hx
    have hd : HasDerivAt (fun θ => 2 * θ - d) 2 x := by
      simpa [sub_eq_add_neg] using ((hasDerivAt_id x).const_mul 2).sub_const d
    have hsin := Real.hasDerivAt_sin (2 * x - d)
    have hcomp := HasDerivAt.comp x hsin hd
    have hdiv := hcomp.div_const 2
    simpa [mul_comm] using hdiv
  have hint : IntervalIntegrable (fun θ => Real.cos (2 * θ - d)) MeasureTheory.volume 0 (2 * Real.pi) := by
    exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => Real.cos (2 * θ - d)) (by fun_prop) 0 (2 * Real.pi)
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt hderiv hint]
  rw [show 2 * (2 * Real.pi) - d = 2 * Real.pi + (2 * Real.pi - d) by ring]
  rw [Real.sin_add]
  rw [Real.sin_two_pi, Real.cos_two_pi]
  rw [Real.sin_sub]
  rw [Real.sin_two_pi, Real.cos_two_pi]
  rw [show 2 * (0 : ℝ) - d = -d by ring]
  rw [Real.sin_neg]
  ring


/-- **The four-cos product** — `∫₀^{2π} cos(θ−a)·cos(θ−b)·cos(θ−c)·cos(θ−d) = π/2·cos(b−a)·cos(d−c) + π/4·cos(a+b−c−d)`,
via the product-to-sum + the 2θ/4θ-moments. The four-factor seed for the N=5 Selberg recursion. -/
theorem integral_cos_sub_mul_cos_sub_mul_cos_sub_mul_cos_sub (a b c d : ℝ) :
    (∫ θ in (0 : ℝ)..(2 * Real.pi), Real.cos (θ - a) * Real.cos (θ - b) * Real.cos (θ - c) * Real.cos (θ - d)) = Real.pi / 2 * Real.cos (b - a) * Real.cos (d - c) + Real.pi / 4 * Real.cos (a + b - c - d) := by
  rw [show (fun θ : ℝ => Real.cos (θ - a) * Real.cos (θ - b) * Real.cos (θ - c) * Real.cos (θ - d)) = (fun θ => (1 / 4) * Real.cos (b - a) * Real.cos (d - c) + (1 / 4) * Real.cos (b - a) * Real.cos (2 * θ - c - d) + (1 / 4) * Real.cos (2 * θ - a - b) * Real.cos (d - c) + (1 / 4) * Real.cos (2 * θ - a - b) * Real.cos (2 * θ - c - d)) by
    funext θ
    have h1 : Real.cos (θ - a) * Real.cos (θ - b) = (Real.cos (b - a) + Real.cos (2 * θ - a - b)) / 2 := by
      have hs := Real.cos_sub (θ - a) (θ - b)
      have ha := Real.cos_add (θ - a) (θ - b)
      rw [show (θ - a) - (θ - b) = b - a by ring] at hs
      rw [show (θ - a) + (θ - b) = 2 * θ - a - b by ring] at ha
      nlinarith [hs, ha]
    have h2 : Real.cos (θ - c) * Real.cos (θ - d) = (Real.cos (d - c) + Real.cos (2 * θ - c - d)) / 2 := by
      have hs := Real.cos_sub (θ - c) (θ - d)
      have ha := Real.cos_add (θ - c) (θ - d)
      rw [show (θ - c) - (θ - d) = d - c by ring] at hs
      rw [show (θ - c) + (θ - d) = 2 * θ - c - d by ring] at ha
      nlinarith [hs, ha]
    rw [h1]
    rw [show ((Real.cos (b - a) + Real.cos (2 * θ - a - b)) / 2) * Real.cos (θ - c) * Real.cos (θ - d) = ((Real.cos (b - a) + Real.cos (2 * θ - a - b)) / 2) * (Real.cos (θ - c) * Real.cos (θ - d)) by ring]
    rw [h2]
    ring_nf]
  have hA : IntervalIntegrable (fun θ : ℝ => (1 / 4) * Real.cos (b - a) * Real.cos (d - c)) MeasureTheory.volume 0 (2 * Real.pi) := by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => (1 / 4) * Real.cos (b - a) * Real.cos (d - c)) continuous_const 0 (2 * Real.pi)
  have hB : IntervalIntegrable (fun θ : ℝ => (1 / 4) * Real.cos (b - a) * Real.cos (2 * θ - c - d)) MeasureTheory.volume 0 (2 * Real.pi) := by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => (1 / 4) * Real.cos (b - a) * Real.cos (2 * θ - c - d)) (by fun_prop) 0 (2 * Real.pi)
  have hC : IntervalIntegrable (fun θ : ℝ => (1 / 4) * Real.cos (2 * θ - a - b) * Real.cos (d - c)) MeasureTheory.volume 0 (2 * Real.pi) := by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => (1 / 4) * Real.cos (2 * θ - a - b) * Real.cos (d - c)) (by fun_prop) 0 (2 * Real.pi)
  have hD : IntervalIntegrable (fun θ : ℝ => (1 / 4) * Real.cos (2 * θ - a - b) * Real.cos (2 * θ - c - d)) MeasureTheory.volume 0 (2 * Real.pi) := by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => (1 / 4) * Real.cos (2 * θ - a - b) * Real.cos (2 * θ - c - d)) (by fun_prop) 0 (2 * Real.pi)
  rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => (1 / 4) * Real.cos (b - a) * Real.cos (d - c) + (1 / 4) * Real.cos (b - a) * Real.cos (2 * θ - c - d) + (1 / 4) * Real.cos (2 * θ - a - b) * Real.cos (d - c)) (g := fun θ => (1 / 4) * Real.cos (2 * θ - a - b) * Real.cos (2 * θ - c - d)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => (1 / 4) * Real.cos (b - a) * Real.cos (d - c) + (1 / 4) * Real.cos (b - a) * Real.cos (2 * θ - c - d) + (1 / 4) * Real.cos (2 * θ - a - b) * Real.cos (d - c)) (by fun_prop) 0 (2 * Real.pi)) hD]
  rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => (1 / 4) * Real.cos (b - a) * Real.cos (d - c) + (1 / 4) * Real.cos (b - a) * Real.cos (2 * θ - c - d)) (g := fun θ => (1 / 4) * Real.cos (2 * θ - a - b) * Real.cos (d - c)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => (1 / 4) * Real.cos (b - a) * Real.cos (d - c) + (1 / 4) * Real.cos (b - a) * Real.cos (2 * θ - c - d)) (by fun_prop) 0 (2 * Real.pi)) hC]
  rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => (1 / 4) * Real.cos (b - a) * Real.cos (d - c)) (g := fun θ => (1 / 4) * Real.cos (b - a) * Real.cos (2 * θ - c - d)) hA hB]
  rw [intervalIntegral.integral_const]
  rw [intervalIntegral.integral_const_mul ((1 / 4) * Real.cos (b - a)) (fun θ => Real.cos (2 * θ - c - d))]
  rw [show (fun θ : ℝ => Real.cos (2 * θ - c - d)) = (fun θ => Real.cos (2 * θ - (c + d))) by funext θ; ring]
  rw [integral_cos_two_mul_sub_zero (c + d)]
  rw [show (fun θ : ℝ => (1 / 4) * Real.cos (2 * θ - a - b) * Real.cos (d - c)) = (fun θ => (1 / 4) * Real.cos (d - c) * Real.cos (2 * θ - a - b)) by funext θ; ring]
  rw [intervalIntegral.integral_const_mul ((1 / 4) * Real.cos (d - c)) (fun θ => Real.cos (2 * θ - a - b))]
  rw [show (fun θ : ℝ => Real.cos (2 * θ - a - b)) = (fun θ => Real.cos (2 * θ - (a + b))) by funext θ; ring]
  rw [integral_cos_two_mul_sub_zero (a + b)]
  rw [show (fun θ : ℝ => (1 / 4) * Real.cos (2 * θ - a - b) * Real.cos (2 * θ - c - d)) = (fun θ => (1 / 4) * (Real.cos (2 * θ - a - b) * Real.cos (2 * θ - c - d))) by funext θ; ring]
  rw [intervalIntegral.integral_const_mul (1 / 4 : ℝ) (fun θ => Real.cos (2 * θ - a - b) * Real.cos (2 * θ - c - d))]
  rw [show (fun θ : ℝ => Real.cos (2 * θ - a - b) * Real.cos (2 * θ - c - d)) = (fun θ => (1 / 2) * (Real.cos (a + b - c - d) + Real.cos (4 * θ - a - b - c - d))) by funext θ; have hs := Real.cos_sub (2 * θ - a - b) (2 * θ - c - d); have ha := Real.cos_add (2 * θ - a - b) (2 * θ - c - d); rw [show (2 * θ - a - b) - (2 * θ - c - d) = c + d - a - b by ring] at hs; rw [show (2 * θ - a - b) + (2 * θ - c - d) = 4 * θ - a - b - c - d by ring] at ha; rw [show c + d - a - b = -(a + b - c - d) by ring, Real.cos_neg] at hs; nlinarith [hs, ha]]
  rw [show (fun θ : ℝ => (1 / 2) * (Real.cos (a + b - c - d) + Real.cos (4 * θ - a - b - c - d))) = (fun θ => (1 / 2) * Real.cos (a + b - c - d) + (1 / 2) * Real.cos (4 * θ - a - b - c - d)) by funext θ; ring]
  rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => (1 / 2) * Real.cos (a + b - c - d)) (g := fun θ => (1 / 2) * Real.cos (4 * θ - a - b - c - d)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => (1 / 2) * Real.cos (a + b - c - d)) continuous_const 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => (1 / 2) * Real.cos (4 * θ - a - b - c - d)) (by fun_prop) 0 (2 * Real.pi))]
  rw [intervalIntegral.integral_const]
  rw [intervalIntegral.integral_const_mul (1 / 2 : ℝ) (fun θ => Real.cos (4 * θ - a - b - c - d))]
  rw [show (fun θ : ℝ => Real.cos (4 * θ - a - b - c - d)) = (fun θ => Real.cos (4 * θ - (a + b + c + d))) by funext θ; ring]
  rw [integral_cos_four_mul_sub_zero (a + b + c + d)]
  ring


/-- **The SU(N) four-factor normalization** — `∫₀^{2π} 4·sin²((θ−a)/2)·4·sin²((θ−b)/2)·4·sin²((θ−c)/2)·4·sin²((θ−d)/2) =
32π + 16π·(Σ six pair-cos) + 8π·cos(b−a)cos(d−c) + 4π·cos(a+b−c−d)`, the four-factor seed (N=5) of the Selberg
recursion. -/
theorem suN_four_factor_normalization (a b c d : ℝ) :
    (∫ θ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ - a) / 2)) ^ 2) * (4 * (Real.sin ((θ - b) / 2)) ^ 2) * (4 * (Real.sin ((θ - c) / 2)) ^ 2) * (4 * (Real.sin ((θ - d) / 2)) ^ 2)) = 32 * Real.pi + 16 * Real.pi * (Real.cos (a - b) + Real.cos (a - c) + Real.cos (a - d) + Real.cos (b - c) + Real.cos (b - d) + Real.cos (c - d)) + 8 * Real.pi * Real.cos (b - a) * Real.cos (d - c) + 4 * Real.pi * Real.cos (a + b - c - d) := by
  rw [show (fun θ : ℝ => (4 * (Real.sin ((θ - a) / 2)) ^ 2) * (4 * (Real.sin ((θ - b) / 2)) ^ 2) * (4 * (Real.sin ((θ - c) / 2)) ^ 2) * (4 * (Real.sin ((θ - d) / 2)) ^ 2)) = (fun θ => 16 - 16 * Real.cos (θ - a) - 16 * Real.cos (θ - b) - 16 * Real.cos (θ - c) - 16 * Real.cos (θ - d) + 16 * Real.cos (θ - a) * Real.cos (θ - b) + 16 * Real.cos (θ - a) * Real.cos (θ - c) + 16 * Real.cos (θ - a) * Real.cos (θ - d) + 16 * Real.cos (θ - b) * Real.cos (θ - c) + 16 * Real.cos (θ - b) * Real.cos (θ - d) + 16 * Real.cos (θ - c) * Real.cos (θ - d) - 16 * Real.cos (θ - a) * Real.cos (θ - b) * Real.cos (θ - c) - 16 * Real.cos (θ - a) * Real.cos (θ - b) * Real.cos (θ - d) - 16 * Real.cos (θ - a) * Real.cos (θ - c) * Real.cos (θ - d) - 16 * Real.cos (θ - b) * Real.cos (θ - c) * Real.cos (θ - d) + 16 * Real.cos (θ - a) * Real.cos (θ - b) * Real.cos (θ - c) * Real.cos (θ - d)) by funext θ; rw [Real.sin_sq_eq_half_sub ((θ - a) / 2), Real.sin_sq_eq_half_sub ((θ - b) / 2), Real.sin_sq_eq_half_sub ((θ - c) / 2), Real.sin_sq_eq_half_sub ((θ - d) / 2)]; ring]
  have hconst : (∫ θ in (0 : ℝ)..(2 * Real.pi), (16 : ℝ)) = 32 * Real.pi := by rw [intervalIntegral.integral_const]; ring
  have h1 : (∫ θ in (0 : ℝ)..(2 * Real.pi), 16 * Real.cos (θ - a)) = 0 := by rw [intervalIntegral.integral_const_mul (16 : ℝ) (fun θ => Real.cos (θ - a))]; rw [integral_cos_sub_zero a]; ring
  have h2 : (∫ θ in (0 : ℝ)..(2 * Real.pi), 16 * Real.cos (θ - b)) = 0 := by rw [intervalIntegral.integral_const_mul (16 : ℝ) (fun θ => Real.cos (θ - b))]; rw [integral_cos_sub_zero b]; ring
  have h3 : (∫ θ in (0 : ℝ)..(2 * Real.pi), 16 * Real.cos (θ - c)) = 0 := by rw [intervalIntegral.integral_const_mul (16 : ℝ) (fun θ => Real.cos (θ - c))]; rw [integral_cos_sub_zero c]; ring
  have h4 : (∫ θ in (0 : ℝ)..(2 * Real.pi), 16 * Real.cos (θ - d)) = 0 := by rw [intervalIntegral.integral_const_mul (16 : ℝ) (fun θ => Real.cos (θ - d))]; rw [integral_cos_sub_zero d]; ring
  have h5 : (∫ θ in (0 : ℝ)..(2 * Real.pi), 16 * Real.cos (θ - a) * Real.cos (θ - b)) = 16 * Real.pi * Real.cos (a - b) := by rw [show (fun θ : ℝ => 16 * Real.cos (θ - a) * Real.cos (θ - b)) = (fun θ => 16 * (Real.cos (θ - a) * Real.cos (θ - b))) by funext θ; ring]; rw [intervalIntegral.integral_const_mul (16 : ℝ) (fun θ => Real.cos (θ - a) * Real.cos (θ - b))]; rw [integral_cos_sub_mul_cos_sub a b]; ring
  have h6 : (∫ θ in (0 : ℝ)..(2 * Real.pi), 16 * Real.cos (θ - a) * Real.cos (θ - c)) = 16 * Real.pi * Real.cos (a - c) := by rw [show (fun θ : ℝ => 16 * Real.cos (θ - a) * Real.cos (θ - c)) = (fun θ => 16 * (Real.cos (θ - a) * Real.cos (θ - c))) by funext θ; ring]; rw [intervalIntegral.integral_const_mul (16 : ℝ) (fun θ => Real.cos (θ - a) * Real.cos (θ - c))]; rw [integral_cos_sub_mul_cos_sub a c]; ring
  have h7 : (∫ θ in (0 : ℝ)..(2 * Real.pi), 16 * Real.cos (θ - a) * Real.cos (θ - d)) = 16 * Real.pi * Real.cos (a - d) := by rw [show (fun θ : ℝ => 16 * Real.cos (θ - a) * Real.cos (θ - d)) = (fun θ => 16 * (Real.cos (θ - a) * Real.cos (θ - d))) by funext θ; ring]; rw [intervalIntegral.integral_const_mul (16 : ℝ) (fun θ => Real.cos (θ - a) * Real.cos (θ - d))]; rw [integral_cos_sub_mul_cos_sub a d]; ring
  have h8 : (∫ θ in (0 : ℝ)..(2 * Real.pi), 16 * Real.cos (θ - b) * Real.cos (θ - c)) = 16 * Real.pi * Real.cos (b - c) := by rw [show (fun θ : ℝ => 16 * Real.cos (θ - b) * Real.cos (θ - c)) = (fun θ => 16 * (Real.cos (θ - b) * Real.cos (θ - c))) by funext θ; ring]; rw [intervalIntegral.integral_const_mul (16 : ℝ) (fun θ => Real.cos (θ - b) * Real.cos (θ - c))]; rw [integral_cos_sub_mul_cos_sub b c]; ring
  have h9 : (∫ θ in (0 : ℝ)..(2 * Real.pi), 16 * Real.cos (θ - b) * Real.cos (θ - d)) = 16 * Real.pi * Real.cos (b - d) := by rw [show (fun θ : ℝ => 16 * Real.cos (θ - b) * Real.cos (θ - d)) = (fun θ => 16 * (Real.cos (θ - b) * Real.cos (θ - d))) by funext θ; ring]; rw [intervalIntegral.integral_const_mul (16 : ℝ) (fun θ => Real.cos (θ - b) * Real.cos (θ - d))]; rw [integral_cos_sub_mul_cos_sub b d]; ring
  have h10 : (∫ θ in (0 : ℝ)..(2 * Real.pi), 16 * Real.cos (θ - c) * Real.cos (θ - d)) = 16 * Real.pi * Real.cos (c - d) := by rw [show (fun θ : ℝ => 16 * Real.cos (θ - c) * Real.cos (θ - d)) = (fun θ => 16 * (Real.cos (θ - c) * Real.cos (θ - d))) by funext θ; ring]; rw [intervalIntegral.integral_const_mul (16 : ℝ) (fun θ => Real.cos (θ - c) * Real.cos (θ - d))]; rw [integral_cos_sub_mul_cos_sub c d]; ring
  have h11 : (∫ θ in (0 : ℝ)..(2 * Real.pi), 16 * Real.cos (θ - a) * Real.cos (θ - b) * Real.cos (θ - c)) = 0 := by rw [show (fun θ : ℝ => 16 * Real.cos (θ - a) * Real.cos (θ - b) * Real.cos (θ - c)) = (fun θ => 16 * (Real.cos (θ - a) * Real.cos (θ - b) * Real.cos (θ - c))) by funext θ; ring]; rw [intervalIntegral.integral_const_mul (16 : ℝ) (fun θ => Real.cos (θ - a) * Real.cos (θ - b) * Real.cos (θ - c))]; rw [integral_cos_sub_mul_cos_sub_mul_cos_sub a b c]; ring
  have h12 : (∫ θ in (0 : ℝ)..(2 * Real.pi), 16 * Real.cos (θ - a) * Real.cos (θ - b) * Real.cos (θ - d)) = 0 := by rw [show (fun θ : ℝ => 16 * Real.cos (θ - a) * Real.cos (θ - b) * Real.cos (θ - d)) = (fun θ => 16 * (Real.cos (θ - a) * Real.cos (θ - b) * Real.cos (θ - d))) by funext θ; ring]; rw [intervalIntegral.integral_const_mul (16 : ℝ) (fun θ => Real.cos (θ - a) * Real.cos (θ - b) * Real.cos (θ - d))]; rw [integral_cos_sub_mul_cos_sub_mul_cos_sub a b d]; ring
  have h13 : (∫ θ in (0 : ℝ)..(2 * Real.pi), 16 * Real.cos (θ - a) * Real.cos (θ - c) * Real.cos (θ - d)) = 0 := by rw [show (fun θ : ℝ => 16 * Real.cos (θ - a) * Real.cos (θ - c) * Real.cos (θ - d)) = (fun θ => 16 * (Real.cos (θ - a) * Real.cos (θ - c) * Real.cos (θ - d))) by funext θ; ring]; rw [intervalIntegral.integral_const_mul (16 : ℝ) (fun θ => Real.cos (θ - a) * Real.cos (θ - c) * Real.cos (θ - d))]; rw [integral_cos_sub_mul_cos_sub_mul_cos_sub a c d]; ring
  have h14 : (∫ θ in (0 : ℝ)..(2 * Real.pi), 16 * Real.cos (θ - b) * Real.cos (θ - c) * Real.cos (θ - d)) = 0 := by rw [show (fun θ : ℝ => 16 * Real.cos (θ - b) * Real.cos (θ - c) * Real.cos (θ - d)) = (fun θ => 16 * (Real.cos (θ - b) * Real.cos (θ - c) * Real.cos (θ - d))) by funext θ; ring]; rw [intervalIntegral.integral_const_mul (16 : ℝ) (fun θ => Real.cos (θ - b) * Real.cos (θ - c) * Real.cos (θ - d))]; rw [integral_cos_sub_mul_cos_sub_mul_cos_sub b c d]; ring
  have h15 : (∫ θ in (0 : ℝ)..(2 * Real.pi), 16 * Real.cos (θ - a) * Real.cos (θ - b) * Real.cos (θ - c) * Real.cos (θ - d)) = 8 * Real.pi * Real.cos (b - a) * Real.cos (d - c) + 4 * Real.pi * Real.cos (a + b - c - d) := by rw [show (fun θ : ℝ => 16 * Real.cos (θ - a) * Real.cos (θ - b) * Real.cos (θ - c) * Real.cos (θ - d)) = (fun θ => 16 * (Real.cos (θ - a) * Real.cos (θ - b) * Real.cos (θ - c) * Real.cos (θ - d))) by funext θ; ring]; rw [intervalIntegral.integral_const_mul (16 : ℝ) (fun θ => Real.cos (θ - a) * Real.cos (θ - b) * Real.cos (θ - c) * Real.cos (θ - d))]; rw [integral_cos_sub_mul_cos_sub_mul_cos_sub_mul_cos_sub a b c d]; ring
  calc
    (∫ θ in (0 : ℝ)..(2 * Real.pi), 16 - 16 * Real.cos (θ - a) - 16 * Real.cos (θ - b) - 16 * Real.cos (θ - c) - 16 * Real.cos (θ - d) + 16 * Real.cos (θ - a) * Real.cos (θ - b) + 16 * Real.cos (θ - a) * Real.cos (θ - c) + 16 * Real.cos (θ - a) * Real.cos (θ - d) + 16 * Real.cos (θ - b) * Real.cos (θ - c) + 16 * Real.cos (θ - b) * Real.cos (θ - d) + 16 * Real.cos (θ - c) * Real.cos (θ - d) - 16 * Real.cos (θ - a) * Real.cos (θ - b) * Real.cos (θ - c) - 16 * Real.cos (θ - a) * Real.cos (θ - b) * Real.cos (θ - d) - 16 * Real.cos (θ - a) * Real.cos (θ - c) * Real.cos (θ - d) - 16 * Real.cos (θ - b) * Real.cos (θ - c) * Real.cos (θ - d) + 16 * Real.cos (θ - a) * Real.cos (θ - b) * Real.cos (θ - c) * Real.cos (θ - d))
        = (∫ θ in (0 : ℝ)..(2 * Real.pi), (16 : ℝ)) - (∫ θ in (0 : ℝ)..(2 * Real.pi), 16 * Real.cos (θ - a)) - (∫ θ in (0 : ℝ)..(2 * Real.pi), 16 * Real.cos (θ - b)) - (∫ θ in (0 : ℝ)..(2 * Real.pi), 16 * Real.cos (θ - c)) - (∫ θ in (0 : ℝ)..(2 * Real.pi), 16 * Real.cos (θ - d)) + (∫ θ in (0 : ℝ)..(2 * Real.pi), 16 * Real.cos (θ - a) * Real.cos (θ - b)) + (∫ θ in (0 : ℝ)..(2 * Real.pi), 16 * Real.cos (θ - a) * Real.cos (θ - c)) + (∫ θ in (0 : ℝ)..(2 * Real.pi), 16 * Real.cos (θ - a) * Real.cos (θ - d)) + (∫ θ in (0 : ℝ)..(2 * Real.pi), 16 * Real.cos (θ - b) * Real.cos (θ - c)) + (∫ θ in (0 : ℝ)..(2 * Real.pi), 16 * Real.cos (θ - b) * Real.cos (θ - d)) + (∫ θ in (0 : ℝ)..(2 * Real.pi), 16 * Real.cos (θ - c) * Real.cos (θ - d)) - (∫ θ in (0 : ℝ)..(2 * Real.pi), 16 * Real.cos (θ - a) * Real.cos (θ - b) * Real.cos (θ - c)) - (∫ θ in (0 : ℝ)..(2 * Real.pi), 16 * Real.cos (θ - a) * Real.cos (θ - b) * Real.cos (θ - d)) - (∫ θ in (0 : ℝ)..(2 * Real.pi), 16 * Real.cos (θ - a) * Real.cos (θ - c) * Real.cos (θ - d)) - (∫ θ in (0 : ℝ)..(2 * Real.pi), 16 * Real.cos (θ - b) * Real.cos (θ - c) * Real.cos (θ - d)) + (∫ θ in (0 : ℝ)..(2 * Real.pi), 16 * Real.cos (θ - a) * Real.cos (θ - b) * Real.cos (θ - c) * Real.cos (θ - d)) := by
          rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => (16 : ℝ) - 16 * Real.cos (θ - a) - 16 * Real.cos (θ - b) - 16 * Real.cos (θ - c) - 16 * Real.cos (θ - d) + 16 * Real.cos (θ - a) * Real.cos (θ - b) + 16 * Real.cos (θ - a) * Real.cos (θ - c) + 16 * Real.cos (θ - a) * Real.cos (θ - d) + 16 * Real.cos (θ - b) * Real.cos (θ - c) + 16 * Real.cos (θ - b) * Real.cos (θ - d) + 16 * Real.cos (θ - c) * Real.cos (θ - d) - 16 * Real.cos (θ - a) * Real.cos (θ - b) * Real.cos (θ - c) - 16 * Real.cos (θ - a) * Real.cos (θ - b) * Real.cos (θ - d) - 16 * Real.cos (θ - a) * Real.cos (θ - c) * Real.cos (θ - d) - 16 * Real.cos (θ - b) * Real.cos (θ - c) * Real.cos (θ - d)) (g := fun θ => 16 * Real.cos (θ - a) * Real.cos (θ - b) * Real.cos (θ - c) * Real.cos (θ - d)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => (16 : ℝ) - 16 * Real.cos (θ - a) - 16 * Real.cos (θ - b) - 16 * Real.cos (θ - c) - 16 * Real.cos (θ - d) + 16 * Real.cos (θ - a) * Real.cos (θ - b) + 16 * Real.cos (θ - a) * Real.cos (θ - c) + 16 * Real.cos (θ - a) * Real.cos (θ - d) + 16 * Real.cos (θ - b) * Real.cos (θ - c) + 16 * Real.cos (θ - b) * Real.cos (θ - d) + 16 * Real.cos (θ - c) * Real.cos (θ - d) - 16 * Real.cos (θ - a) * Real.cos (θ - b) * Real.cos (θ - c) - 16 * Real.cos (θ - a) * Real.cos (θ - b) * Real.cos (θ - d) - 16 * Real.cos (θ - a) * Real.cos (θ - c) * Real.cos (θ - d) - 16 * Real.cos (θ - b) * Real.cos (θ - c) * Real.cos (θ - d)) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 16 * Real.cos (θ - a) * Real.cos (θ - b) * Real.cos (θ - c) * Real.cos (θ - d)) (by fun_prop) 0 (2 * Real.pi))]
          rw [intervalIntegral.integral_sub (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => (16 : ℝ) - 16 * Real.cos (θ - a) - 16 * Real.cos (θ - b) - 16 * Real.cos (θ - c) - 16 * Real.cos (θ - d) + 16 * Real.cos (θ - a) * Real.cos (θ - b) + 16 * Real.cos (θ - a) * Real.cos (θ - c) + 16 * Real.cos (θ - a) * Real.cos (θ - d) + 16 * Real.cos (θ - b) * Real.cos (θ - c) + 16 * Real.cos (θ - b) * Real.cos (θ - d) + 16 * Real.cos (θ - c) * Real.cos (θ - d) - 16 * Real.cos (θ - a) * Real.cos (θ - b) * Real.cos (θ - c) - 16 * Real.cos (θ - a) * Real.cos (θ - b) * Real.cos (θ - d) - 16 * Real.cos (θ - a) * Real.cos (θ - c) * Real.cos (θ - d)) (g := fun θ => 16 * Real.cos (θ - b) * Real.cos (θ - c) * Real.cos (θ - d)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => (16 : ℝ) - 16 * Real.cos (θ - a) - 16 * Real.cos (θ - b) - 16 * Real.cos (θ - c) - 16 * Real.cos (θ - d) + 16 * Real.cos (θ - a) * Real.cos (θ - b) + 16 * Real.cos (θ - a) * Real.cos (θ - c) + 16 * Real.cos (θ - a) * Real.cos (θ - d) + 16 * Real.cos (θ - b) * Real.cos (θ - c) + 16 * Real.cos (θ - b) * Real.cos (θ - d) + 16 * Real.cos (θ - c) * Real.cos (θ - d) - 16 * Real.cos (θ - a) * Real.cos (θ - b) * Real.cos (θ - c) - 16 * Real.cos (θ - a) * Real.cos (θ - b) * Real.cos (θ - d) - 16 * Real.cos (θ - a) * Real.cos (θ - c) * Real.cos (θ - d)) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 16 * Real.cos (θ - b) * Real.cos (θ - c) * Real.cos (θ - d)) (by fun_prop) 0 (2 * Real.pi))]
          rw [intervalIntegral.integral_sub (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => (16 : ℝ) - 16 * Real.cos (θ - a) - 16 * Real.cos (θ - b) - 16 * Real.cos (θ - c) - 16 * Real.cos (θ - d) + 16 * Real.cos (θ - a) * Real.cos (θ - b) + 16 * Real.cos (θ - a) * Real.cos (θ - c) + 16 * Real.cos (θ - a) * Real.cos (θ - d) + 16 * Real.cos (θ - b) * Real.cos (θ - c) + 16 * Real.cos (θ - b) * Real.cos (θ - d) + 16 * Real.cos (θ - c) * Real.cos (θ - d) - 16 * Real.cos (θ - a) * Real.cos (θ - b) * Real.cos (θ - c) - 16 * Real.cos (θ - a) * Real.cos (θ - b) * Real.cos (θ - d)) (g := fun θ => 16 * Real.cos (θ - a) * Real.cos (θ - c) * Real.cos (θ - d)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => (16 : ℝ) - 16 * Real.cos (θ - a) - 16 * Real.cos (θ - b) - 16 * Real.cos (θ - c) - 16 * Real.cos (θ - d) + 16 * Real.cos (θ - a) * Real.cos (θ - b) + 16 * Real.cos (θ - a) * Real.cos (θ - c) + 16 * Real.cos (θ - a) * Real.cos (θ - d) + 16 * Real.cos (θ - b) * Real.cos (θ - c) + 16 * Real.cos (θ - b) * Real.cos (θ - d) + 16 * Real.cos (θ - c) * Real.cos (θ - d) - 16 * Real.cos (θ - a) * Real.cos (θ - b) * Real.cos (θ - c) - 16 * Real.cos (θ - a) * Real.cos (θ - b) * Real.cos (θ - d)) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 16 * Real.cos (θ - a) * Real.cos (θ - c) * Real.cos (θ - d)) (by fun_prop) 0 (2 * Real.pi))]
          rw [intervalIntegral.integral_sub (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => (16 : ℝ) - 16 * Real.cos (θ - a) - 16 * Real.cos (θ - b) - 16 * Real.cos (θ - c) - 16 * Real.cos (θ - d) + 16 * Real.cos (θ - a) * Real.cos (θ - b) + 16 * Real.cos (θ - a) * Real.cos (θ - c) + 16 * Real.cos (θ - a) * Real.cos (θ - d) + 16 * Real.cos (θ - b) * Real.cos (θ - c) + 16 * Real.cos (θ - b) * Real.cos (θ - d) + 16 * Real.cos (θ - c) * Real.cos (θ - d) - 16 * Real.cos (θ - a) * Real.cos (θ - b) * Real.cos (θ - c)) (g := fun θ => 16 * Real.cos (θ - a) * Real.cos (θ - b) * Real.cos (θ - d)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => (16 : ℝ) - 16 * Real.cos (θ - a) - 16 * Real.cos (θ - b) - 16 * Real.cos (θ - c) - 16 * Real.cos (θ - d) + 16 * Real.cos (θ - a) * Real.cos (θ - b) + 16 * Real.cos (θ - a) * Real.cos (θ - c) + 16 * Real.cos (θ - a) * Real.cos (θ - d) + 16 * Real.cos (θ - b) * Real.cos (θ - c) + 16 * Real.cos (θ - b) * Real.cos (θ - d) + 16 * Real.cos (θ - c) * Real.cos (θ - d) - 16 * Real.cos (θ - a) * Real.cos (θ - b) * Real.cos (θ - c)) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 16 * Real.cos (θ - a) * Real.cos (θ - b) * Real.cos (θ - d)) (by fun_prop) 0 (2 * Real.pi))]
          rw [intervalIntegral.integral_sub (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => (16 : ℝ) - 16 * Real.cos (θ - a) - 16 * Real.cos (θ - b) - 16 * Real.cos (θ - c) - 16 * Real.cos (θ - d) + 16 * Real.cos (θ - a) * Real.cos (θ - b) + 16 * Real.cos (θ - a) * Real.cos (θ - c) + 16 * Real.cos (θ - a) * Real.cos (θ - d) + 16 * Real.cos (θ - b) * Real.cos (θ - c) + 16 * Real.cos (θ - b) * Real.cos (θ - d) + 16 * Real.cos (θ - c) * Real.cos (θ - d)) (g := fun θ => 16 * Real.cos (θ - a) * Real.cos (θ - b) * Real.cos (θ - c)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => (16 : ℝ) - 16 * Real.cos (θ - a) - 16 * Real.cos (θ - b) - 16 * Real.cos (θ - c) - 16 * Real.cos (θ - d) + 16 * Real.cos (θ - a) * Real.cos (θ - b) + 16 * Real.cos (θ - a) * Real.cos (θ - c) + 16 * Real.cos (θ - a) * Real.cos (θ - d) + 16 * Real.cos (θ - b) * Real.cos (θ - c) + 16 * Real.cos (θ - b) * Real.cos (θ - d) + 16 * Real.cos (θ - c) * Real.cos (θ - d)) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 16 * Real.cos (θ - a) * Real.cos (θ - b) * Real.cos (θ - c)) (by fun_prop) 0 (2 * Real.pi))]
          rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => (16 : ℝ) - 16 * Real.cos (θ - a) - 16 * Real.cos (θ - b) - 16 * Real.cos (θ - c) - 16 * Real.cos (θ - d) + 16 * Real.cos (θ - a) * Real.cos (θ - b) + 16 * Real.cos (θ - a) * Real.cos (θ - c) + 16 * Real.cos (θ - a) * Real.cos (θ - d) + 16 * Real.cos (θ - b) * Real.cos (θ - c) + 16 * Real.cos (θ - b) * Real.cos (θ - d)) (g := fun θ => 16 * Real.cos (θ - c) * Real.cos (θ - d)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => (16 : ℝ) - 16 * Real.cos (θ - a) - 16 * Real.cos (θ - b) - 16 * Real.cos (θ - c) - 16 * Real.cos (θ - d) + 16 * Real.cos (θ - a) * Real.cos (θ - b) + 16 * Real.cos (θ - a) * Real.cos (θ - c) + 16 * Real.cos (θ - a) * Real.cos (θ - d) + 16 * Real.cos (θ - b) * Real.cos (θ - c) + 16 * Real.cos (θ - b) * Real.cos (θ - d)) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 16 * Real.cos (θ - c) * Real.cos (θ - d)) (by fun_prop) 0 (2 * Real.pi))]
          rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => (16 : ℝ) - 16 * Real.cos (θ - a) - 16 * Real.cos (θ - b) - 16 * Real.cos (θ - c) - 16 * Real.cos (θ - d) + 16 * Real.cos (θ - a) * Real.cos (θ - b) + 16 * Real.cos (θ - a) * Real.cos (θ - c) + 16 * Real.cos (θ - a) * Real.cos (θ - d) + 16 * Real.cos (θ - b) * Real.cos (θ - c)) (g := fun θ => 16 * Real.cos (θ - b) * Real.cos (θ - d)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => (16 : ℝ) - 16 * Real.cos (θ - a) - 16 * Real.cos (θ - b) - 16 * Real.cos (θ - c) - 16 * Real.cos (θ - d) + 16 * Real.cos (θ - a) * Real.cos (θ - b) + 16 * Real.cos (θ - a) * Real.cos (θ - c) + 16 * Real.cos (θ - a) * Real.cos (θ - d) + 16 * Real.cos (θ - b) * Real.cos (θ - c)) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 16 * Real.cos (θ - b) * Real.cos (θ - d)) (by fun_prop) 0 (2 * Real.pi))]
          rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => (16 : ℝ) - 16 * Real.cos (θ - a) - 16 * Real.cos (θ - b) - 16 * Real.cos (θ - c) - 16 * Real.cos (θ - d) + 16 * Real.cos (θ - a) * Real.cos (θ - b) + 16 * Real.cos (θ - a) * Real.cos (θ - c) + 16 * Real.cos (θ - a) * Real.cos (θ - d)) (g := fun θ => 16 * Real.cos (θ - b) * Real.cos (θ - c)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => (16 : ℝ) - 16 * Real.cos (θ - a) - 16 * Real.cos (θ - b) - 16 * Real.cos (θ - c) - 16 * Real.cos (θ - d) + 16 * Real.cos (θ - a) * Real.cos (θ - b) + 16 * Real.cos (θ - a) * Real.cos (θ - c) + 16 * Real.cos (θ - a) * Real.cos (θ - d)) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 16 * Real.cos (θ - b) * Real.cos (θ - c)) (by fun_prop) 0 (2 * Real.pi))]
          rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => (16 : ℝ) - 16 * Real.cos (θ - a) - 16 * Real.cos (θ - b) - 16 * Real.cos (θ - c) - 16 * Real.cos (θ - d) + 16 * Real.cos (θ - a) * Real.cos (θ - b) + 16 * Real.cos (θ - a) * Real.cos (θ - c)) (g := fun θ => 16 * Real.cos (θ - a) * Real.cos (θ - d)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => (16 : ℝ) - 16 * Real.cos (θ - a) - 16 * Real.cos (θ - b) - 16 * Real.cos (θ - c) - 16 * Real.cos (θ - d) + 16 * Real.cos (θ - a) * Real.cos (θ - b) + 16 * Real.cos (θ - a) * Real.cos (θ - c)) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 16 * Real.cos (θ - a) * Real.cos (θ - d)) (by fun_prop) 0 (2 * Real.pi))]
          rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => (16 : ℝ) - 16 * Real.cos (θ - a) - 16 * Real.cos (θ - b) - 16 * Real.cos (θ - c) - 16 * Real.cos (θ - d) + 16 * Real.cos (θ - a) * Real.cos (θ - b)) (g := fun θ => 16 * Real.cos (θ - a) * Real.cos (θ - c)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => (16 : ℝ) - 16 * Real.cos (θ - a) - 16 * Real.cos (θ - b) - 16 * Real.cos (θ - c) - 16 * Real.cos (θ - d) + 16 * Real.cos (θ - a) * Real.cos (θ - b)) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 16 * Real.cos (θ - a) * Real.cos (θ - c)) (by fun_prop) 0 (2 * Real.pi))]
          rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => (16 : ℝ) - 16 * Real.cos (θ - a) - 16 * Real.cos (θ - b) - 16 * Real.cos (θ - c) - 16 * Real.cos (θ - d)) (g := fun θ => 16 * Real.cos (θ - a) * Real.cos (θ - b)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => (16 : ℝ) - 16 * Real.cos (θ - a) - 16 * Real.cos (θ - b) - 16 * Real.cos (θ - c) - 16 * Real.cos (θ - d)) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 16 * Real.cos (θ - a) * Real.cos (θ - b)) (by fun_prop) 0 (2 * Real.pi))]
          rw [intervalIntegral.integral_sub (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => (16 : ℝ) - 16 * Real.cos (θ - a) - 16 * Real.cos (θ - b) - 16 * Real.cos (θ - c)) (g := fun θ => 16 * Real.cos (θ - d)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => (16 : ℝ) - 16 * Real.cos (θ - a) - 16 * Real.cos (θ - b) - 16 * Real.cos (θ - c)) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 16 * Real.cos (θ - d)) (by fun_prop) 0 (2 * Real.pi))]
          rw [intervalIntegral.integral_sub (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => (16 : ℝ) - 16 * Real.cos (θ - a) - 16 * Real.cos (θ - b)) (g := fun θ => 16 * Real.cos (θ - c)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => (16 : ℝ) - 16 * Real.cos (θ - a) - 16 * Real.cos (θ - b)) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 16 * Real.cos (θ - c)) (by fun_prop) 0 (2 * Real.pi))]
          rw [intervalIntegral.integral_sub (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => (16 : ℝ) - 16 * Real.cos (θ - a)) (g := fun θ => 16 * Real.cos (θ - b)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => (16 : ℝ) - 16 * Real.cos (θ - a)) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 16 * Real.cos (θ - b)) (by fun_prop) 0 (2 * Real.pi))]
          rw [intervalIntegral.integral_sub (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => (16 : ℝ)) (g := fun θ => 16 * Real.cos (θ - a)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => (16 : ℝ)) continuous_const 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 16 * Real.cos (θ - a)) (by fun_prop) 0 (2 * Real.pi))]
    _ = 32 * Real.pi + 16 * Real.pi * (Real.cos (a - b) + Real.cos (a - c) + Real.cos (a - d) + Real.cos (b - c) + Real.cos (b - d) + Real.cos (c - d)) + 8 * Real.pi * Real.cos (b - a) * Real.cos (d - c) + 4 * Real.pi * Real.cos (a + b - c - d) := by
          rw [hconst, h1, h2, h3, h4, h5, h6, h7, h8, h9, h10, h11, h12, h13, h14, h15]
          ring


/-- **The SU(4) θ₁-level seed** — `∫ θ₂ ∫ θ₃ ∫ θ₄ ∏ 4·sin² = 192π³` (the θ₁-fiber of the SU(4) Selberg
integral), via `suN_three_factor_normalization` inner + `su4_theta1_sum`. The seed for `su5_weyl_normalization`. -/
theorem su4_weyl_normalization_theta1 (θ₁ : ℝ) :
    (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ∫ θ₃ in (0 : ℝ)..(2 * Real.pi), ∫ θ₄ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₄) / 2)) ^ 2)) = 192 * Real.pi ^ 3 := by
  calc
    (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ∫ θ₃ in (0 : ℝ)..(2 * Real.pi), ∫ θ₄ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₄) / 2)) ^ 2))
        = ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * (16 * Real.pi + 8 * Real.pi * (Real.cos (θ₁ - θ₂) + Real.cos (θ₁ - θ₃) + Real.cos (θ₂ - θ₃))) := by
          apply intervalIntegral.integral_congr
          intro θ₂ hθ₂
          apply intervalIntegral.integral_congr
          intro θ₃ hθ₃
          dsimp only
          rw [show (fun θ₄ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₄) / 2)) ^ 2)) = (fun θ₄ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * ((4 * (Real.sin ((θ₁ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₄) / 2)) ^ 2))) by funext θ₄; ring]
          rw [intervalIntegral.integral_const_mul ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2)) (fun θ₄ => (4 * (Real.sin ((θ₁ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₄) / 2)) ^ 2))]
          rw [show (fun θ₄ : ℝ => (4 * (Real.sin ((θ₁ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₄) / 2)) ^ 2)) = (fun θ₄ => (4 * (Real.sin ((θ₄ - θ₁) / 2)) ^ 2) * (4 * (Real.sin ((θ₄ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₄ - θ₃) / 2)) ^ 2)) by funext θ₄; rw [show (θ₁ - θ₄) / 2 = -((θ₄ - θ₁) / 2) by ring]; rw [show (θ₂ - θ₄) / 2 = -((θ₄ - θ₂) / 2) by ring]; rw [show (θ₃ - θ₄) / 2 = -((θ₄ - θ₃) / 2) by ring]; simp only [Real.sin_neg, neg_sq]]
          rw [suN_three_factor_normalization θ₁ θ₂ θ₃]
    _ = 192 * Real.pi ^ 3 := by
          exact su4_theta1_sum θ₁


/-- **The cos⁴ moment** — `∫₀^{2π} cos⁴(θ−a) = 3π/4`, via the double `cos_sq` expansion + the 2θ/4θ-moments.
The seed for the cos²-weighted θ₁-moment of the Selberg recursion. -/
theorem suN_inner_cos_four_sub (a : ℝ) :
    (∫ θ in (0 : ℝ)..(2 * Real.pi), (Real.cos (θ - a)) ^ 4) = 3 * Real.pi / 4 := by
  rw [show (fun θ : ℝ => (Real.cos (θ - a)) ^ 4) = (fun θ => 1 / 4 + Real.cos (2 * θ - 2 * a) / 2 + (Real.cos (2 * θ - 2 * a)) ^ 2 / 4) by
    funext θ
    calc
      (Real.cos (θ - a)) ^ 4 = ((Real.cos (θ - a)) ^ 2) ^ 2 := by ring
      _ = (1 / 2 + Real.cos (2 * θ - 2 * a) / 2) ^ 2 := by rw [Real.cos_sq (θ - a)]; ring_nf
      _ = 1 / 4 + Real.cos (2 * θ - 2 * a) / 2 + (Real.cos (2 * θ - 2 * a)) ^ 2 / 4 := by ring]
  have hA : IntervalIntegrable (fun θ : ℝ => (1 / 4 : ℝ)) MeasureTheory.volume 0 (2 * Real.pi) := by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => (1 / 4 : ℝ)) continuous_const 0 (2 * Real.pi)
  have hB : IntervalIntegrable (fun θ : ℝ => Real.cos (2 * θ - 2 * a) / 2) MeasureTheory.volume 0 (2 * Real.pi) := by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => Real.cos (2 * θ - 2 * a) / 2) (by fun_prop) 0 (2 * Real.pi)
  have hC : IntervalIntegrable (fun θ : ℝ => (Real.cos (2 * θ - 2 * a)) ^ 2 / 4) MeasureTheory.volume 0 (2 * Real.pi) := by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => (Real.cos (2 * θ - 2 * a)) ^ 2 / 4) (by fun_prop) 0 (2 * Real.pi)
  rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => (1 / 4 : ℝ) + Real.cos (2 * θ - 2 * a) / 2) (g := fun θ => (Real.cos (2 * θ - 2 * a)) ^ 2 / 4) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => (1 / 4 : ℝ) + Real.cos (2 * θ - 2 * a) / 2) (by fun_prop) 0 (2 * Real.pi)) hC]
  rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => (1 / 4 : ℝ)) (g := fun θ => Real.cos (2 * θ - 2 * a) / 2) hA hB]
  rw [intervalIntegral.integral_const]
  rw [show (fun θ : ℝ => Real.cos (2 * θ - 2 * a) / 2) = (fun θ => (1 / 2) * Real.cos (2 * θ - 2 * a)) by funext θ; ring]
  rw [intervalIntegral.integral_const_mul (1 / 2 : ℝ) (fun θ => Real.cos (2 * θ - 2 * a))]
  rw [show (fun θ : ℝ => Real.cos (2 * θ - 2 * a)) = (fun θ => Real.cos (2 * θ - (2 * a))) by funext θ; ring]
  rw [integral_cos_two_mul_sub_zero (2 * a)]
  rw [show (fun θ : ℝ => (Real.cos (2 * θ - 2 * a)) ^ 2 / 4) = (fun θ => (1 / 4) * (Real.cos (2 * θ - 2 * a)) ^ 2) by funext θ; ring]
  rw [intervalIntegral.integral_const_mul (1 / 4 : ℝ) (fun θ => (Real.cos (2 * θ - 2 * a)) ^ 2)]
  rw [show (fun θ : ℝ => (Real.cos (2 * θ - 2 * a)) ^ 2) = (fun θ => 1 / 2 + Real.cos (4 * θ - 4 * a) / 2) by funext θ; rw [Real.cos_sq]; ring]
  rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => (1 / 2 : ℝ)) (g := fun θ => Real.cos (4 * θ - 4 * a) / 2) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => (1 / 2 : ℝ)) continuous_const 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => Real.cos (4 * θ - 4 * a) / 2) (by fun_prop) 0 (2 * Real.pi))]
  rw [intervalIntegral.integral_const]
  rw [show (fun θ : ℝ => Real.cos (4 * θ - 4 * a) / 2) = (fun θ => (1 / 2) * Real.cos (4 * θ - 4 * a)) by funext θ; ring]
  rw [intervalIntegral.integral_const_mul (1 / 2 : ℝ) (fun θ => Real.cos (4 * θ - 4 * a))]
  rw [show (fun θ : ℝ => Real.cos (4 * θ - 4 * a)) = (fun θ => Real.cos (4 * θ - (4 * a))) by funext θ; ring]
  rw [integral_cos_four_mul_sub_zero (4 * a)]
  ring


/-- **The cos³ moment vanishes** — `∫₀^{2π} cos³(θ−a) = 0`, via `Real.cos_three_mul` + the 1θ/3θ-moments.
The seed for the sin²·cos³ moment of the Selberg recursion. -/
theorem suN_inner_cos_cub_sub (a : ℝ) :
    (∫ θ in (0 : ℝ)..(2 * Real.pi), (Real.cos (θ - a)) ^ 3) = 0 := by
  rw [show (fun θ : ℝ => (Real.cos (θ - a)) ^ 3) = (fun θ => (3 / 4) * Real.cos (θ - a) + (1 / 4) * Real.cos (3 * (θ - a))) by funext θ; have h := Real.cos_three_mul (θ - a); nlinarith]
  rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => (3 / 4) * Real.cos (θ - a)) (g := fun θ => (1 / 4) * Real.cos (3 * (θ - a))) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => (3 / 4) * Real.cos (θ - a)) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => (1 / 4) * Real.cos (3 * (θ - a))) (by fun_prop) 0 (2 * Real.pi))]
  rw [intervalIntegral.integral_const_mul (3 / 4 : ℝ) (fun θ => Real.cos (θ - a))]
  rw [integral_cos_sub_zero a]
  rw [intervalIntegral.integral_const_mul (1 / 4 : ℝ) (fun θ => Real.cos (3 * (θ - a)))]
  rw [show (fun θ : ℝ => Real.cos (3 * (θ - a))) = (fun θ => Real.cos (3 * θ - 3 * a)) by funext θ; ring]
  rw [integral_cos_three_mul_sub_zero (3 * a)]
  ring


/-- **The 5θ-moment vanishes** — `∫₀^{2π} cos(5θ−d) = 0`, via the antiderivative `sin(5θ−d)/5`
and the 2π-periodic reduction. The seed for the cos⁵ moment. -/
theorem integral_cos_five_mul_sub_zero (d : ℝ) :
    (∫ θ in (0 : ℝ)..(2 * Real.pi), Real.cos (5 * θ - d)) = 0 := by
  have hderiv : ∀ x ∈ Set.uIcc (0 : ℝ) (2 * Real.pi), HasDerivAt (fun θ => Real.sin (5 * θ - d) / 5) (Real.cos (5 * x - d)) x := by
    intro x hx
    have hd : HasDerivAt (fun θ => 5 * θ - d) 5 x := by
      simpa [sub_eq_add_neg] using ((hasDerivAt_id x).const_mul 5).sub_const d
    have hsin := Real.hasDerivAt_sin (5 * x - d)
    have hcomp := HasDerivAt.comp x hsin hd
    have hdiv := hcomp.div_const 5
    simpa [mul_comm] using hdiv
  have hint : IntervalIntegrable (fun θ => Real.cos (5 * θ - d)) MeasureTheory.volume 0 (2 * Real.pi) := by
    exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => Real.cos (5 * θ - d)) (by fun_prop) 0 (2 * Real.pi)
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt hderiv hint]
  rw [show 5 * (2 * Real.pi) - d = 2 * Real.pi + (2 * Real.pi + (2 * Real.pi + (2 * Real.pi + (2 * Real.pi - d)))) by ring]
  rw [Real.sin_add]
  rw [Real.sin_two_pi, Real.cos_two_pi]
  rw [Real.sin_add]
  rw [Real.sin_two_pi, Real.cos_two_pi]
  rw [Real.sin_add]
  rw [Real.sin_two_pi, Real.cos_two_pi]
  rw [Real.sin_add]
  rw [Real.sin_two_pi, Real.cos_two_pi]
  rw [Real.sin_sub]
  rw [Real.sin_two_pi, Real.cos_two_pi]
  rw [show 5 * (0 : ℝ) - d = -d by ring]
  rw [Real.sin_neg]
  ring


/-- **The cos⁵ moment vanishes** — `∫₀^{2π} cos⁵(θ−a) = 0`, via `cos(5x)` + `cos(3x)` expansions and the 1θ/3θ/5θ-moments.
The seed for the sin²·cos⁵ moment of the Selberg recursion. -/
theorem suN_inner_cos_five_sub (a : ℝ) :
    (∫ θ in (0 : ℝ)..(2 * Real.pi), (Real.cos (θ - a)) ^ 5) = 0 := by
  rw [show (fun θ : ℝ => (Real.cos (θ - a)) ^ 5) = (fun θ => (10 / 16) * Real.cos (θ - a) + (5 / 16) * Real.cos (3 * (θ - a)) + (1 / 16) * Real.cos (5 * (θ - a))) by
    funext θ
    have h3 := Real.cos_three_mul (θ - a)
    have h5 : Real.cos (5 * (θ - a)) = 16 * (Real.cos (θ - a)) ^ 5 - 20 * (Real.cos (θ - a)) ^ 3 + 5 * Real.cos (θ - a) := by
      have h32 := Real.cos_add (3 * (θ - a)) (2 * (θ - a))
      rw [show 3 * (θ - a) + 2 * (θ - a) = 5 * (θ - a) by ring] at h32
      rw [h32, Real.cos_three_mul (θ - a), Real.cos_two_mul (θ - a), Real.sin_three_mul (θ - a), Real.sin_two_mul (θ - a)]
      ring_nf
      rw [show (Real.sin (θ - a)) ^ 4 = ((Real.sin (θ - a)) ^ 2) ^ 2 by ring]
      rw [Real.sin_sq (θ - a)]
      ring_nf
    calc
      (Real.cos (θ - a)) ^ 5 = 1 / 16 * (16 * (Real.cos (θ - a)) ^ 5) := by ring
      _ = 1 / 16 * (Real.cos (5 * (θ - a)) + 20 * (Real.cos (θ - a)) ^ 3 - 5 * Real.cos (θ - a)) := by rw [h5]; ring
      _ = 1 / 16 * (Real.cos (5 * (θ - a)) + 5 * (Real.cos (3 * (θ - a)) + 3 * Real.cos (θ - a)) - 5 * Real.cos (θ - a)) := by rw [h3]; ring
      _ = 10 / 16 * Real.cos (θ - a) + 5 / 16 * Real.cos (3 * (θ - a)) + 1 / 16 * Real.cos (5 * (θ - a)) := by ring]
  rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => (10 / 16) * Real.cos (θ - a) + (5 / 16) * Real.cos (3 * (θ - a))) (g := fun θ => (1 / 16) * Real.cos (5 * (θ - a))) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => (10 / 16) * Real.cos (θ - a) + (5 / 16) * Real.cos (3 * (θ - a))) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => (1 / 16) * Real.cos (5 * (θ - a))) (by fun_prop) 0 (2 * Real.pi))]
  rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => (10 / 16) * Real.cos (θ - a)) (g := fun θ => (5 / 16) * Real.cos (3 * (θ - a))) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => (10 / 16) * Real.cos (θ - a)) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => (5 / 16) * Real.cos (3 * (θ - a))) (by fun_prop) 0 (2 * Real.pi))]
  rw [intervalIntegral.integral_const_mul (10 / 16 : ℝ) (fun θ => Real.cos (θ - a))]
  rw [integral_cos_sub_zero a]
  rw [intervalIntegral.integral_const_mul (5 / 16 : ℝ) (fun θ => Real.cos (3 * (θ - a)))]
  rw [show (fun θ : ℝ => Real.cos (3 * (θ - a))) = (fun θ => Real.cos (3 * θ - 3 * a)) by funext θ; ring]
  rw [integral_cos_three_mul_sub_zero (3 * a)]
  rw [intervalIntegral.integral_const_mul (1 / 16 : ℝ) (fun θ => Real.cos (5 * (θ - a)))]
  rw [show (fun θ : ℝ => Real.cos (5 * (θ - a))) = (fun θ => Real.cos (5 * θ - 5 * a)) by funext θ; ring]
  rw [integral_cos_five_mul_sub_zero (5 * a)]
  ring


/-- **The sin²·cos³ moment** — `∫₀^{2π} 4·sin²((θ−a)/2)·cos³(θ−a) = −3π/2`, via `4·sin² = 2−2cos` + the cos³/cos⁴ moments.
The seed for the cos²-weighted θ₁-moment of the Selberg recursion. -/
theorem suN_inner_sin_sq_cos_cub_sub (a : ℝ) :
    (∫ θ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ - a) / 2)) ^ 2) * (Real.cos (θ - a)) ^ 3) = -(3 * Real.pi / 2) := by
  rw [show (fun θ : ℝ => (4 * (Real.sin ((θ - a) / 2)) ^ 2) * (Real.cos (θ - a)) ^ 3) = (fun θ => 2 * (Real.cos (θ - a)) ^ 3 - 2 * (Real.cos (θ - a)) ^ 4) by funext θ; rw [Real.sin_sq_eq_half_sub ((θ - a) / 2)]; ring]
  rw [intervalIntegral.integral_sub (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => 2 * (Real.cos (θ - a)) ^ 3) (g := fun θ => 2 * (Real.cos (θ - a)) ^ 4) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 2 * (Real.cos (θ - a)) ^ 3) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 2 * (Real.cos (θ - a)) ^ 4) (by fun_prop) 0 (2 * Real.pi))]
  rw [intervalIntegral.integral_const_mul (2 : ℝ) (fun θ => (Real.cos (θ - a)) ^ 3)]
  rw [suN_inner_cos_cub_sub a]
  rw [intervalIntegral.integral_const_mul (2 : ℝ) (fun θ => (Real.cos (θ - a)) ^ 4)]
  rw [suN_inner_cos_four_sub a]
  ring


/-- **The sin²·cos² moment** — `∫₀^{2π} 4·sin²((θ−a)/2)·cos²(θ−a) = 2π`, via `4·sin² = 2−2cos` + the cos²/cos³ moments.
The seed for the cos²-weighted θ₁-moment of the Selberg recursion. -/
theorem suN_inner_sin_sq_cos_sq_sub (a : ℝ) :
    (∫ θ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ - a) / 2)) ^ 2) * (Real.cos (θ - a)) ^ 2) = 2 * Real.pi := by
  rw [show (fun θ : ℝ => (4 * (Real.sin ((θ - a) / 2)) ^ 2) * (Real.cos (θ - a)) ^ 2) = (fun θ => 2 * (Real.cos (θ - a)) ^ 2 - 2 * (Real.cos (θ - a)) ^ 3) by funext θ; rw [Real.sin_sq_eq_half_sub ((θ - a) / 2)]; ring]
  rw [intervalIntegral.integral_sub (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => 2 * (Real.cos (θ - a)) ^ 2) (g := fun θ => 2 * (Real.cos (θ - a)) ^ 3) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 2 * (Real.cos (θ - a)) ^ 2) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 2 * (Real.cos (θ - a)) ^ 3) (by fun_prop) 0 (2 * Real.pi))]
  rw [intervalIntegral.integral_const_mul (2 : ℝ) (fun θ => (Real.cos (θ - a)) ^ 2)]
  rw [show (fun θ : ℝ => (Real.cos (θ - a)) ^ 2) = (fun θ => Real.cos (θ - a) * Real.cos (θ - a)) by funext θ; ring]
  rw [integral_cos_sub_mul_cos_sub a a]
  rw [show a - a = 0 by ring, Real.cos_zero]
  ring
  rw [show (fun θ : ℝ => (Real.cos (θ - a)) ^ 3 * 2) = (fun θ => 2 * (Real.cos (θ - a)) ^ 3) by funext θ; ring]
  rw [intervalIntegral.integral_const_mul (2 : ℝ) (fun θ => (Real.cos (θ - a)) ^ 3)]
  rw [show (∫ θ in (0 : ℝ)..(π : ℝ) * 2, (Real.cos (θ - a)) ^ 3) = 0 by
    rw [show (π : ℝ) * 2 = 2 * π by ring]
    exact suN_inner_cos_cub_sub a]
  ring


/-- **The cos²-weighted θ₁-moment** — `∫ θ₂ ∫ θ₃ F·cos²(θ₁−θ₂) = 10π²`, via `suN_two_factor_normalization`
inner + the sin²·cos²/sin²·cos³ moments. The seed for the su5 θ₁-level sum. -/
theorem su3_weyl_normalization_with_cos_sq_theta1 (θ₁ : ℝ) :
    (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 2) = 10 * Real.pi ^ 2 := by
  calc
    (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 2)
        = ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 2 * (8 * Real.pi + 4 * Real.pi * Real.cos (θ₁ - θ₂)) := by
          apply intervalIntegral.integral_congr
          intro θ₂ hθ₂
          dsimp only
          rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 2) = (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 2 * ((4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2))) by funext θ₃; ring]
          rw [intervalIntegral.integral_const_mul ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 2) (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2))]
          rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2)) = (fun θ₃ => (4 * (Real.sin ((θ₃ - θ₁) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₂) / 2)) ^ 2)) by funext θ₃; rw [show (θ₁ - θ₃) / 2 = -((θ₃ - θ₁) / 2) by ring]; rw [show (θ₂ - θ₃) / 2 = -((θ₃ - θ₂) / 2) by ring]; simp only [Real.sin_neg, neg_sq]]
          rw [suN_two_factor_normalization θ₁ θ₂]
    _ = 10 * Real.pi ^ 2 := by
          rw [show (fun θ₂ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 2 * (8 * Real.pi + 4 * Real.pi * Real.cos (θ₁ - θ₂))) = (fun θ₂ => 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 2) + 4 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 3)) by funext θ₂; ring]
          rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ₂ => 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 2)) (g := fun θ₂ => 4 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 3)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₂ : ℝ => 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 2)) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₂ : ℝ => 4 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 3)) (by fun_prop) 0 (2 * Real.pi))]
          rw [intervalIntegral.integral_const_mul (8 * Real.pi) (fun θ₂ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 2)]
          rw [show (fun θ₂ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 2) = (fun θ₂ => (4 * (Real.sin ((θ₂ - θ₁) / 2)) ^ 2) * (Real.cos (θ₂ - θ₁)) ^ 2) by funext θ₂; rw [show (θ₁ - θ₂) / 2 = -((θ₂ - θ₁) / 2) by ring]; rw [show θ₁ - θ₂ = -(θ₂ - θ₁) by ring]; simp only [Real.sin_neg, Real.cos_neg, neg_sq]]
          rw [suN_inner_sin_sq_cos_sq_sub θ₁]
          rw [intervalIntegral.integral_const_mul (4 * Real.pi) (fun θ₂ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 3)]
          rw [show (fun θ₂ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 3) = (fun θ₂ => (4 * (Real.sin ((θ₂ - θ₁) / 2)) ^ 2) * (Real.cos (θ₂ - θ₁)) ^ 3) by funext θ₂; rw [show (θ₁ - θ₂) / 2 = -((θ₂ - θ₁) / 2) by ring]; rw [show θ₁ - θ₂ = -(θ₂ - θ₁) by ring]; simp only [Real.sin_neg, Real.cos_neg, neg_sq]]
          rw [suN_inner_sin_sq_cos_cub_sub θ₁]
          ring


/-- **The cos·cos-weighted θ₁-moment vanishes** — `∫ θ₂ ∫ θ₃ F·cos(θ₁−θ₂)·cos(θ₁−θ₃) = 0`, via `suN_two_factor_cos_weighted` inner + the sin²·cos/sin²·cos² moments. The seed for the su5 θ₁-level sum. -/
theorem su3_weyl_normalization_with_cos_cos_theta1 (θ₁ : ℝ) :
    (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) * Real.cos (θ₁ - θ₃)) = 0 := by
  calc
    (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) * Real.cos (θ₁ - θ₃))
        = ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) * (-4 * Real.pi - 4 * Real.pi * Real.cos (θ₁ - θ₂)) := by
          apply intervalIntegral.integral_congr
          intro θ₂ hθ₂
          dsimp only
          rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) * Real.cos (θ₁ - θ₃)) = (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) * ((4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃))) by funext θ₃; ring]
          rw [intervalIntegral.integral_const_mul ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂)) (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃))]
          rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃)) = (fun θ₃ => (4 * (Real.sin ((θ₃ - θ₁) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₂) / 2)) ^ 2) * Real.cos (θ₃ - θ₁)) by funext θ₃; rw [show (θ₁ - θ₃) / 2 = -((θ₃ - θ₁) / 2) by ring]; rw [show (θ₂ - θ₃) / 2 = -((θ₃ - θ₂) / 2) by ring]; rw [show θ₁ - θ₃ = -(θ₃ - θ₁) by ring]; simp only [Real.sin_neg, Real.cos_neg, neg_sq]]
          rw [suN_two_factor_cos_weighted θ₁ θ₂]
    _ = 0 := by
          rw [show (fun θ₂ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) * (-4 * Real.pi - 4 * Real.pi * Real.cos (θ₁ - θ₂))) = (fun θ₂ => (-4 * Real.pi) * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂)) + (-4 * Real.pi) * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 2)) by funext θ₂; ring]
          rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ₂ => (-4 * Real.pi) * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))) (g := fun θ₂ => (-4 * Real.pi) * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 2)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₂ : ℝ => (-4 * Real.pi) * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₂ : ℝ => (-4 * Real.pi) * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 2)) (by fun_prop) 0 (2 * Real.pi))]
          rw [intervalIntegral.integral_const_mul (-4 * Real.pi) (fun θ₂ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))]
          rw [show (fun θ₂ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂)) = (fun θ₂ => (4 * (Real.sin ((θ₂ - θ₁) / 2)) ^ 2) * Real.cos (θ₂ - θ₁)) by funext θ₂; rw [show (θ₁ - θ₂) / 2 = -((θ₂ - θ₁) / 2) by ring]; rw [show θ₁ - θ₂ = -(θ₂ - θ₁) by ring]; simp only [Real.sin_neg, Real.cos_neg, neg_sq]]
          rw [suN_inner_cos_mul θ₁]
          rw [intervalIntegral.integral_const_mul (-4 * Real.pi) (fun θ₂ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 2)]
          rw [show (fun θ₂ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 2) = (fun θ₂ => (4 * (Real.sin ((θ₂ - θ₁) / 2)) ^ 2) * (Real.cos (θ₂ - θ₁)) ^ 2) by funext θ₂; rw [show (θ₁ - θ₂) / 2 = -((θ₂ - θ₁) / 2) by ring]; rw [show θ₁ - θ₂ = -(θ₂ - θ₁) by ring]; simp only [Real.sin_neg, Real.cos_neg, neg_sq]]
          rw [suN_inner_cos_sq_mul θ₁]
          ring


/-- **The two-factor cos·cos-weighted moment** — `∫₀^{2π} 4·sin²((θ−a)/2)·4·sin²((θ−b)/2)·cos(θ−a)·cos(θ−b) =
2π + 4π·cos(a−b) + π·cos(2a−2b)`, via the cos·cos/cos²·cos/cos²·cos² decompositions. The seed for the
remaining cos·cos θ₁-moments. -/
theorem suN_two_factor_cos_cos_weighted (a b : ℝ) :
    (∫ θ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ - a) / 2)) ^ 2) * (4 * (Real.sin ((θ - b) / 2)) ^ 2) * Real.cos (θ - a) * Real.cos (θ - b)) = 2 * Real.pi + 4 * Real.pi * Real.cos (a - b) + Real.pi * Real.cos (2 * a - 2 * b) := by
  rw [show (fun θ : ℝ => (4 * (Real.sin ((θ - a) / 2)) ^ 2) * (4 * (Real.sin ((θ - b) / 2)) ^ 2) * Real.cos (θ - a) * Real.cos (θ - b)) = (fun θ => 4 * Real.cos (θ - a) * Real.cos (θ - b) - 4 * (Real.cos (θ - a)) ^ 2 * Real.cos (θ - b) - 4 * Real.cos (θ - a) * (Real.cos (θ - b)) ^ 2 + 4 * (Real.cos (θ - a)) ^ 2 * (Real.cos (θ - b)) ^ 2) by funext θ; rw [Real.sin_sq_eq_half_sub ((θ - a) / 2), Real.sin_sq_eq_half_sub ((θ - b) / 2)]; ring]
  have h1 : (∫ θ in (0 : ℝ)..(2 * Real.pi), 4 * Real.cos (θ - a) * Real.cos (θ - b)) = 4 * Real.pi * Real.cos (a - b) := by
    rw [show (fun θ : ℝ => 4 * Real.cos (θ - a) * Real.cos (θ - b)) = (fun θ => 4 * (Real.cos (θ - a) * Real.cos (θ - b))) by funext θ; ring]
    rw [intervalIntegral.integral_const_mul (4 : ℝ) (fun θ => Real.cos (θ - a) * Real.cos (θ - b))]
    rw [integral_cos_sub_mul_cos_sub a b]
    ring
  have h2 : (∫ θ in (0 : ℝ)..(2 * Real.pi), 4 * (Real.cos (θ - a)) ^ 2 * Real.cos (θ - b)) = 0 := by
    rw [show (fun θ : ℝ => 4 * (Real.cos (θ - a)) ^ 2 * Real.cos (θ - b)) = (fun θ => 2 * Real.cos (θ - b) + 2 * Real.cos (2 * θ - 2 * a) * Real.cos (θ - b)) by funext θ; rw [Real.cos_sq]; ring]
    rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => 2 * Real.cos (θ - b)) (g := fun θ => 2 * Real.cos (2 * θ - 2 * a) * Real.cos (θ - b)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 2 * Real.cos (θ - b)) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 2 * Real.cos (2 * θ - 2 * a) * Real.cos (θ - b)) (by fun_prop) 0 (2 * Real.pi))]
    rw [intervalIntegral.integral_const_mul (2 : ℝ) (fun θ => Real.cos (θ - b))]
    rw [integral_cos_sub_zero b]
    rw [show (fun θ : ℝ => 2 * Real.cos (2 * θ - 2 * a) * Real.cos (θ - b)) = (fun θ => 2 * (Real.cos (2 * θ - 2 * a) * Real.cos (θ - b))) by funext θ; ring]
    rw [intervalIntegral.integral_const_mul (2 : ℝ) (fun θ => Real.cos (2 * θ - 2 * a) * Real.cos (θ - b))]
    rw [show (fun θ : ℝ => Real.cos (2 * θ - 2 * a) * Real.cos (θ - b)) = (fun θ => (1 / 2) * (Real.cos (θ - 2 * a + b) + Real.cos (3 * θ - 2 * a - b))) by funext θ; have hs := Real.cos_sub (2 * θ - 2 * a) (θ - b); have ha := Real.cos_add (2 * θ - 2 * a) (θ - b); rw [show (2 * θ - 2 * a) - (θ - b) = θ - 2 * a + b by ring] at hs; rw [show (2 * θ - 2 * a) + (θ - b) = 3 * θ - 2 * a - b by ring] at ha; rw [hs, ha]; ring_nf]
    rw [intervalIntegral.integral_const_mul (1 / 2 : ℝ) (fun θ => Real.cos (θ - 2 * a + b) + Real.cos (3 * θ - 2 * a - b))]
    rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => Real.cos (θ - 2 * a + b)) (g := fun θ => Real.cos (3 * θ - 2 * a - b)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => Real.cos (θ - 2 * a + b)) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => Real.cos (3 * θ - 2 * a - b)) (by fun_prop) 0 (2 * Real.pi))]
    rw [show (fun θ : ℝ => Real.cos (θ - 2 * a + b)) = (fun θ => Real.cos (θ - (2 * a - b))) by funext θ; ring]
    rw [integral_cos_sub_zero (2 * a - b)]
    rw [show (fun θ : ℝ => Real.cos (3 * θ - 2 * a - b)) = (fun θ => Real.cos (3 * θ - (2 * a + b))) by funext θ; ring]
    rw [integral_cos_three_mul_sub_zero (2 * a + b)]
    ring
  have h3 : (∫ θ in (0 : ℝ)..(2 * Real.pi), 4 * Real.cos (θ - a) * (Real.cos (θ - b)) ^ 2) = 0 := by
    rw [show (fun θ : ℝ => 4 * Real.cos (θ - a) * (Real.cos (θ - b)) ^ 2) = (fun θ => 2 * Real.cos (θ - a) + 2 * Real.cos (θ - a) * Real.cos (2 * θ - 2 * b)) by funext θ; rw [Real.cos_sq]; ring]
    rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => 2 * Real.cos (θ - a)) (g := fun θ => 2 * Real.cos (θ - a) * Real.cos (2 * θ - 2 * b)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 2 * Real.cos (θ - a)) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 2 * Real.cos (θ - a) * Real.cos (2 * θ - 2 * b)) (by fun_prop) 0 (2 * Real.pi))]
    rw [intervalIntegral.integral_const_mul (2 : ℝ) (fun θ => Real.cos (θ - a))]
    rw [integral_cos_sub_zero a]
    rw [show (fun θ : ℝ => 2 * Real.cos (θ - a) * Real.cos (2 * θ - 2 * b)) = (fun θ => 2 * (Real.cos (θ - a) * Real.cos (2 * θ - 2 * b))) by funext θ; ring]
    rw [intervalIntegral.integral_const_mul (2 : ℝ) (fun θ => Real.cos (θ - a) * Real.cos (2 * θ - 2 * b))]
    rw [show (fun θ : ℝ => Real.cos (θ - a) * Real.cos (2 * θ - 2 * b)) = (fun θ => (1 / 2) * (Real.cos (3 * θ - a - 2 * b) + Real.cos (θ - 2 * b + a))) by funext θ; have hs := Real.cos_sub (2 * θ - 2 * b) (θ - a); have ha := Real.cos_add (2 * θ - 2 * b) (θ - a); rw [show (2 * θ - 2 * b) - (θ - a) = θ - 2 * b + a by ring] at hs; rw [show (2 * θ - 2 * b) + (θ - a) = 3 * θ - a - 2 * b by ring] at ha; rw [hs, ha]; ring_nf]
    rw [intervalIntegral.integral_const_mul (1 / 2 : ℝ) (fun θ => Real.cos (3 * θ - a - 2 * b) + Real.cos (θ - 2 * b + a))]
    rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => Real.cos (3 * θ - a - 2 * b)) (g := fun θ => Real.cos (θ - 2 * b + a)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => Real.cos (3 * θ - a - 2 * b)) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => Real.cos (θ - 2 * b + a)) (by fun_prop) 0 (2 * Real.pi))]
    rw [show (fun θ : ℝ => Real.cos (3 * θ - a - 2 * b)) = (fun θ => Real.cos (3 * θ - (a + 2 * b))) by funext θ; ring]
    rw [integral_cos_three_mul_sub_zero (a + 2 * b)]
    rw [show (fun θ : ℝ => Real.cos (θ - 2 * b + a)) = (fun θ => Real.cos (θ - (2 * b - a))) by funext θ; ring]
    rw [integral_cos_sub_zero (2 * b - a)]
    ring
  have h4 : (∫ θ in (0 : ℝ)..(2 * Real.pi), 4 * (Real.cos (θ - a)) ^ 2 * (Real.cos (θ - b)) ^ 2) = 2 * Real.pi + Real.pi * Real.cos (2 * a - 2 * b) := by
    rw [show (fun θ : ℝ => 4 * (Real.cos (θ - a)) ^ 2 * (Real.cos (θ - b)) ^ 2) = (fun θ => 1 + Real.cos (2 * θ - 2 * a) + Real.cos (2 * θ - 2 * b) + Real.cos (2 * θ - 2 * a) * Real.cos (2 * θ - 2 * b)) by funext θ; rw [Real.cos_sq (θ - a), Real.cos_sq (θ - b)]; ring]
    rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => (1 : ℝ) + Real.cos (2 * θ - 2 * a) + Real.cos (2 * θ - 2 * b)) (g := fun θ => Real.cos (2 * θ - 2 * a) * Real.cos (2 * θ - 2 * b)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => (1 : ℝ) + Real.cos (2 * θ - 2 * a) + Real.cos (2 * θ - 2 * b)) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => Real.cos (2 * θ - 2 * a) * Real.cos (2 * θ - 2 * b)) (by fun_prop) 0 (2 * Real.pi))]
    rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => (1 : ℝ) + Real.cos (2 * θ - 2 * a)) (g := fun θ => Real.cos (2 * θ - 2 * b)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => (1 : ℝ) + Real.cos (2 * θ - 2 * a)) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => Real.cos (2 * θ - 2 * b)) (by fun_prop) 0 (2 * Real.pi))]
    rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => (1 : ℝ)) (g := fun θ => Real.cos (2 * θ - 2 * a)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => (1 : ℝ)) continuous_const 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => Real.cos (2 * θ - 2 * a)) (by fun_prop) 0 (2 * Real.pi))]
    rw [intervalIntegral.integral_const]
    rw [show (fun θ : ℝ => Real.cos (2 * θ - 2 * a)) = (fun θ => Real.cos (2 * θ - (2 * a))) by funext θ; ring]
    rw [integral_cos_two_mul_sub_zero (2 * a)]
    rw [show (fun θ : ℝ => Real.cos (2 * θ - 2 * b)) = (fun θ => Real.cos (2 * θ - (2 * b))) by funext θ; ring]
    rw [integral_cos_two_mul_sub_zero (2 * b)]
    rw [show (fun θ : ℝ => Real.cos (2 * θ - 2 * a) * Real.cos (2 * θ - 2 * b)) = (fun θ => (1 / 2) * (Real.cos (2 * a - 2 * b) + Real.cos (4 * θ - 2 * a - 2 * b))) by funext θ; have hs := Real.cos_sub (2 * θ - 2 * a) (2 * θ - 2 * b); have ha := Real.cos_add (2 * θ - 2 * a) (2 * θ - 2 * b); rw [show (2 * θ - 2 * a) - (2 * θ - 2 * b) = 2 * b - 2 * a by ring] at hs; rw [show (2 * θ - 2 * a) + (2 * θ - 2 * b) = 4 * θ - 2 * a - 2 * b by ring] at ha; rw [show 2 * b - 2 * a = -(2 * a - 2 * b) by ring, Real.cos_neg] at hs; rw [hs, ha]; ring_nf]
    rw [intervalIntegral.integral_const_mul (1 / 2 : ℝ) (fun θ => Real.cos (2 * a - 2 * b) + Real.cos (4 * θ - 2 * a - 2 * b))]
    rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => Real.cos (2 * a - 2 * b)) (g := fun θ => Real.cos (4 * θ - 2 * a - 2 * b)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => Real.cos (2 * a - 2 * b)) continuous_const 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => Real.cos (4 * θ - 2 * a - 2 * b)) (by fun_prop) 0 (2 * Real.pi))]
    rw [intervalIntegral.integral_const]
    rw [show (fun θ : ℝ => Real.cos (4 * θ - 2 * a - 2 * b)) = (fun θ => Real.cos (4 * θ - (2 * a + 2 * b))) by funext θ; ring]
    rw [integral_cos_four_mul_sub_zero (2 * a + 2 * b)]
    ring
  rw [show (fun θ : ℝ => 4 * Real.cos (θ - a) * Real.cos (θ - b) - 4 * (Real.cos (θ - a)) ^ 2 * Real.cos (θ - b) - 4 * Real.cos (θ - a) * (Real.cos (θ - b)) ^ 2 + 4 * (Real.cos (θ - a)) ^ 2 * (Real.cos (θ - b)) ^ 2) = (fun θ => (4 * Real.cos (θ - a) * Real.cos (θ - b) + 4 * (Real.cos (θ - a)) ^ 2 * (Real.cos (θ - b)) ^ 2) - (4 * (Real.cos (θ - a)) ^ 2 * Real.cos (θ - b) + 4 * Real.cos (θ - a) * (Real.cos (θ - b)) ^ 2)) by funext θ; ring]
  rw [intervalIntegral.integral_sub (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => 4 * Real.cos (θ - a) * Real.cos (θ - b) + 4 * (Real.cos (θ - a)) ^ 2 * (Real.cos (θ - b)) ^ 2) (g := fun θ => 4 * (Real.cos (θ - a)) ^ 2 * Real.cos (θ - b) + 4 * Real.cos (θ - a) * (Real.cos (θ - b)) ^ 2) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 4 * Real.cos (θ - a) * Real.cos (θ - b) + 4 * (Real.cos (θ - a)) ^ 2 * (Real.cos (θ - b)) ^ 2) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 4 * (Real.cos (θ - a)) ^ 2 * Real.cos (θ - b) + 4 * Real.cos (θ - a) * (Real.cos (θ - b)) ^ 2) (by fun_prop) 0 (2 * Real.pi))]
  rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => 4 * Real.cos (θ - a) * Real.cos (θ - b)) (g := fun θ => 4 * (Real.cos (θ - a)) ^ 2 * (Real.cos (θ - b)) ^ 2) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 4 * Real.cos (θ - a) * Real.cos (θ - b)) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 4 * (Real.cos (θ - a)) ^ 2 * (Real.cos (θ - b)) ^ 2) (by fun_prop) 0 (2 * Real.pi))]
  rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => 4 * (Real.cos (θ - a)) ^ 2 * Real.cos (θ - b)) (g := fun θ => 4 * Real.cos (θ - a) * (Real.cos (θ - b)) ^ 2) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 4 * (Real.cos (θ - a)) ^ 2 * Real.cos (θ - b)) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 4 * Real.cos (θ - a) * (Real.cos (θ - b)) ^ 2) (by fun_prop) 0 (2 * Real.pi))]
  rw [h1, h2, h3, h4]
  ring


/-- **The sin²·cos(2θ) moment vanishes** — `∫₀^{2π} 4·sin²((θ−a)/2)·cos(2θ−2a) = 0`, via `4·sin² = 2−2cos`
+ the cos(θ−a)·cos(2θ−2a) product. The seed for the cos₁₃·cos₂₃ θ₁-moment. -/
theorem suN_inner_cos_two_mul (a : ℝ) :
    (∫ θ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ - a) / 2)) ^ 2) * Real.cos (2 * θ - 2 * a)) = 0 := by
  rw [show (fun θ : ℝ => (4 * (Real.sin ((θ - a) / 2)) ^ 2) * Real.cos (2 * θ - 2 * a)) = (fun θ => 2 * Real.cos (2 * θ - 2 * a) - 2 * Real.cos (θ - a) * Real.cos (2 * θ - 2 * a)) by funext θ; rw [Real.sin_sq_eq_half_sub ((θ - a) / 2)]; ring]
  rw [intervalIntegral.integral_sub (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => 2 * Real.cos (2 * θ - 2 * a)) (g := fun θ => 2 * Real.cos (θ - a) * Real.cos (2 * θ - 2 * a)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 2 * Real.cos (2 * θ - 2 * a)) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 2 * Real.cos (θ - a) * Real.cos (2 * θ - 2 * a)) (by fun_prop) 0 (2 * Real.pi))]
  rw [intervalIntegral.integral_const_mul (2 : ℝ) (fun θ => Real.cos (2 * θ - 2 * a))]
  rw [show (fun θ : ℝ => Real.cos (2 * θ - 2 * a)) = (fun θ => Real.cos (2 * θ - (2 * a))) by funext θ; ring]
  rw [integral_cos_two_mul_sub_zero (2 * a)]
  rw [show (fun θ : ℝ => 2 * Real.cos (θ - a) * Real.cos (2 * θ - 2 * a)) = (fun θ => 2 * (Real.cos (θ - a) * Real.cos (2 * θ - 2 * a))) by funext θ; ring]
  rw [intervalIntegral.integral_const_mul (2 : ℝ) (fun θ => Real.cos (θ - a) * Real.cos (2 * θ - 2 * a))]
  rw [show (fun θ : ℝ => Real.cos (θ - a) * Real.cos (2 * θ - 2 * a)) = (fun θ => (1 / 2) * (Real.cos (3 * θ - 3 * a) + Real.cos (θ - a))) by funext θ; have hs := Real.cos_sub (2 * θ - 2 * a) (θ - a); have ha := Real.cos_add (2 * θ - 2 * a) (θ - a); rw [show (2 * θ - 2 * a) - (θ - a) = θ - a by ring] at hs; rw [show (2 * θ - 2 * a) + (θ - a) = 3 * θ - 3 * a by ring] at ha; rw [show Real.cos (θ - a) * Real.cos (2 * θ - 2 * a) = Real.cos (2 * θ - 2 * a) * Real.cos (θ - a) by ring]; nlinarith [hs, ha]]
  rw [intervalIntegral.integral_const_mul (1 / 2 : ℝ) (fun θ => Real.cos (3 * θ - 3 * a) + Real.cos (θ - a))]
  rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => Real.cos (3 * θ - 3 * a)) (g := fun θ => Real.cos (θ - a)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => Real.cos (3 * θ - 3 * a)) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => Real.cos (θ - a)) (by fun_prop) 0 (2 * Real.pi))]
  rw [show (fun θ : ℝ => Real.cos (3 * θ - 3 * a)) = (fun θ => Real.cos (3 * θ - (3 * a))) by funext θ; ring]
  rw [integral_cos_three_mul_sub_zero (3 * a)]
  rw [integral_cos_sub_zero a]
  ring


/-- **The cos₁₃·cos₂₃-weighted θ₁-moment vanishes** — `∫ θ₂ ∫ θ₃ F·cos(θ₁−θ₃)·cos(θ₂−θ₃) = 0`, via `suN_two_factor_cos_cos_weighted` inner + the sin²/sin²·cos/sin²·cos(2θ) moments. The seed for the su5 θ₁-level sum. -/
theorem su3_weyl_normalization_with_cos_13_cos_23_theta1 (θ₁ : ℝ) :
    (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃) * Real.cos (θ₂ - θ₃)) = 0 := by
  calc
    (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃) * Real.cos (θ₂ - θ₃))
        = ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (2 * Real.pi + 4 * Real.pi * Real.cos (θ₁ - θ₂) + Real.pi * Real.cos (2 * θ₁ - 2 * θ₂)) := by
          apply intervalIntegral.integral_congr
          intro θ₂ hθ₂
          dsimp only
          rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃) * Real.cos (θ₂ - θ₃)) = (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * ((4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃) * Real.cos (θ₂ - θ₃))) by funext θ₃; ring]
          rw [intervalIntegral.integral_const_mul ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2)) (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃) * Real.cos (θ₂ - θ₃))]
          rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃) * Real.cos (θ₂ - θ₃)) = (fun θ₃ => (4 * (Real.sin ((θ₃ - θ₁) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₂) / 2)) ^ 2) * Real.cos (θ₃ - θ₁) * Real.cos (θ₃ - θ₂)) by funext θ₃; rw [show (θ₁ - θ₃) / 2 = -((θ₃ - θ₁) / 2) by ring]; rw [show (θ₂ - θ₃) / 2 = -((θ₃ - θ₂) / 2) by ring]; rw [show θ₁ - θ₃ = -(θ₃ - θ₁) by ring]; rw [show θ₂ - θ₃ = -(θ₃ - θ₂) by ring]; simp only [Real.sin_neg, Real.cos_neg, neg_sq]]
          rw [suN_two_factor_cos_cos_weighted θ₁ θ₂]
    _ = 0 := by
          rw [show (fun θ₂ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (2 * Real.pi + 4 * Real.pi * Real.cos (θ₁ - θ₂) + Real.pi * Real.cos (2 * θ₁ - 2 * θ₂))) = (fun θ₂ => 2 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2)) + 4 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂)) + Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (2 * θ₁ - 2 * θ₂))) by funext θ₂; ring]
          rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ₂ => 2 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2)) + 4 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))) (g := fun θ₂ => Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (2 * θ₁ - 2 * θ₂))) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₂ : ℝ => 2 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2)) + 4 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₂ : ℝ => Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (2 * θ₁ - 2 * θ₂))) (by fun_prop) 0 (2 * Real.pi))]
          rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ₂ => 2 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2))) (g := fun θ₂ => 4 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₂ : ℝ => 2 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2))) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₂ : ℝ => 4 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))) (by fun_prop) 0 (2 * Real.pi))]
          rw [intervalIntegral.integral_const_mul (2 * Real.pi) (fun θ₂ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2))]
          rw [show (fun θ₂ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2)) = (fun θ₂ => (4 * (Real.sin ((θ₂ - θ₁) / 2)) ^ 2)) by funext θ₂; rw [show (θ₁ - θ₂) / 2 = -((θ₂ - θ₁) / 2) by ring]; simp only [Real.sin_neg, neg_sq]]
          rw [suN_inner_normalization θ₁]
          rw [intervalIntegral.integral_const_mul (4 * Real.pi) (fun θ₂ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))]
          rw [show (fun θ₂ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂)) = (fun θ₂ => (4 * (Real.sin ((θ₂ - θ₁) / 2)) ^ 2) * Real.cos (θ₂ - θ₁)) by funext θ₂; rw [show (θ₁ - θ₂) / 2 = -((θ₂ - θ₁) / 2) by ring]; rw [show θ₁ - θ₂ = -(θ₂ - θ₁) by ring]; simp only [Real.sin_neg, Real.cos_neg, neg_sq]]
          rw [suN_inner_cos_mul θ₁]
          rw [intervalIntegral.integral_const_mul (Real.pi) (fun θ₂ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (2 * θ₁ - 2 * θ₂))]
          rw [show (fun θ₂ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (2 * θ₁ - 2 * θ₂)) = (fun θ₂ => (4 * (Real.sin ((θ₂ - θ₁) / 2)) ^ 2) * Real.cos (2 * θ₂ - 2 * θ₁)) by funext θ₂; rw [show (θ₁ - θ₂) / 2 = -((θ₂ - θ₁) / 2) by ring]; rw [show 2 * θ₁ - 2 * θ₂ = -(2 * θ₂ - 2 * θ₁) by ring]; simp only [Real.sin_neg, Real.cos_neg, neg_sq]]
          rw [suN_inner_cos_two_mul θ₁]
          ring


/-- **The cos₁₂·cos₂₃-weighted θ₁-moment vanishes** — `∫ θ₂ ∫ θ₃ F·cos(θ₁−θ₂)·cos(θ₂−θ₃) = 0`, via `suN_two_factor_cos_weighted` inner + the sin²·cos/sin²·cos² moments. The seed for the su5 θ₁-level sum. -/
theorem su3_weyl_normalization_with_cos_12_cos_23_theta1 (θ₁ : ℝ) :
    (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) * Real.cos (θ₂ - θ₃)) = 0 := by
  calc
    (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) * Real.cos (θ₂ - θ₃))
        = ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) * (-4 * Real.pi - 4 * Real.pi * Real.cos (θ₂ - θ₁)) := by
          apply intervalIntegral.integral_congr
          intro θ₂ hθ₂
          dsimp only
          rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) * Real.cos (θ₂ - θ₃)) = (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) * ((4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃))) by funext θ₃; ring]
          rw [intervalIntegral.integral_const_mul ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂)) (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃))]
          rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃)) = (fun θ₃ => (4 * (Real.sin ((θ₃ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₁) / 2)) ^ 2) * Real.cos (θ₃ - θ₂)) by funext θ₃; rw [show (θ₁ - θ₃) / 2 = -((θ₃ - θ₁) / 2) by ring]; rw [show (θ₂ - θ₃) / 2 = -((θ₃ - θ₂) / 2) by ring]; rw [show θ₂ - θ₃ = -(θ₃ - θ₂) by ring]; simp only [Real.sin_neg, Real.cos_neg, neg_sq]; ring]
          rw [suN_two_factor_cos_weighted θ₂ θ₁]
    _ = 0 := by
          rw [show (fun θ₂ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) * (-4 * Real.pi - 4 * Real.pi * Real.cos (θ₂ - θ₁))) = (fun θ₂ => (-4 * Real.pi) * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂)) + (-4 * Real.pi) * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) * Real.cos (θ₂ - θ₁))) by funext θ₂; ring]
          rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ₂ => (-4 * Real.pi) * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))) (g := fun θ₂ => (-4 * Real.pi) * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) * Real.cos (θ₂ - θ₁))) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₂ : ℝ => (-4 * Real.pi) * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₂ : ℝ => (-4 * Real.pi) * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) * Real.cos (θ₂ - θ₁))) (by fun_prop) 0 (2 * Real.pi))]
          rw [intervalIntegral.integral_const_mul (-4 * Real.pi) (fun θ₂ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))]
          rw [show (fun θ₂ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂)) = (fun θ₂ => (4 * (Real.sin ((θ₂ - θ₁) / 2)) ^ 2) * Real.cos (θ₂ - θ₁)) by funext θ₂; rw [show (θ₁ - θ₂) / 2 = -((θ₂ - θ₁) / 2) by ring]; rw [show θ₁ - θ₂ = -(θ₂ - θ₁) by ring]; simp only [Real.sin_neg, Real.cos_neg, neg_sq]]
          rw [suN_inner_cos_mul θ₁]
          rw [intervalIntegral.integral_const_mul (-4 * Real.pi) (fun θ₂ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) * Real.cos (θ₂ - θ₁))]
          rw [show (fun θ₂ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) * Real.cos (θ₂ - θ₁)) = (fun θ₂ => (4 * (Real.sin ((θ₂ - θ₁) / 2)) ^ 2) * (Real.cos (θ₂ - θ₁)) ^ 2) by funext θ₂; rw [show (θ₁ - θ₂) / 2 = -((θ₂ - θ₁) / 2) by ring]; rw [show θ₁ - θ₂ = -(θ₂ - θ₁) by ring]; rw [show θ₂ - θ₁ = -(θ₁ - θ₂) by ring]; simp only [Real.sin_neg, Real.cos_neg, neg_sq]; ring]
          rw [suN_inner_cos_sq_mul θ₁]
          ring


/-- **The SU(4) cos-weighted θ₁-moment** — `∫ θ₂ ∫ θ₃ ∫ θ₄ F·cos(θ₁−θ₂) = −48π³`, via `suN_three_factor_normalization` inner + the θ₂-level sin²·cos/sin²·cos²/sin²·cos³ seeds. The seed for the su5 θ₁-level sum. -/
theorem su4_weyl_normalization_with_cos_theta1 (θ₁ : ℝ) :
    (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ∫ θ₃ in (0 : ℝ)..(2 * Real.pi), ∫ θ₄ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₄) / 2)) ^ 2) * Real.cos (θ₁ - θ₂)) = -48 * Real.pi ^ 3 := by
  calc
    (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ∫ θ₃ in (0 : ℝ)..(2 * Real.pi), ∫ θ₄ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₄) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))
        = ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) * (16 * Real.pi + 8 * Real.pi * (Real.cos (θ₁ - θ₂) + Real.cos (θ₁ - θ₃) + Real.cos (θ₂ - θ₃))) := by
          apply intervalIntegral.integral_congr
          intro θ₂ hθ₂
          apply intervalIntegral.integral_congr
          intro θ₃ hθ₃
          dsimp only
          rw [show (fun θ₄ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₄) / 2)) ^ 2) * Real.cos (θ₁ - θ₂)) = (fun θ₄ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) * ((4 * (Real.sin ((θ₁ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₄) / 2)) ^ 2))) by funext θ₄; ring]
          rw [intervalIntegral.integral_const_mul ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂)) (fun θ₄ => (4 * (Real.sin ((θ₁ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₄) / 2)) ^ 2))]
          rw [show (fun θ₄ : ℝ => (4 * (Real.sin ((θ₁ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₄) / 2)) ^ 2)) = (fun θ₄ => (4 * (Real.sin ((θ₄ - θ₁) / 2)) ^ 2) * (4 * (Real.sin ((θ₄ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₄ - θ₃) / 2)) ^ 2)) by funext θ₄; rw [show (θ₁ - θ₄) / 2 = -((θ₄ - θ₁) / 2) by ring]; rw [show (θ₂ - θ₄) / 2 = -((θ₄ - θ₂) / 2) by ring]; rw [show (θ₃ - θ₄) / 2 = -((θ₄ - θ₃) / 2) by ring]; simp only [Real.sin_neg, neg_sq]]
          rw [suN_three_factor_normalization θ₁ θ₂ θ₃]
    _ = -48 * Real.pi ^ 3 := by
      calc
        (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) * (16 * Real.pi + 8 * Real.pi * (Real.cos (θ₁ - θ₂) + Real.cos (θ₁ - θ₃) + Real.cos (θ₂ - θ₃))))
            = ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), 64 * Real.pi ^ 2 * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂)) + 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 2 * (8 * Real.pi + 4 * Real.pi * Real.cos (θ₁ - θ₂))) := by
              apply intervalIntegral.integral_congr
              intro θ₂ hθ₂
              dsimp only
              rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) * (16 * Real.pi + 8 * Real.pi * (Real.cos (θ₁ - θ₂) + Real.cos (θ₁ - θ₃) + Real.cos (θ₂ - θ₃)))) = (fun θ₃ => 16 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂)) + 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) * Real.cos (θ₁ - θ₂)) + 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) * Real.cos (θ₁ - θ₃)) + 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) * Real.cos (θ₂ - θ₃))) by funext θ₃; ring]
              rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ₃ => 16 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂)) + 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) * Real.cos (θ₁ - θ₂)) + 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) * Real.cos (θ₁ - θ₃))) (g := fun θ₃ => 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) * Real.cos (θ₂ - θ₃))) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₃ : ℝ => 16 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂)) + 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) * Real.cos (θ₁ - θ₂)) + 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) * Real.cos (θ₁ - θ₃))) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₃ : ℝ => 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) * Real.cos (θ₂ - θ₃))) (by fun_prop) 0 (2 * Real.pi))]
              rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ₃ => 16 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂)) + 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) * Real.cos (θ₁ - θ₂))) (g := fun θ₃ => 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) * Real.cos (θ₁ - θ₃))) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₃ : ℝ => 16 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂)) + 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) * Real.cos (θ₁ - θ₂))) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₃ : ℝ => 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) * Real.cos (θ₁ - θ₃))) (by fun_prop) 0 (2 * Real.pi))]
              rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ₃ => 16 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))) (g := fun θ₃ => 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) * Real.cos (θ₁ - θ₂))) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₃ : ℝ => 16 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₃ : ℝ => 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) * Real.cos (θ₁ - θ₂))) (by fun_prop) 0 (2 * Real.pi))]
              rw [intervalIntegral.integral_const_mul (16 * Real.pi) (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))]
              rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂)) = (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) * ((4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2))) by funext θ₃; ring]
              rw [intervalIntegral.integral_const_mul ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂)) (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2))]
              rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2)) = (fun θ₃ => (4 * (Real.sin ((θ₃ - θ₁) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₂) / 2)) ^ 2)) by funext θ₃; rw [show (θ₁ - θ₃) / 2 = -((θ₃ - θ₁) / 2) by ring]; rw [show (θ₂ - θ₃) / 2 = -((θ₃ - θ₂) / 2) by ring]; simp only [Real.sin_neg, neg_sq]]
              rw [suN_two_factor_normalization θ₁ θ₂]
              rw [intervalIntegral.integral_const_mul (8 * Real.pi) (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) * Real.cos (θ₁ - θ₂))]
              rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) * Real.cos (θ₁ - θ₂)) = (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 2 * ((4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2))) by funext θ₃; ring]
              rw [intervalIntegral.integral_const_mul ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 2) (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2))]
              rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2)) = (fun θ₃ => (4 * (Real.sin ((θ₃ - θ₁) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₂) / 2)) ^ 2)) by funext θ₃; rw [show (θ₁ - θ₃) / 2 = -((θ₃ - θ₁) / 2) by ring]; rw [show (θ₂ - θ₃) / 2 = -((θ₃ - θ₂) / 2) by ring]; simp only [Real.sin_neg, neg_sq]]
              rw [suN_two_factor_normalization θ₁ θ₂]
              rw [intervalIntegral.integral_const_mul (8 * Real.pi) (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) * Real.cos (θ₁ - θ₃))]
              rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) * Real.cos (θ₁ - θ₃)) = (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) * ((4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃))) by funext θ₃; ring]
              rw [intervalIntegral.integral_const_mul ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂)) (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃))]
              rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃)) = (fun θ₃ => (4 * (Real.sin ((θ₃ - θ₁) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₂) / 2)) ^ 2) * Real.cos (θ₃ - θ₁)) by funext θ₃; rw [show (θ₁ - θ₃) / 2 = -((θ₃ - θ₁) / 2) by ring]; rw [show (θ₂ - θ₃) / 2 = -((θ₃ - θ₂) / 2) by ring]; rw [show θ₁ - θ₃ = -(θ₃ - θ₁) by ring]; simp only [Real.sin_neg, Real.cos_neg, neg_sq]]
              rw [suN_two_factor_cos_weighted θ₁ θ₂]
              rw [intervalIntegral.integral_const_mul (8 * Real.pi) (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) * Real.cos (θ₂ - θ₃))]
              rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) * Real.cos (θ₂ - θ₃)) = (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) * ((4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃))) by funext θ₃; ring]
              rw [intervalIntegral.integral_const_mul ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂)) (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃))]
              rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃)) = (fun θ₃ => (4 * (Real.sin ((θ₃ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₁) / 2)) ^ 2) * Real.cos (θ₃ - θ₂)) by funext θ₃; rw [show (θ₁ - θ₃) / 2 = -((θ₃ - θ₁) / 2) by ring]; rw [show (θ₂ - θ₃) / 2 = -((θ₃ - θ₂) / 2) by ring]; rw [show θ₂ - θ₃ = -(θ₃ - θ₂) by ring]; simp only [Real.sin_neg, Real.cos_neg, neg_sq]; ring]
              rw [suN_two_factor_cos_weighted θ₂ θ₁]
              rw [show Real.cos (θ₂ - θ₁) = Real.cos (θ₁ - θ₂) by rw [show θ₂ - θ₁ = -(θ₁ - θ₂) by ring, Real.cos_neg]]
              ring
        _ = -48 * Real.pi ^ 3 := by
              rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ₂ => 64 * Real.pi ^ 2 * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))) (g := fun θ₂ => 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 2 * (8 * Real.pi + 4 * Real.pi * Real.cos (θ₁ - θ₂)))) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₂ : ℝ => 64 * Real.pi ^ 2 * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₂ : ℝ => 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 2 * (8 * Real.pi + 4 * Real.pi * Real.cos (θ₁ - θ₂)))) (by fun_prop) 0 (2 * Real.pi))]
              rw [intervalIntegral.integral_const_mul (64 * Real.pi ^ 2) (fun θ₂ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))]
              rw [show (fun θ₂ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂)) = (fun θ₂ => (4 * (Real.sin ((θ₂ - θ₁) / 2)) ^ 2) * Real.cos (θ₂ - θ₁)) by funext θ₂; rw [show (θ₁ - θ₂) / 2 = -((θ₂ - θ₁) / 2) by ring]; rw [show θ₁ - θ₂ = -(θ₂ - θ₁) by ring]; simp only [Real.sin_neg, Real.cos_neg, neg_sq]]
              rw [suN_inner_cos_mul θ₁]
              rw [intervalIntegral.integral_const_mul (8 * Real.pi) (fun θ₂ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 2 * (8 * Real.pi + 4 * Real.pi * Real.cos (θ₁ - θ₂)))]
              rw [show (fun θ₂ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 2 * (8 * Real.pi + 4 * Real.pi * Real.cos (θ₁ - θ₂))) = (fun θ₂ => 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 2) + 4 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 3)) by funext θ₂; ring]
              rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ₂ => 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 2)) (g := fun θ₂ => 4 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 3)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₂ : ℝ => 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 2)) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₂ : ℝ => 4 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 3)) (by fun_prop) 0 (2 * Real.pi))]
              rw [intervalIntegral.integral_const_mul (8 * Real.pi) (fun θ₂ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 2)]
              rw [show (fun θ₂ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 2) = (fun θ₂ => (4 * (Real.sin ((θ₂ - θ₁) / 2)) ^ 2) * (Real.cos (θ₂ - θ₁)) ^ 2) by funext θ₂; rw [show (θ₁ - θ₂) / 2 = -((θ₂ - θ₁) / 2) by ring]; rw [show θ₁ - θ₂ = -(θ₂ - θ₁) by ring]; simp only [Real.sin_neg, Real.cos_neg, neg_sq]]
              rw [suN_inner_cos_sq_mul θ₁]
              rw [intervalIntegral.integral_const_mul (4 * Real.pi) (fun θ₂ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 3)]
              rw [show (fun θ₂ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 3) = (fun θ₂ => (4 * (Real.sin ((θ₂ - θ₁) / 2)) ^ 2) * (Real.cos (θ₂ - θ₁)) ^ 3) by funext θ₂; rw [show (θ₁ - θ₂) / 2 = -((θ₂ - θ₁) / 2) by ring]; rw [show θ₁ - θ₂ = -(θ₂ - θ₁) by ring]; simp only [Real.sin_neg, Real.cos_neg, neg_sq]]
              rw [suN_inner_sin_sq_cos_cub_sub θ₁]
              ring


/-- **The two-factor cos²-weighted moment** — `∫₀^{2π} 4·sin²((θ−a)/2)·4·sin²((θ−b)/2)·cos²(θ−a) =
4π + 3π·cos(a−b)`, via the cos²/cos³/cos²·cos/cos³·cos decompositions. The seed for the cos²(θ₁−θ₃) θ₁-moment. -/
theorem suN_two_factor_cos_sq_weighted (a b : ℝ) :
    (∫ θ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ - a) / 2)) ^ 2) * (4 * (Real.sin ((θ - b) / 2)) ^ 2) * (Real.cos (θ - a)) ^ 2) = 4 * Real.pi + 3 * Real.pi * Real.cos (a - b) := by
  rw [show (fun θ : ℝ => (4 * (Real.sin ((θ - a) / 2)) ^ 2) * (4 * (Real.sin ((θ - b) / 2)) ^ 2) * (Real.cos (θ - a)) ^ 2) = (fun θ => 4 * (Real.cos (θ - a)) ^ 2 - 4 * (Real.cos (θ - a)) ^ 3 - 4 * (Real.cos (θ - a)) ^ 2 * Real.cos (θ - b) + 4 * (Real.cos (θ - a)) ^ 3 * Real.cos (θ - b)) by funext θ; rw [Real.sin_sq_eq_half_sub ((θ - a) / 2), Real.sin_sq_eq_half_sub ((θ - b) / 2)]; ring]
  have h1 : (∫ θ in (0 : ℝ)..(2 * Real.pi), 4 * (Real.cos (θ - a)) ^ 2) = 4 * Real.pi := by
    rw [show (fun θ : ℝ => 4 * (Real.cos (θ - a)) ^ 2) = (fun θ => 4 * ((Real.cos (θ - a)) ^ 2)) by funext θ; ring]
    rw [intervalIntegral.integral_const_mul (4 : ℝ) (fun θ => (Real.cos (θ - a)) ^ 2)]
    rw [integral_cos_sub_sq a]
  have h2 : (∫ θ in (0 : ℝ)..(2 * Real.pi), 4 * (Real.cos (θ - a)) ^ 3) = 0 := by
    rw [show (fun θ : ℝ => 4 * (Real.cos (θ - a)) ^ 3) = (fun θ => 4 * ((Real.cos (θ - a)) ^ 3)) by funext θ; ring]
    rw [intervalIntegral.integral_const_mul (4 : ℝ) (fun θ => (Real.cos (θ - a)) ^ 3)]
    rw [suN_inner_cos_cub_sub a]
    norm_num
  have h3 : (∫ θ in (0 : ℝ)..(2 * Real.pi), 4 * (Real.cos (θ - a)) ^ 2 * Real.cos (θ - b)) = 0 := by
    rw [show (fun θ : ℝ => 4 * (Real.cos (θ - a)) ^ 2 * Real.cos (θ - b)) = (fun θ => 2 * Real.cos (θ - b) + 2 * Real.cos (2 * θ - 2 * a) * Real.cos (θ - b)) by funext θ; rw [Real.cos_sq]; ring]
    rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => 2 * Real.cos (θ - b)) (g := fun θ => 2 * Real.cos (2 * θ - 2 * a) * Real.cos (θ - b)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 2 * Real.cos (θ - b)) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 2 * Real.cos (2 * θ - 2 * a) * Real.cos (θ - b)) (by fun_prop) 0 (2 * Real.pi))]
    rw [intervalIntegral.integral_const_mul (2 : ℝ) (fun θ => Real.cos (θ - b))]
    rw [integral_cos_sub_zero b]
    rw [show (fun θ : ℝ => 2 * Real.cos (2 * θ - 2 * a) * Real.cos (θ - b)) = (fun θ => 2 * (Real.cos (2 * θ - 2 * a) * Real.cos (θ - b))) by funext θ; ring]
    rw [intervalIntegral.integral_const_mul (2 : ℝ) (fun θ => Real.cos (2 * θ - 2 * a) * Real.cos (θ - b))]
    rw [show (fun θ : ℝ => Real.cos (2 * θ - 2 * a) * Real.cos (θ - b)) = (fun θ => (1 / 2) * (Real.cos (θ - 2 * a + b) + Real.cos (3 * θ - 2 * a - b))) by funext θ; have hs := Real.cos_sub (2 * θ - 2 * a) (θ - b); have ha := Real.cos_add (2 * θ - 2 * a) (θ - b); rw [show (2 * θ - 2 * a) - (θ - b) = θ - 2 * a + b by ring] at hs; rw [show (2 * θ - 2 * a) + (θ - b) = 3 * θ - 2 * a - b by ring] at ha; rw [hs, ha]; ring_nf]
    rw [intervalIntegral.integral_const_mul (1 / 2 : ℝ) (fun θ => Real.cos (θ - 2 * a + b) + Real.cos (3 * θ - 2 * a - b))]
    rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => Real.cos (θ - 2 * a + b)) (g := fun θ => Real.cos (3 * θ - 2 * a - b)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => Real.cos (θ - 2 * a + b)) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => Real.cos (3 * θ - 2 * a - b)) (by fun_prop) 0 (2 * Real.pi))]
    rw [show (fun θ : ℝ => Real.cos (θ - 2 * a + b)) = (fun θ => Real.cos (θ - (2 * a - b))) by funext θ; ring]
    rw [integral_cos_sub_zero (2 * a - b)]
    rw [show (fun θ : ℝ => Real.cos (3 * θ - 2 * a - b)) = (fun θ => Real.cos (3 * θ - (2 * a + b))) by funext θ; ring]
    rw [integral_cos_three_mul_sub_zero (2 * a + b)]
    norm_num
  have h4 : (∫ θ in (0 : ℝ)..(2 * Real.pi), 4 * (Real.cos (θ - a)) ^ 3 * Real.cos (θ - b)) = 3 * Real.pi * Real.cos (a - b) := by
    rw [show (fun θ : ℝ => 4 * (Real.cos (θ - a)) ^ 3 * Real.cos (θ - b)) = (fun θ => 3 * Real.cos (θ - a) * Real.cos (θ - b) + Real.cos (3 * θ - 3 * a) * Real.cos (θ - b)) by funext θ; have h := Real.cos_three_mul (θ - a); rw [show 3 * (θ - a) = 3 * θ - 3 * a by ring] at h; rw [h]; ring_nf]
    rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => 3 * Real.cos (θ - a) * Real.cos (θ - b)) (g := fun θ => Real.cos (3 * θ - 3 * a) * Real.cos (θ - b)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 3 * Real.cos (θ - a) * Real.cos (θ - b)) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => Real.cos (3 * θ - 3 * a) * Real.cos (θ - b)) (by fun_prop) 0 (2 * Real.pi))]
    rw [show (fun θ : ℝ => 3 * Real.cos (θ - a) * Real.cos (θ - b)) = (fun θ => 3 * (Real.cos (θ - a) * Real.cos (θ - b))) by funext θ; ring]
    rw [intervalIntegral.integral_const_mul (3 : ℝ) (fun θ => Real.cos (θ - a) * Real.cos (θ - b))]
    rw [integral_cos_sub_mul_cos_sub a b]
    rw [show (fun θ : ℝ => Real.cos (3 * θ - 3 * a) * Real.cos (θ - b)) = (fun θ => (1 / 2) * (Real.cos (2 * θ - 3 * a + b) + Real.cos (4 * θ - 3 * a - b))) by funext θ; have hs := Real.cos_sub (3 * θ - 3 * a) (θ - b); have ha := Real.cos_add (3 * θ - 3 * a) (θ - b); rw [show (3 * θ - 3 * a) - (θ - b) = 2 * θ - 3 * a + b by ring] at hs; rw [show (3 * θ - 3 * a) + (θ - b) = 4 * θ - 3 * a - b by ring] at ha; rw [hs, ha]; ring_nf]
    rw [intervalIntegral.integral_const_mul (1 / 2 : ℝ) (fun θ => Real.cos (2 * θ - 3 * a + b) + Real.cos (4 * θ - 3 * a - b))]
    rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => Real.cos (2 * θ - 3 * a + b)) (g := fun θ => Real.cos (4 * θ - 3 * a - b)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => Real.cos (2 * θ - 3 * a + b)) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => Real.cos (4 * θ - 3 * a - b)) (by fun_prop) 0 (2 * Real.pi))]
    rw [show (fun θ : ℝ => Real.cos (2 * θ - 3 * a + b)) = (fun θ => Real.cos (2 * θ - (3 * a - b))) by funext θ; ring]
    rw [integral_cos_two_mul_sub_zero (3 * a - b)]
    rw [show (fun θ : ℝ => Real.cos (4 * θ - 3 * a - b)) = (fun θ => Real.cos (4 * θ - (3 * a + b))) by funext θ; ring]
    rw [integral_cos_four_mul_sub_zero (3 * a + b)]
    ring
  rw [show (fun θ : ℝ => 4 * (Real.cos (θ - a)) ^ 2 - 4 * (Real.cos (θ - a)) ^ 3 - 4 * (Real.cos (θ - a)) ^ 2 * Real.cos (θ - b) + 4 * (Real.cos (θ - a)) ^ 3 * Real.cos (θ - b)) = (fun θ => (4 * (Real.cos (θ - a)) ^ 2 + 4 * (Real.cos (θ - a)) ^ 3 * Real.cos (θ - b)) - (4 * (Real.cos (θ - a)) ^ 3 + 4 * (Real.cos (θ - a)) ^ 2 * Real.cos (θ - b))) by funext θ; ring]
  rw [intervalIntegral.integral_sub (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => 4 * (Real.cos (θ - a)) ^ 2 + 4 * (Real.cos (θ - a)) ^ 3 * Real.cos (θ - b)) (g := fun θ => 4 * (Real.cos (θ - a)) ^ 3 + 4 * (Real.cos (θ - a)) ^ 2 * Real.cos (θ - b)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 4 * (Real.cos (θ - a)) ^ 2 + 4 * (Real.cos (θ - a)) ^ 3 * Real.cos (θ - b)) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 4 * (Real.cos (θ - a)) ^ 3 + 4 * (Real.cos (θ - a)) ^ 2 * Real.cos (θ - b)) (by fun_prop) 0 (2 * Real.pi))]
  rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => 4 * (Real.cos (θ - a)) ^ 2) (g := fun θ => 4 * (Real.cos (θ - a)) ^ 3 * Real.cos (θ - b)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 4 * (Real.cos (θ - a)) ^ 2) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 4 * (Real.cos (θ - a)) ^ 3 * Real.cos (θ - b)) (by fun_prop) 0 (2 * Real.pi))]
  rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ => 4 * (Real.cos (θ - a)) ^ 3) (g := fun θ => 4 * (Real.cos (θ - a)) ^ 2 * Real.cos (θ - b)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 4 * (Real.cos (θ - a)) ^ 3) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ : ℝ => 4 * (Real.cos (θ - a)) ^ 2 * Real.cos (θ - b)) (by fun_prop) 0 (2 * Real.pi))]
  rw [h1, h2, h3, h4]
  ring


/-- **The cos²(θ₁−θ₃)-weighted θ₁-moment** — `∫ θ₂ ∫ θ₃ F·cos²(θ₁−θ₃) = 10π²`, via `suN_two_factor_cos_sq_weighted` inner + the sin²/sin²·cos moments. The seed for the su4 cos₁₃ θ₁-moment. -/
theorem su3_weyl_normalization_with_cos_sq_13_theta1 (θ₁ : ℝ) :
    (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * (Real.cos (θ₁ - θ₃)) ^ 2) = 10 * Real.pi ^ 2 := by
  calc
    (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * (Real.cos (θ₁ - θ₃)) ^ 2)
        = ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * Real.pi + 3 * Real.pi * Real.cos (θ₁ - θ₂)) := by
          apply intervalIntegral.integral_congr
          intro θ₂ hθ₂
          dsimp only
          rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * (Real.cos (θ₁ - θ₃)) ^ 2) = (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * ((4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * (Real.cos (θ₁ - θ₃)) ^ 2)) by funext θ₃; ring]
          rw [intervalIntegral.integral_const_mul ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2)) (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * (Real.cos (θ₁ - θ₃)) ^ 2)]
          rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * (Real.cos (θ₁ - θ₃)) ^ 2) = (fun θ₃ => (4 * (Real.sin ((θ₃ - θ₁) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₂) / 2)) ^ 2) * (Real.cos (θ₃ - θ₁)) ^ 2) by funext θ₃; rw [show (θ₁ - θ₃) / 2 = -((θ₃ - θ₁) / 2) by ring]; rw [show (θ₂ - θ₃) / 2 = -((θ₃ - θ₂) / 2) by ring]; rw [show θ₁ - θ₃ = -(θ₃ - θ₁) by ring]; simp only [Real.sin_neg, Real.cos_neg, neg_sq]]
          rw [suN_two_factor_cos_sq_weighted θ₁ θ₂]
    _ = 10 * Real.pi ^ 2 := by
          rw [show (fun θ₂ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * Real.pi + 3 * Real.pi * Real.cos (θ₁ - θ₂))) = (fun θ₂ => 4 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2)) + 3 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))) by funext θ₂; ring]
          rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ₂ => 4 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2))) (g := fun θ₂ => 3 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₂ : ℝ => 4 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2))) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₂ : ℝ => 3 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))) (by fun_prop) 0 (2 * Real.pi))]
          rw [intervalIntegral.integral_const_mul (4 * Real.pi) (fun θ₂ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2))]
          rw [show (fun θ₂ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2)) = (fun θ₂ => (4 * (Real.sin ((θ₂ - θ₁) / 2)) ^ 2)) by funext θ₂; rw [show (θ₁ - θ₂) / 2 = -((θ₂ - θ₁) / 2) by ring]; simp only [Real.sin_neg, neg_sq]]
          rw [suN_inner_normalization θ₁]
          rw [intervalIntegral.integral_const_mul (3 * Real.pi) (fun θ₂ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))]
          rw [show (fun θ₂ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂)) = (fun θ₂ => (4 * (Real.sin ((θ₂ - θ₁) / 2)) ^ 2) * Real.cos (θ₂ - θ₁)) by funext θ₂; rw [show (θ₁ - θ₂) / 2 = -((θ₂ - θ₁) / 2) by ring]; rw [show θ₁ - θ₂ = -(θ₂ - θ₁) by ring]; simp only [Real.sin_neg, Real.cos_neg, neg_sq]]
          rw [suN_inner_cos_mul θ₁]
          ring


/-- **The SU(4) cos₁₃-weighted θ₁-moment** — `∫ θ₂ ∫ θ₃ ∫ θ₄ F·cos(θ₁−θ₃) = −48π³`, via `suN_three_factor_normalization` inner + the two-factor cos/cos²/cos·cos-weighted moments. The seed for the su5 θ₁-level sum. -/
theorem su4_weyl_normalization_with_cos_13_theta1 (θ₁ : ℝ) :
    (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ∫ θ₃ in (0 : ℝ)..(2 * Real.pi), ∫ θ₄ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₄) / 2)) ^ 2) * Real.cos (θ₁ - θ₃)) = -48 * Real.pi ^ 3 := by
  calc
    (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ∫ θ₃ in (0 : ℝ)..(2 * Real.pi), ∫ θ₄ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₄) / 2)) ^ 2) * Real.cos (θ₁ - θ₃))
        = ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃) * (16 * Real.pi + 8 * Real.pi * (Real.cos (θ₁ - θ₂) + Real.cos (θ₁ - θ₃) + Real.cos (θ₂ - θ₃))) := by
          apply intervalIntegral.integral_congr
          intro θ₂ hθ₂
          apply intervalIntegral.integral_congr
          intro θ₃ hθ₃
          dsimp only
          rw [show (fun θ₄ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₄) / 2)) ^ 2) * Real.cos (θ₁ - θ₃)) = (fun θ₄ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃) * ((4 * (Real.sin ((θ₁ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₄) / 2)) ^ 2))) by funext θ₄; ring]
          rw [intervalIntegral.integral_const_mul ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃)) (fun θ₄ => (4 * (Real.sin ((θ₁ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₄) / 2)) ^ 2))]
          rw [show (fun θ₄ : ℝ => (4 * (Real.sin ((θ₁ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₄) / 2)) ^ 2)) = (fun θ₄ => (4 * (Real.sin ((θ₄ - θ₁) / 2)) ^ 2) * (4 * (Real.sin ((θ₄ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₄ - θ₃) / 2)) ^ 2)) by funext θ₄; rw [show (θ₁ - θ₄) / 2 = -((θ₄ - θ₁) / 2) by ring]; rw [show (θ₂ - θ₄) / 2 = -((θ₄ - θ₂) / 2) by ring]; rw [show (θ₃ - θ₄) / 2 = -((θ₄ - θ₃) / 2) by ring]; simp only [Real.sin_neg, neg_sq]]
          rw [suN_three_factor_normalization θ₁ θ₂ θ₃]
    _ = -48 * Real.pi ^ 3 := by
      calc
        (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃) * (16 * Real.pi + 8 * Real.pi * (Real.cos (θ₁ - θ₂) + Real.cos (θ₁ - θ₃) + Real.cos (θ₂ - θ₃))))
            = ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (-16 * Real.pi ^ 2 - 40 * Real.pi ^ 2 * Real.cos (θ₁ - θ₂) - 32 * Real.pi ^ 2 * (Real.cos (θ₁ - θ₂)) ^ 2 + 8 * Real.pi ^ 2 * Real.cos (2 * θ₁ - 2 * θ₂)) := by
              apply intervalIntegral.integral_congr
              intro θ₂ hθ₂
              dsimp only
              rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃) * (16 * Real.pi + 8 * Real.pi * (Real.cos (θ₁ - θ₂) + Real.cos (θ₁ - θ₃) + Real.cos (θ₂ - θ₃)))) = (fun θ₃ => 16 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃)) + 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃) * Real.cos (θ₁ - θ₂)) + 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃) * Real.cos (θ₁ - θ₃)) + 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃) * Real.cos (θ₂ - θ₃))) by funext θ₃; ring]
              rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ₃ => 16 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃)) + 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃) * Real.cos (θ₁ - θ₂)) + 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃) * Real.cos (θ₁ - θ₃))) (g := fun θ₃ => 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃) * Real.cos (θ₂ - θ₃))) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₃ : ℝ => 16 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃)) + 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃) * Real.cos (θ₁ - θ₂)) + 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃) * Real.cos (θ₁ - θ₃))) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₃ : ℝ => 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃) * Real.cos (θ₂ - θ₃))) (by fun_prop) 0 (2 * Real.pi))]
              rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ₃ => 16 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃)) + 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃) * Real.cos (θ₁ - θ₂))) (g := fun θ₃ => 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃) * Real.cos (θ₁ - θ₃))) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₃ : ℝ => 16 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃)) + 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃) * Real.cos (θ₁ - θ₂))) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₃ : ℝ => 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃) * Real.cos (θ₁ - θ₃))) (by fun_prop) 0 (2 * Real.pi))]
              rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ₃ => 16 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃))) (g := fun θ₃ => 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃) * Real.cos (θ₁ - θ₂))) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₃ : ℝ => 16 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃))) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₃ : ℝ => 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃) * Real.cos (θ₁ - θ₂))) (by fun_prop) 0 (2 * Real.pi))]
              rw [intervalIntegral.integral_const_mul (16 * Real.pi) (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃))]
              rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃)) = (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * ((4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃))) by funext θ₃; ring]
              rw [intervalIntegral.integral_const_mul ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2)) (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃))]
              rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃)) = (fun θ₃ => (4 * (Real.sin ((θ₃ - θ₁) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₂) / 2)) ^ 2) * Real.cos (θ₃ - θ₁)) by funext θ₃; rw [show (θ₁ - θ₃) / 2 = -((θ₃ - θ₁) / 2) by ring]; rw [show (θ₂ - θ₃) / 2 = -((θ₃ - θ₂) / 2) by ring]; rw [show θ₁ - θ₃ = -(θ₃ - θ₁) by ring]; simp only [Real.sin_neg, Real.cos_neg, neg_sq]]
              rw [suN_two_factor_cos_weighted θ₁ θ₂]
              rw [intervalIntegral.integral_const_mul (8 * Real.pi) (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃) * Real.cos (θ₁ - θ₂))]
              rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃) * Real.cos (θ₁ - θ₂)) = (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) * ((4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃))) by funext θ₃; ring]
              rw [intervalIntegral.integral_const_mul ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂)) (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃))]
              rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃)) = (fun θ₃ => (4 * (Real.sin ((θ₃ - θ₁) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₂) / 2)) ^ 2) * Real.cos (θ₃ - θ₁)) by funext θ₃; rw [show (θ₁ - θ₃) / 2 = -((θ₃ - θ₁) / 2) by ring]; rw [show (θ₂ - θ₃) / 2 = -((θ₃ - θ₂) / 2) by ring]; rw [show θ₁ - θ₃ = -(θ₃ - θ₁) by ring]; simp only [Real.sin_neg, Real.cos_neg, neg_sq]]
              rw [suN_two_factor_cos_weighted θ₁ θ₂]
              rw [intervalIntegral.integral_const_mul (8 * Real.pi) (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃) * Real.cos (θ₁ - θ₃))]
              rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃) * Real.cos (θ₁ - θ₃)) = (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * ((4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * (Real.cos (θ₁ - θ₃)) ^ 2)) by funext θ₃; ring]
              rw [intervalIntegral.integral_const_mul ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2)) (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * (Real.cos (θ₁ - θ₃)) ^ 2)]
              rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * (Real.cos (θ₁ - θ₃)) ^ 2) = (fun θ₃ => (4 * (Real.sin ((θ₃ - θ₁) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₂) / 2)) ^ 2) * (Real.cos (θ₃ - θ₁)) ^ 2) by funext θ₃; rw [show (θ₁ - θ₃) / 2 = -((θ₃ - θ₁) / 2) by ring]; rw [show (θ₂ - θ₃) / 2 = -((θ₃ - θ₂) / 2) by ring]; rw [show θ₁ - θ₃ = -(θ₃ - θ₁) by ring]; simp only [Real.sin_neg, Real.cos_neg, neg_sq]]
              rw [suN_two_factor_cos_sq_weighted θ₁ θ₂]
              rw [intervalIntegral.integral_const_mul (8 * Real.pi) (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃) * Real.cos (θ₂ - θ₃))]
              rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃) * Real.cos (θ₂ - θ₃)) = (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * ((4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃) * Real.cos (θ₂ - θ₃))) by funext θ₃; ring]
              rw [intervalIntegral.integral_const_mul ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2)) (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃) * Real.cos (θ₂ - θ₃))]
              rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₁ - θ₃) * Real.cos (θ₂ - θ₃)) = (fun θ₃ => (4 * (Real.sin ((θ₃ - θ₁) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₂) / 2)) ^ 2) * Real.cos (θ₃ - θ₁) * Real.cos (θ₃ - θ₂)) by funext θ₃; rw [show (θ₁ - θ₃) / 2 = -((θ₃ - θ₁) / 2) by ring]; rw [show (θ₂ - θ₃) / 2 = -((θ₃ - θ₂) / 2) by ring]; rw [show θ₁ - θ₃ = -(θ₃ - θ₁) by ring]; rw [show θ₂ - θ₃ = -(θ₃ - θ₂) by ring]; simp only [Real.sin_neg, Real.cos_neg, neg_sq]]
              rw [suN_two_factor_cos_cos_weighted θ₁ θ₂]
              ring
        _ = -48 * Real.pi ^ 3 := by
              rw [show (fun θ₂ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (-16 * Real.pi ^ 2 - 40 * Real.pi ^ 2 * Real.cos (θ₁ - θ₂) - 32 * Real.pi ^ 2 * (Real.cos (θ₁ - θ₂)) ^ 2 + 8 * Real.pi ^ 2 * Real.cos (2 * θ₁ - 2 * θ₂))) = (fun θ₂ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (-16 * Real.pi ^ 2 - 40 * Real.pi ^ 2 * Real.cos (θ₁ - θ₂)) + (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (-32 * Real.pi ^ 2 * (Real.cos (θ₁ - θ₂)) ^ 2 + 8 * Real.pi ^ 2 * Real.cos (2 * θ₁ - 2 * θ₂))) by funext θ₂; ring]
              rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ₂ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (-16 * Real.pi ^ 2 - 40 * Real.pi ^ 2 * Real.cos (θ₁ - θ₂))) (g := fun θ₂ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (-32 * Real.pi ^ 2 * (Real.cos (θ₁ - θ₂)) ^ 2 + 8 * Real.pi ^ 2 * Real.cos (2 * θ₁ - 2 * θ₂))) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₂ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (-16 * Real.pi ^ 2 - 40 * Real.pi ^ 2 * Real.cos (θ₁ - θ₂))) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₂ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (-32 * Real.pi ^ 2 * (Real.cos (θ₁ - θ₂)) ^ 2 + 8 * Real.pi ^ 2 * Real.cos (2 * θ₁ - 2 * θ₂))) (by fun_prop) 0 (2 * Real.pi))]
              rw [show (fun θ₂ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (-16 * Real.pi ^ 2 - 40 * Real.pi ^ 2 * Real.cos (θ₁ - θ₂))) = (fun θ₂ => (-16 * Real.pi ^ 2) * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2)) + (-40 * Real.pi ^ 2) * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))) by funext θ₂; ring]
              rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ₂ => (-16 * Real.pi ^ 2) * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2))) (g := fun θ₂ => (-40 * Real.pi ^ 2) * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₂ : ℝ => (-16 * Real.pi ^ 2) * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2))) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₂ : ℝ => (-40 * Real.pi ^ 2) * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))) (by fun_prop) 0 (2 * Real.pi))]
              rw [intervalIntegral.integral_const_mul (-16 * Real.pi ^ 2) (fun θ₂ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2))]
              rw [show (fun θ₂ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2)) = (fun θ₂ => (4 * (Real.sin ((θ₂ - θ₁) / 2)) ^ 2)) by funext θ₂; rw [show (θ₁ - θ₂) / 2 = -((θ₂ - θ₁) / 2) by ring]; simp only [Real.sin_neg, neg_sq]]
              rw [suN_inner_normalization θ₁]
              rw [intervalIntegral.integral_const_mul (-40 * Real.pi ^ 2) (fun θ₂ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))]
              rw [show (fun θ₂ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂)) = (fun θ₂ => (4 * (Real.sin ((θ₂ - θ₁) / 2)) ^ 2) * Real.cos (θ₂ - θ₁)) by funext θ₂; rw [show (θ₁ - θ₂) / 2 = -((θ₂ - θ₁) / 2) by ring]; rw [show θ₁ - θ₂ = -(θ₂ - θ₁) by ring]; simp only [Real.sin_neg, Real.cos_neg, neg_sq]]
              rw [suN_inner_cos_mul θ₁]
              rw [show (fun θ₂ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (-32 * Real.pi ^ 2 * (Real.cos (θ₁ - θ₂)) ^ 2 + 8 * Real.pi ^ 2 * Real.cos (2 * θ₁ - 2 * θ₂))) = (fun θ₂ => (-32 * Real.pi ^ 2) * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 2) + (8 * Real.pi ^ 2) * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (2 * θ₁ - 2 * θ₂))) by funext θ₂; ring]
              rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ₂ => (-32 * Real.pi ^ 2) * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 2)) (g := fun θ₂ => (8 * Real.pi ^ 2) * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (2 * θ₁ - 2 * θ₂))) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₂ : ℝ => (-32 * Real.pi ^ 2) * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 2)) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₂ : ℝ => (8 * Real.pi ^ 2) * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (2 * θ₁ - 2 * θ₂))) (by fun_prop) 0 (2 * Real.pi))]
              rw [intervalIntegral.integral_const_mul (-32 * Real.pi ^ 2) (fun θ₂ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 2)]
              rw [show (fun θ₂ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 2) = (fun θ₂ => (4 * (Real.sin ((θ₂ - θ₁) / 2)) ^ 2) * (Real.cos (θ₂ - θ₁)) ^ 2) by funext θ₂; rw [show (θ₁ - θ₂) / 2 = -((θ₂ - θ₁) / 2) by ring]; rw [show θ₁ - θ₂ = -(θ₂ - θ₁) by ring]; simp only [Real.sin_neg, Real.cos_neg, neg_sq]]
              rw [suN_inner_cos_sq_mul θ₁]
              rw [intervalIntegral.integral_const_mul (8 * Real.pi ^ 2) (fun θ₂ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (2 * θ₁ - 2 * θ₂))]
              rw [show (fun θ₂ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (2 * θ₁ - 2 * θ₂)) = (fun θ₂ => (4 * (Real.sin ((θ₂ - θ₁) / 2)) ^ 2) * Real.cos (2 * θ₂ - 2 * θ₁)) by funext θ₂; rw [show (θ₁ - θ₂) / 2 = -((θ₂ - θ₁) / 2) by ring]; rw [show 2 * θ₁ - 2 * θ₂ = -(2 * θ₂ - 2 * θ₁) by ring]; simp only [Real.sin_neg, Real.cos_neg, neg_sq]]
              rw [suN_inner_cos_two_mul θ₁]
              ring


/-- **The cos²(θ₂−θ₃)-weighted θ₁-moment** — `∫ θ₂ ∫ θ₃ F·cos²(θ₂−θ₃) = 10π²`, via `suN_two_factor_cos_sq_weighted` inner + the sin²/sin²·cos moments. The seed for the su4 cos₂₃ θ₁-moment. -/
theorem su4_weyl_normalization_with_cos_23_theta1 (θ₁ : ℝ) :
    (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ∫ θ₃ in (0 : ℝ)..(2 * Real.pi), ∫ θ₄ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₄) / 2)) ^ 2) * Real.cos (θ₂ - θ₃)) = -48 * Real.pi ^ 3 := by
  calc
    (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ∫ θ₃ in (0 : ℝ)..(2 * Real.pi), ∫ θ₄ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₄) / 2)) ^ 2) * Real.cos (θ₂ - θ₃))
        = ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃) * (16 * Real.pi + 8 * Real.pi * (Real.cos (θ₁ - θ₂) + Real.cos (θ₁ - θ₃) + Real.cos (θ₂ - θ₃))) := by
          apply intervalIntegral.integral_congr
          intro θ₂ hθ₂
          apply intervalIntegral.integral_congr
          intro θ₃ hθ₃
          dsimp only
          rw [show (fun θ₄ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₄) / 2)) ^ 2) * Real.cos (θ₂ - θ₃)) = (fun θ₄ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃) * ((4 * (Real.sin ((θ₁ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₄) / 2)) ^ 2))) by funext θ₄; ring]
          rw [intervalIntegral.integral_const_mul ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃)) (fun θ₄ => (4 * (Real.sin ((θ₁ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₄) / 2)) ^ 2))]
          rw [show (fun θ₄ : ℝ => (4 * (Real.sin ((θ₁ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₄) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₄) / 2)) ^ 2)) = (fun θ₄ => (4 * (Real.sin ((θ₄ - θ₁) / 2)) ^ 2) * (4 * (Real.sin ((θ₄ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₄ - θ₃) / 2)) ^ 2)) by funext θ₄; rw [show (θ₁ - θ₄) / 2 = -((θ₄ - θ₁) / 2) by ring]; rw [show (θ₂ - θ₄) / 2 = -((θ₄ - θ₂) / 2) by ring]; rw [show (θ₃ - θ₄) / 2 = -((θ₄ - θ₃) / 2) by ring]; simp only [Real.sin_neg, neg_sq]]
          rw [suN_three_factor_normalization θ₁ θ₂ θ₃]
    _ = -48 * Real.pi ^ 3 := by
      calc
        (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃) * (16 * Real.pi + 8 * Real.pi * (Real.cos (θ₁ - θ₂) + Real.cos (θ₁ - θ₃) + Real.cos (θ₂ - θ₃))))
            = ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (-16 * Real.pi ^ 2 - 40 * Real.pi ^ 2 * Real.cos (θ₁ - θ₂) - 32 * Real.pi ^ 2 * (Real.cos (θ₁ - θ₂)) ^ 2 + 8 * Real.pi ^ 2 * Real.cos (2 * θ₁ - 2 * θ₂)) := by
              apply intervalIntegral.integral_congr
              intro θ₂ hθ₂
              dsimp only
              rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃) * (16 * Real.pi + 8 * Real.pi * (Real.cos (θ₁ - θ₂) + Real.cos (θ₁ - θ₃) + Real.cos (θ₂ - θ₃)))) = (fun θ₃ => 16 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃)) + 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃) * Real.cos (θ₁ - θ₂)) + 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃) * Real.cos (θ₁ - θ₃)) + 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * (Real.cos (θ₂ - θ₃)) ^ 2)) by funext θ₃; ring]
              rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ₃ => 16 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃)) + 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃) * Real.cos (θ₁ - θ₂)) + 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃) * Real.cos (θ₁ - θ₃))) (g := fun θ₃ => 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * (Real.cos (θ₂ - θ₃)) ^ 2)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₃ : ℝ => 16 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃)) + 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃) * Real.cos (θ₁ - θ₂)) + 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃) * Real.cos (θ₁ - θ₃))) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₃ : ℝ => 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * (Real.cos (θ₂ - θ₃)) ^ 2)) (by fun_prop) 0 (2 * Real.pi))]
              rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ₃ => 16 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃)) + 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃) * Real.cos (θ₁ - θ₂))) (g := fun θ₃ => 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃) * Real.cos (θ₁ - θ₃))) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₃ : ℝ => 16 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃)) + 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃) * Real.cos (θ₁ - θ₂))) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₃ : ℝ => 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃) * Real.cos (θ₁ - θ₃))) (by fun_prop) 0 (2 * Real.pi))]
              rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ₃ => 16 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃))) (g := fun θ₃ => 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃) * Real.cos (θ₁ - θ₂))) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₃ : ℝ => 16 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃))) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₃ : ℝ => 8 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃) * Real.cos (θ₁ - θ₂))) (by fun_prop) 0 (2 * Real.pi))]
              rw [intervalIntegral.integral_const_mul (16 * Real.pi) (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃))]
              rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃)) = (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * ((4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃))) by funext θ₃; ring]
              rw [intervalIntegral.integral_const_mul ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2)) (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃))]
              rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃)) = (fun θ₃ => (4 * (Real.sin ((θ₃ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₁) / 2)) ^ 2) * Real.cos (θ₃ - θ₂)) by funext θ₃; rw [show (θ₁ - θ₃) / 2 = -((θ₃ - θ₁) / 2) by ring]; rw [show (θ₂ - θ₃) / 2 = -((θ₃ - θ₂) / 2) by ring]; rw [show θ₂ - θ₃ = -(θ₃ - θ₂) by ring]; simp only [Real.sin_neg, Real.cos_neg, neg_sq]; ring]
              rw [suN_two_factor_cos_weighted θ₂ θ₁]
              rw [intervalIntegral.integral_const_mul (8 * Real.pi) (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃) * Real.cos (θ₁ - θ₂))]
              rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃) * Real.cos (θ₁ - θ₂)) = (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂) * ((4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃))) by funext θ₃; ring]
              rw [intervalIntegral.integral_const_mul ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂)) (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃))]
              rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃)) = (fun θ₃ => (4 * (Real.sin ((θ₃ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₁) / 2)) ^ 2) * Real.cos (θ₃ - θ₂)) by funext θ₃; rw [show (θ₁ - θ₃) / 2 = -((θ₃ - θ₁) / 2) by ring]; rw [show (θ₂ - θ₃) / 2 = -((θ₃ - θ₂) / 2) by ring]; rw [show θ₂ - θ₃ = -(θ₃ - θ₂) by ring]; simp only [Real.sin_neg, Real.cos_neg, neg_sq]; ring]
              rw [suN_two_factor_cos_weighted θ₂ θ₁]
              rw [intervalIntegral.integral_const_mul (8 * Real.pi) (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃) * Real.cos (θ₁ - θ₃))]
              rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃) * Real.cos (θ₁ - θ₃)) = (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * ((4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃) * Real.cos (θ₁ - θ₃))) by funext θ₃; ring]
              rw [intervalIntegral.integral_const_mul ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2)) (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃) * Real.cos (θ₁ - θ₃))]
              rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * Real.cos (θ₂ - θ₃) * Real.cos (θ₁ - θ₃)) = (fun θ₃ => (4 * (Real.sin ((θ₃ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₁) / 2)) ^ 2) * Real.cos (θ₃ - θ₂) * Real.cos (θ₃ - θ₁)) by funext θ₃; rw [show (θ₁ - θ₃) / 2 = -((θ₃ - θ₁) / 2) by ring]; rw [show (θ₂ - θ₃) / 2 = -((θ₃ - θ₂) / 2) by ring]; rw [show θ₂ - θ₃ = -(θ₃ - θ₂) by ring]; rw [show θ₁ - θ₃ = -(θ₃ - θ₁) by ring]; simp only [Real.sin_neg, Real.cos_neg, neg_sq]; ring]
              rw [suN_two_factor_cos_cos_weighted θ₂ θ₁]
              rw [intervalIntegral.integral_const_mul (8 * Real.pi) (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * (Real.cos (θ₂ - θ₃)) ^ 2)]
              rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * (Real.cos (θ₂ - θ₃)) ^ 2) = (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * ((4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * (Real.cos (θ₂ - θ₃)) ^ 2)) by funext θ₃; ring]
              rw [intervalIntegral.integral_const_mul ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2)) (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * (Real.cos (θ₂ - θ₃)) ^ 2)]
              rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * (Real.cos (θ₂ - θ₃)) ^ 2) = (fun θ₃ => (4 * (Real.sin ((θ₃ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₁) / 2)) ^ 2) * (Real.cos (θ₃ - θ₂)) ^ 2) by funext θ₃; rw [show (θ₁ - θ₃) / 2 = -((θ₃ - θ₁) / 2) by ring]; rw [show (θ₂ - θ₃) / 2 = -((θ₃ - θ₂) / 2) by ring]; rw [show θ₂ - θ₃ = -(θ₃ - θ₂) by ring]; simp only [Real.sin_neg, Real.cos_neg, neg_sq]; ring]
              rw [suN_two_factor_cos_sq_weighted θ₂ θ₁]
              rw [show θ₂ - θ₁ = -(θ₁ - θ₂) by ring]
              rw [show 2 * θ₂ - 2 * θ₁ = -(2 * θ₁ - 2 * θ₂) by ring]
              simp only [Real.cos_neg]
              ring
        _ = -48 * Real.pi ^ 3 := by
              rw [show (fun θ₂ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (-16 * Real.pi ^ 2 - 40 * Real.pi ^ 2 * Real.cos (θ₁ - θ₂) - 32 * Real.pi ^ 2 * (Real.cos (θ₁ - θ₂)) ^ 2 + 8 * Real.pi ^ 2 * Real.cos (2 * θ₁ - 2 * θ₂))) = (fun θ₂ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (-16 * Real.pi ^ 2 - 40 * Real.pi ^ 2 * Real.cos (θ₁ - θ₂)) + (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (-32 * Real.pi ^ 2 * (Real.cos (θ₁ - θ₂)) ^ 2 + 8 * Real.pi ^ 2 * Real.cos (2 * θ₁ - 2 * θ₂))) by funext θ₂; ring]
              rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ₂ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (-16 * Real.pi ^ 2 - 40 * Real.pi ^ 2 * Real.cos (θ₁ - θ₂))) (g := fun θ₂ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (-32 * Real.pi ^ 2 * (Real.cos (θ₁ - θ₂)) ^ 2 + 8 * Real.pi ^ 2 * Real.cos (2 * θ₁ - 2 * θ₂))) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₂ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (-16 * Real.pi ^ 2 - 40 * Real.pi ^ 2 * Real.cos (θ₁ - θ₂))) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₂ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (-32 * Real.pi ^ 2 * (Real.cos (θ₁ - θ₂)) ^ 2 + 8 * Real.pi ^ 2 * Real.cos (2 * θ₁ - 2 * θ₂))) (by fun_prop) 0 (2 * Real.pi))]
              rw [show (fun θ₂ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (-16 * Real.pi ^ 2 - 40 * Real.pi ^ 2 * Real.cos (θ₁ - θ₂))) = (fun θ₂ => (-16 * Real.pi ^ 2) * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2)) + (-40 * Real.pi ^ 2) * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))) by funext θ₂; ring]
              rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ₂ => (-16 * Real.pi ^ 2) * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2))) (g := fun θ₂ => (-40 * Real.pi ^ 2) * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₂ : ℝ => (-16 * Real.pi ^ 2) * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2))) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₂ : ℝ => (-40 * Real.pi ^ 2) * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))) (by fun_prop) 0 (2 * Real.pi))]
              rw [intervalIntegral.integral_const_mul (-16 * Real.pi ^ 2) (fun θ₂ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2))]
              rw [show (fun θ₂ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2)) = (fun θ₂ => (4 * (Real.sin ((θ₂ - θ₁) / 2)) ^ 2)) by funext θ₂; rw [show (θ₁ - θ₂) / 2 = -((θ₂ - θ₁) / 2) by ring]; simp only [Real.sin_neg, neg_sq]]
              rw [suN_inner_normalization θ₁]
              rw [intervalIntegral.integral_const_mul (-40 * Real.pi ^ 2) (fun θ₂ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂))]
              rw [show (fun θ₂ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₁ - θ₂)) = (fun θ₂ => (4 * (Real.sin ((θ₂ - θ₁) / 2)) ^ 2) * Real.cos (θ₂ - θ₁)) by funext θ₂; rw [show (θ₁ - θ₂) / 2 = -((θ₂ - θ₁) / 2) by ring]; rw [show θ₁ - θ₂ = -(θ₂ - θ₁) by ring]; simp only [Real.sin_neg, Real.cos_neg, neg_sq]]
              rw [suN_inner_cos_mul θ₁]
              rw [show (fun θ₂ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (-32 * Real.pi ^ 2 * (Real.cos (θ₁ - θ₂)) ^ 2 + 8 * Real.pi ^ 2 * Real.cos (2 * θ₁ - 2 * θ₂))) = (fun θ₂ => (-32 * Real.pi ^ 2) * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 2) + (8 * Real.pi ^ 2) * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (2 * θ₁ - 2 * θ₂))) by funext θ₂; ring]
              rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ₂ => (-32 * Real.pi ^ 2) * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 2)) (g := fun θ₂ => (8 * Real.pi ^ 2) * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (2 * θ₁ - 2 * θ₂))) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₂ : ℝ => (-32 * Real.pi ^ 2) * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 2)) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₂ : ℝ => (8 * Real.pi ^ 2) * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (2 * θ₁ - 2 * θ₂))) (by fun_prop) 0 (2 * Real.pi))]
              rw [intervalIntegral.integral_const_mul (-32 * Real.pi ^ 2) (fun θ₂ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 2)]
              rw [show (fun θ₂ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (Real.cos (θ₁ - θ₂)) ^ 2) = (fun θ₂ => (4 * (Real.sin ((θ₂ - θ₁) / 2)) ^ 2) * (Real.cos (θ₂ - θ₁)) ^ 2) by funext θ₂; rw [show (θ₁ - θ₂) / 2 = -((θ₂ - θ₁) / 2) by ring]; rw [show θ₁ - θ₂ = -(θ₂ - θ₁) by ring]; simp only [Real.sin_neg, Real.cos_neg, neg_sq]]
              rw [suN_inner_cos_sq_mul θ₁]
              rw [intervalIntegral.integral_const_mul (8 * Real.pi ^ 2) (fun θ₂ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (2 * θ₁ - 2 * θ₂))]
              rw [show (fun θ₂ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (2 * θ₁ - 2 * θ₂)) = (fun θ₂ => (4 * (Real.sin ((θ₂ - θ₁) / 2)) ^ 2) * Real.cos (2 * θ₂ - 2 * θ₁)) by funext θ₂; rw [show (θ₁ - θ₂) / 2 = -((θ₂ - θ₁) / 2) by ring]; rw [show 2 * θ₁ - 2 * θ₂ = -(2 * θ₂ - 2 * θ₁) by ring]; simp only [Real.sin_neg, Real.cos_neg, neg_sq]]
              rw [suN_inner_cos_two_mul θ₁]
              ring

theorem su3_weyl_normalization_with_cos_sq_23_theta1 (θ₁ : ℝ) :
    (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * (Real.cos (θ₂ - θ₃)) ^ 2) = 10 * Real.pi ^ 2 := by
  calc
    (∫ θ₂ in (0 : ℝ)..(2 * Real.pi), ∫ θ₃ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * (Real.cos (θ₂ - θ₃)) ^ 2)
        = ∫ θ₂ in (0 : ℝ)..(2 * Real.pi), (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * Real.pi + 3 * Real.pi * Real.cos (θ₂ - θ₁)) := by
          apply intervalIntegral.integral_congr
          intro θ₂ hθ₂
          dsimp only
          rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * (Real.cos (θ₂ - θ₃)) ^ 2) = (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * ((4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * (Real.cos (θ₂ - θ₃)) ^ 2)) by funext θ₃; ring]
          rw [intervalIntegral.integral_const_mul ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2)) (fun θ₃ => (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * (Real.cos (θ₂ - θ₃)) ^ 2)]
          rw [show (fun θ₃ : ℝ => (4 * (Real.sin ((θ₁ - θ₃) / 2)) ^ 2) * (4 * (Real.sin ((θ₂ - θ₃) / 2)) ^ 2) * (Real.cos (θ₂ - θ₃)) ^ 2) = (fun θ₃ => (4 * (Real.sin ((θ₃ - θ₂) / 2)) ^ 2) * (4 * (Real.sin ((θ₃ - θ₁) / 2)) ^ 2) * (Real.cos (θ₃ - θ₂)) ^ 2) by funext θ₃; rw [show (θ₁ - θ₃) / 2 = -((θ₃ - θ₁) / 2) by ring]; rw [show (θ₂ - θ₃) / 2 = -((θ₃ - θ₂) / 2) by ring]; rw [show θ₂ - θ₃ = -(θ₃ - θ₂) by ring]; simp only [Real.sin_neg, Real.cos_neg, neg_sq]; ring]
          rw [suN_two_factor_cos_sq_weighted θ₂ θ₁]
    _ = 10 * Real.pi ^ 2 := by
          rw [show (fun θ₂ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * (4 * Real.pi + 3 * Real.pi * Real.cos (θ₂ - θ₁))) = (fun θ₂ => 4 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2)) + 3 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₂ - θ₁))) by funext θ₂; ring]
          rw [intervalIntegral.integral_add (a := (0 : ℝ)) (b := 2 * Real.pi) (f := fun θ₂ => 4 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2))) (g := fun θ₂ => 3 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₂ - θ₁))) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₂ : ℝ => 4 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2))) (by fun_prop) 0 (2 * Real.pi)) (by exact @Continuous.intervalIntegrable ℝ _ MeasureTheory.volume _ (fun θ₂ : ℝ => 3 * Real.pi * ((4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₂ - θ₁))) (by fun_prop) 0 (2 * Real.pi))]
          rw [intervalIntegral.integral_const_mul (4 * Real.pi) (fun θ₂ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2))]
          rw [show (fun θ₂ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2)) = (fun θ₂ => (4 * (Real.sin ((θ₂ - θ₁) / 2)) ^ 2)) by funext θ₂; rw [show (θ₁ - θ₂) / 2 = -((θ₂ - θ₁) / 2) by ring]; simp only [Real.sin_neg, neg_sq]]
          rw [suN_inner_normalization θ₁]
          rw [intervalIntegral.integral_const_mul (3 * Real.pi) (fun θ₂ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₂ - θ₁))]
          rw [show (fun θ₂ : ℝ => (4 * (Real.sin ((θ₁ - θ₂) / 2)) ^ 2) * Real.cos (θ₂ - θ₁)) = (fun θ₂ => (4 * (Real.sin ((θ₂ - θ₁) / 2)) ^ 2) * Real.cos (θ₂ - θ₁)) by funext θ₂; rw [show (θ₁ - θ₂) / 2 = -((θ₂ - θ₁) / 2) by ring]; simp only [Real.sin_neg, neg_sq]]
          rw [suN_inner_cos_mul θ₁]
          ring

end QM
