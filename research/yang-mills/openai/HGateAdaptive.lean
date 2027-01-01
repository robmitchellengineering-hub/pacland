import Mathlib.Analysis.SpecialFunctions.Exp
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.LinearCombination
import Mathlib.Tactic.Ring

/-! Quaternion commutator and inverse-paired Metropolis bounds. -/
set_option autoImplicit false
noncomputable section
namespace YangMills.Pacland.HGateAdaptive

/-- The real part of p q p⁻¹ q⁻¹, p = (a,b,0,0), q = (u,x,y,z).
The other axes are cyclic permutations. -/
theorem commutator (a b u x y z : ℝ) (hp : a^2+b^2 = 1)
    (hq : u^2+x^2+y^2+z^2 = 1) :
    1 - (((a*u-b*x)*a + (a*x+b*u)*b)*u +
         ((a*x+b*u)*a - (a*u-b*x)*b)*x +
         ((a*y-b*z)*a - (a*z+b*y)*b)*y +
         ((a*z+b*y)*a + (a*y-b*z)*b)*z) =
      2*b^2*(y^2+z^2) := by
  linear_combination -(u^2+x^2+y^2+z^2)*hp - hq

theorem contraction (u x y z : ℝ) (hu : 117/125 ≤ u)
    (hq : u^2+x^2+y^2+z^2 = 1) (hy : x^2 ≤ y^2) (hz : x^2 ≤ z^2) :
    (1-u)/4 ≤ 2*(44/125:ℝ)^2*(y^2+z^2) ∧
    2*(44/125:ℝ)^2*(y^2+z^2) ≤ (1-u)/2 := by
  have hle : u ≤ 1 := by nlinarith [sq_nonneg x,sq_nonneg y,sq_nonneg z]
  constructor
  · nlinarith [mul_nonneg (sub_nonneg.mpr hle) (sub_nonneg.mpr hu)]
  · nlinarith [sq_nonneg (1-u),sq_nonneg x]

/-- At the first crossing of the price budget. -/
theorem crossing {d d' β : ℝ} (hb : 0 < β)
    (before : 1 < 6*β*d) (step : d/4 ≤ d') (after : 6*β*d' ≤ 1) :
    1/24 < β*d' ∧ β*d' ≤ 1/6 := by
  constructor
  · nlinarith [mul_le_mul_of_nonneg_left step hb.le]
  · linarith

def accept (x : ℝ) := min 1 (Real.exp (-x))

theorem pair_rate {a b : ℝ} (h : a+b ≤ 2) :
    Real.exp (-1) / 2 ≤ (accept a + accept b) / 2 := by
  have hn (t : ℝ) : 0 ≤ accept t := le_min zero_le_one (Real.exp_pos _).le
  have hx (t : ℝ) (ht : t ≤ 1) : Real.exp (-1) ≤ accept t :=
    le_min (Real.exp_le_one_iff.mpr (by norm_num)) (Real.exp_le_exp.mpr (neg_le_neg ht))
  rcases le_total a 1 with ha|ha
  · linarith [hx a ha,hn b]
  · linarith [hx b (by linarith),hn a]

#print axioms commutator
#print axioms contraction
#print axioms crossing
#print axioms pair_rate
end YangMills.Pacland.HGateAdaptive
