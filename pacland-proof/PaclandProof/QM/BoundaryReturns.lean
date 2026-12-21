/-
Copyright (c) 2026 Rob Mitchell. All rights reserved.
Released under MIT license as described in the file LICENSE.
Authors: PACLAND contributors
-/
module

public import Mathlib.Analysis.InnerProductSpace.Basic
public import Mathlib.Analysis.Fourier.Inversion
public import Mathlib.Analysis.SpecialFunctions.ImproperIntegrals
public import Mathlib.MeasureTheory.Integral.Prod
public import Mathlib.Tactic.FieldSimp
public import Mathlib.Tactic.Ring

/-!
# Real-time boundary returns and positive energy

Recover Euclidean heat pairings from real-time correlation functions by a Cauchy
average. The Fourier transform convention here has a factor of 2π, while the
translation characteristic function uses angular frequency.
-/

open MeasureTheory Set FourierTransform
open scoped Real

@[expose] public section
noncomputable section
namespace QM.BoundaryReturns

/-- Physical-time density at positive Euclidean time s. -/
def weight (s t : ℝ) : ℝ := s / (Real.pi * (s ^ 2 + t ^ 2))

theorem weight_integrable {s : ℝ} (hs : 0 < s) : Integrable (weight s) := by
  have h := (integrable_inv_one_add_mul_sq (inv_ne_zero hs.ne')).const_mul
    (1 / (Real.pi * s))
  refine h.congr (ae_of_all _ fun t => ?_)
  change 1 / (Real.pi * s) * (1 + (s⁻¹ * t) ^ 2)⁻¹ = weight s t
  unfold weight
  field_simp

private def damp (a x : ℝ) : ℂ := (Real.exp (-(a * |x|)) : ℂ)

private theorem damp_int {a : ℝ} (ha : 0 < a) : Integrable (damp a) := by
  have hl : IntegrableOn (damp a) (Iic 0) :=
    (integrableOn_exp_mul_Iic ha 0).ofReal.congr
      (by filter_upwards [ae_restrict_mem measurableSet_Iic] with x hx
          simp [damp, abs_of_nonpos (show x ≤ 0 from hx)])
  have hr : IntegrableOn (damp a) (Ioi 0) :=
    (integrableOn_exp_mul_Ioi (neg_lt_zero.mpr ha) 0).ofReal.congr
      (by filter_upwards [ae_restrict_mem measurableSet_Ioi] with x hx
          simp [damp, abs_of_pos (show 0 < x from hx)])
  simpa [Iic_union_Ioi] using hl.union hr

private lemma fraction {a : ℝ} (ha : 0 < a) (z : ℝ) :
    1 / ((a : ℂ) - z * Complex.I) + -1 / (-(a : ℂ) - z * Complex.I) =
    ((2 * a / (a ^ 2 + z ^ 2) : ℝ) : ℂ) := by
  have h1 : (a : ℂ) - z * Complex.I ≠ 0 := by
    intro h
    exact ha.ne' (by simpa using congrArg Complex.re h)
  have h2 : -(a : ℂ) - z * Complex.I ≠ 0 := by
    intro h
    exact ha.ne' (by simpa using congrArg Complex.re h)
  have h3 : (↑(a ^ 2 + z ^ 2) : ℂ) ≠ 0 := by exact_mod_cast
    (show a ^ 2 + z ^ 2 ≠ 0 from by positivity)
  rw [Complex.ofReal_div]
  field_simp
  push_cast
  ring_nf
  simp [Complex.I_sq]

private theorem damp_transform {a : ℝ} (ha : 0 < a) (w : ℝ) :
    𝓕 (damp a) w = ((2 * a / (a ^ 2 + (2 * Real.pi * w) ^ 2) : ℝ) : ℂ) := by
  let z := 2 * Real.pi * w
  let g := fun x : ℝ => Complex.exp (↑(-2 * Real.pi * x * w) * Complex.I) • damp a x
  let b := (a : ℂ) - z * Complex.I
  let c := -(a : ℂ) - z * Complex.I
  have hb : 0 < b.re := by simpa [b] using ha
  have hc : c.re < 0 := by simpa [c] using ha
  have hg : Integrable g := by
    refine (damp_int ha).norm.mono' (by unfold g damp; fun_prop) (ae_of_all _ fun x => ?_)
    simp only [g, smul_eq_mul, norm_mul, Complex.norm_exp_ofReal_mul_I, one_mul, le_refl]
  have hl : EqOn g (fun x => Complex.exp (b * x)) (Iic (0 : ℝ)) := by
    intro x hx
    simp only [g, damp, b, z, abs_of_nonpos (show x ≤ 0 from hx), smul_eq_mul,
      Complex.ofReal_exp, ← Complex.exp_add]
    congr 1
    push_cast
    ring
  have hr : EqOn g (fun x => Complex.exp (c * x)) (Ioi (0 : ℝ)) := by
    intro x hx
    simp only [g, damp, c, z, abs_of_pos (show 0 < x from hx), smul_eq_mul,
      Complex.ofReal_exp, ← Complex.exp_add]
    congr 1
    push_cast
    ring
  rw [Real.fourier_real_eq_integral_exp_smul, ← integral_add_compl measurableSet_Iic hg,
    compl_Iic, setIntegral_congr_fun measurableSet_Iic hl,
    setIntegral_congr_fun measurableSet_Ioi hr, integral_exp_mul_complex_Iic hb,
    integral_exp_mul_complex_Ioi hc]
  simp only [Complex.ofReal_zero, mul_zero, Complex.exp_zero]
  exact fraction ha z

private theorem weight_transform {s : ℝ} (hs : 0 < s) (w : ℝ) :
    𝓕 (damp (2 * Real.pi * s)) w = (weight s w : ℂ) := by
  rw [damp_transform (by positivity)]
  congr 1
  unfold weight
  field_simp

theorem weight_nonneg {s : ℝ} (hs : 0 < s) (t : ℝ) : 0 ≤ weight s t := by
  unfold weight
  positivity

/-- Fourier inversion recovers the heat multiplier, including the zero-energy atom. -/
theorem weight_cos {s : ℝ} (hs : 0 < s) (E : ℝ) :
    (∫ t : ℝ, weight s t * Real.cos (t * E)) = Real.exp (-(s * |E|)) := by
  let a := 2 * Real.pi * s
  let x := E / (2 * Real.pi)
  have ha : 0 < a := by unfold a; positivity
  have hF : 𝓕 (damp a) = fun t => (weight s t : ℂ) := funext (weight_transform hs)
  have hfi : Integrable (𝓕 (damp a)) := hF.symm ▸ (weight_integrable hs).ofReal
  have hinv := (damp_int ha).fourierInv_fourier_eq hfi
    (show ContinuousAt (damp a) x from
      (show Continuous (damp a) by unfold damp; fun_prop).continuousAt)
  rw [Real.fourierInv_eq_fourier_neg, hF, Real.fourier_real_eq_integral_exp_smul] at hinv
  let g := fun t : ℝ => Complex.exp (↑(-2 * Real.pi * t * -x) * Complex.I) •
    (weight s t : ℂ)
  have hi : Integrable g := by
    refine (weight_integrable hs).norm.mono' (by unfold g weight; fun_prop)
      (ae_of_all _ fun t => ?_)
    simp only [g, smul_eq_mul, norm_mul, Complex.norm_exp_ofReal_mul_I, one_mul,
      Complex.norm_real, le_refl]
  have hax : a * |x| = s * |E| := by
    unfold a x
    rw [abs_div, abs_of_pos (show 0 < 2 * Real.pi from by positivity)]
    field_simp
  calc
    _ = ∫ t, RCLike.re (g t) := by
      refine integral_congr_ae (ae_of_all _ fun t => ?_)
      change _ = (g t).re
      have ht : -2 * Real.pi * t * -x = t * E := by unfold x; field_simp
      simp only [g, ht, smul_eq_mul, Complex.mul_re, Complex.exp_ofReal_mul_I_re,
        Complex.ofReal_re, Complex.ofReal_im, mul_zero, sub_zero]
      exact mul_comm _ _
    _ = _ := by
      rw [integral_re hi]
      change (∫ t, g t).re = _
      change (∫ t, g t) = damp a x at hinv
      rw [hinv, damp, hax, Complex.ofReal_re]

theorem weight_mass {s : ℝ} (hs : 0 < s) : (∫ t, weight s t) = 1 := by
  simpa using weight_cos hs 0

/-- A finite spectral measure, with no density or discreteness assumption. -/
theorem heat_of_cosine {P : Type*} [MeasurableSpace P] (μ : Measure P)
    [IsFiniteMeasure μ] {energy : P → ℝ} (hm : Measurable energy)
    (hp : ∀ᵐ p ∂μ, 0 ≤ energy p) {s : ℝ} (hs : 0 < s) :
    (∫ p, Real.exp (-(s * energy p)) ∂μ) =
      ∫ t : ℝ, weight s t * (∫ p, Real.cos (t * energy p) ∂μ) := by
  let g (p : P) (t : ℝ) := weight s t * Real.cos (t * energy p)
  have hi : Integrable (Function.uncurry g) (μ.prod volume) := by
    refine ((weight_integrable hs).comp_snd (μ := μ)).mono'
      (by unfold Function.uncurry g weight; fun_prop) (ae_of_all _ fun z => ?_)
    simp only [Function.uncurry, g, Real.norm_eq_abs, abs_mul,
      abs_of_nonneg (weight_nonneg hs _)]
    exact mul_le_of_le_one_right (weight_nonneg hs _) (Real.abs_cos_le_one _)
  calc
    _ = ∫ p, (∫ t : ℝ, g p t) ∂μ := by
      apply integral_congr_ae
      filter_upwards [hp] with p h
      unfold g
      rw [weight_cos hs, abs_of_nonneg h]
    _ = _ := by
      rw [integral_integral_swap hi]
      simp only [g, integral_const_mul]


/-- Average across phases and across physical time in either order. Continuity
is required only for fixed real time. There is no global bound across words. -/
theorem average_weight {X : Type*} [MetricSpace X] [CompactSpace X]
    [MeasurableSpace X] [BorelSpace X] (ν : Measure X) [IsFiniteMeasure ν]
    (F : X → ℝ → ℝ) (hc : ∀ t, Continuous fun i => F i t)
    (hm : ∀ i, Measurable (F i)) {M : ℝ} (hb : ∀ i t, |F i t| ≤ M)
    {s : ℝ} (hs : 0 < s) :
    (∫ i, (∫ t : ℝ, weight s t * F i t) ∂ν) =
      ∫ t : ℝ, weight s t * (∫ i, F i t ∂ν) := by
  let g (i : X) (t : ℝ) := weight s t * F i t
  have hg : Measurable (Function.uncurry g) := by
    apply measurable_uncurry_of_continuous_of_measurable
    · exact fun t => continuous_const.mul (hc t)
    · exact fun i => (show Measurable (weight s) by unfold weight; fun_prop).mul (hm i)
  have hi : Integrable (Function.uncurry g) (ν.prod volume) := by
    refine (((weight_integrable hs).mul_const M).comp_snd (μ := ν)).mono'
      hg.aestronglyMeasurable (ae_of_all _ fun z => ?_)
    simp only [Function.uncurry, g, Real.norm_eq_abs, abs_mul, abs_of_nonneg (weight_nonneg hs _)]
    exact mul_le_mul_of_nonneg_left (hb _ _) (weight_nonneg hs _)
  rw [integral_integral_swap hi]
  simp only [g, integral_const_mul]

/-- Equation (5) for a family of positive-energy scalar spectral measures.
An unselected boundary function B need only agree with the mean at fixed time. -/
theorem heat_of_boundary {X P : Type*} [MetricSpace X] [CompactSpace X]
    [MeasurableSpace X] [BorelSpace X] [MeasurableSpace P]
    (ν : Measure X) [IsFiniteMeasure ν] (μ : X → Measure P) [∀ i, IsFiniteMeasure (μ i)]
    {energy : P → ℝ} (hm : Measurable energy) (hp : ∀ i, ∀ᵐ p ∂μ i, 0 ≤ energy p)
    (F : X → ℝ → ℝ) (B : ℝ → ℝ)
    (hf : ∀ i t, F i t = ∫ p, Real.cos (t * energy p) ∂μ i)
    (hc : ∀ t, Continuous fun i => F i t)
    (hb : ∀ t, (∫ i, F i t ∂ν) = B t) {s : ℝ} (hs : 0 < s) :
    (∫ i, (∫ p, Real.exp (-(s * energy p)) ∂μ i) ∂ν) =
      ∫ t : ℝ, weight s t * B t := by
  have hfm : ∀ i, Measurable (F i) := by
    intro i
    simp_rw [show F i = fun t => ∫ p, Real.cos (t * energy p) ∂μ i from funext (hf i)]
    have h : Measurable (fun z : ℝ × P => Real.cos (z.1 * energy z.2)) := by fun_prop
    exact (h.stronglyMeasurable.integral_prod_right').measurable
  obtain ⟨M, hM⟩ := (isCompact_range (hc 0)).bddAbove
  have hbd (i : X) (t : ℝ) : |F i t| ≤ M := by
    apply le_trans _ (hM (mem_range_self i))
    rw [hf, hf]
    simp only [zero_mul, Real.cos_zero]
    rw [← Real.norm_eq_abs]
    apply (norm_integral_le_integral_norm _).trans
    refine integral_mono_of_nonneg (ae_of_all _ fun p => norm_nonneg _)
      (integrable_const _) (ae_of_all _ fun p => ?_)
    dsimp only
    rw [Real.norm_eq_abs]
    exact Real.abs_cos_le_one _
  calc
    _ = ∫ i, (∫ t : ℝ, weight s t * F i t) ∂ν := by
      refine integral_congr_ae (ae_of_all _ fun i => ?_)
      dsimp only
      rw [heat_of_cosine (μ i) hm (hp i) hs]
      simp_rw [hf]
    _ = _ := by
      rw [average_weight ν F hc hfm hbd hs]
      simp_rw [hb]


section Words

variable {I J : Type*} [Fintype I] [Fintype J]

/-- The two lists can have different lengths. Conjugate coefficients on the left. -/
def pairSum (c : I → ℂ) (d : J → ℂ) (K : I → J → ℂ) : ℂ :=
  ∑ i, ∑ j, star (c i) * (d j * K i j)

theorem word_pairing {H : Type*} [NormedAddCommGroup H] [InnerProductSpace ℂ H]
    (c : I → ℂ) (d : J → ℂ) (v : I → H) (w : J → H) (U : H →L[ℂ] H)
    (K : I → J → ℂ) (hk : ∀ i j, inner ℂ (v i) (U (w j)) = K i j) :
    inner ℂ (∑ i, c i • v i) (U (∑ j, d j • w j)) = pairSum c d K := by
  simp only [pairSum, map_sum, map_smul, sum_inner, inner_sum,
    inner_smul_left, inner_smul_right, hk, Finset.mul_sum]
  rw [Finset.sum_comm]
  apply Finset.sum_congr rfl
  intro i _
  apply Finset.sum_congr rfl
  intro j _
  exact mul_left_comm _ _ _

variable {X : Type*} [MetricSpace X] [CompactSpace X] [MeasurableSpace X] [BorelSpace X]
  (ν : Measure X) [IsFiniteMeasure ν]

theorem pairSum_mean (c : I → ℂ) (d : J → ℂ)
    (K : X → I → J → ℂ) (hc : ∀ i j, Continuous fun ξ => K ξ i j) :
    (∫ ξ, pairSum c d (K ξ) ∂ν) =
      pairSum c d (fun i j => ∫ ξ, K ξ i j ∂ν) := by
  have hi (i : I) (j : J) : Integrable (fun ξ => star (c i) * (d j * K ξ i j)) ν :=
    (((hc i j).integrable_of_hasCompactSupport
      (HasCompactSupport.of_compactSpace _)).const_mul _).const_mul _
  unfold pairSum
  rw [integral_finsetSum _ (fun i _ => integrable_finsetSum _ fun j _ => hi i j)]
  apply Finset.sum_congr rfl
  intro i _
  dsimp only
  rw [integral_finsetSum _ (fun j _ => hi i j)]
  simp only [integral_const_mul]

/-- Recover the real cosine transform from a complex matrix coefficient. -/
theorem re_translation {P : Type*} [MeasurableSpace P] (μ : Measure P) [IsFiniteMeasure μ]
    {energy : P → ℝ} (hm : Measurable energy) (t : ℝ) :
    (∫ p, Complex.exp (↑(t * energy p) * Complex.I) ∂μ).re =
      ∫ p, Real.cos (t * energy p) ∂μ := by
  have hi : Integrable (fun p => Complex.exp (↑(t * energy p) * Complex.I)) μ := by
    refine (integrable_const (1 : ℝ)).mono' (by fun_prop) (ae_of_all _ fun p => ?_)
    simp only [Complex.norm_exp_ofReal_mul_I, le_refl]
  simpa only [RCLike.re_to_complex, Complex.exp_ofReal_mul_I_re] using
    (integral_re hi).symm

/-- The time-zero term is a real boundary value, never a singular density. -/
def reading (B : ℝ → ℝ) (s : ℝ) : ℝ :=
  if s = 0 then B 0 else ∫ t, weight s t * B t

/-- Finite common words. The input boundary values are the unselected pairings
of single words. Energy is measured in the same representation as U. -/
theorem word_heat {P : Type*} [MeasurableSpace P]
    {H : X → Type*} [∀ ξ, NormedAddCommGroup (H ξ)]
    [∀ ξ, InnerProductSpace ℂ (H ξ)] (v : ∀ ξ, I → H ξ) (U : ∀ ξ, ℝ → H ξ →L[ℂ] H ξ)
    (K : X → ℝ → I → I → ℂ) (B : ℝ → I → I → ℂ)
    (hk : ∀ ξ t i j, inner ℂ (v ξ i) (U ξ t (v ξ j)) = K ξ t i j)
    (hc : ∀ t i j, Continuous fun ξ => K ξ t i j)
    (hb : ∀ t i j, (∫ ξ, K ξ t i j ∂ν) = B t i j)
    (c : I → ℂ) (μ : X → Measure P) [∀ ξ, IsFiniteMeasure (μ ξ)]
    {energy : P → ℝ} (hm : Measurable energy) (hp : ∀ ξ, ∀ᵐ p ∂μ ξ, 0 ≤ energy p)
    (hspec : ∀ ξ t, let w := ∑ i, c i • v ξ i
      inner ℂ w (U ξ t w) = ∫ p, Complex.exp (↑(t * energy p) * Complex.I) ∂μ ξ)
    {s : ℝ} (hs : 0 ≤ s) :
    (∫ ξ, (∫ p, Real.exp (-(s * energy p)) ∂μ ξ) ∂ν) =
      reading (fun t => (pairSum c c (B t)).re) s := by
  let F (ξ : X) (t : ℝ) := (pairSum c c (K ξ t)).re
  have hf (ξ : X) (t : ℝ) : F ξ t = ∫ p, Real.cos (t * energy p) ∂μ ξ := by
    unfold F
    rw [← word_pairing c c (v ξ) (v ξ) (U ξ t) _ (hk ξ t), hspec ξ t, re_translation _ hm]
  have hcont (t : ℝ) : Continuous fun ξ => pairSum c c (K ξ t) := by
    unfold pairSum
    exact continuous_finsetSum _ fun i _ => continuous_finsetSum _ fun j _ =>
      continuous_const.mul (continuous_const.mul (hc t i j))
  have hmean (t : ℝ) : (∫ ξ, F ξ t ∂ν) = (pairSum c c (B t)).re := by
    have hi := (hcont t).integrable_of_hasCompactSupport (μ := ν)
      (HasCompactSupport.of_compactSpace _)
    have he := integral_re hi
    simp only [RCLike.re_to_complex] at he
    unfold F
    rw [he, pairSum_mean ν c c (fun ξ => K ξ t) (hc t)]
    simp_rw [hb]
  rcases hs.eq_or_lt with h | h
  · subst s
    simp only [reading, ite_true]
    rw [← hmean]
    simp_rw [hf]
    simp
  · simp only [reading, h.ne', ↓reduceIte]
    exact heat_of_boundary ν μ hm hp F _ hf
      (fun t => Complex.continuous_re.comp (hcont t)) hmean h

end Words

end QM.BoundaryReturns
