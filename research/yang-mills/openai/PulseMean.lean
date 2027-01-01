import PulseMeasure

/-! Pass the non-divided estimate to the phase mean. The averaged budget
may hold even if some individual phases have very small forward drop. -/
set_option autoImplicit false
noncomputable section
namespace YangMills.Pacland.Packing
open MeasureTheory

theorem mean_packed {X : Type} [MeasurableSpace X] (μ : Measure X)
    (d d' m : X → ℝ) (N u : ℝ) (hn : 0 < N) (hu : 0 < u)
    (hd : Integrable d μ) (hd' : Integrable d' μ) (hm : Integrable m μ)
    (h : ∀ᵐ i ∂μ, drop u * N^2 * d i ≤
      N^2 * (d i - d' i) + 8 * drop u * (N * (2*m i)))
    (budget : 32 * (∫ i, m i ∂μ) ≤ N * (∫ i, d i ∂μ)) :
    (∫ i, d' i ∂μ) ≤ (1 - drop u / 2) * (∫ i, d i ∂μ) := by
  have b := integral_mono_ae (hd.const_mul (drop u * N^2))
    (((hd.sub hd').const_mul (N^2)).add (((hm.const_mul 2).const_mul N).const_mul (8*drop u))) h
  simp only [Pi.add_apply] at b
  rw [integral_add ((hd.sub hd').const_mul _) (((hm.const_mul _).const_mul _).const_mul _)] at b
  simp only [integral_const_mul, Pi.sub_apply] at b
  rw [integral_sub hd hd'] at b
  exact restricted_contraction hu hn b le_rfl budget

/-- A bounded array cannot meet the budget eventually when the initial
charge is positive and the drops tend to zero. -/
theorem budget_exhausted (d : ℕ → ℝ) {M : ℝ} (hM : 0 < M) (N : ℝ)
    (h : Filter.Tendsto d Filter.atTop (nhds 0)) :
    ∀ᶠ n in Filter.atTop, N * d n < 32 * M := by
  have ht : Filter.Tendsto (fun n => N * d n) Filter.atTop (nhds 0) := by
    simpa only [mul_zero] using h.const_mul N
  exact ht.eventually (gt_mem_nhds (by positivity))

#print axioms mean_packed
#print axioms budget_exhausted
end YangMills.Pacland.Packing
