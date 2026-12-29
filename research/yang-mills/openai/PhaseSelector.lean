import Mathlib

/-! Continuum selector on a compact metric phase space. This construction uses
only the chosen point and the phase metric. It does not construct Wilson tests. -/
set_option autoImplicit false
noncomputable section
open MeasureTheory Filter Topology
namespace YangMills.Pacland

variable {X : Type*} [MetricSpace X] [MeasurableSpace X] [BorelSpace X] [CompactSpace X]
variable (μ : Measure X) [IsFiniteMeasure μ] [μ.IsOpenPosMeasure] (a : X)

def tent (j : ℕ) (x : X) : ℝ := max 0 (1 / ((j : ℝ) + 1) - dist x a)

omit [MeasurableSpace X] [BorelSpace X] [CompactSpace X] in
lemma tent_cont (j : ℕ) : Continuous (tent a j) := by
  unfold tent
  exact continuous_const.max (continuous_const.sub (continuous_id.dist continuous_const))

lemma tent_mass (j : ℕ) : 0 < ∫ x, tent a j x ^ 2 ∂μ := by
  have hc := (tent_cont a j).pow 2
  refine integral_pos_of_integrable_nonneg_nonzero hc
    (hc.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
    (fun x => sq_nonneg _) (x := a) ?_
  unfold tent
  rw [dist_self, sub_zero]
  positivity

def selectMean (f : X → ℝ) (j : ℕ) : ℝ :=
  (∫ x, tent a j x ^ 2 * f x ∂μ) / (∫ x, tent a j x ^ 2 ∂μ)

/-- Apply the same weight to the entire signed observable f. -/
theorem selectMean_limit (f : X → ℝ) (hf : Continuous f) :
    Tendsto (selectMean μ a f) atTop (𝓝 (f a)) := by
  refine Metric.tendsto_nhds.mpr fun ε he => ?_
  obtain ⟨δ, hd, hδ⟩ := Metric.continuousAt_iff.mp (hf.continuousAt (x := a)) (ε/2) (half_pos he)
  have hr : Tendsto (fun j : ℕ => 1 / ((j : ℝ) + 1)) atTop (𝓝 0) :=
    tendsto_one_div_add_atTop_nhds_zero_nat
  filter_upwards [hr.eventually (gt_mem_nhds hd)] with j hj
  let w := fun x => tent a j x ^ 2
  have hw : Continuous w := (tent_cont a j).pow 2
  have hi (g : X → ℝ) (hg : Continuous g) : Integrable g μ :=
    hg.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have hb (x : X) : |w x * f x - w x * f a| ≤ w x * (ε/2) := by
    rw [← mul_sub, abs_mul, abs_of_nonneg (show 0 ≤ w x from sq_nonneg _)]
    by_cases h : dist x a < 1 / ((j : ℝ) + 1)
    · exact mul_le_mul_of_nonneg_left (by simpa [Real.dist_eq] using
        (hδ (h.trans hj)).le) (sq_nonneg _)
    · have hz : tent a j x = 0 := max_eq_left (sub_nonpos.mpr (le_of_not_gt h))
      simp [w, hz]
  have hp : 0 < ∫ x, w x ∂μ := tent_mass μ a j
  rw [Real.dist_eq, selectMean]
  change |(∫ x, w x * f x ∂μ) / (∫ x, w x ∂μ) - f a| < ε
  rw [div_sub' hp.ne', abs_div, abs_of_pos hp, div_lt_iff₀ hp]
  refine lt_of_le_of_lt ?_ (mul_lt_mul_of_pos_right (half_lt_self he) hp)
  rw [mul_comm (ε/2), ← integral_mul_const, ← integral_mul_const,
    ← integral_sub (hi (fun x => w x * f x) (hw.mul hf))
      (hi (fun x => w x * f a) (hw.mul continuous_const))]
  apply le_trans abs_integral_le_integral_abs
  exact integral_mono (hi (fun x => |w x * f x - w x * f a|)
    ((hw.mul hf).sub (hw.mul continuous_const)).abs)
    (hi (fun x => w x * (ε/2)) (hw.mul continuous_const)) hb

/-- Finite preparations need accuracy relative to the selector mass. -/
theorem selectMean_transfer (f : X → ℝ) (hf : Continuous f) (y : ℕ → ℝ)
    (e : ℕ → ℝ) (he : Tendsto e atTop (𝓝 0))
    (h : ∀ᶠ j in atTop,
      |y j * (∫ x, tent a j x ^ 2 ∂μ) - (∫ x, tent a j x ^ 2 * f x ∂μ)| ≤
        e j * (∫ x, tent a j x ^ 2 ∂μ)) : Tendsto y atTop (𝓝 (f a)) := by
  have hd : Tendsto (fun j => y j - selectMean μ a f j) atTop (𝓝 0) := by
    refine squeeze_zero_norm' ?_ he
    filter_upwards [h] with j hj
    have hp := tent_mass μ a j
    rw [Real.norm_eq_abs, selectMean, sub_div' hp.ne', abs_div, abs_of_pos hp, div_le_iff₀ hp]
    exact hj
  simpa using hd.add (selectMean_limit μ a f hf)

#print axioms selectMean_transfer
#print axioms tent_mass
#print axioms selectMean_limit
end YangMills.Pacland
