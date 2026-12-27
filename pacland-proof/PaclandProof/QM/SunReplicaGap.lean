import Mathlib

/-!
Strong-coupling replica constants: `p = 1 − e^(−4N|β|)`, `q = 15p`, and the strict-contraction
range `q < 1 ⟺ |β| < log(15/14)/(4N)`.
-/

noncomputable section
open scoped BigOperators

namespace QM.SunReplica

noncomputable def replicaP (N : ℕ) (β : ℝ) : ℝ := 1 - Real.exp (-4 * (N : ℝ) * |β|)
noncomputable def replicaQ (N : ℕ) (β : ℝ) : ℝ := 15 * replicaP N β

theorem replicaP_lt_one (N : ℕ) (β : ℝ) : replicaP N β < 1 := by
  unfold replicaP
  have hpos : 0 < Real.exp (-4 * (N : ℝ) * |β|) := Real.exp_pos _
  linarith

theorem replicaP_pos (N : ℕ) (hN : 0 < N) (β : ℝ) (hβ : 0 < |β|) : 0 < replicaP N β := by
  unfold replicaP
  have harg : -4 * (N : ℝ) * |β| < 0 := by
    have hNℝ : 0 < (N : ℝ) := by exact_mod_cast hN
    have hpos : 0 < 4 * (N : ℝ) * |β| := mul_pos (mul_pos (by norm_num) hNℝ) hβ
    linarith
  have hexp : Real.exp (-4 * (N : ℝ) * |β|) < 1 := Real.exp_lt_one_iff.mpr harg
  linarith

theorem replicaQ_pos (N : ℕ) (hN : 0 < N) (β : ℝ) (hβ : 0 < |β|) : 0 < replicaQ N β := by
  unfold replicaQ
  exact mul_pos (by norm_num) (replicaP_pos N hN β hβ)

theorem replicaQ_lt_one_iff (N : ℕ) (hN : 0 < N) (β : ℝ) :
    replicaQ N β < 1 ↔ |β| < Real.log (15 / 14) / (4 * (N : ℝ)) := by
  unfold replicaQ replicaP
  have hNℝ : 0 < (N : ℝ) := by exact_mod_cast hN
  have h4N : 0 < 4 * (N : ℝ) := mul_pos (by norm_num) hNℝ
  have hlogeq : -Real.log (14 / 15) = Real.log (15 / 14) := by
    rw [← Real.log_inv]
    norm_num
  have hlogiff : ∀ y : ℝ, Real.log (14 / 15) < y ↔ 14 / 15 < Real.exp y :=
    fun y => Real.log_lt_iff_lt_exp (x := 14 / 15) (y := y) (by norm_num : (0 : ℝ) < 14 / 15)
  constructor
  · intro hq
    have he : 14 / 15 < Real.exp (-4 * (N : ℝ) * |β|) := by
      nlinarith [hq]
    have hlog : Real.log (14 / 15) < -4 * (N : ℝ) * |β| :=
      (hlogiff (-4 * (N : ℝ) * |β|)).mpr he
    have hβlt : 4 * (N : ℝ) * |β| < Real.log (15 / 14) := by
      rw [← hlogeq]
      linarith
    exact (lt_div_iff₀ h4N).mpr (by simpa [mul_comm, mul_left_comm, mul_assoc] using hβlt)
  · intro hβ
    have hβ' : |β| * (4 * (N : ℝ)) < Real.log (15 / 14) := (lt_div_iff₀ h4N).mp hβ
    have hlog : Real.log (14 / 15) < -4 * (N : ℝ) * |β| := by
      rw [← hlogeq] at hβ'
      nlinarith
    have he : 14 / 15 < Real.exp (-4 * (N : ℝ) * |β|) :=
      (hlogiff (-4 * (N : ℝ) * |β|)).mp hlog
    nlinarith [he]

/-- **The geometric majorant.** In the strict-contraction range `0 < |β| < log(15/14)/(4N)`, the
branching ratio `q = replicaQ N β` satisfies `0 < q < 1`, so the marked-chain geometric series sums
to `(1 − q)⁻¹` — the volume-uniform majorant of the union bound in the replica cancellation. -/
theorem replicaQ_geometric_sum (N : ℕ) (hN : 0 < N) (β : ℝ)
    (hβpos : 0 < |β|) (hβlt : |β| < Real.log (15 / 14) / (4 * (N : ℝ))) :
    ∑' d : ℕ, replicaQ N β ^ d = (1 - replicaQ N β)⁻¹ := by
  have hqpos : 0 < replicaQ N β := replicaQ_pos N hN β hβpos
  have hqlt : replicaQ N β < 1 := (replicaQ_lt_one_iff N hN β).mpr hβlt
  have habs : |replicaQ N β| < 1 := by
    rwa [abs_of_pos hqpos]
  exact tsum_geometric_of_abs_lt_one habs

end QM.SunReplica

#print axioms QM.SunReplica.replicaQ_lt_one_iff
