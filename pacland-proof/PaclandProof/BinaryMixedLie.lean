import Mathlib.Analysis.Real.Sqrt

/-! # H∞ binary mixed-Lie — the Galois-invariant integer sequence

The Hilbert-series arithmetic (proof-spine target 10) rests on one fact: for `α, β = 3 ± 2√2`
(the two roots of `x² − 6x + 1`), the symmetric power sum `αⁿ + βⁿ` is an **integer** for every
`n`. This is the Galois-invariance behind `l_n = (1/n) Σ μ(d)(1 + α^(n/d) + β^(n/d)) ∈ ℤ`.

Kernel-checked here, no `sorry`/`axiom`: `α·β = 1`, `α + β = 6`, `α² = 6α − 1`, and
`αⁿ + βⁿ ∈ ℤ` for all `n` (Lucas recurrence `M₀ = 2, M₁ = 6, M_{n+2} = 6·M_{n+1} − M_n`). -/

noncomputable section
namespace PaclandProof
open Real

/-- `α = 3 + 2√2`. -/
def alpha : ℝ := 3 + 2 * sqrt 2
/-- `β = 3 − 2√2`. -/
def beta : ℝ := 3 - 2 * sqrt 2

/-- `(√2)² = 2`. -/
lemma sqrt2_sq : (sqrt 2 : ℝ) ^ 2 = 2 := by
  rw [sq, Real.mul_self_sqrt (by norm_num : (0 : ℝ) ≤ 2)]

/-- **α · β = 1** — `(3 + 2√2)(3 − 2√2) = 9 − 8 = 1`. -/
lemma alpha_mul_beta : alpha * beta = 1 := by
  unfold alpha beta
  nlinarith [sqrt2_sq]

/-- **α + β = 6**. -/
lemma alpha_add_beta : alpha + beta = 6 := by
  unfold alpha beta
  ring

/-- **α² = 6α − 1** (α is a root of `x² − 6x + 1`). -/
lemma alpha_sq : alpha ^ 2 = 6 * alpha - 1 := by
  unfold alpha
  nlinarith [sqrt2_sq]

/-- `β² = 6β − 1`. -/
lemma beta_sq : beta ^ 2 = 6 * beta - 1 := by
  unfold beta
  nlinarith [sqrt2_sq]

/-- The symmetric power sum `αⁿ + βⁿ` is an integer for every `n`, via the Lucas recurrence
`M₀ = 2, M₁ = 6, M_{n+2} = 6·M_{n+1} − M_n`. -/
lemma symmetric_power_int (n : ℕ) : ∃ m : ℤ, (alpha ^ n + beta ^ n : ℝ) = (m : ℝ) := by
  induction n using Nat.strong_induction_on with
  | h n ih =>
      match n with
      | 0 => exact ⟨2, by norm_num⟩
      | 1 => exact ⟨6, by unfold alpha beta; ring⟩
      | k + 2 =>
          obtain ⟨m1, hm1⟩ := ih (k + 1) (by omega)
          obtain ⟨m0, hm0⟩ := ih k (by omega)
          refine ⟨6 * m1 - m0, ?_⟩
          calc
            (alpha ^ (k + 2) + beta ^ (k + 2) : ℝ)
                = alpha ^ k * alpha ^ 2 + beta ^ k * beta ^ 2 := by ring
            _ = alpha ^ k * (6 * alpha - 1) + beta ^ k * (6 * beta - 1) := by
                  rw [alpha_sq, beta_sq]
            _ = 6 * (alpha ^ (k + 1) + beta ^ (k + 1)) - (alpha ^ k + beta ^ k) := by ring
            _ = 6 * (m1 : ℝ) - (m0 : ℝ) := by rw [hm1, hm0]
            _ = ((6 * m1 - m0 : ℤ) : ℝ) := by norm_num

end PaclandProof
end
