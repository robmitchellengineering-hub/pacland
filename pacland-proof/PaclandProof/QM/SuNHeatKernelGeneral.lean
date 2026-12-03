import Mathlib
import PaclandProof.QM.Bessel

/-!
# The cosine orthogonality — the key input to the general-n Bessel integral

The general-j SU(2) heat-kernel coefficient `c_j = (2j+1)·I_{2j+1}(2β)/β` needs the general-n Bessel
integral `∫₀^π exp(x·cos θ)·cos(nθ) dθ = π·Iₙ(x)`, which in turn needs the cosine orthogonality
`∫₀^π cos(mθ)·cos(nθ) dθ = (π/2)·δ_{mn}`. This file kernel-checks that orthogonality — the `m = n`
case (`π/2`, via `cos² = (1 + cos(2·))`/2) and the `m ≠ n` case (`0`, via the product-to-sum and
`integral_cos_int_of_ne_zero`). The remaining step to the full general-n integral is the term-by-term
integration of the Jacobi–Anger series (summability + dominated convergence).
-/

open Real intervalIntegral
open scoped BigOperators

noncomputable section

namespace QM

/-- `∫₀^π cos(kθ) dθ = 0` for an integer `k ≠ 0` (the antiderivative `sin(kθ)/k` vanishes at `0, π`
because `sin(kπ) = 0`). The natural-number case `integral_cos_of_ne_zero` is this at `k : ℕ`. -/
lemma integral_cos_int_of_ne_zero (k : ℤ) (hk : k ≠ 0) :
    (∫ θ in (0 : ℝ)..Real.pi, Real.cos ((k : ℝ) * θ)) = 0 := by
  have hderiv : ∀ θ : ℝ, HasDerivAt (fun t : ℝ => Real.sin ((k : ℝ) * t) / (k : ℝ)) (Real.cos ((k : ℝ) * θ)) θ := by
    intro θ
    have hsin : HasDerivAt (fun t : ℝ => Real.sin ((k : ℝ) * t)) ((k : ℝ) * Real.cos ((k : ℝ) * θ)) θ := by
      simpa [mul_comm] using (Real.hasDerivAt_sin ((k : ℝ) * θ)).comp θ (hasDerivAt_const_mul (k : ℝ) θ (hasDerivAt_id θ))
    convert hsin.div_const (k : ℝ) using 1
    field_simp [show (k : ℝ) ≠ 0 by exact_mod_cast hk]
  have hcont : ContinuousOn (fun t : ℝ => Real.sin ((k : ℝ) * t) / (k : ℝ)) (Set.Icc (0 : ℝ) Real.pi) := by
    exact (by continuity : Continuous (fun t : ℝ => Real.sin ((k : ℝ) * t) / (k : ℝ))).continuousOn
  rw [intervalIntegral.integral_eq_sub_of_hasDerivAt_of_le (le_of_lt Real.pi_pos) hcont (fun θ hθ => hderiv θ)]
  simp [Real.sin_zero]
  rw [show (k : ℝ) * Real.pi = (k * (1 : ℤ) : ℤ) * Real.pi by norm_num]
  rw [show (k : ℝ) * Real.pi = (k : ℤ) * Real.pi by norm_num]
  have hsinpi : Real.sin ((k : ℤ) * Real.pi) = 0 := Real.sin_int_mul_pi k
  rw [hsinpi]
  field_simp [show (k : ℝ) ≠ 0 by exact_mod_cast hk]

/-- **The cosine orthogonality on `[0, π]`**: `∫₀^π cos(mθ)·cos(nθ) dθ = (π/2)·δ_{mn}` for
`m, n ≥ 1`. The product-to-sum `2·cos(mθ)cos(nθ) = cos((m+n)θ) + cos((m−n)θ)` splits it into two
integer-multiple cosines, each vanishing by `integral_cos_int_of_ne_zero` unless `m = n`. -/
theorem integral_cos_mul_cos (m n : ℕ) (hm : 0 < m) (hn : 0 < n) :
    (∫ θ in (0 : ℝ)..Real.pi, Real.cos ((m : ℝ) * θ) * Real.cos ((n : ℝ) * θ))
      = if m = n then Real.pi / 2 else 0 := by
  by_cases hmn : m = n
  · subst hmn
    rw [if_pos rfl]
    have hsq : (fun θ : ℝ => Real.cos ((m : ℝ) * θ) * Real.cos ((m : ℝ) * θ))
        = fun θ : ℝ => (1 + Real.cos ((2 * m : ℕ) * θ)) / 2 := by
      funext θ
      rw [Real.cos_sq]
      rw [show (2 : ℝ) * ((m : ℝ) * θ) = ((2 * m : ℕ) : ℝ) * θ by norm_num]
    rw [intervalIntegral.integral_congr hsq]
    rw [intervalIntegral.integral_div]
    rw [intervalIntegral.integral_add]
    · rw [intervalIntegral.integral_const]
      have hc : ∫ θ in (0 : ℝ)..Real.pi, Real.cos (((2 * m : ℕ) : ℝ) * θ) = 0 := by
        exact integral_cos_of_ne_zero (by omega : (2 * m : ℕ) ≠ 0)
      rw [hc]
      norm_num
    · simp [intervalIntegral.intervalIntegrable_const]
  · rw [if_neg hmn]
    -- product-to-sum, then both integer-multiple cosines vanish
    have hprod : (fun θ : ℝ => Real.cos ((m : ℝ) * θ) * Real.cos ((n : ℝ) * θ))
        = fun θ : ℝ => (Real.cos (((m + n : ℕ) : ℝ) * θ) + Real.cos (((m - n : ℤ) : ℝ) * θ)) / 2 := by
      funext θ
      have hcadd := Real.cos_add ((m : ℝ) * θ) ((n : ℝ) * θ)
      have hcsub := Real.cos_sub ((m : ℝ) * θ) ((n : ℝ) * θ)
      -- cos((m+n)θ) + cos((m-n)θ) = 2 cos(mθ)cos(nθ)
      rw [show (m : ℝ) * θ + (n : ℝ) * θ = (((m + n : ℕ) : ℝ) * θ) by norm_num] at hcadd
      rw [show (m : ℝ) * θ - (n : ℝ) * θ = (((m - n : ℤ) : ℝ) * θ) by norm_num] at hcsub
      rw [hcadd, hcsub]
      linarith
    rw [intervalIntegral.integral_congr hprod]
    rw [intervalIntegral.integral_div]
    rw [intervalIntegral.integral_add]
    · have h1 : ∫ θ in (0 : ℝ)..Real.pi, Real.cos (((m + n : ℕ) : ℝ) * θ) = 0 := by
        exact integral_cos_of_ne_zero (by omega : (m + n : ℕ) ≠ 0)
      have h2 : ∫ θ in (0 : ℝ)..Real.pi, Real.cos (((m - n : ℤ) : ℝ) * θ) = 0 := by
        exact integral_cos_int_of_ne_zero (m - n : ℤ) (by omega : (m - n : ℤ) ≠ 0)
      rw [h1, h2]
      norm_num
    · simp [intervalIntegral.intervalIntegrable_const]

end QM
