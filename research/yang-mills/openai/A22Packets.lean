import A22Target
import A22Bump

/-! Keep a term-by-term origin relation when assembling a signed sum.
A2.2 and B must refer to the same xs. No B estimate is inferred here. -/
set_option autoImplicit false
noncomputable section
namespace YangMills.Pacland
open MeasureTheory Filter Topology
variable {g : GaugeGroup} {C : WilsonFamily g} (T : Hierarchy C)

/-- Two successive limits. Pick a finite separation first, then a bump index.
The relation records which Terms are allowed, including their coefficients. -/
theorem term_of_limits (ok : Term C → Prop) (z : ℝ) (u : ℕ → ℝ)
    (hu : Tendsto u atTop (𝓝 z))
    (hb : ∀ᶠ m in atTop, ∃ b : ℕ → Term C, (∀ k, ok (b k)) ∧
      Tendsto (fun k => averaged T [b k]) atTop (𝓝 (u m))) :
    ∀ ε : ℝ, 0 < ε → ∃ t, ok t ∧ |averaged T [t] - z| < ε := by
  intro ε he
  obtain ⟨m, ⟨b, ho, ht⟩, hm⟩ := (hb.and (Metric.tendsto_nhds.mp hu (ε/2) (half_pos he))).exists
  obtain ⟨k, hk⟩ := (Metric.tendsto_nhds.mp ht (ε/2) (half_pos he)).exists
  refine ⟨b k, ho k, ?_⟩
  rw [← Real.dist_eq]
  exact (dist_triangle _ (u m) _).trans_lt ((add_lt_add hk hm).trans_eq (add_halves ε))

variable {W : Type*} (value : W → ℝ) (origin : W → Term C → Prop)

theorem realize_list
    (h : ∀ a ε, 0 < ε → ∃ t, origin a t ∧ |averaged T [t] - value a| < ε)
    (p : List W) (ε : ℝ) (he : 0 < ε) :
    ∃ xs, List.Forall₂ origin p xs ∧ |averaged T xs - (p.map value).sum| < ε := by
  induction p generalizing ε with
  | nil => exact ⟨[], .nil, by simpa [averaged] using he⟩
  | cons a p ih =>
    obtain ⟨t, ho, ht⟩ := h a (ε/2) (half_pos he)
    obtain ⟨xs, hxs, hs⟩ := ih (ε/2) (half_pos he)
    refine ⟨t :: xs, .cons ho hxs, ?_⟩
    have hadd : averaged T (t :: xs) = averaged T [t] + averaged T xs := by simp [averaged]
    rw [hadd, List.map_cons, List.sum_cons, add_sub_add_comm]
    exact (abs_add_le _ _).trans_lt ((add_lt_add ht hs).trans_eq (add_halves ε))

/-- The packet coefficients here INCLUDE 1/D_j. Picking one finite list per
triple does not change the prescribed order of the later Wilson limits. -/
theorem samples_of_packets [IsFiniteMeasure T.phaseMeasure] [T.phaseMeasure.IsOpenPosMeasure]
    (h : ∀ a ε, 0 < ε → ∃ t, origin a t ∧ |averaged T [t] - value a| < ε)
    (f : PhaseData T) (p : Word T → ℕ → ℕ → List W)
    (hp : ∀ w n, ∀ᶠ j : ℕ in atTop,
      |((p w n j).map value).sum * selectorMass T j - numerator T f w n j| ≤
        (1 / ((j : ℝ)+1)) * selectorMass T j) :
    ∃ xs : Samples T, (∀ w n j, List.Forall₂ origin (p w n j) (xs w n j)) ∧
      RelativeApprox T f xs := by
  have choose₁ (w : Word T) (n j : ℕ) := realize_list T value origin h (p w n j)
    (1 / ((j : ℝ)+1)) (by positivity)
  choose xs ho ha using choose₁
  refine ⟨xs, ho, relative_of_budgets T f xs
    (fun w n j => ((p w n j).map value).sum * selectorMass T j) hp ?_⟩
  intro w n
  refine Eventually.of_forall fun j => ?_
  have hd : 0 < selectorMass T j := tent_mass T.phaseMeasure T.selected j
  rw [← sub_mul, abs_mul, abs_of_pos hd]
  exact mul_le_mul_of_nonneg_right (ha w n j).le hd.le

/-- Stronger test for a candidate packet. Check the full phase profile,
not a fit to its unknown mean. coeff includes 1/D. -/
theorem budget_of_profile [IsProbabilityMeasure T.phaseMeasure]
    (D r : ℝ) (p f : T.Character → ℝ) (hp : Continuous p) (hf : Continuous f)
    (ha : ∀ i, |p i * D - f i| ≤ r * D) :
    |(∫ i, p i ∂T.phaseMeasure) * D - (∫ i, f i ∂T.phaseMeasure)| ≤ r * D := by
  have hi (u : T.Character → ℝ) (hu : Continuous u) : Integrable u T.phaseMeasure :=
    hu.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  rw [← integral_mul_const, ← integral_sub ((hi p hp).mul_const D) (hi f hf)]
  apply le_trans abs_integral_le_integral_abs
  calc
    _ ≤ ∫ _ : T.Character, r * D ∂T.phaseMeasure :=
      integral_mono (((hi p hp).mul_const D).sub (hi f hf)).abs (integrable_const _) ha
    _ = _ := by simp

#print axioms budget_of_profile
#print axioms term_of_limits
#print axioms realize_list
#print axioms samples_of_packets
end YangMills.Pacland
