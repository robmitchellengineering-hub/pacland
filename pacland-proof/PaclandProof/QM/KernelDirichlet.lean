/-
Copyright (c) 2026 Rob Mitchell. All rights reserved.
Released under MIT license as described in the file LICENSE.
Authors: PACLAND contributors
-/
module

public import PaclandProof.QM.WilsonOscillation
public import Mathlib.MeasureTheory.Function.LocallyIntegrable
public import Mathlib.MeasureTheory.Group.Integral
public import Mathlib.MeasureTheory.Integral.Prod
public import Mathlib.Tactic.Ring
public import Mathlib.Tactic.Linarith

/-!
# A Dirichlet form on the full compact state space

The intended example is Haar probability on a compact metrizable group.
The kernel may also be on a space of slices. No reduction to angles is used.
The minorization must be estimated separately at each cutoff and volume.
-/

@[expose] public section

noncomputable section
open MeasureTheory
namespace QM

variable {X : Type*} [TopologicalSpace X] [CompactSpace X] [SecondCountableTopology X]
  [MeasurableSpace X] [BorelSpace X] (μ : Measure X) [IsProbabilityMeasure μ]

/-- Twice the quadratic form of I - K. Continuity on the compact product
supplies integrability of each summand separately before expansion. -/
theorem compact_dirichlet_identity (K : X × X → ℝ) (hK : Continuous K)
    (hs : ∀ x y, K (x, y) = K (y, x)) (hr : ∀ x, ∫ y, K (x, y) ∂μ = 1)
    (f : X → ℝ) (hf : Continuous f) :
    (∫ p, K p * (f p.1 - f p.2) ^ 2 ∂μ.prod μ) =
      2 * ((∫ x, f x ^ 2 ∂μ) - ∫ p, K p * (f p.1 * f p.2) ∂μ.prod μ) := by
  let A := fun p : X × X => K p * f p.1 ^ 2
  let B := fun p : X × X => K p * (f p.1 * f p.2)
  let C := fun p : X × X => K p * f p.2 ^ 2
  have int (g : X × X → ℝ) (h : Continuous g) : Integrable g (μ.prod μ) :=
    h.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have ha := int A (by unfold A; fun_prop)
  have hb := int B (by unfold B; fun_prop)
  have hc := int C (by unfold C; fun_prop)
  have row : (∫ p, A p ∂μ.prod μ) = ∫ x, f x ^ 2 ∂μ := by
    rw [integral_prod A ha]
    apply integral_congr_ae
    filter_upwards with x
    simp only [A, integral_mul_const, hr, one_mul]
  have col : (∫ p, C p ∂μ.prod μ) = ∫ x, f x ^ 2 ∂μ := by
    rw [integral_prod_symm C hc]
    apply integral_congr_ae
    filter_upwards with y
    simp only [C, integral_mul_const, show (∫ x, K (x, y) ∂μ) = 1 from by
      simp_rw [fun x => hs x y]; exact hr y, one_mul]
  have heq : (fun p : X × X => K p * (f p.1 - f p.2) ^ 2) =
      (fun p => A p - 2 * B p + C p) := by
    funext p
    unfold A B C
    ring
  have hab : Integrable (fun p => A p - 2 * B p) (μ.prod μ) := ha.sub (hb.const_mul 2)
  rw [heq, integral_add hab hc, integral_sub ha (hb.const_mul 2),
    integral_const_mul, row, col]
  unfold B
  ring

/-- A pointwise lower bound on the density yields a quantitative form gap
on the mean-zero subspace. The constant is allowed to depend on K. -/
theorem compact_dirichlet_gap (K : X × X → ℝ) (hK : Continuous K)
    (hs : ∀ x y, K (x, y) = K (y, x)) (hr : ∀ x, ∫ y, K (x, y) ∂μ = 1)
    {δ : ℝ} (hδ : ∀ p, δ ≤ K p) (f : X → ℝ) (hf : Continuous f)
    (hzero : ∫ x, f x ∂μ = 0) :
    δ * (∫ x, f x ^ 2 ∂μ) ≤
      (∫ x, f x ^ 2 ∂μ) - ∫ p, K p * (f p.1 * f p.2) ∂μ.prod μ := by
  let d := fun p : X × X => (f p.1 - f p.2) ^ 2
  have hd : Continuous d := by unfold d; fun_prop
  have hdInt := hd.integrable_of_hasCompactSupport (μ := μ.prod μ)
    (HasCompactSupport.of_compactSpace _)
  have hkInt := (hK.mul hd).integrable_of_hasCompactSupport (μ := μ.prod μ)
    (HasCompactSupport.of_compactSpace _)
  have hu := integral_mono (hdInt.const_mul δ) hkInt
    (fun p => mul_le_mul_of_nonneg_right (hδ p) (sq_nonneg _))
  have hi := compact_dirichlet_identity μ (fun _ => 1) continuous_const
    (fun _ _ => rfl) (by intro; simp) f hf
  simp only [one_mul, integral_prod_mul, hzero, zero_mul, sub_zero] at hi
  simp only [Pi.mul_apply, d] at hu
  rw [integral_const_mul, hi, compact_dirichlet_identity μ K hK hs hr f hf] at hu
  linarith

section Group

variable [Group X] [IsTopologicalGroup X] [Measure.IsMulLeftInvariant μ]

/-- One compact group variable. The trace function can be the real part of
a character, with d the representation dimension. -/
def groupTransferDensity (χ : X → ℝ) (β : ℝ) (p : X × X) : ℝ :=
  wilsonWeight β (χ (p.1⁻¹ * p.2)) / ∫ z, wilsonWeight β (χ z) ∂μ

/-- Quantitative form gap for continuous mean-zero functions on the *full*
group with Haar probability. No commutativity or discretization assumption.
This is one convolution kernel. Its constant deteriorates at weak coupling. -/
theorem group_transfer_form_gap {χ : X → ℝ} (hχ : Continuous χ)
    (heven : ∀ x, χ x⁻¹ = χ x) {d β : ℝ} (hd : ∀ x, |χ x| ≤ d) (hβ : 0 ≤ β)
    (f : X → ℝ) (hf : Continuous f) (hzero : ∫ x, f x ∂μ = 0) :
    Real.exp (-(2 * d * β)) * (∫ x, f x ^ 2 ∂μ) ≤
      (∫ x, f x ^ 2 ∂μ) - ∫ p, groupTransferDensity μ χ β p * (f p.1 * f p.2) ∂μ.prod μ := by
  let w : X → ℝ := fun x => wilsonWeight β (χ x)
  let Z := ∫ z, w z ∂μ
  have hw : Continuous w := (continuous_const.mul hχ).rexp
  have hwInt := hw.integrable_of_hasCompactSupport (μ := μ)
    (HasCompactSupport.of_compactSpace _)
  have hwPos : ∀ x, 0 < w x := fun _ => Real.exp_pos _
  have hZ : 0 < Z := by
    apply (integral_pos_iff_support_of_nonneg (fun x => (hwPos x).le) hwInt).mpr
    rw [show Function.support w = Set.univ from
      Set.eq_univ_of_forall (fun x => (hwPos x).ne'), measure_univ]
    exact zero_lt_one
  apply compact_dirichlet_gap μ _ _ _ _ _ f hf hzero
  · exact (hw.comp (continuous_fst.inv.mul continuous_snd)).div_const Z
  · intro x y
    simp only [groupTransferDensity]
    rw [← heven (x⁻¹ * y), mul_inv_rev, inv_inv]
  · intro x
    change (∫ y, w (x⁻¹ * y) / Z ∂μ) = 1
    rw [integral_div, integral_mul_left_eq_self, div_self hZ.ne']
  · intro p
    let g := p.1⁻¹ * p.2
    change Real.exp (-(2 * d * β)) ≤ w g / Z
    rw [le_div_iff₀ hZ]
    have lower (z : X) : Real.exp (-(2 * d * β)) * w z ≤ w g := by
      have h := (abs_le.mp (wilsonWeight_log_oscillation hβ (hd g) (hd z))).1
      rw [← le_div_iff₀ (hwPos z)]
      exact (Real.exp_le_exp.mpr h).trans_eq (Real.exp_log (div_pos (hwPos g) (hwPos z)))
    have h := integral_mono (hwInt.const_mul _) (integrable_const (w g)) lower
    rw [integral_const_mul, integral_const, probReal_univ, one_smul] at h
    exact h

end Group
end QM
