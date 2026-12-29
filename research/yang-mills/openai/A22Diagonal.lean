import A22Target

/-! Approximate the state only at the selected point. The common selector
for the two lags may shrink faster than the state preparation improves. -/
set_option autoImplicit false
noncomputable section
namespace YangMills.Pacland
open Filter MeasureTheory Topology

variable {X : Type*} [MetricSpace X] [MeasurableSpace X] [BorelSpace X] [CompactSpace X]
variable (μ : Measure X) [IsFiniteMeasure μ] [μ.IsOpenPosMeasure] (a : X)

/-- m is fixed using the continuous preparations and the point a alone.
The target z is absent from the rule choosing m. -/
theorem preparation_schedule (u : ℕ → X → ℝ) (hc : ∀ l, Continuous (u l)) :
    ∃ m : ℕ → ℕ, Tendsto m atTop atTop ∧
      Tendsto (fun j => selectMean μ a (u (m j)) j - u (m j) a) atTop (𝓝 0) := by
  classical
  let r := fun l : ℕ => 1 / ((l : ℝ)+1)
  let good := fun j l => |selectMean μ a (u l) j - u l a| < r l
  have hg (l : ℕ) : ∀ᶠ j in atTop, good j l := by
    have h := Metric.tendsto_nhds.mp (selectMean_limit μ a _ (hc l)) (r l)
      (by unfold r; positivity)
    simpa only [good, Real.dist_eq] using h
  let m := fun j => Nat.findGreatest (good j) j
  have hm : Tendsto m atTop atTop := by
    refine tendsto_atTop.2 fun l => ?_
    filter_upwards [eventually_ge_atTop l, hg l] with j hj h
    exact Nat.le_findGreatest hj h
  refine ⟨m, hm, ?_⟩
  have hr : Tendsto r atTop (𝓝 0) := tendsto_one_div_add_atTop_nhds_zero_nat
  refine squeeze_zero_norm' ?_ (hr.comp hm)
  filter_upwards [hm.eventually (eventually_gt_atTop 0)] with j hj
  have h : good j (m j) := Nat.findGreatest_of_ne_zero (P := good j) (n := j) rfl (ne_of_gt hj)
  rw [Real.norm_eq_abs]
  exact le_of_lt h

/-- Once a schedule and Wilson lists are specified, errors are measured
against the normalized prepared mean. No uniform rate over phases is assumed. -/
theorem relative_from_preparations (f : X → ℝ) (hf : Continuous f)
    (u : ℕ → X → ℝ) (hu : Tendsto (fun l => u l a) atTop (𝓝 (f a)))
    (m : ℕ → ℕ) (hm : Tendsto m atTop atTop)
    (hs : Tendsto (fun j => selectMean μ a (u (m j)) j - u (m j) a) atTop (𝓝 0))
    (y : ℕ → ℝ)
    (hy : Tendsto (fun j => y j - selectMean μ a (u (m j)) j) atTop (𝓝 0)) :
    ∃ e : ℕ → ℝ, Tendsto e atTop (𝓝 0) ∧ ∀ᶠ j in atTop,
      |y j * (∫ i, tent a j i ^ 2 ∂μ) - (∫ i, tent a j i ^ 2 * f i ∂μ)| ≤
        e j * (∫ i, tent a j i ^ 2 ∂μ) := by
  have hlim : Tendsto y atTop (𝓝 (f a)) := by
    simpa [Function.comp_def] using (hy.add hs).add (hu.comp hm)
  refine ⟨fun j => |y j - selectMean μ a f j|, ?_, ?_⟩
  · simpa using (hlim.sub (selectMean_limit μ a f hf)).abs
  refine Eventually.of_forall fun j => ?_
  have hp := tent_mass μ a j
  dsimp only [selectMean]
  rw [sub_div' hp.ne', abs_div, abs_of_pos hp, div_mul_cancel₀ _ hp.ne']

#print axioms preparation_schedule
#print axioms relative_from_preparations
end YangMills.Pacland
