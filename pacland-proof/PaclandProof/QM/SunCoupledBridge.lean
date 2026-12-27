import PaclandProof.QM.YMCoupledTwoPoint

/-!
Finite coupled SU(N) Wilson measure and the spatial part of the transfer.
All definitions refer to FullLattice. This file does not prove continuum decay.
-/
open MeasureTheory
noncomputable section
namespace QM.SunCoupled

variable {N L : ℕ} [NeZero N] [NeZero L]

abbrev Field (N L : ℕ) :=
  latticeLinks4 L → Matrix.specialUnitaryGroup (Fin N) ℂ

theorem link_probability (N L : ℕ) [NeZero N] :
    IsProbabilityMeasure (haarMeasureOnLinks (N := N) (L := L)) := by
  have : IsProbabilityMeasure (suNHaar N) := suNHaar_isProbabilityMeasure N
  unfold haarMeasureOnLinks
  infer_instance

theorem spatial_probability (N L : ℕ) [NeZero N] :
    IsProbabilityMeasure (haarMeasureOnSpatialLinks (N := N) (L := L)) := by
  have : IsProbabilityMeasure (suNHaar N) := suNHaar_isProbabilityMeasure N
  unfold haarMeasureOnSpatialLinks
  infer_instance

theorem temporal_probability (N L : ℕ) [NeZero N] :
    IsProbabilityMeasure (haarMeasureOnTimeLinks (N := N) (L := L)) := by
  have : IsProbabilityMeasure (suNHaar N) := suNHaar_isProbabilityMeasure N
  unfold haarMeasureOnTimeLinks
  infer_instance

def density (β : ℝ) (U : Field N L) : ℝ :=
  Real.exp (-β * wilsonActionOnLinks U) / partitionFunction (N := N) (L := L) β

def law (N L : ℕ) [NeZero N] [NeZero L] (β : ℝ) : Measure (Field N L) :=
  (haarMeasureOnLinks (N := N) (L := L)).withDensity
    (fun U => ENNReal.ofReal (density β U))

theorem density_nonneg (β : ℝ) (U : Field N L) : 0 ≤ density β U :=
  div_nonneg (Real.exp_pos _).le (partitionFunction_pos (N := N) (L := L) β).le

theorem density_integrable (N L : ℕ) [NeZero N] [NeZero L] (β : ℝ) :
    Integrable (density (N := N) (L := L) β) haarMeasureOnLinks :=
  (wilsonActionOnLinks_exp_integrable (N := N) (L := L) β).div_const _

theorem density_total (N L : ℕ) [NeZero N] [NeZero L] (β : ℝ) :
    (∫ U : Field N L, density β U ∂haarMeasureOnLinks) = 1 := by
  unfold density
  rw [integral_div]
  exact div_self (partitionFunction_pos (N := N) (L := L) β).ne'

instance law_probability (N L : ℕ) [NeZero N] [NeZero L] (β : ℝ) :
    IsProbabilityMeasure (law N L β) where
  measure_univ := by
    unfold law
    rw [withDensity_apply _ MeasurableSet.univ, Measure.restrict_univ]
    rw [← ofReal_integral_eq_lintegral_ofReal (density_integrable N L β)
        (Filter.Eventually.of_forall (density_nonneg β)), density_total, ENNReal.ofReal_one]

def spatialAction (U : Field N L) : ℝ :=
  ∑ p : latticeTimePlaquettes3 L, wilsonPlaquetteN
    (plaquetteHolonomy U (p.1, ⟨p.2.val + 3, by omega⟩))

private theorem planes (f : Fin 6 → ℝ) :
    (∑ i, f i) = (∑ i : Fin 3, f ⟨i.val, by omega⟩) +
      ∑ i : Fin 3, f ⟨i.val + 3, by omega⟩ := by
  simp only [Fin.sum_univ_succ, Fin.sum_univ_zero, add_zero]
  change f 0 + (f 1 + (f 2 + (f 3 + (f 4 + f 5)))) =
    (f 0 + (f 1 + f 2)) + (f 3 + (f 4 + f 5))
  ring

theorem split_action (U : Field N L) :
    wilsonActionOnLinks U = transferAction4D U + spatialAction U := by
  unfold wilsonActionOnLinks transferAction4D spatialAction
  conv_lhs => rw [Fintype.sum_prod_type]
  conv_rhs =>
    lhs
    rw [Fintype.sum_prod_type]
  conv_rhs =>
    rhs
    rw [Fintype.sum_prod_type]
  rw [← Finset.sum_add_distrib]
  apply Finset.sum_congr rfl
  intro s _
  exact planes (fun i => wilsonPlaquetteN (plaquetteHolonomy U (s, i)))

theorem split_density (β : ℝ) (U : Field N L) :
    density β U = (transferOperator4D β U * Real.exp (-β * spatialAction U)) /
      partitionFunction (N := N) (L := L) β := by
  unfold density transferOperator4D
  rw [split_action, mul_add, Real.exp_add]

/-- The two observables are evaluated under a single interacting law. -/
theorem law_pair (β : ℝ) (f g : Field N L → ℝ) :
    (∫ U, f U * g U ∂law N L β) =
      gibbsMoment wilsonActionOnLinks haarMeasureOnLinks β f g /
        partitionFunction (N := N) (L := L) β := by
  have hm : AEMeasurable (fun U : Field N L => ENNReal.ofReal (density β U))
      haarMeasureOnLinks :=
    (density_integrable N L β).aestronglyMeasurable.aemeasurable.ennreal_ofReal
  unfold law gibbsMoment
  rw [integral_withDensity_eq_integral_toReal_smul₀ hm
    (Filter.Eventually.of_forall (fun _ => ENNReal.ofReal_lt_top)), ← integral_div]
  apply integral_congr_ae
  filter_upwards with U
  rw [ENNReal.toReal_ofReal (density_nonneg β U), smul_eq_mul]
  unfold density
  ring

/-- Keep the full product inside one link integral and normalize by its own Z. -/
theorem law_product (β : ℝ) (f g : Field N L → ℝ) :
    (∫ U, f U * g U ∂law N L β) =
      (Real.exp (-β * (Fintype.card (latticePlaquettes4 L) : ℝ)) *
        ∫ U : Field N L, f U * g U *
          (∏ p : latticePlaquettes4 L, Real.exp (β *
            (Matrix.trace (plaquetteHolonomy U p : Matrix (Fin N) (Fin N) ℂ)).re))
             ∂haarMeasureOnLinks) / partitionFunction (N := N) (L := L) β := by
  rw [law_pair]
  exact congrArg (fun z : ℝ => z / partitionFunction (N := N) (L := L) β)
    (suNGibbsMoment_eq_prod_heat_kernel (suNHaar N) β f g)

end QM.SunCoupled

#print axioms QM.SunCoupled.law_product
#print axioms QM.SunCoupled.law_probability
#print axioms QM.SunCoupled.split_density
