import Mathlib
noncomputable section
open scoped BigOperators
set_option maxHeartbeats 2000000

namespace QM

theorem geometric_tail_sum (C r : ℝ) (hr : 0 ≤ r) (hr1 : r < 1) (d : ℕ) :
    (∑' n : ℕ, C * r ^ (d + 1 + n)) = C * r ^ (d + 1) * (1 - r)⁻¹ := by
  have hgeom : (∑' n : ℕ, r ^ n) = (1 - r)⁻¹ := tsum_geometric_of_lt_one hr hr1
  calc
    (∑' n : ℕ, C * r ^ (d + 1 + n)) = (∑' n : ℕ, C * r ^ (d + 1) * r ^ n) := by
      apply tsum_congr
      intro n
      rw [pow_add, mul_assoc]
    _ = C * r ^ (d + 1) * (∑' n : ℕ, r ^ n) := by
      rw [tsum_mul_left]
    _ = C * r ^ (d + 1) * (1 - r)⁻¹ := by rw [hgeom]

theorem animal_cluster_decay (count w : ℕ → ℝ) (C D q : ℝ)
    (hD : 0 ≤ D) (hC : 0 ≤ C) (hq : 0 ≤ q) (hconv : D * q < 1)
    (hcount : ∀ n, |count n| ≤ D ^ n) (hw : ∀ n, |w n| ≤ C * q ^ n) (d : ℕ) :
    |∑' n : ℕ, count (d + 1 + n) * w (d + 1 + n)| ≤ C * (D * q) ^ (d + 1) / (1 - D * q) := by
  let r : ℝ := D * q
  have hr : 0 ≤ r := by dsimp [r]; exact mul_nonneg hD hq
  have hr1 : r < 1 := by dsimp [r]; exact hconv
  have hpoint : ∀ n, |count n * w n| ≤ C * r ^ n := by
    intro n
    calc
      |count n * w n| ≤ |count n| * |w n| := (abs_mul _ _).le
      _ ≤ D ^ n * (C * q ^ n) := by
        exact mul_le_mul_of_nonneg (hcount n) (hw n) (abs_nonneg (count n)) (mul_nonneg hC (pow_nonneg hq n))
      _ = C * r ^ n := by
        dsimp [r]
        rw [mul_pow]
        ring
  have hsum_geom : Summable (fun n : ℕ => C * r ^ (d + 1 + n)) := by
    simpa [pow_add, mul_assoc] using
      ((summable_geometric_of_lt_one hr hr1).mul_left (C * r ^ (d + 1)))
  have hsum_abs : Summable (fun n : ℕ => ‖count (d + 1 + n) * w (d + 1 + n)‖) := by
    exact Summable.of_nonneg_of_le (fun n => norm_nonneg _)
      (fun n => by simpa [Real.norm_eq_abs] using hpoint (d + 1 + n)) hsum_geom
  have htail := geometric_tail_sum C r hr hr1 d
  calc
    |∑' n : ℕ, count (d + 1 + n) * w (d + 1 + n)| = ‖∑' n : ℕ, count (d + 1 + n) * w (d + 1 + n)‖ := by
      rw [Real.norm_eq_abs]
    _ ≤ ∑' n : ℕ, ‖count (d + 1 + n) * w (d + 1 + n)‖ := by
      exact norm_tsum_le_tsum_norm hsum_abs
    _ ≤ ∑' n : ℕ, C * r ^ (d + 1 + n) := by
      exact hsum_abs.tsum_le_tsum (fun n => by simpa [Real.norm_eq_abs] using hpoint (d + 1 + n)) hsum_geom
    _ = C * r ^ (d + 1) / (1 - r) := by
      rw [htail]
      rw [div_eq_mul_inv]
    _ = C * (D * q) ^ (d + 1) / (1 - D * q) := by
      dsimp [r]

/-- **The linear-exponential absorption**: `2n ≤ 2ⁿ` for `n ≥ 1`. This is the building block that folds
the `2n` factor in the animal bound `|V|·(2n)·(Δ+1)^(2(n−1))` into a clean `Dⁿ` for the concrete
`animal_cluster_decay` composition (the size-class assembly step of `cluster_expansion_spectral_gap`). -/
theorem linear_le_exp_two (n : ℕ) (hn : 1 ≤ n) : (2 * (n : ℝ)) ≤ 2 ^ n := by
  induction n with
  | zero => omega
  | succ n ih =>
      by_cases h : n = 0
      · subst n; norm_num
      · have hn' : 1 ≤ n := Nat.succ_le_of_lt (Nat.pos_of_ne_zero h)
        have ih' : (2 * (n : ℝ)) ≤ 2 ^ n := ih hn'
        have h2 : (2 : ℝ) ≤ 2 ^ n := by
          have hpow : (2 : ℝ) ^ 1 ≤ (2 : ℝ) ^ n :=
            pow_le_pow_right₀ (by norm_num : (1 : ℝ) ≤ 2) hn'
          simpa using hpow
        rw [pow_succ]
        push_cast
        linarith [ih', h2]

#print axioms QM.linear_le_exp_two
end QM

#print axioms QM.geometric_tail_sum


#print axioms QM.animal_cluster_decay
