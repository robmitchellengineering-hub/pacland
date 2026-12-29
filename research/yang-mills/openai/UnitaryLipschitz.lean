import Mathlib.MeasureTheory.Integral.Bochner.Set
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.FieldSimp

/-! Discharge hdir by the telescoping argument (no Lie-group exponential API).

For a strongly continuous one-parameter unitary group V(t) = U(exp(tX)) with
generator d, so N·(V(1/N)v − v) → d as N → ∞, the telescoping identity and
unitarity give ‖V(1)v − v‖ ≤ N·‖V(1/N)v − v‖ for every N ≥ 1, and passing to
the limit yields ‖V(1)v − v‖ ≤ ‖d‖.  This is hdir on the generator domain,
for arbitrary G. -/
noncomputable section
open Filter Topology
open scoped BigOperators
namespace YangMills.Pacland

variable {E : Type*} [NormedAddCommGroup E] [NormedSpace ℝ E]

theorem unitary_group_generator_lipschitz
    (V : ℝ → E →L[ℝ] E) (d v : E)
    (hV0 : V 0 = 1)
    (hadd : ∀ s t, V (s + t) = (V s).comp (V t))
    (hiso : ∀ t w, ‖(V t) w‖ = ‖w‖)
    (hgen : Tendsto (fun N : ℕ => (N : ℝ) • ((V ((N : ℝ)⁻¹)) v - v)) atTop (𝓝 d)) :
    ‖(V 1) v - v‖ ≤ ‖d‖ := by
  have htelescope (N : ℕ) (hN : 0 < N) :
      ‖(V 1) v - v‖ ≤ ‖(N : ℝ) • ((V ((N : ℝ)⁻¹)) v - v)‖ := by
    have hNnz : (N : ℝ) ≠ 0 := by exact_mod_cast hN.ne'
    have hstep (k : ℕ) (hk : k < N) :
        (V (((k + 1 : ℕ) : ℝ) / N)) v - (V ((k : ℝ) / N)) v =
          (V ((k : ℝ) / N)) ((V ((N : ℝ)⁻¹)) v - v) := by
      have hadd' : V (((k + 1 : ℕ) : ℝ) / N) = V ((k : ℝ) / N + (N : ℝ)⁻¹) := by
        congr 1
        rw [Nat.cast_succ]
        field_simp [hNnz]
      rw [hadd', hadd]
      rw [ContinuousLinearMap.comp_apply, ← map_sub]
    have htele : (V 1) v - v = ∑ k ∈ Finset.range N,
        (V ((k : ℝ) / N)) ((V ((N : ℝ)⁻¹)) v - v) := by
      have h0 : V ((0 : ℝ) / N) = V 0 := by congr 1; norm_num [hNnz]
      have hN' : V ((N : ℝ) / N) = V 1 := by congr 1; field_simp [hNnz]
      calc
        (V 1) v - v = (V ((N : ℝ) / N)) v - (V ((0 : ℝ) / N)) v := by
            rw [hN', h0, hV0]
            simp
        _ = ∑ k ∈ Finset.range N, ((V (((k + 1 : ℕ) : ℝ) / N)) v - (V ((k : ℝ) / N)) v) := by
            simpa using (Finset.sum_range_sub (fun m => (V ((m : ℝ) / N)) v) N).symm
        _ = ∑ k ∈ Finset.range N, (V ((k : ℝ) / N)) ((V ((N : ℝ)⁻¹)) v - v) := by
            apply Finset.sum_congr rfl
            intro k hk
            exact hstep k (Finset.mem_range.mp hk)
    calc
      ‖(V 1) v - v‖ = ‖∑ k ∈ Finset.range N, (V ((k : ℝ) / N)) ((V ((N : ℝ)⁻¹)) v - v)‖ := by rw [htele]
      _ ≤ ∑ k ∈ Finset.range N, ‖(V ((k : ℝ) / N)) ((V ((N : ℝ)⁻¹)) v - v)‖ := by
          exact norm_sum_le (Finset.range N) _
      _ = ∑ k ∈ Finset.range N, ‖(V ((N : ℝ)⁻¹)) v - v‖ := by
          apply Finset.sum_congr rfl
          intro k hk
          exact hiso ((k : ℝ) / N) ((V ((N : ℝ)⁻¹)) v - v)
      _ = N * ‖(V ((N : ℝ)⁻¹)) v - v‖ := by
          rw [Finset.sum_const, Finset.card_range, nsmul_eq_mul]
      _ = ‖(N : ℝ) • ((V ((N : ℝ)⁻¹)) v - v)‖ := by
          rw [norm_smul]
          simp [Real.norm_of_nonneg (by exact_mod_cast hN.le : (0 : ℝ) ≤ N)]
  exact le_of_tendsto_of_tendsto tendsto_const_nhds hgen.norm
    ((eventually_gt_atTop 0).mono fun N hN => htelescope N hN)

#print axioms unitary_group_generator_lipschitz
end YangMills.Pacland
