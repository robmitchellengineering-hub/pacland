import Mathlib
noncomputable section
open scoped BigOperators

namespace QM

/-- **The geometric-series tail** — the abstract heart of the polymer-expansion → exponential-decay step
(the abstract core of `cluster_expansion_spectral_gap`): `Σ' n, C·r^(d+1+n) = C·r^(d+1)·(1−r)⁻¹` for
`0 ≤ r < 1`. -/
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

end QM

#print axioms QM.geometric_tail_sum
