import PublicWilson
import YM.Gauge.MatrixGroup
import WilsonFold

/-! Site dissemination on the original public Wilson law. The remaining
geometric site-cut and partition estimates are explicit inputs. -/
set_option autoImplicit false
noncomputable section
namespace YangMills.Pacland.WilsonAnimals.PublicMoment
open MeasureTheory Real SiteMoment
variable (g : GaugeGroup) (l : ℕ+) (β : ℝ)

def core : YM.Gauge := ⟨g.n, g.image, g.imageClosed⟩
local instance : CompactSpace g.image := inferInstanceAs (CompactSpace (core g).El)
local instance : SecondCountableTopology g.image :=
  inferInstanceAs (SecondCountableTopology (core g).El)

def prior : Measure (Configuration g l) := Measure.pi (fun _ => (core g).probHaar)
local instance : IsProbabilityMeasure (prior g l) := by
  unfold prior
  exact @Measure.pi.instIsProbabilityMeasure _ _ _ _ _ (fun i => (core g).probHaar_isProbability)

def price (f : Face l.val) (U : Configuration g l) :=
  (core g).price (plaquette U f.1 f.2.val.1 f.2.val.2)

def action (f : Face l.val) (U : Configuration g l) := β * price g l f U
def density (U : Configuration g l) := exp (-β * wilsonEnergy U)
def Z := ∫ U, density g l β U ∂prior g l
abbrev law := wilsonLaw g l β (core g).probHaar

@[fun_prop] theorem price_cont (f : Face l.val) : Continuous (price g l f) := by
  apply (core g).continuous_price.comp (f := fun U : Configuration g l =>
    plaquette U f.1 f.2.val.1 f.2.val.2)
  unfold plaquette
  fun_prop

theorem sum_price (U : Configuration g l) :
    ∑ f, price g l f U = wilsonEnergy U := rfl

@[fun_prop] theorem density_cont : Continuous (density g l β) := by
  unfold density
  simp_rw [← sum_price]
  fun_prop

theorem density_int : Integrable (density g l β) (prior g l) :=
  (density_cont g l β).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)

theorem Z_pos : 0 < Z g l β := by
  refine (integral_pos_iff_support_of_nonneg (fun U => (exp_pos _).le)
    (density_int g l β)).mpr ?_
  have hs : Function.support (density g l β) = Set.univ :=
    Set.eq_univ_of_forall (fun _ => (exp_pos _).ne')
  change 0 < prior g l (Function.support (density g l β))
  rw [hs,measure_univ]; exact zero_lt_one

instance law_prob : IsProbabilityMeasure (law g l β) where
  measure_univ := by
    change ((prior g l).withDensity (fun U => ENNReal.ofReal (density g l β U / Z g l β))) _ = _
    rw [withDensity_apply _ MeasurableSet.univ, setLIntegral_univ,
      ← ofReal_integral_eq_lintegral_ofReal ((density_int g l β).div_const (Z g l β))]
    · rw [integral_div, ← Z, div_self (Z_pos g l β).ne', ENNReal.ofReal_one]
    exact ae_of_all _ fun U => (div_pos (exp_pos _) (Z_pos g l β)).le

theorem reweight (F : Configuration g l → ℝ) :
    (∫ U, F U ∂law g l β) =
      (∫ U, density g l β U * F U ∂prior g l) / Z g l β := by
  change (∫ U, F U ∂(prior g l).withDensity
    (fun U => ENNReal.ofReal (density g l β U / Z g l β))) = _
  rw [integral_withDensity_eq_integral_toReal_smul
    (((density_cont g l β).measurable.div_const _).ennreal_ofReal)
    (ae_of_all _ fun _ => ENNReal.ofReal_lt_top), ← integral_div]
  refine integral_congr_ae (ae_of_all _ fun U => ?_)
  dsimp only [density]
  rw [ENNReal.toReal_ofReal (div_pos (exp_pos _) (Z_pos g l β)).le, smul_eq_mul]
  ring

theorem half_ratio :
    log (mgf (law g l β) (action g l β) Finset.univ) =
      log (Z g l (β/2)) - log (Z g l β) := by
  unfold mgf
  rw [reweight, ← Real.log_div (Z_pos g l (β/2)).ne' (Z_pos g l β).ne']
  congr 2
  refine integral_congr_ae (ae_of_all _ fun U => ?_)
  dsimp only [density,weight,action]
  rw [← Real.exp_add, ← Finset.mul_sum, sum_price]
  congr 1
  ring

theorem public_moment {n : ℕ} (hL : l.val = 4*n) (hβ : 0 ≤ β)
    (cuts : FoldGram (mgf (law g l β) (action g l β)))
    {A B b : ℝ} (ha : 0 ≤ A) (hb : 0 ≤ B) (hbL : b ≤ B * l.val)
    (lower : -96*(l.val:ℝ)^4 - (3*(l.val:ℝ)^4+1)*b ≤ log (Z g l β))
    (upper : log (Z g l (β/2)) ≤ 3*((l.val:ℝ)^4-(l.val:ℝ)^3)*(A-b)) :
    Moment (wilsonLaw g l β (core g).probHaar) (action g l β) (exp (256*(96+3*A+4*B))) := by
  have hc (f : Face l.val) : Continuous (action g l β f) :=
    continuous_const.mul (price_cont g l f)
  refine of_site_cuts (law g l β) (action g l β) hL (site_from_fold hL cuts) (fun f => (hc f).measurable)
    (fun f U => mul_nonneg hβ ((core g).price_range _).1) ?_ ha hb hbL lower upper
    (half_ratio g l β)
  intro s
  have : Continuous (weight (action g l β) s) := by
    unfold weight
    exact Real.continuous_exp.comp ((continuous_finsetSum s fun f _ => hc f).div_const (2:ℝ))
  exact this.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)

#print axioms law_prob
#print axioms reweight
#print axioms half_ratio
#print axioms public_moment
end YangMills.Pacland.WilsonAnimals.PublicMoment
