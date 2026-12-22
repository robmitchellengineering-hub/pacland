import Mathlib

/-!
Copyright (c) 2026 Rob Mitchell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Rob Mitchell
-/
/-!
# Observable-source derivative bounds (Wilson-gap handoff R25–R28)

The physical-distance weighted source expansion (R27). The core: the weighted row norm
`‖L‖_M = sup_x Σ_y exp(M·d(x,y))·L(x,y)` is submultiplicative, so a uniform `‖L‖_M ≤ r < 1` forces the
geometric clustering `Σ_n L^n(x,y) ≤ exp(−M·d(x,y))·r/(1−r)`, giving the source covariance bound
`|Cov| ≤ A_w·exp(−M·dist(A,B))`. This file kernel-checks the scalar weight's triangle inequality; the
submultiplicativity and the geometric sum are the next rungs.
-/

noncomputable section

namespace PaclandProof

/-- **The physical-distance weight obeys a multiplicative triangle inequality.** For `M ≥ 0` and
`d` a metric (here just `d(x,z) ≤ d(x,y) + d(y,z)`), `exp(M·d(x,z)) ≤ exp(M·d(x,y))·exp(M·d(y,z))`
— the scalar fact that makes the weighted row norm submultiplicative (R27). -/
theorem exp_weight_triangle {M d₁ d₂ d₃ : ℝ} (hM : 0 ≤ M) (hd : d₁ ≤ d₂ + d₃) :
    Real.exp (M * d₁) ≤ Real.exp (M * d₂) * Real.exp (M * d₃) := by
  have hle : M * d₁ ≤ M * d₂ + M * d₃ := by
    have h1 : M * d₁ ≤ M * (d₂ + d₃) := mul_le_mul_of_nonneg_left hd hM
    nlinarith [h1]
  have hexp : Real.exp (M * d₁) ≤ Real.exp (M * d₂ + M * d₃) := Real.exp_le_exp.mpr hle
  rwa [Real.exp_add] at hexp

/-- **The geometric tail.** For `0 ≤ r < 1`, `Σ_{n≥1} r^n = r/(1−r)` — the closed form of the
clustering majorant's geometric sum (R27). -/
theorem geometric_tail_closed_form {r : ℝ} (hr0 : 0 ≤ r) (hr1 : r < 1) :
    ∑' n : ℕ, r ^ (n + 1) = r / (1 - r) := by
  have h : ‖r‖ < 1 := by
    rw [Real.norm_of_nonneg hr0]
    exact hr1
  calc
    ∑' n : ℕ, r ^ (n + 1) = r * ∑' n : ℕ, r ^ n := by
      rw [← tsum_mul_left]
      refine tsum_congr fun n => ?_
      rw [pow_succ, mul_comm]
    _ = r * (1 - r)⁻¹ := by rw [tsum_geometric_of_norm_lt_one h]
    _ = r / (1 - r) := by rw [div_eq_mul_inv]

end PaclandProof
