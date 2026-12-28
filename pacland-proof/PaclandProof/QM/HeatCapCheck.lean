import Mathlib

/-! Two strictly positive modes test the proposed identification of the
spectral cap with a cap applied after taking a quadratic form.
Take k = 1, t = log 2, C = diag(1,4), f = (1,1).
The first inequality holds and the stronger second bound fails. -/
namespace QM

theorem heat_cap_order_witness :
    let t := Real.log 2
    let b := (1 - Real.exp (-(2 * t))) / 2
    let heat := (1 - Real.exp (-t)) + (1 - Real.exp (-(4 * t)))
    0 < t ∧ b * (min 1 2 + min 4 2) ≤ heat ∧ heat < b * min (1 + 4) (2 * (1 + 1)) := by
  have he (n : ℕ) : Real.exp (-((n : ℝ) * Real.log 2)) = ((2 : ℝ)^n)⁻¹ := by
    rw [Real.exp_neg, Real.exp_nat_mul, Real.exp_log (by norm_num : (0 : ℝ) < 2)]
  have h1 := he 1
  have h2 := he 2
  have h4 := he 4
  norm_num at h1 h2 h4
  refine ⟨Real.log_pos (by norm_num), ?_⟩
  norm_num [h1, h2, h4, min_def]

#print axioms heat_cap_order_witness
/-- For f = lo + hi use the Casimir bound on lo and the norm bound on hi.
The parallelogram identity and positivity absorb cross terms with a factor 2.
No commutation of the comparison form and Casimir is required. -/
theorem heat_cap_comparison {E : Type*} [AddCommGroup E]
    (A : E → ℝ) (pos : ∀ x, 0 ≤ A x)
    (para : ∀ x y, A (x+y) + A (x-y) = 2 * (A x + A y))
    (lo hi : E) (L U b heat : ℝ) (hb : 0 ≤ b)
    (hlo : A lo ≤ L) (hhi : A hi ≤ U) (hheat : b * (L + U) ≤ heat) :
    (b / 2) * A (lo+hi) ≤ heat := by
  have h : A (lo+hi) ≤ 2 * (L + U) := by
    linarith [para lo hi, pos (lo-hi)]
  nlinarith [mul_le_mul_of_nonneg_left h hb]

#print axioms heat_cap_comparison
end QM
