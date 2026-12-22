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

end PaclandProof
