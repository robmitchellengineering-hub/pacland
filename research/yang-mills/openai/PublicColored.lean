import PublicMoment
import ColoredMoment

noncomputable section
namespace YangMills.Pacland.WilsonAnimals.PublicMoment
open MeasureTheory Real SiteMoment
set_option autoImplicit false
variable (g : GaugeGroup) (l : ℕ+) (β α : ℝ)
local instance : CompactSpace g.image := inferInstanceAs (CompactSpace (core g).El)
local instance : SecondCountableTopology g.image :=
  inferInstanceAs (SecondCountableTopology (core g).El)

local instance : IsProbabilityMeasure (prior g l) := by
  unfold prior
  exact @Measure.pi.instIsProbabilityMeasure _ _ _ _ _ (fun i => (core g).probHaar_isProbability)

local notation "P" => Pat (Face l.val)

def tilt (s d : P) (U : Configuration g l) :=
  exp ((∑ f ∈ d, action g l β f U) + α * ∑ f ∈ s \ d, action g l β f U)

def partialZ (s d : P) :=
  ∫ U, density g l β U * tilt g l β α s d U ∂prior g l

theorem partial_pos (s d : P) : 0 < partialZ g l β α s d := by
  have hc (f : Face l.val) : Continuous (action g l β f) :=
    continuous_const.mul (price_cont g l f)
  have ht : Continuous (tilt g l β α s d) :=
    Real.continuous_exp.comp ((continuous_finsetSum d fun f _ => hc f).add
      (continuous_const.mul (continuous_finsetSum _ fun f _ => hc f)))
  have hp (U : Configuration g l) : 0 < density g l β U * tilt g l β α s d U :=
    mul_pos (exp_pos _) (exp_pos _)
  unfold partialZ
  refine (integral_pos_iff_support_of_nonneg (fun U => (hp U).le)
    (((density_cont g l β).mul ht).integrable_of_hasCompactSupport
      (HasCompactSupport.of_compactSpace _))).mpr ?_
  have hs : Function.support (fun U => density g l β U * tilt g l β α s d U) = Set.univ :=
    Set.eq_univ_of_forall (fun U => (hp U).ne')
  rw [hs, measure_univ]
  exact zero_lt_one

-- The two analytic partition inputs and the unscaled reflection input are explicit.
theorem public_colored {n : ℕ} (hL : l.val = 4*n) {I A B b : ℝ} (hi : 0 < I)
    (ha : 0 ≤ A) (hb : 0 ≤ B) (hbL : b ≤ B * l.val)
    (lower : -96*(l.val:ℝ)^4 - (3*(l.val:ℝ)^4+1)*b ≤ log (Z g l β))
    (upper : ∀ s d : P, d ⊆ s → log ((√I)^d.card * partialZ g l β α s d) ≤
      3*((l.val:ℝ)^4-(l.val:ℝ)^3)*(A-b))
    (cuts : ∀ j p (s d : P), d ⊆ s →
      Gram (partialZ g l β α (copied j p s true) (copied j p d true) / Z g l β)
        (partialZ g l β α s d / Z g l β)
        (partialZ g l β α (copied j p s false) (copied j p d false) / Z g l β))
    (s d : P) (hd : d ⊆ s) :
    (√I)^d.card * (∫ U, tilt g l β α s d U ∂wilsonLaw g l β (core g).probHaar)
      ≤ (exp (256*(96+3*A+4*B)))^s.card := by
  change (√I)^d.card * (∫ U, tilt g l β α s d U ∂law g l β) ≤ _
  rw [reweight]
  refine colored_spread hL (fun t e => partialZ g l β α t e / Z g l β)
    (Real.sqrt_pos.mpr hi) (by positivity)
    (fun t e _ => div_pos (partial_pos g l β α t e) (Z_pos g l β)) ?_ cuts ?_ s d hd
  · simp [partialZ,tilt]
    exact div_self (Z_pos g l β).ne'
  intro t e he
  rw [← mul_div_assoc, Real.log_div (mul_pos (pow_pos (Real.sqrt_pos.mpr hi) _)
    (partial_pos g l β α t e)).ne' (Z_pos g l β).ne']
  have hl : (1:ℝ) ≤ l.val := by exact_mod_cast l.property
  refine (total_cost hl hb ha hbL lower (upper t e he)).trans ?_
  rw [show (l.val:ℝ) = 4*n by exact_mod_cast hL]
  exact le_of_eq (by ring)

#print axioms partial_pos
#print axioms public_colored
end YangMills.Pacland.WilsonAnimals.PublicMoment
