/-
Copyright (c) 2026 Rob Mitchell. All rights reserved.
Released under MIT license as described in the file LICENSE.
Authors: PACLAND contributors
-/
module

public import PaclandProof.QM.WordDecay

/-!
# A band test for periodic returns

The moment measure may have support above one. Ordered convergence and
the disappearance of interior spectral weight are separate inputs.
-/

open Filter MeasureTheory Topology
open QM.PhaseGap

@[expose] public section
noncomputable section
namespace QM.WilsonReturns

/-- For y = tₖ/tᵢ > 0 take L = 2mn + m + h. A self-adjoint insertion
has equal squared matrix entries in both directions. -/
theorem paired_drop {y : ℝ} (hy : 0 < y) (m n h : ℕ) :
    (y ^ m) ^ n * (1-y ^ m) + y ^ (m*n + m*n + m + h) * ((y⁻¹) ^ m) ^ n * (1-(y⁻¹) ^ m) =
    (y ^ m) ^ n * (1-y ^ m) * (1-y ^ h) := by
  rw [pow_add, pow_add, pow_add, pow_mul, inv_pow, inv_pow]
  field_simp
  ring

theorem paired_nonneg {y : ℝ} (hy : 0 < y) (hu : y ≤ 1) (m n h : ℕ) :
    0 ≤ (y ^ m) ^ n * (1-y ^ m) + y ^ (m*n + m*n + m + h) * ((y⁻¹) ^ m) ^ n * (1-(y⁻¹) ^ m) := by
  rw [paired_drop hy]
  exact mul_nonneg (mul_nonneg (by positivity)
    (sub_nonneg.mpr (pow_le_one₀ hy.le hu))) (sub_nonneg.mpr (pow_le_one₀ hy.le hu))

def window (r s : ℝ) := (Set.Ioc r s).indicator (fun _ => (1:ℝ))

theorem upper_scalar {r s z : ℝ} (hr : 0 < r) (hs : s < 1) (hz : 0 ≤ z) (n : ℕ) :
    z ^ n - z ^ (n + 1) ≤ (r ^ n + (1-s)) + window r s z := by
  rw [show z ^ n - z ^ (n + 1) = z ^ n * (1-z) by ring]
  have hrn := pow_nonneg hr.le n
  have hzn := pow_nonneg hz n
  by_cases a : z ≤ r
  · rw [window, Set.indicator_of_notMem (fun h => (not_lt.mpr a) h.1)]
    linarith [(mul_le_of_le_one_right hzn (show 1-z ≤ 1 by linarith)).trans
      (pow_le_pow_left₀ hz a n)]
  by_cases b : z ≤ s
  · rw [window, Set.indicator_of_mem (show z ∈ Set.Ioc r s from ⟨lt_of_not_ge a,b⟩)]
    linarith [(mul_le_of_le_one_right hzn (show 1-z ≤ 1 by linarith)).trans
      (pow_le_one₀ hz (b.trans hs.le))]
  rw [window, Set.indicator_of_notMem (fun h => b h.2)]
  rcases le_total z 1 with c | c
  · linarith [mul_le_of_le_one_left (sub_nonneg.mpr c) (pow_le_one₀ hz c (n := n))]
  · linarith [mul_nonpos_of_nonneg_of_nonpos hzn (sub_nonpos.mpr c)]

theorem lower_scalar {r s z : ℝ} (hr : 0 < r) (hs : s < 1) (hz : 0 ≤ z) (n : ℕ) :
    r ^ n * (1-s) ^ 2 * window r s z ≤
      (z ^ n - z ^ (n + 1)) - (z ^ (n + 1) - z ^ (n + 2)) := by
  rw [show (z ^ n - z ^ (n + 1)) - (z ^ (n + 1) - z ^ (n + 2)) = z ^ n * (1-z) ^ 2 by ring]
  by_cases h : z ∈ Set.Ioc r s
  · rw [window, Set.indicator_of_mem h, mul_one]
    exact mul_le_mul (pow_le_pow_left₀ hr.le h.1.le n)
      (pow_le_pow_left₀ (sub_nonneg.mpr hs.le) (sub_le_sub_left h.2 1) 2)
      (sq_nonneg _) (pow_nonneg hz _)
  · rw [window, Set.indicator_of_notMem h, mul_zero]
    positivity

def moment (μ : Measure ℝ) (n : ℕ) := ∫ z, z ^ n ∂μ
def diff (μ : Measure ℝ) (n : ℕ) := moment μ n - moment μ (n + 1)
def band (μ : Measure ℝ) (r s : ℝ) := ∫ z, window r s z ∂μ

section
variable {μ : Measure ℝ} [IsFiniteMeasure μ] {r s : ℝ} {n : ℕ}

theorem upper (hr : 0 < r) (hs : s < 1) (hp : ∀ᵐ z ∂μ, 0 ≤ z)
    (hn : Integrable (fun z => z ^ n) μ) (ha : Integrable (fun z => z ^ (n + 1)) μ) :
    diff μ n ≤ (r ^ n + (1-s)) * moment μ 0 + band μ r s := by
  have hi : Integrable (window r s) μ :=
    (integrable_const _).indicator measurableSet_Ioc
  unfold diff moment band
  simp only [pow_zero]
  rw [← integral_sub hn ha, ← integral_const_mul, ← integral_add
    ((integrable_const _).const_mul _) hi]
  apply integral_mono_ae (hn.sub ha) (((integrable_const _).const_mul _).add hi)
  filter_upwards [hp] with z hz
  simpa using upper_scalar hr hs hz n

theorem lower (hr : 0 < r) (hs : s < 1) (hp : ∀ᵐ z ∂μ, 0 ≤ z)
    (hn : Integrable (fun z => z ^ n) μ) (ha : Integrable (fun z => z ^ (n + 1)) μ)
    (hb : Integrable (fun z => z ^ (n + 2)) μ) :
    r ^ n * (1-s) ^ 2 * band μ r s ≤ diff μ n - diff μ (n + 1) := by
  have hi : Integrable (window r s) μ :=
    (integrable_const _).indicator measurableSet_Ioc
  unfold diff moment band
  rw [← integral_sub hn ha, ← integral_sub ha hb, ← integral_sub (hn.sub' ha) (ha.sub' hb),
    ← integral_const_mul]
  apply integral_mono_ae (hi.const_mul _) ((hn.sub ha).sub (ha.sub hb))
  filter_upwards [hp] with z hz
  exact lower_scalar hr hs hz n

end

/-- The filter may be an ordered limit. For each fixed moment it is enough
that the box eventually accommodates that separation. -/
structure Readings {α : Type*} (l : Filter α) (μ : α → Measure ℝ) (D : ℕ → ℝ) : Prop where
  pos : ∀ᶠ a in l, ∀ᵐ z ∂μ a, 0 ≤ z
  finite : ∀ n : ℕ, ∀ᶠ a in l, Integrable (fun z => z ^ n) (μ a)
  limit : ∀ n, Tendsto (fun a => diff (μ a) n) l (𝓝 (D n))

section
variable {α : Type*} {l : Filter α} [l.NeBot]
  {μ : α → Measure ℝ} [∀ a, IsFiniteMeasure (μ a)] {D : ℕ → ℝ} {C r q s : ℝ}

/-- The endpoint is peeled off after passing to the ordered limit. -/
theorem rate_of_bands (h : Readings l μ D) (hr : 0 < r) (hu : r < 1)
    (bound : ∀ᶠ a in l, moment (μ a) 0 ≤ C)
    (gone : ∀ s : ℝ, r < s → s < 1 → ∀ ε : ℝ, 0 < ε →
      ∀ᶠ a in l, band (μ a) r s ≤ ε) (n : ℕ) :
    D n ≤ C * r ^ n := by
  have est (s : ℝ) (ha : r < s) (hb : s < 1) : D n ≤ (r ^ n + (1-s)) * C := by
    apply le_of_forall_pos_le_add
    intro ε he
    apply le_of_tendsto (h.limit n)
    filter_upwards [bound, gone s ha hb ε he, h.pos, h.finite n, h.finite (n + 1)]
      with a hbnd heps hp hn hn'
    exact (upper hr hb hp hn hn').trans (add_le_add
      (mul_le_mul_of_nonneg_left hbnd (add_nonneg (pow_nonneg hr.le _) (sub_nonneg.mpr hb.le)))
      heps)
  have L : Tendsto (fun s : ℝ => (r ^ n + (1-s)) * C) (𝓝[<] 1)
      (𝓝 ((r ^ n + (1-(1:ℝ))) * C)) :=
    (show Continuous (fun s : ℝ => (r ^ n + (1-s)) * C) by fun_prop).continuousWithinAt
  have result := ge_of_tendsto L (by
    filter_upwards [self_mem_nhdsWithin, mem_nhdsWithin_of_mem_nhds (lt_mem_nhds hu)]
      with s hb ha
    exact est s ha hb)
  simpa [mul_comm] using result

theorem small_power (hq : 0 < q) (hr : 0 ≤ r) (hrq : r < q)
    (C ε : ℝ) (he : 0 < ε) : ∃ n : ℕ, C * r ^ n < ε * q ^ n := by
  have t := (tendsto_pow_atTop_nhds_zero_of_lt_one (div_nonneg hr hq.le)
    ((div_lt_one hq).mpr hrq)).const_mul C
  rw [mul_zero] at t
  obtain ⟨n, hn⟩ := (t.eventually (gt_mem_nhds he)).exists
  change C * (r/q) ^ n < ε at hn
  rw [div_pow, ← mul_div_assoc, div_lt_iff₀ (pow_pos hq n)] at hn
  exact ⟨n, hn⟩

omit [l.NeBot] in
/-- Conversely, every interior band strictly above the rate disappears.
The proof uses second differences and requires no bound on reverse ratios. -/
theorem bands_of_rate (h : Readings l μ D) (hq : 0 ≤ q) (hr : q < r) (hs : s < 1)
    (pos : ∀ n, 0 ≤ D n) (decay : ∀ n, D n ≤ C * q ^ n)
    (ε : ℝ) (he : 0 < ε) : ∀ᶠ a in l, band (μ a) r s ≤ ε := by
  have hr' := hq.trans_lt hr
  have hp : 0 < (1-s) ^ 2 := pow_pos (sub_pos.mpr hs) _
  obtain ⟨n, hn⟩ := small_power hr' hq hr C (ε * (1-s) ^ 2) (mul_pos he hp)
  have ha : D n - D (n + 1) < r ^ n * (1-s) ^ 2 * ε := by
    linarith [decay n, pos (n + 1)]
  filter_upwards [((h.limit n).sub (h.limit (n + 1))).eventually (gt_mem_nhds ha),
    h.pos, h.finite n, h.finite (n + 1), h.finite (n + 2)] with a hlt hpos h0 h1 h2
  exact le_of_mul_le_mul_left ((lower hr' hs hpos h0 h1 h2).trans (le_of_lt hlt))
    (mul_pos (pow_pos hr' _) hp)
end

/-- From UV convergence in each sufficiently large box, then infinite
volume, get convergence along the ordered filter. -/
theorem ordered_limit {ι κ : Type*} {f : Filter ι} {g : Filter κ}
    {A : ι × κ → ℝ} {B : ι → ℝ} {d : ℝ}
    (uv : ∀ᶠ L in f, Tendsto (fun k => A (L, k)) g (𝓝 (B L)))
    (vol : Tendsto B f (𝓝 d)) :
    Tendsto A (f.curry g) (𝓝 d) := by
  apply tendsto_order.mpr
  constructor
  · intro b hb
    rw [eventually_curry_iff]
    filter_upwards [uv, vol.eventually (lt_mem_nhds hb)] with L hL h
    exact hL.eventually (lt_mem_nhds h)
  · intro b hb
    rw [eventually_curry_iff]
    filter_upwards [uv, vol.eventually (gt_mem_nhds hb)] with L hL h
    exact hL.eventually (gt_mem_nhds h)


open scoped InnerProductSpace

theorem rate_of_spectrum {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E]
    [CompleteSpace E] (T : E →L[ℂ] E) (hT : IsSelfAdjoint T)
    {q : ℝ} (_hq : 0 ≤ q) (hu : q < 1) (cut : spectrum ℝ T ⊆ Set.Icc 0 q ∪ {1})
    (v : E) (n : ℕ) :
    0 ≤ dropAt T v n ∧ dropAt T v n ≤ q ^ n * dropAt T v 0 := by
  let f (l : ℕ) := fun x : ℝ => x ^ l * (1 - x)
  have hpos : 0 ≤ cfc (f n) T := by
    apply cfc_nonneg
    intro x hx
    rcases cut hx with h | h
    · exact mul_nonneg (pow_nonneg h.1 _) (sub_nonneg.mpr (h.2.trans hu.le))
    · change x = 1 at h
      simp [f, h]
  refine ⟨(ContinuousLinearMap.nonneg_iff_isPositive.mp hpos).re_inner_nonneg_left v, ?_⟩
  have hle : cfc (f n) T ≤ cfc (fun x => q ^ n * f 0 x) T := by
    apply (cfc_le_iff (f n) (fun x => q ^ n * f 0 x) T).mpr
    intro x hx
    rcases cut hx with h | h
    · simpa [f] using mul_le_mul_of_nonneg_right (pow_le_pow_left₀ h.1 h.2 n)
        (sub_nonneg.mpr (h.2.trans hu.le))
    · change x = 1 at h
      simp [f, h]
  rw [cfc_const_mul (q ^ n) (f 0) T] at hle
  have he := (ContinuousLinearMap.le_def.mp hle).re_inner_nonneg_left v
  change 0 ≤ (inner ℂ ((q ^ n • cfc (f 0) T - cfc (f n) T) v) v).re at he
  simp only [sub_apply, smul_apply, inner_sub_left, inner_smul_left_eq_smul,
    Complex.sub_re, Complex.smul_re] at he
  exact sub_nonneg.mp he

/-- Exact equivalence, with the same cutoff q in both directions.
Specialise l to atTop.curry atTop for box then mesh quantifiers.
There is no assumption of convergence for discontinuous spectral projections. -/
theorem spectrum_iff_bands
    {X : Type*} [TopologicalSpace X] [CompactSpace X]
    [MeasurableSpace X] [BorelSpace X] {ν : Measure X}
    [IsProbabilityMeasure ν] [ν.IsOpenPosMeasure]
    {H : X → Type*} [∀ i, NormedAddCommGroup (H i)]
    [∀ i, InnerProductSpace ℂ (H i)] [∀ i, CompleteSpace (H i)]
    (T : ∀ i, H i →L[ℂ] H i) (hT : ∀ i, IsSelfAdjoint (T i))
    (hs : ∀ i, spectrum ℝ (T i) ⊆ Set.Icc 0 1)
    {W : Type*} (v : ∀ i, W → H i)
    (hd : ∀ i, Dense (Submodule.span ℂ (Set.range (v i)) : Set (H i)))
    (hD : ∀ w n, Continuous (fun i => dropAt (T i) (v i w) n))
    {q : ℝ} (hq : 0 < q) (hu : q < 1)
    {α : Type*} (l : Filter α) [l.NeBot]
    (μ : W → α → Measure ℝ) [∀ w a, IsFiniteMeasure (μ w a)]
    (link : ∀ w, Readings l (μ w) (fun n => ∫ i, dropAt (T i) (v i w) n ∂ν))
    (bound : ∀ w, ∃ C, ∀ᶠ a in l, moment (μ w a) 0 ≤ C) :
    (∀ i, spectrum ℝ (T i) ⊆ Set.Icc 0 q ∪ {1}) ↔
    (∀ w, ∀ r s : ℝ, q < r → r < s → s < 1 → ∀ ε : ℝ, 0 < ε →
      ∀ᶠ a in l, band (μ w a) r s ≤ ε) := by
  constructor
  · intro cut w r s hr _ hsu
    have ht (i : X) (n : ℕ) := rate_of_spectrum (T i) (hT i) hq.le hu (cut i) (v i w) n
    have hi (n : ℕ) := (hD w n).integrable_of_hasCompactSupport
      (μ := ν) (HasCompactSupport.of_compactSpace _)
    apply bands_of_rate (C := ∫ i, dropAt (T i) (v i w) 0 ∂ν)
      (link w) hq.le hr hsu (fun n => integral_nonneg (fun i => (ht i n).1))
    intro n
    rw [mul_comm, ← integral_const_mul]
    exact integral_mono (hi n) ((hi 0).const_mul _) (fun i => (ht i n).2)
  · intro gone i x hx
    rcases lt_or_eq_of_le (hs i hx).2 with h | h
    · refine Or.inl ⟨(hs i hx).1, le_of_not_gt ?_⟩
      intro hqx
      obtain ⟨p, hqp, hpx⟩ := exists_between hqx
      obtain ⟨r, hqr, hrp⟩ := exists_between hqp
      have hr := hq.trans hqr
      have hp := hr.trans hrp
      have hp1 := hpx.trans h
      have step := WordDecay.spectrum_of_word_readings (ν := ν) T hT hs v hd hD hp hp1
      have result : spectrum ℝ (T i) ⊆ Set.Icc 0 p ∪ {1} := by
        suffices small : ∀ w, ∀ ε : ℝ, 0 < ε → ∃ n,
            (∫ i, dropAt (T i) (v i w) n ∂ν) < ε * p ^ n from (step small).2 i
        intro w ε he
        obtain ⟨C, hb⟩ := bound w
        obtain ⟨n, hn⟩ := small_power hp hr.le hrp C ε he
        exact ⟨n, (rate_of_bands (link w) hr (hrp.trans hp1) hb
          (fun s => gone w r s hqr) n).trans_lt hn⟩
      rcases result hx with hh | hh
      · exact (not_lt.mpr hh.2) hpx
      · exact h.ne hh
    · exact Or.inr h

/-- First refine the lattice in the fixed box, then grow the box and only
then shrink the positive-time test to the configuration. -/
def triple : Filter (ℕ × ℕ × ℕ) := atTop.curry (atTop.curry atTop)

instance : triple.NeBot := by
  constructor
  intro h
  have bad : ∀ᶠ _a in triple, False := by simp [h]
  simp only [triple, eventually_curry_iff] at bad
  obtain ⟨_, hj⟩ := bad.exists
  obtain ⟨_, hp⟩ := hj.exists
  obtain ⟨_, hk⟩ := hp.exists
  exact hk

theorem triple_limit {A : ℕ × ℕ × ℕ → ℝ} {B : ℕ → ℕ → ℝ} {C : ℕ → ℝ} {d : ℝ}
    (uv : ∀ j, ∀ᶠ p in atTop, Tendsto (fun k => A (j, p, k)) atTop (𝓝 (B j p)))
    (vol : ∀ j, Tendsto (B j) atTop (𝓝 (C j)))
    (pt : Tendsto C atTop (𝓝 d)) : Tendsto A triple (𝓝 d) := by
  apply ordered_limit (B := C) _ pt
  exact Eventually.of_forall fun j => ordered_limit (B := B j) (uv j) (vol j)

/-- Applied to a fixed extraction. The endpoint mass bound follows from
the return at time zero, with no uniform constant across word labels. -/
theorem spectrum_iff_ordered_bands
    {X : Type*} [TopologicalSpace X] [CompactSpace X]
    [MeasurableSpace X] [BorelSpace X] {ν : Measure X}
    [IsProbabilityMeasure ν] [ν.IsOpenPosMeasure]
    {H : X → Type*} [∀ i, NormedAddCommGroup (H i)]
    [∀ i, InnerProductSpace ℂ (H i)] [∀ i, CompleteSpace (H i)]
    (T : ∀ i, H i →L[ℂ] H i) (hT : ∀ i, IsSelfAdjoint (T i))
    (hs : ∀ i, spectrum ℝ (T i) ⊆ Set.Icc 0 1)
    {W : Type*} (v : ∀ i, W → H i)
    (hd : ∀ i, Dense (Submodule.span ℂ (Set.range (v i)) : Set (H i)))
    (hD : ∀ w n, Continuous (fun i => dropAt (T i) (v i w) n))
    {q : ℝ} (hq : 0 < q) (hu : q < 1)
    (μ : W → ℕ × ℕ × ℕ → Measure ℝ) [∀ w a, IsFiniteMeasure (μ w a)]
    (B : W → ℕ → ℕ → ℕ → ℝ) (C : W → ℕ → ℕ → ℝ) (R : W → ℕ → ℝ)
    (pos : ∀ w, ∀ᶠ a in triple, ∀ᵐ z ∂μ w a, 0 ≤ z)
    (fin : ∀ w, ∀ n : ℕ, ∀ᶠ a in triple, Integrable (fun z => z ^ n) (μ w a))
    (uv : ∀ w n j, ∀ᶠ p in atTop,
      Tendsto (fun k => moment (μ w (j, p, k)) n) atTop (𝓝 (B w n j p)))
    (vol : ∀ w n j, Tendsto (B w n j) atTop (𝓝 (C w n j)))
    (point : ∀ w n, Tendsto (C w n) atTop (𝓝 (R w n)))
    (mean : ∀ w n, R w n - R w (n + 1) = ∫ i, dropAt (T i) (v i w) n ∂ν) :
    (∀ i, spectrum ℝ (T i) ⊆ Set.Icc 0 q ∪ {1}) ↔
    (∀ w, ∀ r s : ℝ, q < r → r < s → s < 1 → ∀ ε : ℝ, 0 < ε →
      ∀ᶠ j in atTop, ∀ᶠ p in atTop, ∀ᶠ k in atTop, band (μ w (j, p, k)) r s ≤ ε) := by
  have tends (w : W) (n : ℕ) :
      Tendsto (fun a => moment (μ w a) n) triple (𝓝 (R w n)) :=
    triple_limit (B := B w n) (C := C w n) (uv w n) (vol w n) (point w n)
  have link (w : W) : Readings triple (μ w) (fun n => ∫ i, dropAt (T i) (v i w) n ∂ν) := by
    refine ⟨pos w, fin w, fun n => ?_⟩
    rw [← mean]
    exact (tends w n).sub (tends w (n + 1))
  have bound (w : W) : ∃ K, ∀ᶠ a in triple, moment (μ w a) 0 ≤ K := by
    refine ⟨R w 0 + 1, ?_⟩
    exact (tends w 0).eventually (ge_mem_nhds (lt_add_one _))
  simpa only [triple, eventually_curry_iff] using
    spectrum_iff_bands (ν := ν) T hT hs v hd hD hq hu triple μ link bound

/-- Folding the two directions onto the same real frequency. -/
def fold (z : ℝ) := 2*z/(1+z^2)
def coeff (k : ℕ) (z : ℝ) := (1+z)*(1-fold z)*(fold z)^k
def response (μ : Measure ℝ) (k : ℕ) := ∫ z, coeff k z ∂μ

theorem fold_range {z : ℝ} (h : 0 ≤ z) : fold z ∈ Set.Icc (0:ℝ) 1 := by
  unfold fold
  exact ⟨by positivity, (div_le_one (by positivity)).mpr (by nlinarith [sq_nonneg (1-z)])⟩

theorem fold_strict {x y : ℝ} (h : 0 ≤ x) (hxy : x < y) (hy : y ≤ 1) :
    fold x < fold y := by
  unfold fold
  rw [div_lt_div_iff₀ (by positivity) (by positivity)]
  have h1 := mul_le_of_le_one_right h hy
  have h2 := mul_pos (sub_pos.mpr hxy) (sub_pos.mpr (h1.trans_lt (hxy.trans_le hy)))
  linarith

private theorem geometric_loss {x : ℝ} (hx : 0 ≤ x) (hu : x ≤ 1) (k : ℕ) :
    ((k:ℝ)+1)*(1-x)*x^k ≤ 1-x^(k+1) := by
  induction k with
  | zero => simp
  | succ k ih =>
    push_cast
    have a : 0 ≤ ((k:ℝ)+1) * (1-x) := mul_nonneg (by positivity) (sub_nonneg.mpr hu)
    have hh := mul_le_mul_of_nonneg_left
      (show x^(k+1) ≤ x^k by rw [pow_succ]; exact mul_le_of_le_one_right (pow_nonneg hx _) hu) a
    rw [pow_succ x (k+1)]
    linarith

theorem coeff_nonneg {z : ℝ} (hz : 0 ≤ z) (k : ℕ) : 0 ≤ coeff k z :=
  mul_nonneg (mul_nonneg (by positivity) (sub_nonneg.mpr (fold_range hz).2))
    (pow_nonneg (fold_range hz).1 _)

theorem coeff_cap {z : ℝ} (hz : 0 ≤ z) (k : ℕ) :
    ((k:ℝ)+1)*coeff k z ≤ 1+z := by
  obtain ⟨hl,hu⟩ := fold_range hz
  have h := (geometric_loss hl hu k).trans (sub_le_self _ (pow_nonneg hl _))
  unfold coeff
  linarith [mul_le_mul_of_nonneg_left h (show 0 ≤ 1+z by positivity)]

theorem coeff_floor {r s z : ℝ} (hr : 0 < r) (hs : s < 1) (hz : 0 ≤ z) (k : ℕ) :
    (1-fold s)*(fold r)^k * window r s z ≤ coeff k z := by
  by_cases h : z ∈ Set.Ioc r s
  · rw [window, Set.indicator_of_mem h, mul_one]
    have h1 := (fold_strict hr.le h.1 (h.2.trans hs.le)).le
    have h2 : fold z ≤ fold s := by
      rcases lt_or_eq_of_le h.2 with hlt|he
      · exact (fold_strict hz hlt hs.le).le
      · exact le_of_eq (congrArg fold he)
    exact mul_le_mul ((sub_le_sub_left h2 1).trans
      (le_mul_of_one_le_left (sub_nonneg.mpr (fold_range hz).2) (by linarith)))
      (pow_le_pow_left₀ (fold_range hr.le).1 h1 k) (pow_nonneg (fold_range hr.le).1 k)
      (mul_nonneg (by positivity) (sub_nonneg.mpr (fold_range hz).2))
  · rw [window, Set.indicator_of_notMem h, mul_zero]
    exact coeff_nonneg hz _

/-- A finite-measure estimate independent of volume, matrix dimension and
adjoint symmetry. It loses a power of k, short of the desired exponential. -/
theorem response_bounds {μ : Measure ℝ} [IsFiniteMeasure μ] (hp : ∀ᵐ z ∂μ, 0 ≤ z)
    (hi : Integrable (fun z => z ^ (1 : ℕ)) μ)
    {r s : ℝ} (hr : 0 < r) (hs : s < 1) (k : ℕ) :
    (1-fold s)*(fold r)^k * band μ r s ≤ response μ k ∧
    ((k:ℝ)+1)*response μ k ≤ moment μ 0 + moment μ 1 := by
  have hw : Integrable (window r s) μ :=
    (integrable_const _).indicator measurableSet_Ioc
  have h1 : Integrable (fun z => 1 + z ^ (1 : ℕ)) μ := (integrable_const _).add hi
  have hc : Continuous (coeff k) := by
    unfold coeff fold
    fun_prop (disch := intro z; positivity)
  have hc' : Integrable (coeff k) μ := by
    apply h1.mono' hc.aestronglyMeasurable
    filter_upwards [hp] with z hz
    rw [Real.norm_of_nonneg (coeff_nonneg hz k), pow_one]
    exact (le_mul_of_one_le_left (coeff_nonneg hz k)
      (show 1 ≤ (k:ℝ)+1 by simp)).trans (coeff_cap hz k)
  unfold response band moment
  simp only [pow_zero]
  rw [← integral_const_mul, ← integral_const_mul, ← integral_add (integrable_const _) hi]
  constructor
  · apply integral_mono_ae (hw.const_mul _) hc'
    filter_upwards [hp] with z hz
    exact coeff_floor hr hs hz k
  · apply integral_mono_ae (hc'.const_mul _) h1
    filter_upwards [hp] with z hz
    simpa using coeff_cap hz k

/-- Only one sufficiently small real-frequency coefficient per tolerance
is needed. In particular fixed-order estimates are not substituted for a rate. -/
theorem bands_of_response {α : Type*} {l : Filter α}
    {μ : α → Measure ℝ} [∀ a, IsFiniteMeasure (μ a)]
    (hp : ∀ᶠ a in l, ∀ᵐ z ∂μ a, 0 ≤ z)
    (hi : ∀ᶠ a in l, Integrable (fun z => z ^ (1 : ℕ)) (μ a))
    {q : ℝ} (hq : 0 < q)
    (small : ∀ δ : ℝ, 0 < δ → ∃ k, ∀ᶠ a in l, response (μ a) k ≤ δ * (fold q)^k)
    (r s : ℝ) (hr : q < r) (hrs : r < s) (hs : s < 1)
    (ε : ℝ) (he : 0 < ε) : ∀ᶠ a in l, band (μ a) r s ≤ ε := by
  have h1 : fold s < 1 := by
    have u := fold_strict ((hq.trans hr).trans hrs).le hs le_rfl
    norm_num [fold] at u ⊢
    exact u
  have hd := sub_pos.mpr h1
  have hqr := fold_strict hq.le hr (hrs.trans hs).le
  have hq0 := (fold_range hq.le).1
  obtain ⟨k, hk⟩ := small (ε * (1-fold s)) (mul_pos he hd)
  filter_upwards [hp, hi, hk] with a ha hi' hu
  have h := (response_bounds ha hi' (hq.trans hr) hs k).1
  have hb := hu.trans (mul_le_mul_of_nonneg_left (pow_le_pow_left₀ hq0 hqr.le k)
    (mul_pos he hd).le)
  apply le_of_mul_le_mul_left _ (mul_pos hd (pow_pos (hq0.trans_lt hqr) k))
  linarith
end QM.WilsonReturns
