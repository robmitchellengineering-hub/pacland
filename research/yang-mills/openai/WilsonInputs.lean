import PublicMoment

/-! The remaining Wilson-specific obligations, packaged: an instance of
`WilsonInputs` (the FoldGram site-cut, the tree lower bound, the slab upper
bound, and the ball constants A, B with b ≤ B·L) discharges `Moment` on the
actual Wilson law. -/
set_option autoImplicit false
noncomputable section
namespace YangMills.Pacland.WilsonAnimals.PublicMoment
open MeasureTheory Real SiteMoment

/-- The remaining obligations, as a single named structure. -/
structure WilsonInputs (g : GaugeGroup) (l : ℕ+) (β : ℝ) where
  A : ℝ
  B : ℝ
  b : ℝ
  ha : 0 ≤ A
  hb : 0 ≤ B
  hbL : b ≤ B * (l.val : ℝ)
  foldGram : FoldGram (mgf (law g l β) (action g l β))
  lower : -96*(l.val:ℝ)^4 - (3*(l.val:ℝ)^4+1)*b ≤ log (Z g l β)
  upper : log (Z g l (β/2)) ≤ 3*((l.val:ℝ)^4-(l.val:ℝ)^3)*(A-b)

/-- One `WilsonInputs` per (g,l,β) with L = 4n discharges the joint exponential
moment `Moment` on the actual Wilson law — the last premise of `WilsonAnimals`. -/
theorem wilson_moment (g : GaugeGroup) (l : ℕ+) (β : ℝ) {n : ℕ}
    (hL : l.val = 4*n) (hβ : 0 ≤ β) (inp : WilsonInputs g l β) :
    Moment (wilsonLaw g l β (core g).probHaar) (action g l β) (exp (256*(96+3*inp.A+4*inp.B))) :=
  public_moment g l β hL hβ inp.foldGram inp.ha inp.hb inp.hbL inp.lower inp.upper

end YangMills.Pacland.WilsonAnimals.PublicMoment
