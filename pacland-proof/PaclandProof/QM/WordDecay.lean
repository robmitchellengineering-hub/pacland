/-
Copyright (c) 2026 Rob Mitchell. All rights reserved.
Released under MIT license as described in the file LICENSE.
Authors: PACLAND contributors
-/
module

public import PaclandProof.QM.PhaseGap

/-!
# A long-time test on individual words

Assume a common q in (0,1). For each word and each positive tolerance, just
one mean drop smaller than the tolerance times q ^ n suffices. The time may
depend on the word and tolerance. The words need only have dense linear span.
The needed estimate for the interacting Wilson fields remains a hypothesis.
-/

open Filter MeasureTheory Topology
open scoped InnerProductSpace
open QM.PhaseGap

@[expose] public section
noncomputable section
namespace QM.WordDecay

variable {X : Type*} [TopologicalSpace X] [CompactSpace X]
  [MeasurableSpace X] [BorelSpace X] {ν : Measure X}
  [IsProbabilityMeasure ν] [ν.IsOpenPosMeasure]

/-- A visible positive lower bound anywhere forces a positive mean at that scale. -/
theorem vanish_of_small_readings {b : X → ℝ} {D : ℕ → X → ℝ} {q : ℝ}
    (hb : Continuous b) (hb0 : ∀ i, 0 ≤ b i) (hD : ∀ n, Continuous (D n))
    (lower : ∀ n i, q ^ n * b i ≤ D n i)
    (small : ∀ ε : ℝ, 0 < ε → ∃ n, (∫ i, D n i ∂ν) < ε * q ^ n) :
    ∀ i, b i = 0 := by
  have hi := hb.integrable_of_hasCompactSupport (μ := ν) (HasCompactSupport.of_compactSpace _)
  have hz : (∫ i, b i ∂ν) = 0 := by
    refine le_antisymm (le_of_not_gt ?_) (integral_nonneg hb0)
    intro hp
    obtain ⟨n, hn⟩ := small _ hp
    rw [mul_comm, ← integral_const_mul] at hn
    exact (not_lt.mpr (integral_mono (hi.const_mul _)
      ((hD n).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
      (lower n))) hn
  have hae : b =ᵐ[ν] 0 := (integral_eq_zero_iff_of_nonneg hb0 hi).mp hz
  exact fun i => congrFun (Measure.eq_of_ae_eq hae hb continuous_const) i

section Operator
variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [CompleteSpace E]

private theorem lower_scalar {x q : ℝ} (hx : x ∈ Set.Icc (0 : ℝ) 1)
    (hq : 0 ≤ q) (k n : ℕ) :
    q ^ n * (x ^ (k+1) * (1-x) - q * (x ^ k * (1-x))) ≤ x ^ n * (1-x) := by
  rw [show q ^ n * (x ^ (k+1) * (1-x) - q * (x ^ k * (1-x))) =
         q ^ n * (x^k * (x-q)) * (1-x) by rw [pow_succ]; ring]
  apply mul_le_mul_of_nonneg_right _ (sub_nonneg.mpr hx.2)
  rcases le_total x q with h | h
  · exact (mul_nonpos_of_nonneg_of_nonpos (pow_nonneg hq n)
      (mul_nonpos_of_nonneg_of_nonpos (pow_nonneg hx.1 k) (sub_nonpos.mpr h))).trans
      (pow_nonneg hx.1 n)
  · exact (mul_le_of_le_one_right (pow_nonneg hq n)
      ((mul_le_of_le_one_left (sub_nonneg.mpr h) (pow_le_one₀ hx.1 hx.2)).trans
        ((sub_le_self x hq).trans hx.2))).trans (pow_le_pow_left₀ hq h n)

/-- Every later violation of a step bound gives a lower bound at all times. -/
theorem shifted_lower (T : E →L[ℂ] E) (hT : IsSelfAdjoint T)
    (hs : spectrum ℝ T ⊆ Set.Icc 0 1) (v : E) {q : ℝ} (hq : 0 ≤ q) (k n : ℕ) :
    q ^ n * max (dropAt T v (k+1) - q * dropAt T v k) 0 ≤ dropAt T v n := by
  let f (l : ℕ) := fun x : ℝ => x ^ l * (1 - x)
  have hpos : 0 ≤ cfc (f n) T := by
    apply cfc_nonneg
    exact fun x hx => mul_nonneg (pow_nonneg (hs hx).1 n) (sub_nonneg.mpr (hs hx).2)
  have hle : cfc (fun x => q ^ n * (f (k+1) x - q * f k x)) T ≤ cfc (f n) T := by
    apply (cfc_le_iff (fun x => q ^ n * (f (k+1) x - q * f k x)) (f n) T).mpr
    exact fun _ hx => lower_scalar (hs hx) hq k n
  rw [cfc_const_mul (q ^ n) (fun x => f (k+1) x - q * f k x) T,
    cfc_sub (f (k+1)) (fun x => q * f k x) T, cfc_const_mul q (f k) T] at hle
  rw [mul_max_of_nonneg _ _ (pow_nonneg hq n), mul_zero]
  apply max_le _ ((ContinuousLinearMap.nonneg_iff_isPositive.mp hpos).re_inner_nonneg_left v)
  have he := (ContinuousLinearMap.le_def.mp hle).re_inner_nonneg_left v
  change 0 ≤ (inner ℂ ((cfc (f n) T - q ^ n •
    (cfc (f (k+1)) T - q • cfc (f k) T)) v) v).re at he
  simp only [sub_apply, smul_apply,
    inner_sub_left, inner_smul_left_eq_smul, Complex.sub_re, Complex.smul_re] at he
  exact sub_nonneg.mp he

/-- Word-dependent constants extend to the whole linear span by positivity. -/
theorem decay_on_span (T : E →L[ℂ] E) (hT : IsSelfAdjoint T)
    (hs : spectrum ℝ T ⊆ Set.Icc 0 1) {q : ℝ}
    {W : Type*} (v : W → E)
    (rate : ∀ w, ∃ C : ℝ, ∀ n, dropAt T (v w) n ≤ C * q ^ n)
    {u : E} (hu : u ∈ Submodule.span ℂ (Set.range v)) :
    ∃ C : ℝ, ∀ n, dropAt T u n ≤ C * q ^ n := by
  induction hu using Submodule.span_induction with
  | mem x h =>
    obtain ⟨w, rfl⟩ := h
    exact rate w
  | zero => exact ⟨0, fun n => by simp [dropAt]⟩
  | add x y _ _ ix iy =>
    obtain ⟨C, hx⟩ := ix
    obtain ⟨B, hy⟩ := iy
    refine ⟨2*(C+B), fun n => ?_⟩
    have hp : 0 ≤ dropAt T (x-y) n :=
      le_trans (mul_nonneg (pow_nonneg (show (0 : ℝ) ≤ 1 from zero_le_one) n)
        (le_max_right _ _)) (dropAt_lower T hT hs (x-y) zero_le_one n)
    have par : dropAt T (x+y) n + dropAt T (x-y) n =
        2 * (dropAt T x n + dropAt T y n) := by
      simp only [dropAt, map_add, map_sub, inner_add_left, inner_add_right,
        inner_sub_left, inner_sub_right, Complex.add_re, Complex.sub_re]
      ring
    linarith [hx n, hy n]
  | smul a x _ ih =>
    obtain ⟨C, hx⟩ := ih
    have fac : 0 ≤ a.re ^ 2 + a.im ^ 2 := add_nonneg (sq_nonneg _) (sq_nonneg _)
    refine ⟨(a.re ^ 2 + a.im ^ 2)*C, fun n => ?_⟩
    have he : dropAt T (a • x) n = (a.re ^ 2 + a.im ^ 2) * dropAt T x n := by
      simp only [dropAt, map_smul, inner_smul_left, inner_smul_right,
        Complex.mul_re, Complex.mul_im, Complex.conj_re, Complex.conj_im]
      ring
    rw [he, mul_assoc]
    exact mul_le_mul_of_nonneg_left (hx n) fac

end Operator

/-- A common q and individually chosen small readings suffice for every phase.
Only the complex linear span of the measured vectors has to be dense. -/
theorem spectrum_of_word_readings
    {H : X → Type*} [∀ i, NormedAddCommGroup (H i)]
    [∀ i, InnerProductSpace ℂ (H i)] [∀ i, CompleteSpace (H i)]
    (T : ∀ i, H i →L[ℂ] H i) (hT : ∀ i, IsSelfAdjoint (T i))
    (hs : ∀ i, spectrum ℝ (T i) ⊆ Set.Icc 0 1)
    {W : Type*} (v : ∀ i, W → H i)
    (hd : ∀ i, Dense (Submodule.span ℂ (Set.range (v i)) : Set (H i)))
    (hD : ∀ w n, Continuous (fun i => dropAt (T i) (v i w) n))
    {q : ℝ} (hq : 0 < q) (hlt : q < 1)
    (small : ∀ w, ∀ ε : ℝ, 0 < ε → ∃ n,
      (∫ i, dropAt (T i) (v i w) n ∂ν) < ε * q ^ n) :
    0 < 1 - q ∧ ∀ i, spectrum ℝ (T i) ⊆ Set.Icc 0 q ∪ {1} := by
  have step (w : W) (k : ℕ) (i : X) :
      dropAt (T i) (v i w) (k+1) ≤ q * dropAt (T i) (v i w) k := by
    let D := fun n j => dropAt (T j) (v j w) n
    let b := fun j => max (D (k+1) j - q * D k j) 0
    have hb : Continuous b :=
      ((hD w (k+1)).sub (continuous_const.mul (hD w k))).max continuous_const
    have hz := vanish_of_small_readings (ν := ν) (D := D) hb (fun _ => le_max_right _ _)
      (hD w) (fun n j => shifted_lower (T j) (hT j) (hs j) (v j w) hq.le k n) (small w) i
    exact sub_nonpos.mp ((le_max_left _ _).trans_eq hz)
  refine ⟨sub_pos.mpr hlt, ?_⟩
  intro i
  have rate (w : W) : ∃ C : ℝ, ∀ n, dropAt (T i) (v i w) n ≤ C * q ^ n := by
    refine ⟨dropAt (T i) (v i w) 0, fun n => ?_⟩
    induction n with
    | zero => simp
    | succ n ih =>
      apply (step w n i).trans
      rw [pow_succ, ← mul_assoc, mul_comm q]
      exact mul_le_mul_of_nonneg_right ih hq.le
  let S := Submodule.span ℂ (Set.range (v i))
  have ds : DenseRange (fun u : S => (u : H i)) := by
    apply (hd i).mono
    intro z hz
    exact ⟨⟨z, hz⟩, rfl⟩
  have gap := spectrum_of_mean_decay (ν := ν) (H := fun _ : X => H i)
    (fun _ => T i) (fun _ => hT i) (fun _ => hs i)
    (fun _ (u : S) => (u : H i)) (fun _ => ds) (fun _ _ => continuous_const)
    hq.le (fun u => by
      obtain ⟨C, hC⟩ := decay_on_span (T i) (hT i) (hs i) (v i) rate u.property
      exact ⟨C, fun n => by simpa using hC n⟩)
  intro x hx
  rcases lt_or_eq_of_le (hs i hx).2 with h | h
  · exact Or.inl ⟨(hs i hx).1, le_of_not_gt (fun h' => gap i x hx h' h)⟩
  · exact Or.inr h

/-- The continuum limit in a fixed box need only hold for large enough boxes,
depending on the word and the chosen time. The time is fixed before both limits. -/
theorem spectrum_of_ordered_word_readings
    {H : X → Type*} [∀ i, NormedAddCommGroup (H i)]
    [∀ i, InnerProductSpace ℂ (H i)] [∀ i, CompleteSpace (H i)]
    (T : ∀ i, H i →L[ℂ] H i) (hT : ∀ i, IsSelfAdjoint (T i))
    (hs : ∀ i, spectrum ℝ (T i) ⊆ Set.Icc 0 1)
    {W : Type*} (v : ∀ i, W → H i)
    (hd : ∀ i, Dense (Submodule.span ℂ (Set.range (v i)) : Set (H i)))
    (hD : ∀ w n, Continuous (fun i => dropAt (T i) (v i w) n))
    {q : ℝ} (hq : 0 < q) (hlt : q < 1)
    (A : W → ℕ → ℕ → ℕ → ℝ) (B : W → ℕ → ℕ → ℝ)
    (uv : ∀ w n, ∀ᶠ L in atTop, Tendsto (fun k => A w L k n) atTop (𝓝 (B w L n)))
    (vol : ∀ w n, Tendsto (fun L => B w L n) atTop
      (𝓝 (∫ i, dropAt (T i) (v i w) n ∂ν)))
    (small : ∀ w, ∀ δ : ℝ, 0 < δ → ∃ n, ∀ᶠ L in atTop, ∀ᶠ k in atTop,
      A w L k n ≤ δ * q ^ n) :
    0 < 1 - q ∧ ∀ i, spectrum ℝ (T i) ⊆ Set.Icc 0 q ∪ {1} := by
  apply spectrum_of_word_readings (ν := ν) T hT hs v hd hD hq hlt
  intro w ε he
  obtain ⟨n, hn⟩ := small w (ε/2) (half_pos he)
  refine ⟨n, lt_of_le_of_lt ?_ (mul_lt_mul_of_pos_right (half_lt_self he) (pow_pos hq n))⟩
  apply le_of_tendsto (vol w n)
  filter_upwards [uv w n, hn] with L hu hL
  exact le_of_tendsto hu hL

end QM.WordDecay
