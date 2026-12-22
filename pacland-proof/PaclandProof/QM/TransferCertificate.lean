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

/-- **The transfer certificate, PSD case.** For a nonnegative eigenvalue `0 ≤ x` (the PSD operator
`L ≥ 0`), `x² ≥ c·x` forces `x = 0 ∨ c ≤ x` — i.e. the spectrum of `L` is in `{0} ∪ [c, ∞)`, so the
open interval `(0, c)` is excluded. This is the scalar form of `L² ≥ cL ⟹ gap ≥ c`. -/
theorem certificate_gap_scalar_of_nonneg {x c : ℝ} (hc : 0 < c) (hx0 : 0 ≤ x) (h : c * x ≤ x ^ 2) :
    x = 0 ∨ c ≤ x := by
  rcases certificate_gap_scalar (le_of_lt hc) h with hneg | hpos
  · left
    exact le_antisymm hneg hx0
  · right
    exact hpos

/-- **The transfer spectrum is excluded from `(1−c, 1)`.** For the transfer eigenvalue `μ = 1 − x`
with `x` the `L = I − T` eigenvalue, the PSD certificate `c ≤ x ≤ 1` gives `μ ≤ 1 − c` — the transfer
spectrum cannot lie in the open interval `(1−c, 1)`, separating the vacuum (`μ = 1`, i.e. `x = 0`)
from the excited sector by the gap `c`. -/
theorem certificate_transfer_spectrum_excluded {x c μ : ℝ} (hμ : μ = 1 - x) (hc : 0 < c)
    (hcx : c ≤ x) (hx1 : x ≤ 1) : μ ≤ 1 - c := by
  nlinarith

/-- **The mass-gap positivity.** For `0 < c < 1`, the certificate's spectral lower bound gives a
positive mass gap: `−log(1−c) > 0`. (This is the recovered `Δ_G ≥ −log(1−c_G)/τ`, with `τ` the
physical time scale absorbed into the normalization.) -/
theorem mass_gap_of_certificate {c : ℝ} (hc0 : 0 < c) (hc1 : c < 1) :
    0 < -Real.log (1 - c) := by
  have h1cpos : 0 < 1 - c := by nlinarith [hc1]
  have h1clt1 : 1 - c < 1 := by nlinarith [hc0]
  nlinarith [Real.log_neg h1cpos h1clt1]

/-- **The R12 certificate symbol.** `D² − cD` on `D = I − T` has symbol
`(1−z)(1−c−z) = (1−c) − (2−c)z + z²` — the signed three-return polynomial the Wilson-gap handoff R12
identifies as the exact expression to estimate from (47)/(67)/(68)–(71). -/
theorem certificate_polynomial_factorization {z c : ℝ} :
    (1 - z) * (1 - c - z) = (1 - c) - (2 - c) * z + z ^ 2 := by
  ring

/-- **The certificate excludes `(1−c, 1)`.** If the transfer eigenvalue `z ≤ 1` satisfies
`(1−z)(1−c−z) ≥ 0` (the certificate `D² ≥ cD`), then `z ≤ 1−c` or `z = 1` — the transfer spectrum lies
in `[0, 1−c] ∪ {1}`, matching the existing `spectrum_of_three_readings` conclusion `σ(T) ⊆ Icc 0 q ∪ {1}`
with `q = 1−c`. -/
theorem certificate_polynomial_excludes {z c : ℝ} (hc : 0 ≤ c) (hz1 : z ≤ 1)
    (h : 0 ≤ (1 - z) * (1 - c - z)) : z ≤ 1 - c ∨ z = 1 := by
  by_cases hz : z = 1
  · right
    exact hz
  · left
    have hzlt1 : z < 1 := lt_of_le_of_ne hz1 hz
    have h1zpos : 0 < 1 - z := by nlinarith [hzlt1]
    have h1cz : 0 ≤ 1 - c - z := nonneg_of_mul_nonneg_right h h1zpos
    nlinarith

end PaclandProof
