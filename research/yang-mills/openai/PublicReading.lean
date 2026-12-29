import PublicGap

/-! First step in SourceTest.identify on the actual public hierarchy.
The formula involves the spectral measure of a public word. Identifying
the two integrals with the selected Wilson preparations remains separate. -/
noncomputable section
open MeasureTheory Filter
namespace YangMills.Pacland

variable {g : GaugeGroup} {C : WilsonFamily g} (T : Hierarchy C)

def wordMeasure (w : Word T) : Measure Spacetime :=
  T.theory.energyMomentum.diagonal (T.theory.fields.vector w).1

theorem word_forward {order : ℕ → ℕ} (h : T.Properties order) (w : Word T) :
    ∀ᵐ p ∂wordMeasure T w, 0 ≤ time p := by
  let E := T.theory.energyMomentum
  let v := (T.theory.fields.vector w).1
  have hm : MeasurableSet forwardCone := by
    unfold forwardCone
    apply measurableSet_le
    · unfold spatial
      fun_prop
    · unfold time
      fun_prop
  have hz := E.diagonalIdentity hm.compl v
  have he : E.projection forwardConeᶜ = 0 := h.reconstruction.axioms.w0.positiveEnergy
  rw [he] at hz
  have hr : (E.diagonal v).real forwardConeᶜ = 0 := by simpa using hz
  have hn : E.diagonal v forwardConeᶜ = 0 := by
    exact (ENNReal.toReal_eq_zero_iff _).mp hr |>.resolve_right (measure_ne_top _ _)
  change ∀ᵐ p ∂E.diagonal v, 0 ≤ time p
  filter_upwards [measure_eq_zero_iff_ae_notMem.mp hn] with p hp
  exact (norm_nonneg _).trans (Set.notMem_compl_iff.mp hp : p ∈ forwardCone)

def heatReturn (w : Word T) (n : ℕ) : ℝ :=
  ∫ p, Real.exp (-(n : ℝ) * time p) ∂wordMeasure T w

theorem reading_eq_heat_sub {order : ℕ → ℕ} (h : T.Properties order)
    (w : Word T) (n : ℕ) :
    reading T w n = heatReturn T w n - heatReturn T w (n+1) := by
  let μ := wordMeasure T w
  have : IsFiniteMeasure μ := by unfold μ wordMeasure; infer_instance
  have hi (k : ℕ) : Integrable (fun p => step p ^ k) μ := by
    refine Integrable.of_bound (step_cont.pow k).aestronglyMeasurable 1 ?_
    exact Eventually.of_forall fun p => by
      rw [Real.norm_eq_abs, abs_of_nonneg (pow_nonneg (step_bounds p).1 _)]
      exact pow_le_one₀ (step_bounds p).1 (step_bounds p).2
  have hr (k : ℕ) : heatReturn T w k = ∫ p, step p ^ k ∂μ := by
    apply integral_congr_ae
    filter_upwards [word_forward T h w] with p hp
    rw [step, max_eq_right hp, ← Real.exp_nat_mul, mul_neg, neg_mul]
  rw [hr n, hr (n+1), ← integral_sub (hi n) (hi (n+1))]
  change (∫ p, step p ^ n * (1-step p) ∂μ) = _
  apply integral_congr_ae
  exact Eventually.of_forall fun p => by simp [mul_sub, pow_succ]

#print axioms word_forward
#print axioms reading_eq_heat_sub
end YangMills.Pacland
