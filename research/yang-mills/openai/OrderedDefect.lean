import Mathlib.Analysis.SpecialFunctions.Exp
import Mathlib.Tactic.Ring

open Filter Topology
namespace YangMills.Pacland

/-- The defect alone needs to converge. No convergence of eigenvalues,
    eigenvectors or the separate vacuum terms is required. -/
theorem ordered_defect {d : ℝ} (a : ℕ → ℕ → ℝ) (b : ℕ → ℝ)
    (mesh : ∀ᶠ L in atTop, Tendsto (a L) atTop (𝓝 (b L)))
    (volume : Tendsto b atTop (𝓝 d))
    (bound : ∀ ε : ℝ, 0 < ε → ∃ᶠ L in atTop, ∃ᶠ k in atTop, a L k ≤ ε) :
    d ≤ 0 := by
  by_contra! hd
  have h : d ≤ d / 2 := by
    apply le_of_tendsto_of_frequently volume
    exact ((bound _ (half_pos hd)).and_eventually mesh).mono fun L hL =>
      le_of_tendsto_of_frequently hL.2 hL.1
  exact (half_lt_self hd).not_ge h

theorem drop_small (D : ℕ → ℝ) (M : ℝ) (hM : 0 < M)
    (h : ∀ n, D (n+1) ≤ (Real.exp (-M))^2 * D n)
    (ε : ℝ) (he : 0 < ε) :
    ∃ n : ℕ, D n < ε * Real.exp (-M)^n := by
  let r := Real.exp (-M)
  have hr : 0 < r := Real.exp_pos _
  have hr1 : r < 1 := Real.exp_lt_one_iff.mpr (neg_lt_zero.mpr hM)
  have hD (n : ℕ) : D n ≤ (r^n * D 0) * r^n := by
    induction n with
    | zero => simp
    | succ n ih =>
      calc
        D (n+1) ≤ r^2 * D n := h n
        _ ≤ r^2 * ((r^n * D 0) * r^n) := mul_le_mul_of_nonneg_left ih (sq_nonneg _)
        _ = _ := by rw [pow_succ]; ring
  have ht : Tendsto (fun n : ℕ => r^n * D 0) atTop (𝓝 0) := by
    simpa using (tendsto_pow_atTop_nhds_zero_of_lt_one hr.le hr1).mul_const (D 0)
  obtain ⟨n, hn⟩ := (ht.eventually (gt_mem_nhds he)).exists
  exact ⟨n, (hD n).trans_lt (mul_lt_mul_of_pos_right hn (pow_pos hr n))⟩

#print axioms ordered_defect
#print axioms drop_small
end YangMills.Pacland
