import Mathlib.Analysis.CStarAlgebra.ContinuousFunctionalCalculus.Order
import Mathlib.Analysis.CStarAlgebra.ContinuousLinearMap
import Mathlib.Analysis.InnerProductSpace.StarOrder
import Mathlib.Data.NNReal.Defs

/-! The bounded heat spectrum input of WordDecay, including the zero space. -/
set_option autoImplicit false
noncomputable section
namespace YangMills.Pacland.Packet
open scoped NNReal
variable {K : Type} [NormedAddCommGroup K] [InnerProductSpace ℂ K] [CompleteSpace K]

theorem heat_spectrum (E : ℝ≥0 → K →L[ℂ] K)
    (time : ∀ t s, E (t+s) = (E t).comp (E s))
    (sym : ∀ t, (E t).adjoint = E t)
    (shrinks : ∀ t, ‖E t‖ ≤ 1) (t : ℝ≥0) :
    IsSelfAdjoint (E t) ∧ spectrum ℝ (E t) ⊆ Set.Icc 0 1 := by
  refine ⟨sym t,?_⟩
  have eq : E t = star (E (t/2)) * E (t/2) := by
    change E t = (E (t/2)).adjoint.comp (E (t/2))
    rw [sym,← time,add_halves]
  intro x hx
  constructor
  · rw [eq] at hx
    exact spectrum_star_mul_self_nonneg x hx
  · have hunit : ‖(1 : K →L[ℂ] K)‖ ≤ 1 := by
      apply ContinuousLinearMap.opNorm_le_bound _ zero_le_one
      intro z
      simp
    have hb := spectrum.norm_le_norm_mul_of_mem hx
    exact (le_abs_self x).trans ((Real.norm_eq_abs _).symm.le.trans
      (hb.trans ((mul_le_mul (shrinks t) hunit (norm_nonneg _) zero_le_one).trans
      (one_mul (1:ℝ)).le)))

#print axioms heat_spectrum
end YangMills.Pacland.Packet
