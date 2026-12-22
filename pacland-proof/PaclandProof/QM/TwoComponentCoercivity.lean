import Mathlib

/-!
Copyright (c) 2026 Rob Mitchell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Rob Mitchell
-/
/-!
# Two-component coercivity (Wilson-gap handoff R1)

For a two-component decomposition `x = u + v` with a positive self-adjoint form `D`, the cross term
`2·⟨u,Dv⟩` is controlled by the strict cross angle `|⟨u,Dv⟩| ≤ ρ·√(⟨u,Du⟩·⟨v,Dv⟩)`, `ρ < 1`; combining
with the component deficits `⟨u,Du⟩ ≥ a·‖u‖²`, `⟨v,Dv⟩ ≥ b·‖v‖²` yields the collective deficit
`⟨x,Dx⟩ ≥ (1−ρ)·min(a,b)·‖x‖²`. This file kernel-checks the scalar AM–GM core; the Hilbert-space lift
is the next rung.
-/

noncomputable section

namespace PaclandProof

/-- **The cross-term AM–GM core (R1).** For `A,B ≥ 0` and `ρ ≥ 0`,
`A + B − 2ρ·√(A·B) ≥ (1−ρ)·(A+B)` — the `2·√(A·B) ≤ A+B` step that turns a strict cross angle into a
collective deficit. -/
theorem cross_term_coercivity_scalar {A B ρ : ℝ} (hA : 0 ≤ A) (hB : 0 ≤ B) (hρ : 0 ≤ ρ) :
    (1 - ρ) * (A + B) ≤ A + B - 2 * ρ * Real.sqrt (A * B) := by
  have hamgm : 2 * Real.sqrt (A * B) ≤ A + B := by
    have hAB : 0 ≤ A * B := mul_nonneg hA hB
    have hsqrt_nonneg : 0 ≤ 2 * Real.sqrt (A * B) :=
      mul_nonneg (by norm_num) (Real.sqrt_nonneg _)
    have hsum_nonneg : 0 ≤ A + B := by nlinarith [hA, hB]
    have hsq : 0 ≤ (A - B) ^ 2 := sq_nonneg _
    have hsq_le : (2 * Real.sqrt (A * B)) ^ 2 ≤ (A + B) ^ 2 := by
      rw [mul_pow, Real.sq_sqrt hAB]
      nlinarith [hsq]
    have habs : |2 * Real.sqrt (A * B)| ≤ |A + B| := sq_le_sq.mp hsq_le
    rwa [abs_of_nonneg hsqrt_nonneg, abs_of_nonneg hsum_nonneg] at habs
  have hρmul : ρ * (2 * Real.sqrt (A * B)) ≤ ρ * (A + B) :=
    mul_le_mul_of_nonneg_left hamgm hρ
  nlinarith [hρmul]

/-- **The collective deficit is positive for a strict angle (R1, scalar conclusion).** If `0 < ρ < 1`
and the smaller component deficit `m > 0`, then the collective deficit `(1−ρ)·m` is strictly positive —
the two-component mechanism excludes low-energy modes when the cross angle is strict. -/
theorem two_component_deficit_pos {ρ m : ℝ} (hρ : 0 ≤ ρ) (hρ1 : ρ < 1) (hm : 0 < m) :
    0 < (1 - ρ) * m := by
  have h1ρ : 0 < 1 - ρ := by nlinarith
  exact mul_pos h1ρ hm

end PaclandProof
