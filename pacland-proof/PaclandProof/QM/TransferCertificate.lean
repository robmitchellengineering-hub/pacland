import Mathlib

/-!
Copyright (c) 2026 Rob Mitchell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Rob Mitchell
-/
/-!
# The transfer certificate — `L² ≥ c·L ⟹ gap ≥ c` (v19 §20 / recovered thermal estimate §5)

For a self-adjoint nonnegative `L` with `L² ≥ c·L` (Loewner, `c > 0`), the spectrum of `L` is
contained in `{0} ∪ [c, ∞)`. Applied to `L = I − T` (the normalized transfer operator), the
recovered interacting estimate `(I−T)² ≥ c_G(I−T)` excludes transfer spectrum in `(1−c_G, 1)` and
yields the mass gap `Δ_G ≥ −log(1−c_G)/τ > 0`.

This file kernel-checks the scalar core and the gap-positivity consequence; the operator/matrix lift
is the next rung.
-/

noncomputable section

namespace PaclandProof

/-- **The transfer certificate, scalar core.** If `x² ≥ c·x` with `c ≥ 0`, then `x ≤ 0 ∨ c ≤ x` —
so the spectrum of `L` under `L² ≥ cL` lies in `{0} ∪ [c, ∞)`. -/
theorem certificate_gap_scalar {x c : ℝ} (hc : 0 ≤ c) (h : c * x ≤ x ^ 2) :
    x ≤ 0 ∨ c ≤ x := by
  by_cases hx : 0 < x
  · right
    have hprod : 0 ≤ x * (x - c) := by nlinarith [h]
    have hsub : 0 ≤ x - c := nonneg_of_mul_nonneg_right hprod hx
    nlinarith
  · left
    linarith

/-- **The mass-gap positivity.** For `0 < c < 1`, the certificate's spectral lower bound gives a
positive mass gap: `−log(1−c) > 0`. (This is the recovered `Δ_G ≥ −log(1−c_G)/τ`, with `τ` the
physical time scale absorbed into the normalization.) -/
theorem mass_gap_of_certificate {c : ℝ} (hc0 : 0 < c) (hc1 : c < 1) :
    0 < -Real.log (1 - c) := by
  have h1cpos : 0 < 1 - c := by nlinarith [hc1]
  have h1clt1 : 1 - c < 1 := by nlinarith [hc0]
  nlinarith [Real.log_neg h1cpos h1clt1]

end PaclandProof
