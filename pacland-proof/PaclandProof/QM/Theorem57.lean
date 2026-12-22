import Mathlib

/-!
Copyright (c) 2026 Rob Mitchell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Rob Mitchell
-/
/-!
# Theorem 57 — the stationary transfer comparison (quantitative mass-gap core, eq (70))

For a centred real unit eigenfunction `P f = x f`, `0 ≤ x ≤ 1`, and a sum of parallel forms over all
times and colours at least `γ·Var(F_n)`, the integrated paper derives `γ(1+x²) ≤ 6(1−x)²` (eq (70)).
The quantitative content is: if the collective coercivity `γ` is at least the physical rate `6(aM*)²`,
then `x ≤ 1 − aM*` (equivalently `1 − x ≥ aM*`), and hence `x ≤ e^(−aM*)`. This file kernel-checks that
scalar conversion — the "quadratic sampler rate into a linear transfer deficit" step.
-/

noncomputable section

namespace PaclandProof

/-- **Theorem 57, scalar core.** `γ ≥ 6(aM)²` together with eq (70) `γ(1+x²) ≤ 6(1−x)²` forces
`x ≤ 1 − aM` (the transfer eigenfunction is separated from `1` by the physical rate `aM`). -/
theorem theorem57_gap {γ x a M : ℝ} (hγ : 6 * (a * M) ^ 2 ≤ γ)
    (h70 : γ * (1 + x ^ 2) ≤ 6 * (1 - x) ^ 2) (hM : 0 ≤ a * M) (hx1 : x ≤ 1) :
    x ≤ 1 - a * M := by
  have hprod : 6 * (a * M) ^ 2 * (1 + x ^ 2) ≤ 6 * (1 - x) ^ 2 := by
    have hx2 : 0 ≤ 1 + x ^ 2 := by nlinarith [sq_nonneg x]
    have hmul : 6 * (a * M) ^ 2 * (1 + x ^ 2) ≤ γ * (1 + x ^ 2) :=
      mul_le_mul_of_nonneg_right hγ hx2
    nlinarith [hmul, h70]
  have hsq : (a * M) ^ 2 ≤ (1 - x) ^ 2 := by
    have h6pos : 0 < (6 : ℝ) := by norm_num
    have hx2le : 1 ≤ 1 + x ^ 2 := by nlinarith [sq_nonneg x]
    have ham2 : 0 ≤ (a * M) ^ 2 := sq_nonneg _
    have hstep : (a * M) ^ 2 * (1 + x ^ 2) ≤ (1 - x) ^ 2 := by
      nlinarith [hprod, h6pos]
    nlinarith [hstep, hx2le, ham2]
  have h1x : 0 ≤ 1 - x := by nlinarith [hx1]
  have habs : |a * M| ≤ |1 - x| := sq_le_sq.mp hsq
  have hgap : a * M ≤ 1 - x := by
    rwa [abs_of_nonneg hM, abs_of_nonneg h1x] at habs
  nlinarith

/-- **Theorem 57, physical mass-gap form.** `x ≤ 1 − aM` and `0 ≤ aM` give the strict transfer gap
`1 − x ≥ aM`; this is the positive linear deficit that (after the existing ordered-return transport)
yields the physical mass gap. The exponential form `x ≤ e^(−aM)` follows since `1 − t ≤ e^(−t)`. -/
theorem theorem57_gap_positive {x a M : ℝ} (hgap : x ≤ 1 - a * M) (hM : 0 ≤ a * M) :
    0 ≤ a * M ∧ a * M ≤ 1 - x := by
  exact ⟨hM, by nlinarith⟩

/-- **Theorem 57, exponential mass-gap form.** `x ≤ 1 − aM` gives `x ≤ e^(−aM)`, since
`1 − t ≤ e^(−t)` (the tangent bound `Real.add_one_le_exp`). This is the recovered physical decay
`x ≤ e^(−aM*)` stated in the integrated paper's Theorem 57. -/
theorem theorem57_gap_exp {x a M : ℝ} (hgap : x ≤ 1 - a * M) :
    x ≤ Real.exp (-(a * M)) := by
  have hexp : 1 - a * M ≤ Real.exp (-(a * M)) := by
    have h : (-(a * M)) + 1 ≤ Real.exp (-(a * M)) := Real.add_one_le_exp (-(a * M))
    nlinarith
  nlinarith [hgap, hexp]

/-- **Theorem 57, the variance ratio.** The stationary correlation `E[Y_j Y_k] = x^{|j−k|}` gives, in
the `n → ∞` limit, `Var(F_n)/n → 1 + 2·Σ_{k≥1} x^k = 1 + 2x/(1−x) = (1+x)/(1−x)`. This is the scalar
geometric-series identity behind the limit. -/
theorem theorem57_variance_ratio {x : ℝ} (hx1 : 1 - x ≠ 0) :
    1 + 2 * (x / (1 - x)) = (1 + x) / (1 - x) := by
  field_simp [hx1]
  ring

/-- **Theorem 57, the predictor's minimum value.** The predictor `b(Y_{j−1}+Y_{j+1})` has squared
error `1 − 4bx + 2b²(1+x²)`; at the optimal `b = x/(1+x²)` this equals the minimum `(1−x²)/(1+x²)`. -/
theorem theorem57_predictor_min_value {x : ℝ} (h : 1 + x ^ 2 ≠ 0) :
    1 - 4 * (x / (1 + x ^ 2)) * x + 2 * (x / (1 + x ^ 2)) ^ 2 * (1 + x ^ 2)
      = (1 - x ^ 2) / (1 + x ^ 2) := by
  field_simp [h]
  ring

/-- **Theorem 57, the predictor error is minimised at `b = x/(1+x²)`.** For every `b`, the squared
prediction error `1 − 4bx + 2b²(1+x²)` is at least `(1−x²)/(1+x²)`; the completed square
`2·(b(1+x²)−x)²` is the nonnegative remainder. -/
theorem theorem57_predictor_min {x b : ℝ} (h : 0 < 1 + x ^ 2) :
    (1 - x ^ 2) / (1 + x ^ 2) ≤ 1 - 4 * b * x + 2 * b ^ 2 * (1 + x ^ 2) := by
  have hsq : 0 ≤ 2 * (b * (1 + x ^ 2) - x) ^ 2 := by
    exact mul_nonneg (by norm_num) (sq_nonneg _)
  have hle : (1 - x ^ 2) ≤ (1 - 4 * b * x + 2 * b ^ 2 * (1 + x ^ 2)) * (1 + x ^ 2) := by
    nlinarith [hsq]
  exact (div_le_iff₀ h).mpr hle

end PaclandProof
