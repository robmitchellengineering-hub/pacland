/-
Copyright (c) 2026 Rob Mitchell. All rights reserved.
Released under MIT license as described in the file LICENSE.
Authors: PACLAND contributors
-/
module

public import Mathlib.Analysis.CStarAlgebra.ContinuousFunctionalCalculus.Order
public import Mathlib.Analysis.CStarAlgebra.ContinuousLinearMap
public import Mathlib.Analysis.InnerProductSpace.StarOrder
public import Mathlib.MeasureTheory.Function.LocallyIntegrable
public import Mathlib.MeasureTheory.Integral.Bochner.Basic
public import Mathlib.MeasureTheory.Measure.OpenPos
public import Mathlib.Analysis.SpecificLimits.Basic
public import Mathlib.Tactic.Linarith

/-!
# Passing a gap from averaged time differences to each phase

Fix a physical time step. For a positive contraction T, the difference of two
successive return amplitudes tests x^n (1-x) on the spectrum. This kills the
whole fixed space, even when a mixture has more than one vacuum.

The final theorem concerns the real spectrum of the actual bounded operators
supplied to it. It needs a common decay rate for a dense set of tests, with
test-dependent prefactors. Establishing such a bound for Wilson theory is open.
-/

open Filter MeasureTheory Topology
open scoped InnerProductSpace

@[expose] public section

noncomputable section
namespace QM.PhaseGap

variable {X : Type*} [TopologicalSpace X] [CompactSpace X]
  [MeasurableSpace X] [BorelSpace X] {ν : Measure X}
  [IsProbabilityMeasure ν] [ν.IsOpenPosMeasure]

/-- An exponential lower bound on a continuous positive part cannot coexist
with a strictly faster upper bound on the mean, even at a single phase. -/
theorem vanish_of_mean_decay {b : X → ℝ} {D : ℕ → X → ℝ} {q r C : ℝ}
    (hb : Continuous b) (hb0 : ∀ i, 0 ≤ b i) (hD : ∀ n, Continuous (D n))
    (hq : 0 ≤ q) (hr : q < r) (lower : ∀ n i, r ^ n * b i ≤ D n i)
    (upper : ∀ n, (∫ i, D n i ∂ν) ≤ C * q ^ n) :
    ∀ i, b i = 0 := by
  have hi := hb.integrable_of_hasCompactSupport (μ := ν) (HasCompactSupport.of_compactSpace _)
  have rp : 0 < r := hq.trans_lt hr
  have hbound (n : ℕ) : (∫ i, b i ∂ν) ≤ C * (q / r) ^ n := by
    rw [div_pow, ← mul_div_assoc, le_div_iff₀ (pow_pos rp n), mul_comm, ← integral_const_mul]
    exact le_trans (integral_mono (hi.const_mul _)
      ((hD n).integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _))
      (lower n)) (upper n)
  have hz : (∫ i, b i ∂ν) = 0 := by
    have hlim := (tendsto_pow_atTop_nhds_zero_of_lt_one (div_nonneg hq rp.le)
      ((div_lt_one rp).mpr hr)).const_mul C
    rw [mul_zero] at hlim
    exact le_antisymm (ge_of_tendsto hlim (Eventually.of_forall hbound))
      (integral_nonneg hb0)
  have hae : b =ᵐ[ν] 0 := (integral_eq_zero_iff_of_nonneg hb0 hi).mp hz
  exact fun i => congrFun (Measure.eq_of_ae_eq hae hb continuous_const) i

section Operator

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [CompleteSpace E]

/-- The real part of the return amplitude lost between steps n and n+1. -/
def dropAt (T : E →L[ℂ] E) (v : E) (n : ℕ) : ℝ :=
  (inner ℂ ((cfc (fun x : ℝ => x ^ n * (1 - x)) T) v) v).re

theorem dropAt_eq (T : E →L[ℂ] E) (hT : IsSelfAdjoint T) (v : E) (n : ℕ) :
    dropAt T v n = (inner ℂ ((T ^ n) v) v).re - (inner ℂ ((T ^ (n + 1)) v) v).re := by
  have h : (fun x : ℝ => x ^ n * (1 - x)) = (fun x => x ^ n - x ^ (n + 1)) := by
    funext x
    rw [pow_succ, mul_sub, mul_one]
  rw [dropAt, h, cfc_sub (· ^ n : ℝ → ℝ) (· ^ (n+1)) T,
    cfc_pow_id T n hT, cfc_pow_id T (n+1) hT, sub_apply,
    inner_sub_left, Complex.sub_re]

private theorem scalar_bound {x r : ℝ} (hx : x ∈ Set.Icc (0 : ℝ) 1)
    (hr : 0 ≤ r) (n : ℕ) :
    r ^ n * (x ^ 1 * (1 - x) - r * (x ^ 0 * (1 - x))) ≤ x ^ n * (1 - x) := by
  rw [pow_one, pow_zero, one_mul, ← sub_mul, ← mul_assoc]
  apply mul_le_mul_of_nonneg_right _ (sub_nonneg.mpr hx.2)
  rcases le_total x r with h | h
  · exact (mul_nonpos_of_nonneg_of_nonpos (pow_nonneg hr n) (sub_nonpos.mpr h)).trans
      (pow_nonneg hx.1 n)
  · exact (mul_le_of_le_one_right (pow_nonneg hr n)
      (sub_le_self x hr |>.trans hx.2)).trans (pow_le_pow_left₀ hr h n)

/-- The positive part can be estimated before averaging. The two short-time
values need not separately distinguish a mixed phase from a pure one. -/
theorem dropAt_lower (T : E →L[ℂ] E) (hT : IsSelfAdjoint T)
    (hs : spectrum ℝ T ⊆ Set.Icc 0 1) (v : E) {r : ℝ} (hr : 0 ≤ r) (n : ℕ) :
    r ^ n * max (dropAt T v 1 - r * dropAt T v 0) 0 ≤ dropAt T v n := by
  let f (k : ℕ) := fun x : ℝ => x ^ k * (1 - x)
  have hpos : 0 ≤ cfc (f n) T := by
    apply cfc_nonneg
    exact fun x hx => mul_nonneg (pow_nonneg (hs hx).1 n) (sub_nonneg.mpr (hs hx).2)
  have hle : cfc (fun x => r ^ n * (f 1 x - r * f 0 x)) T ≤ cfc (f n) T := by
    apply (cfc_le_iff (fun x => r ^ n * (f 1 x - r * f 0 x)) (f n) T).mpr
    exact fun x hx => scalar_bound (hs hx) hr n
  rw [cfc_const_mul (r ^ n) (fun x => f 1 x - r * f 0 x) T,
    cfc_sub (f 1) (fun x => r * f 0 x) T, cfc_const_mul r (f 0) T] at hle
  rw [mul_max_of_nonneg _ _ (pow_nonneg hr n), mul_zero]
  apply max_le _ ((ContinuousLinearMap.nonneg_iff_isPositive.mp hpos).re_inner_nonneg_left v)
  have he := (ContinuousLinearMap.le_def.mp hle).re_inner_nonneg_left v
  change 0 ≤ (inner ℂ ((cfc (f n) T - r ^ n • (cfc (f 1) T - r • cfc (f 0) T)) v) v).re at he
  simp only [sub_apply, smul_apply,
    inner_sub_left, inner_smul_left_eq_smul, Complex.sub_re, Complex.smul_re] at he
  exact sub_nonneg.mp he

/-- The form inequality holds on a dense set of vectors. Functional calculus
then rules out continuous as well as point spectrum in the open interval. -/
theorem spectrum_of_dropAt_le {T : E →L[ℂ] E} (hT : IsSelfAdjoint T) {q : ℝ}
    {W : Type*} {v : W → E} (hd : DenseRange v)
    (h : ∀ w, dropAt T (v w) 1 ≤ q * dropAt T (v w) 0) :
    ∀ x ∈ spectrum ℝ T, q < x → x < 1 → False := by
  let f (k : ℕ) := fun x : ℝ => x ^ k * (1 - x)
  let g := fun x => q * f 0 x - f 1 x
  have hn : 0 ≤ cfc g T := by
    apply ContinuousLinearMap.nonneg_iff_isPositive.mpr
    refine ⟨ContinuousLinearMap.isSelfAdjoint_iff_isSymmetric.mp (cfc_predicate g T), ?_⟩
    intro u
    change 0 ≤ (inner ℂ (cfc g T u) u).re
    refine hd.induction_on (p := fun z => 0 ≤ (inner ℂ (cfc g T z) z).re)
      u (isClosed_le continuous_const (by fun_prop)) ?_
    intro w
    dsimp [g]
    rw [cfc_sub (fun x => q * f 0 x) (f 1) T, cfc_const_mul q (f 0) T, sub_apply,
      smul_apply, inner_sub_left, inner_smul_left_eq_smul,
      Complex.sub_re, Complex.smul_re]
    exact sub_nonneg.mpr (h w)
  intro x hx hq hx1
  have hu := (cfc_nonneg_iff g T).mp hn x hx
  simp only [g, f, pow_zero, one_mul, pow_one] at hu
  exact (not_le.mpr (mul_lt_mul_of_pos_right hq (sub_pos.mpr hx1))) (sub_nonneg.mp hu)

end Operator

/-- A common exponential rate in the mixture excludes spectrum in (q,1)
for *every* phase, including a selected phase of measure zero. -/
theorem spectrum_of_mean_decay
    {H : X → Type*} [∀ i, NormedAddCommGroup (H i)]
    [∀ i, InnerProductSpace ℂ (H i)] [∀ i, CompleteSpace (H i)]
    (T : ∀ i, H i →L[ℂ] H i) (hT : ∀ i, IsSelfAdjoint (T i))
    (hs : ∀ i, spectrum ℝ (T i) ⊆ Set.Icc 0 1)
    {W : Type*} (v : ∀ i, W → H i) (hd : ∀ i, DenseRange (v i))
    (hD : ∀ w n, Continuous (fun i => dropAt (T i) (v i w) n))
    {q : ℝ} (hq : 0 ≤ q)
    (hdec : ∀ w, ∃ C : ℝ, ∀ n, (∫ i, dropAt (T i) (v i w) n ∂ν) ≤ C * q ^ n) :
    ∀ i, ∀ x ∈ spectrum ℝ (T i), q < x → x < 1 → False := by
  intro i
  apply spectrum_of_dropAt_le (hT i) (hd i)
  intro w
  let D := fun n j => dropAt (T j) (v j w) n
  obtain ⟨C, hC⟩ := hdec w
  have step (r : ℝ) (hr : q < r) : D 1 i ≤ r * D 0 i := by
    let b := fun j => max (D 1 j - r * D 0 j) 0
    have hb : Continuous b :=
      ((hD w 1).sub (continuous_const.mul (hD w 0))).max continuous_const
    have hz := vanish_of_mean_decay (ν := ν) (D := D) hb (fun _ => le_max_right _ _)
      (hD w) hq hr (fun n j => dropAt_lower (T j) (hT j) (hs j) (v j w)
        (hq.trans hr.le) n) hC i
    exact sub_nonpos.mp ((le_max_left _ _).trans_eq hz)
  exact ge_of_tendsto (show Tendsto (fun r : ℝ => r * D 0 i) (𝓝[>] q) (𝓝 (q * D 0 i)) from
    (tendsto_nhdsWithin_of_tendsto_nhds tendsto_id).mul_const _)
    (eventually_mem_nhdsWithin.mono step)

/-- A single inequality survives the two limits with an additive error
that can be made arbitrarily small in the same order. -/
theorem step_limit {A : ℕ → ℕ → ℕ → ℝ} {B : ℕ → ℕ → ℝ}
    {D : ℕ → ℝ} {q : ℝ} {n : ℕ}
    (uv : ∀ L j, Tendsto (fun k => A L k j) atTop (𝓝 (B L j)))
    (vol : ∀ j, Tendsto (fun L => B L j) atTop (𝓝 (D j)))
    (step : ∀ ε : ℝ, 0 < ε → ∀ᶠ L in atTop, ∀ᶠ k in atTop,
      A L k (n + 1) ≤ q * A L k n + ε) :
    D (n + 1) ≤ q * D n := by
  have approx (ε : ℝ) (he : 0 < ε) : D (n + 1) ≤ q * D n + ε := by
    apply le_of_tendsto_of_tendsto (vol (n + 1)) (((vol n).const_mul q).add_const ε)
    filter_upwards [step ε he] with L hL
    exact le_of_tendsto_of_tendsto (uv L (n+1)) (((uv L n).const_mul q).add_const ε) hL
  by_contra! hbad
  linarith [approx ((D (n+1) - q * D n) / 2) (by linarith)]

/-- Remove the cutoff at fixed volume before following a volume subsequence.
For each fixed test and separation, the permitted error tends to zero in that
order. No uniformity in the test, separation or onset of the estimate is needed. -/
theorem decay_of_lattice_steps {A : ℕ → ℕ → ℕ → ℝ} {B : ℕ → ℕ → ℝ}
    {D : ℕ → ℝ} {q : ℝ} (hq : 0 ≤ q)
    (uv : ∀ L n, Tendsto (fun k => A L k n) atTop (𝓝 (B L n)))
    (vol : ∀ n, Tendsto (fun L => B L n) atTop (𝓝 (D n)))
    (step : ∀ n, ∀ ε : ℝ, 0 < ε → ∀ᶠ L in atTop, ∀ᶠ k in atTop,
      A L k (n + 1) ≤ q * A L k n + ε) :
    ∀ n, D n ≤ D 0 * q ^ n := by
  have h (n : ℕ) : D (n + 1) ≤ q * D n := step_limit uv vol (step n)
  intro n
  induction n with
  | zero => simp
  | succ n ih =>
    rw [pow_succ, ← mul_assoc, mul_comm _ q]
    exact (h n).trans (mul_le_mul_of_nonneg_left ih hq)

/-- A sufficient finite-volume criterion for a gap of the limiting transfers.
The caller identifies the limiting differences with the averaged returns of
these operators. The common rate q must be strictly below one. -/
theorem spectrum_of_lattice_steps
    {H : X → Type*} [∀ i, NormedAddCommGroup (H i)]
    [∀ i, InnerProductSpace ℂ (H i)] [∀ i, CompleteSpace (H i)]
    (T : ∀ i, H i →L[ℂ] H i) (hT : ∀ i, IsSelfAdjoint (T i))
    (hs : ∀ i, spectrum ℝ (T i) ⊆ Set.Icc 0 1)
    {W : Type*} (v : ∀ i, W → H i) (hd : ∀ i, DenseRange (v i))
    (hD : ∀ w n, Continuous (fun i => dropAt (T i) (v i w) n))
    {q : ℝ} (hq : 0 ≤ q) (hlt : q < 1)
    (A : W → ℕ → ℕ → ℕ → ℝ) (B : W → ℕ → ℕ → ℝ)
    (uv : ∀ w L n, Tendsto (fun k => A w L k n) atTop (𝓝 (B w L n)))
    (vol : ∀ w n, Tendsto (fun L => B w L n) atTop
      (𝓝 (∫ i, dropAt (T i) (v i w) n ∂ν)))
    (step : ∀ w n, ∀ ε : ℝ, 0 < ε → ∀ᶠ L in atTop, ∀ᶠ k in atTop,
      A w L k (n + 1) ≤ q * A w L k n + ε) :
    0 < 1 - q ∧
      ∀ i, spectrum ℝ (T i) ⊆ Set.Icc 0 q ∪ {1} := by
  have gap := spectrum_of_mean_decay (ν := ν) T hT hs v hd hD hq
    (fun w => ⟨_, decay_of_lattice_steps hq (uv w) (vol w) (step w)⟩)
  refine ⟨sub_pos.mpr hlt, ?_⟩
  intro i x hx
  rcases lt_or_eq_of_le (hs i hx).2 with h | h
  · exact Or.inl ⟨(hs i hx).1, le_of_not_gt (fun h' => gap i x hx h' h)⟩
  · exact Or.inr h

/-- It suffices to compare the first two differences for each test (three
correlation readings). Time shifts need only be available in the limit.
The shifted test is common to all phases. -/
theorem spectrum_of_three_readings
    {H : X → Type*} [∀ i, NormedAddCommGroup (H i)]
    [∀ i, InnerProductSpace ℂ (H i)] [∀ i, CompleteSpace (H i)]
    (T : ∀ i, H i →L[ℂ] H i) (hT : ∀ i, IsSelfAdjoint (T i))
    (hs : ∀ i, spectrum ℝ (T i) ⊆ Set.Icc 0 1)
    {W : Type*} (v : ∀ i, W → H i) (hd : ∀ i, DenseRange (v i))
    (hD : ∀ w n, Continuous (fun i => dropAt (T i) (v i w) n))
    {q : ℝ} (hq : 0 ≤ q) (hlt : q < 1)
    (A : W → ℕ → ℕ → ℕ → ℝ) (B : W → ℕ → ℕ → ℝ)
    (uv : ∀ w L n, Tendsto (fun k => A w L k n) atTop (𝓝 (B w L n)))
    (vol : ∀ w n, Tendsto (fun L => B w L n) atTop
      (𝓝 (∫ i, dropAt (T i) (v i w) n ∂ν)))
    (shift : ∀ w n, ∃ u, ∀ i,
      dropAt (T i) (v i w) n = dropAt (T i) (v i u) 0 ∧
      dropAt (T i) (v i w) (n + 1) = dropAt (T i) (v i u) 1)
    (step : ∀ u, ∀ ε : ℝ, 0 < ε → ∀ᶠ L in atTop, ∀ᶠ k in atTop,
      A u L k 1 ≤ q * A u L k 0 + ε) :
    0 < 1 - q ∧
      ∀ i, spectrum ℝ (T i) ⊆ Set.Icc 0 q ∪ {1} := by
  apply spectrum_of_lattice_steps (ν := ν) T hT hs v hd hD hq hlt A B uv vol
  intro w n ε he
  obtain ⟨u, hu⟩ := shift w n
  have h := step_limit (n := 0) (q := q) (uv u) (vol u) (step u)
  have key : (∫ i, dropAt (T i) (v i w) (n + 1) ∂ν) ≤
      q * (∫ i, dropAt (T i) (v i w) n ∂ν) := by
    simp_rw [fun i => (hu i).2, fun i => (hu i).1]
    exact h
  have outer := (vol w (n+1)).sub ((vol w n).const_mul q)
  filter_upwards [outer.eventually (gt_mem_nhds ((sub_nonpos.mpr key).trans_lt he))] with L hL
  have inner := (uv w L (n+1)).sub ((uv w L n).const_mul q)
  filter_upwards [inner.eventually (gt_mem_nhds hL)] with k hk
  exact (sub_le_iff_le_add'.mp (le_of_lt hk))

end QM.PhaseGap
