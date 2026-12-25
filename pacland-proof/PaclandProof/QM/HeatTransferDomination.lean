import Mathlib

/-!
Copyright (c) 2026 Rob Mitchell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Rob Mitchell
-/
/-!
# The §26 bounded heat-transfer domination (scalar core)

On SU(2) Haar, `C` the bi-invariant Casimir Laplacian and `M` the norm-5 quaternion averaging
operator with `L = I − M`: on each Casimir eigenspace of eigenvalue `c`, `L ≤ min(k·c, 2)` in form
sense, and concavity/monotonicity of `1 − exp(−t·c)` gives the bounded heat-transfer comparison
`I − exp(−tC) ≥ b(t)L`, `b(t) = (1−exp(−2t/k))/2`, `k = arccos(1/√5)²/2`.

This file kernel-checks the scalar inequality that drives that comparison. The arithmetic expansion
`δ > 0` (Bourgain–Gamburd) and the physical interacting-Wilson comparison remain OPEN.
-/

noncomputable section

namespace PaclandProof

/-- **The §26 scalar heat-transfer domination.** For `t, k > 0` and `c ≥ 0`:
`1 − exp(−t·c) ≥ ((1 − exp(−2t/k))/2) · min(k·c, 2)`.

Case `k·c ≤ 2` is the secant (concavity) bound of `1 − exp(−t·c)` between `0` and `2/k`; case
`2 ≤ k·c` is monotonicity of `1 − exp(−t·c)`. -/
theorem heat_transfer_domination_scalar {t c k : ℝ} (ht : 0 < t) (hk : 0 < k) (hc : 0 ≤ c) :
    (1 - Real.exp (-(t * c))) ≥ ((1 - Real.exp (-(2 * t / k))) / 2) * min (k * c) 2 := by
  by_cases hkc : k * c ≤ 2
  · -- concavity (secant) case: k·c ≤ 2
    have hmin : min (k * c) 2 = k * c := min_eq_left hkc
    rw [hmin]
    have ha : 0 ≤ (k * c) / 2 := div_nonneg (mul_nonneg (le_of_lt hk) hc) (by norm_num)
    have hb : 0 ≤ 1 - (k * c) / 2 := by nlinarith [hkc]
    have hab : (k * c) / 2 + (1 - (k * c) / 2) = 1 := by ring
    have hprod : k * c / 2 * (2 * t / k) = t * c := by
      field_simp [hk.ne']
    have hconv : Real.exp (-(t * c)) ≤ ((k * c) / 2) * Real.exp (-(2 * t / k)) + (1 - (k * c) / 2) := by
      simpa [Real.exp_zero, mul_zero, add_zero, hprod] using
        (convexOn_exp.2 (Set.mem_univ (-(2 * t / k))) (Set.mem_univ (0 : ℝ)) ha hb hab)
    have hgoal : 1 - Real.exp (-(t * c)) ≥ (k * c) / 2 * (1 - Real.exp (-(2 * t / k))) := by
      nlinarith
    simpa [div_eq_mul_inv, mul_comm, mul_left_comm, mul_assoc] using hgoal
  · -- monotonicity case: 2 ≤ k·c
    have hmin : min (k * c) 2 = 2 := min_eq_right (by nlinarith [hkc])
    rw [hmin]
    have hkc' : 2 ≤ k * c := le_of_lt (not_le.mp hkc)
    have hmono : -(t * c) ≤ -(2 * t / k) := by
      rw [neg_le_neg_iff]
      rw [div_le_iff₀ hk]
      nlinarith [hkc', ht]
    have hexp : Real.exp (-(t * c)) ≤ Real.exp (-(2 * t / k)) := Real.exp_le_exp.mpr hmono
    have hres : 1 - Real.exp (-(2 * t / k)) ≤ 1 - Real.exp (-(t * c)) := by nlinarith [hexp]
    simpa using hres

end PaclandProof


/-- **The operator heat-transfer domination (the `hdom` discharge).** If the heat kernel Dirichlet form
`E_H = I − exp(−tC)` dominates `b·min(k·E_C, 2·norm²)` in form sense (`hH` — the per-eigenspace lift of
`heat_transfer_domination_scalar` through the Casimir decomposition), and the norm-5 averaging form `E_L`
satisfies the Bourgain–Gamburd bound `E_L ≤ min(k·E_C, 2·norm²)` (`hL` — the cited arithmetic expansion),
then `b·E_L ≤ E_H` — the gauge form dominates the arithmetic form by `κ = b(t)`. This is EXACTLY the
`hdom` input of `QM.poincare_of_ramanujan_gap_domination`, so this theorem turns the two named analytic
inputs (`hH` the operator scalar-core lift, `hL` the BG bound) into the transport's domination hypothesis.
The remaining OPEN bits are therefore precisely `hH` and `hL` — nothing else. -/
theorem heat_transfer_domination_operator
    {α : Type*} [Fintype α]
    (E_H E_L E_C norm2 : (α → ℝ) → ℝ) (b k : ℝ) (hb : 0 ≤ b)
    (hH : ∀ f, b * min (k * E_C f) (2 * norm2 f) ≤ E_H f)
    (hL : ∀ f, E_L f ≤ min (k * E_C f) (2 * norm2 f)) :
    ∀ f, b * E_L f ≤ E_H f := by
  intro f
  exact le_trans (mul_le_mul_of_nonneg_left (hL f) hb) (hH f)
