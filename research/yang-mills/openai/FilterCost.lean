import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
namespace YangMills.Pacland.FilterCost
open Finset

-- The constant term of the Taylor jet at c is one.
theorem charge {ι : Type} (s : Finset ι) (p : ι → ℝ) (d : ι → ℕ)
    {c ρ : ℝ} (hc : 0 ≤ c) (h : c ≤ ρ) (hit : ∑ i ∈ s, p i*c^(d i) = 1) :
    1 ≤ ∑ i ∈ s, |p i| *ρ^(d i) := by
  rw [← hit]
  exact sum_le_sum fun i _ => mul_le_mul (le_abs_self _) (pow_le_pow_left₀ hc h _)
    (pow_nonneg hc _) (abs_nonneg _)

theorem entry_floor {ι : Type} (s : Finset ι) (p : ι → ℝ) (d : ι → ℕ)
    {c ρ a : ℝ} (hc : 0 ≤ c) (h : c ≤ ρ) (ha : 0 ≤ a)
    (hit : ∑ i ∈ s, p i*c^(d i) = 1) (B : ι → ι → ℝ)
    (lower : ∀ i ∈ s, ∀ j ∈ s, a * ρ^(d i+d j) ≤ B i j) :
    a ≤ ∑ i ∈ s, ∑ j ∈ s, |p i| * |p j| * B i j := by
  have hh := charge s p d hc h hit
  calc
    a ≤ a * ((∑ i ∈ s, |p i| *ρ^(d i)) * ∑ i ∈ s, |p i| *ρ^(d i)) :=
      le_mul_of_one_le_right ha (one_le_mul_of_one_le_of_one_le hh hh)
    _ = ∑ i ∈ s, ∑ j ∈ s, |p i| *|p j| *(a*ρ^(d i+d j)) := by
      rw [sum_mul, mul_sum]
      apply sum_congr rfl
      intro i _
      rw [mul_sum, mul_sum]
      apply sum_congr rfl
      intro j _
      rw [pow_add]; ring
    _ ≤ _ := sum_le_sum fun i hi => sum_le_sum fun j hj =>
      mul_le_mul_of_nonneg_left (lower i hi j hj) (by positivity)

#print axioms charge
#print axioms entry_floor
end YangMills.Pacland.FilterCost

namespace YangMills.Pacland.FilterCost
-- u: paired residual, v: differentiated boundary amplitude,
-- z: any parameter tangent. Inner products are real.
theorem projected {E D V Z U W : ℝ} (stationary : U = 0)
    (positive : ∀ a b : ℝ, 0 ≤ E + 2*a*D + 2*b*U + a^2*V + 2*a*b*W + b^2*Z)
    (t : ℝ) :
    D^2 ≤ E * (V - 2*t*W + t^2*Z) := by
  subst U
  let L := V - 2*t*W + t^2*Z
  have h (a : ℝ) : 0 ≤ E + 2*a*D + a^2*L := by
    unfold L
    linarith [positive a (-a*t)]
  have hL : 0 ≤ L := by
    by_contra! hl
    have h0 : 0 ≤ E := by linarith [h 0]
    have ha := h ((E+1-L)/(-L))
    have hb := h (-((E+1-L)/(-L)))
    have step : 0 ≤ E + ((E+1-L)/(-L))^2*L := by linarith
    have neg : 0 < -L := by linarith
    field_simp at step
    have extra := mul_nonpos_of_nonneg_of_nonpos step hl.le
    rw [add_mul, div_mul_cancel₀ _ hl.ne] at extra
    nlinarith [mul_nonpos_of_nonneg_of_nonpos h0 hl.le]
  change D^2 ≤ E*L
  by_cases l : L = 0
  · rw [l] at h ⊢
    by_cases hd : D = 0
    · simp [hd]
    have aux := h (-(E+1)/D)
    rw [mul_assoc 2, div_mul_cancel₀ _ hd] at aux
    linarith [h 0]
  have aux := h (-D/L)
  have hp := lt_of_le_of_ne hL (Ne.symm l)
  field_simp at aux
  linarith
#print axioms projected
end YangMills.Pacland.FilterCost
