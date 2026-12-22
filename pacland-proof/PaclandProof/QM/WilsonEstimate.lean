/-
Copyright (c) 2026 Rob Mitchell. All rights reserved.
Released under MIT license as described in the file LICENSE.
Authors: PACLAND contributors
-/
module

public import PaclandProof.QM.WilsonReturns
public import Mathlib.Analysis.Calculus.Deriv.Mul
public import Mathlib.Analysis.Calculus.Deriv.Add

/-!
# An estimate on periodic Wilson readings

The positive coefficient is controlled by a second difference even before
the ordered limits. Ratios above one and non-Hermitian insertions are allowed.
The resulting power law does not assert exponential decay.
-/

open Filter MeasureTheory Topology

@[expose] public section
noncomputable section
namespace QM.WilsonReturns

/-- Double the separation while keeping a bound valid in both directions. -/
theorem fold_double {z : ℝ} (hz : 0 ≤ z) : fold z ^ 4 ≤ fold (z ^ 2) := by
  have h : fold (z ^ 2) * (2 - fold z ^ 2) = fold z ^ 2 := by
    unfold fold
    field_simp
    ring
  have hd : 0 < 2 - fold z ^ 2 := by
    obtain ⟨lo, hi⟩ := fold_range hz
    nlinarith
  apply le_of_mul_le_mul_right _ hd
  rw [h]
  nlinarith only [mul_nonneg (sq_nonneg (fold z)) (sq_nonneg (1 - fold z ^ 2))]

theorem fold_dyadic {z : ℝ} (hz : 0 ≤ z) (j : ℕ) :
    fold z ^ (4 ^ j) ≤ fold (z ^ (2 ^ j)) := by
  induction j with
  | zero => simp
  | succ j ih =>
    rw [pow_succ 4, pow_succ 2, pow_mul, pow_mul]
    exact (pow_le_pow_left₀ (pow_nonneg (fold_range hz).1 _) ih 4).trans
      (fold_double (pow_nonneg hz _))

theorem coeff_antitone {z : ℝ} (hz : 0 ≤ z) : Antitone (fun k => coeff k z) := by
  intro k l h
  obtain ⟨lo, hi⟩ := fold_range hz
  exact mul_le_mul_of_nonneg_left (pow_le_pow_of_le_one lo hi h)
    (mul_nonneg (by positivity) (sub_nonneg.mpr hi))

/-- Pointwise control by a second difference. No assumption z ≤ 1. -/
theorem coeff_second {z : ℝ} (hz : 0 ≤ z) {j k : ℕ} (hk : 4 ^ j ≤ k) :
    coeff k z ≤ 3 * ((z^(2^j) - z^(2^j+1)) - (z^(2^j+1) - z^(2^j+2))) := by
  have hw : (1+z)*(1-fold z) ≤ (3/2 : ℝ)*(1-z)^2 := by
    unfold fold
    field_simp
    nlinarith only [mul_nonneg (sq_nonneg (1-z))
      (show 0 ≤ 3*z^2 - 2*z + 1 by nlinarith [sq_nonneg (z-1)])]
  have ht : fold z ^ (4 ^ j) ≤ 2*z^(2^j) := by
    apply (fold_dyadic hz j).trans
    exact div_le_self (by positivity) (by nlinarith [sq_nonneg (z^(2^j))])
  refine (coeff_antitone hz hk).trans ?_
  unfold coeff
  have hh := mul_le_mul hw ht (pow_nonneg (fold_range hz).1 _) (by positivity)
  rw [pow_succ z (2^j+1), pow_succ z (2^j)]
  linarith only [hh]

/-- Directly on the finite trace, with the three indicated moments.
In particular no convergence of a sharp band projector is needed. -/
theorem response_second {μ : Measure ℝ} [IsFiniteMeasure μ]
    (hp : ∀ᵐ z ∂μ, 0 ≤ z) {j k : ℕ} (hk : 4 ^ j ≤ k)
    (hn : Integrable (fun z => z ^ (2^j)) μ)
    (ha : Integrable (fun z => z ^ (2^j+1)) μ)
    (hb : Integrable (fun z => z ^ (2^j+2)) μ) :
    response μ k ≤ 3 * (diff μ (2^j) - diff μ (2^j+1)) := by
  have hh := ((hn.sub' ha).sub' (ha.sub' hb)).const_mul (3:ℝ)
  have hh' : ∀ᵐ z ∂μ, coeff k z ≤
      3 * ((z^(2^j) - z^(2^j+1)) - (z^(2^j+1) - z^(2^j+2))) := by
    filter_upwards [hp] with z hz
    exact coeff_second hz hk
  have hc : Continuous (coeff k) := by
    unfold coeff fold
    fun_prop (disch := intro z; positivity)
  have hi : Integrable (coeff k) μ := by
    apply hh.mono' hc.aestronglyMeasurable
    filter_upwards [hp, hh'] with z hz h
    rwa [Real.norm_of_nonneg (coeff_nonneg hz k)]
  unfold response diff moment
  rw [← integral_sub hn ha, ← integral_sub ha hb, ← integral_sub (hn.sub' ha) (ha.sub' hb),
    ← integral_const_mul]
  exact integral_mono_ae hi hh hh'

/-- An upper bound survives passing to a fixed separation first.
The order of mesh, volume and preparation can be encoded by triple. -/
theorem ordered_response_second {α : Type*} {l : Filter α}
    {μ : α → Measure ℝ} [∀ a, IsFiniteMeasure (μ a)] {D : ℕ → ℝ}
    (h : Readings l μ D) {j k : ℕ} (hk : 4 ^ j ≤ k) {ε : ℝ} (he : 0 < ε) :
    ∀ᶠ a in l, response (μ a) k ≤ 3 * (D (2^j) - D (2^j+1)) + ε := by
  have ht := ((h.limit (2^j)).sub (h.limit (2^j+1))).const_mul (3:ℝ)
  filter_upwards [h.pos, h.finite (2^j), h.finite (2^j+1), h.finite (2^j+2),
    ht.eventually (gt_mem_nhds (lt_add_of_pos_right _ he))] with a hp hn ha hb hu
  exact (response_second hp hk hn ha hb).trans hu.le

/-- Pair powers equally far from the middle. This works even for z > 1. -/
theorem middle_power {z : ℝ} (hz : 0 ≤ z) (n : ℕ) :
    (2*(n:ℝ)+1) * z^n ≤ ∑ i ∈ Finset.range (2*n+1), z^i := by
  induction n with
  | zero => simp
  | succ n ih =>
    rw [show 2*(n+1)+1 = (2*n+1)+1+1 by omega, Finset.sum_range_succ,
      Finset.sum_range_succ', pow_zero, show 2*n+1+1 = (n+1)*2 by omega, pow_mul]
    simp only [pow_succ z, ← Finset.sum_mul, Nat.cast_succ]
    nlinarith only [mul_le_mul_of_nonneg_right ih hz, sq_nonneg (z^n*z-1)]

/-- A centred block of consecutive powers gives a wide second difference. -/
theorem wide_scalar {z : ℝ} (hz : 0 ≤ z) (n : ℕ) :
    (2*(n:ℝ)+1)^2 * ((z^(4*n) - z^(4*n+1)) - (z^(4*n+1) - z^(4*n+2))) ≤
      (z^(2*n) - z^(4*n+1)) - (z^(4*n+1) - z^(6*n+2)) := by
  have hm := middle_power hz n
  have hh := mul_le_mul_of_nonneg_left
    (pow_le_pow_left₀ (by positivity) hm 2) (show 0 ≤ z^(2*n) by positivity)
  have hs := mul_le_mul_of_nonneg_right hh (sq_nonneg (z-1))
  conv_rhs at hs => rw [mul_assoc, ← mul_pow, geom_sum_mul]
  rw [show 6*n+2 = 2*n+(2*n+1)*2 by omega, pow_add z (2*n) ((2*n+1)*2),
    pow_mul z (2*n+1) 2, show 4*n+2 = 4*n+1+1 by omega, pow_succ z (4*n+1),
    pow_succ z (4*n), show 4*n = 2*n+2*n by omega, pow_add z (2*n) (2*n)]
  rw [pow_succ z (2*n), show 2*n = n*2 by omega, pow_mul] at hs
  rw [show 2*n = n*2 by omega, pow_mul, pow_succ z (n*2), pow_mul]
  linarith only [hs]

/-- Only three, now widely separated, moments need be supplied. -/
theorem wide_coeff {z : ℝ} (hz : 0 ≤ z) {j k n : ℕ}
    (hn : n = 2^j) (hk : 4^(j+2) ≤ k) :
    (2*(n:ℝ)+1)^2 * coeff k z ≤
      3 * ((z^(2*n) - z^(4*n+1)) - (z^(4*n+1) - z^(6*n+2))) := by
  have h := coeff_second hz hk
  rw [show 2^(j+2) = 4*n by rw [hn, pow_add]; ring] at h
  linarith only [mul_le_mul_of_nonneg_left h (sq_nonneg (2*(n:ℝ)+1)), wide_scalar hz n]

theorem response_wide {μ : Measure ℝ} [IsFiniteMeasure μ]
    (hp : ∀ᵐ z ∂μ, 0 ≤ z) {j k n : ℕ} (hn : n = 2^j) (hk : 4^(j+2) ≤ k)
    (ha : Integrable (fun z => z ^ (2*n)) μ)
    (hb : Integrable (fun z => z ^ (4*n+1)) μ)
    (hc : Integrable (fun z => z ^ (6*n+2)) μ) :
    (2*(n:ℝ)+1)^2 * response μ k ≤
      3 * ((moment μ (2*n) - moment μ (4*n+1)) -
        (moment μ (4*n+1) - moment μ (6*n+2))) := by
  have hu := ((ha.sub' hb).sub' (hb.sub' hc)).const_mul (3:ℝ)
  have hw : ∀ᵐ z ∂μ, (2*(n:ℝ)+1)^2 * coeff k z ≤
      3 * ((z^(2*n) - z^(4*n+1)) - (z^(4*n+1) - z^(6*n+2))) := by
    filter_upwards [hp] with z hz
    exact wide_coeff hz hn hk
  have ht : Continuous (fun z => (2*(n:ℝ)+1)^2 * coeff k z) := by
    unfold coeff fold
    fun_prop (disch := intro z; positivity)
  have hi : Integrable (fun z => (2*(n:ℝ)+1)^2 * coeff k z) μ := by
    apply hu.mono' ht.aestronglyMeasurable
    filter_upwards [hp, hw] with z hz h
    exact (Real.norm_of_nonneg
      (mul_nonneg (sq_nonneg _) (coeff_nonneg hz k))).le.trans h
  unfold response moment
  rw [← integral_sub ha hb, ← integral_sub hb hc, ← integral_sub (ha.sub' hb) (hb.sub' hc),
    ← integral_const_mul, ← integral_const_mul]
  exact integral_mono_ae hi hu hw

theorem choose_window {k : ℕ} (hk : 16 ≤ k) :
    ∃ j : ℕ, 4^(j+2) ≤ k ∧ (k:ℝ)+1 ≤ 64 * ((↑(2^j:ℕ):ℝ))^2 := by
  have h := Nat.pow_log_le_self 4 (show k ≠ 0 by omega)
  have u := Nat.lt_pow_succ_log_self (show 1 < 4 by decide) k
  have ha : 2 ≤ Nat.log 4 k := by
    by_contra! h'
    have hh := Nat.pow_le_pow_right (show 0 < 4 by decide)
      (show (Nat.log 4 k).succ ≤ 2 by omega)
    omega
  let j := Nat.log 4 k - 2
  rw [show Nat.log 4 k = j+2 by omega] at h u
  refine ⟨j, h, ?_⟩
  have hz : k+1 ≤ 64 * (2^j)^2 := by
    convert Nat.succ_le_of_lt u using 1
    rw [← pow_mul, Nat.mul_comm j 2, pow_mul, pow_succ 4 (j+2), pow_add 4 j 2]
    ring
  exact_mod_cast hz

/-- Inverse-square heat decay on this vector yields inverse-square decay
in the coefficient index, on the original finite measures in the ordered
filter. The heat input may use a word-dependent constant and a nonzero atom. -/
theorem response_inverse_square {α : Type*} {l : Filter α}
    {μ : α → Measure ℝ} [∀ a, IsFiniteMeasure (μ a)] {R : ℕ → ℝ}
    (hp : ∀ᶠ a in l, ∀ᵐ z ∂μ a, 0 ≤ z)
    (hi : ∀ t : ℕ, ∀ᶠ a in l, Integrable (fun z => z ^ t) (μ a))
    (hr : ∀ t, Tendsto (fun a => moment (μ a) t) l (𝓝 (R t)))
    (hm : Antitone R) {P A : ℝ} (hl : ∀ t, P ≤ R t)
    (decay : ∀ t : ℕ, 0 < t → (t:ℝ)^2 * (R t - P) ≤ A)
    {k : ℕ} (hk : 16 ≤ k) {ε : ℝ} (he : 0 < ε) :
    ∀ᶠ a in l, ((k:ℝ)+1)^2 * response (μ a) k ≤ 768*A + ε := by
  obtain ⟨j,hj,hb⟩ := choose_window hk
  let n := 2^j
  have hn : 0 < n := by unfold n; positivity
  have hlim := ((((hr (2*n)).sub (hr (4*n+1))).sub
    ((hr (4*n+1)).sub (hr (6*n+2)))).const_mul (3:ℝ)).const_mul
      (256 * (2*(n:ℝ))^2)
  have hval : 256 * (2*(n:ℝ))^2 * (3 * ((R (2*n) - R (4*n+1)) -
      (R (4*n+1) - R (6*n+2)))) ≤ 768*A := by
    have hd := decay (2*n) (by omega)
    push_cast at hd
    have hv := mul_le_mul_of_nonneg_left
      (show (R (2*n) - R (4*n+1)) - (R (4*n+1) - R (6*n+2)) ≤ R (2*n) - P by
        linarith [hl (4*n+1), hm (show 4*n+1 ≤ 6*n+2 by omega)]) (sq_nonneg (2*(n:ℝ)))
    linarith only [hd,hv]
  have hk' : ((k:ℝ)+1)^2 ≤ 256 * (2*(n:ℝ))^2 * (2*(n:ℝ)+1)^2 := by
    have hs : (k:ℝ)+1 ≤ 16 * (2*(n:ℝ)) * (2*(n:ℝ)+1) := by
      change (k:ℝ)+1 ≤ 64*(n:ℝ)^2 at hb
      nlinarith
    linarith only [pow_le_pow_left₀ (by positivity) hs 2]
  filter_upwards [hp,hi (2*n),hi (4*n+1),hi (6*n+2),
    hlim.eventually (gt_mem_nhds (hval.trans_lt (lt_add_of_pos_right _ he)))] with a h0 ha h1 h2 h3
  have hc : 0 ≤ response (μ a) k := by
    apply integral_nonneg_of_ae
    filter_upwards [h0] with z hz
    exact coeff_nonneg hz k
  apply (mul_le_mul_of_nonneg_right hk' hc).trans
  rw [mul_assoc]
  exact (mul_le_mul_of_nonneg_left (response_wide h0 (n:=n) rfl hj ha h1 h2)
    (by positivity)).trans h3.le

/-- Rows p and q of a positive kernel after normalization. Their unknown
normalization ratio s is shared by every column. The comparison below
removes it after integration. -/
theorem row_chord {a s p q : ℝ} (ha : 0 < a) (hs : 0 < s)
    (hp : 0 < p) (hq : 0 < q) (hl : s*q ≤ a*p) (hu : p ≤ a*s*q)
    (x y t : ℝ) :
    a * (p + s^2*q) * (x-y)^2 ≤
      (a+s)*(1+a*s)*(p*(x-t)^2 + q*(y-t)^2) := by
  have hb : 0 ≤ (a*p-s*q)*(a*s*q-p)*(x-y)^2 :=
    mul_nonneg (mul_nonneg (sub_nonneg.mpr hl) (sub_nonneg.mpr hu)) (sq_nonneg _)
  have hc : 0 ≤ (a+s)*(1+a*s)*(p*(x-t)+q*(y-t))^2 := by positivity
  apply le_of_mul_le_mul_left _ (show 0 < p+q by positivity)
  linarith only [hb,hc]

/-- The factor is independent of the unknown row normalizations.
For the Wilson kernel a = exp(B d) with d the sum of link distances. -/
theorem row_overlap {Y : Type*} [MeasurableSpace Y] {μ : Measure Y}
    {a s : ℝ} (ha : 0 < a) (hs : 0 < s)
    {p q : Y → ℝ} (hp : Integrable p μ) (hq : Integrable q μ)
    (np : ∫ z, p z ∂μ = 1) (nq : ∫ z, q z ∂μ = 1)
    (hb : ∀ᵐ z ∂μ, 0 < p z ∧ 0 < q z ∧ s*q z ≤ a*p z ∧ p z ≤ a*s*q z)
    (x y : ℝ) (g : Y → ℝ)
    (ip : Integrable (fun z => p z * (x-g z)^2) μ)
    (iq : Integrable (fun z => q z * (y-g z)^2) μ) :
    2*a*(x-y)^2 ≤ (a+1)^2 *
      ((∫ z, p z * (x-g z)^2 ∂μ) + (∫ z, q z * (y-g z)^2 ∂μ)) := by
  let L := (∫ z, p z * (x-g z)^2 ∂μ) + (∫ z, q z * (y-g z)^2 ∂μ)
  have hL : 0 ≤ L := by
    apply add_nonneg
    · apply integral_nonneg_of_ae
      filter_upwards [hb] with z hz
      exact mul_nonneg hz.1.le (sq_nonneg _)
    · apply integral_nonneg_of_ae
      filter_upwards [hb] with z hz
      exact mul_nonneg hz.2.1.le (sq_nonneg _)
  have hi : a * (1 + s^2) * (x-y)^2 ≤ (a+s)*(1+a*s)*L := by
    unfold L
    rw [show 1 + s^2 = (∫ z, p z ∂μ) + s^2 * (∫ z, q z ∂μ) by rw [np, nq, mul_one]]
    rw [← integral_const_mul (s^2), ← integral_add hp (hq.const_mul _),
      ← integral_const_mul, ← integral_mul_const, ← integral_add ip iq,
      ← integral_const_mul]
    have left : Integrable (fun z => a * (p z + s^2*q z) * (x-y)^2) μ :=
      Integrable.mul_const (Integrable.const_mul (hp.add (hq.const_mul (s^2))) a) _
    have right := (ip.add iq).const_mul ((a+s)*(1+a*s))
    apply integral_mono_ae left right
    filter_upwards [hb] with z hz
    exact row_chord ha hs hz.1 hz.2.1 hz.2.2.1 hz.2.2.2 x y (g z)
  have ht : 2*((a+s)*(1+a*s)) ≤ (a+1)^2*(1+s^2) := by
    linarith only [mul_nonneg (show 0 ≤ a^2+1 by positivity) (sq_nonneg (s-1))]
  change 2*a*(x-y)^2 ≤ (a+1)^2*L
  apply le_of_mul_le_mul_left _ (show 0 < 1+s^2 by positivity)
  linarith only [hi,mul_le_mul_of_nonneg_right ht hL]

/-- Multiplication by an arbitrary positive spatial weight u, followed by
row normalization, preserves the required ratio comparison with scale s. -/
theorem cancel_spatial {a u k k' F F' : ℝ}
    (hu : 0 < u) (hk : 0 < k) (hk' : 0 < k') (hF : 0 < F) (hF' : 0 < F')
    (hl : k' ≤ a*k) (hh : k ≤ a*k') :
    let p := k*u/F
    let q := k'*u/F'
    let s := F'/F
    0 < p ∧ 0 < q ∧ s*q ≤ a*p ∧ p ≤ a*s*q := by
  dsimp only
  refine ⟨by positivity, by positivity, ?_, ?_⟩
  · field_simp
    exact hl
  · field_simp
    exact hh

/-- Integrate the row comparison against an arbitrary coupling with
equal marginals. The comparison kernel need not have a density.
Set g = P f to obtain the I − P² form for reversible P. -/
theorem coupled_form {X Y : Type*} [MeasurableSpace X] [MeasurableSpace Y]
    {μ : Measure Y} {γ : Measure (X × X)} {a : ℝ} (ha : 0 < a)
    (u : Y → ℝ) (K : X → Y → ℝ) (F : X → ℝ)
    (hu : ∀ y, 0 < u y) (hK : ∀ x y, 0 < K x y) (hF : ∀ x, 0 < F x)
    (hc : ∀ᵐ t ∂γ, ∀ y, K t.2 y ≤ a*K t.1 y ∧ K t.1 y ≤ a*K t.2 y)
    (p : X → Y → ℝ) (hp : ∀ x y, p x y = K x y*u y/F x)
    (hi : ∀ x, Integrable (p x) μ) (hn : ∀ x, ∫ y, p x y ∂μ = 1)
    (f : X → ℝ) (g : Y → ℝ)
    (he : ∀ x, Integrable (fun y => p x y * (f x - g y)^2) μ)
    (L : X → ℝ) (hL : ∀ x, L x = ∫ y, p x y * (f x - g y)^2 ∂μ)
    (h1 : Integrable (fun t => L t.1) γ) (h2 : Integrable (fun t => L t.2) γ)
    (hm : (∫ t, L t.1 ∂γ) = ∫ t, L t.2 ∂γ)
    (hd : Integrable (fun t => (f t.1 - f t.2)^2) γ) :
    a * (∫ t, (f t.1 - f t.2)^2 ∂γ) ≤ (a+1)^2 * (∫ t, L t.1 ∂γ) := by
  have hh : 2*a * (∫ t, (f t.1 - f t.2)^2 ∂γ) ≤
      (a+1)^2 * ((∫ t, L t.1 ∂γ) + (∫ t, L t.2 ∂γ)) := by
    rw [← integral_const_mul, ← integral_add h1 h2, ← integral_const_mul]
    apply integral_mono_ae (hd.const_mul _) ((h1.add h2).const_mul _)
    filter_upwards [hc] with t ht
    simp only [Pi.add_apply, hL]
    refine row_overlap ha (div_pos (hF t.2) (hF t.1)) (hi t.1) (hi t.2)
      (hn t.1) (hn t.2) ?_ _ _ _ (he t.1) (he t.2)
    filter_upwards with y
    rw [hp,hp]
    exact cancel_spatial (hu y) (hK t.1 y) (hK t.2 y) (hF t.1) (hF t.2)
      (ht y).1 (ht y).2
  rw [← hm] at hh
  linarith only [hh]

/-- Scalar part of the representation change. The trace calculation
identifying this scale for the faithful direct sum is on paper. -/
theorem block_slope {d b D : ℝ} (hd : 1 ≤ d) (hb : 0 < b) (hD : 0 ≤ D) :
    ∃ r : ℕ, 1 ≤ r ∧ D * (b / ((d + (r:ℝ)*d^r)/(d + d^r))) < 1 := by
  obtain ⟨r,hr⟩ := exists_nat_gt (2*D*b + 1)
  have hr1 : 1 ≤ r := by
    exact_mod_cast (show (1:ℝ) ≤ r by nlinarith)
  have hd0 : 0 < d := by linarith
  have hpow : d ≤ d^r := by simpa using pow_le_pow_right₀ hd hr1
  refine ⟨r,hr1,?_⟩
  rw [← mul_div_assoc, div_lt_iff₀ (by positivity), one_mul,
    lt_div_iff₀ (by positivity)]
  have hh := mul_lt_mul_of_pos_right hr (pow_pos hd0 r)
  linarith only [hh, mul_le_mul_of_nonneg_left hpow (mul_nonneg hD hb.le),
    pow_pos hd0 r, hd0]

/-- At displacement D the local comparison factor costs less than one
inverse time step. The logarithm is fixed by the external mesh. -/
theorem block_clock {B D l δ : ℝ} (hb : 0 ≤ B) (hd : 0 ≤ D)
    (h : B*D ≤ (1-δ)*l) :
    ((Real.exp (B*D)+1)^2 / (2*Real.exp (B*D))) * Real.exp (-l) ≤
      2 * Real.exp (-(δ*l)) := by
  have hu : 1 ≤ Real.exp (B*D) := Real.one_le_exp (mul_nonneg hb hd)
  have hv : (Real.exp (B*D)+1)^2 / (2*Real.exp (B*D)) ≤ 2*Real.exp (B*D) := by
    rw [div_le_iff₀ (by positivity)]
    nlinarith
  apply (mul_le_mul_of_nonneg_right hv (Real.exp_pos _).le).trans
  rw [mul_assoc, ← Real.exp_add]
  exact mul_le_mul_of_nonneg_left (Real.exp_le_exp.mpr (by linarith)) (by norm_num)

/-- Spacing m in the three readings is free. All reversed pairs give
a nonnegative contribution even for a nonsymmetric insertion. -/
theorem band_wide {μ : Measure ℝ} [IsFiniteMeasure μ] {r s : ℝ}
    (hr : 0 < r) (hrs : r < s) (hs : s < 1) (hp : ∀ᵐ z ∂μ, 0 ≤ z)
    {n m : ℕ} (hn : Integrable (fun z => z ^ n) μ)
    (ha : Integrable (fun z => z ^ (n+m)) μ)
    (hb : Integrable (fun z => z ^ (n+m+m)) μ) :
    r^n * (1-s^m)^2 * band μ r s ≤
      (moment μ n - moment μ (n+m)) - (moment μ (n+m) - moment μ (n+m+m)) := by
  have hi : Integrable (window r s) μ :=
    (integrable_const _).indicator measurableSet_Ioc
  unfold moment band
  rw [← integral_sub hn ha, ← integral_sub ha hb, ← integral_sub (hn.sub' ha) (ha.sub' hb),
    ← integral_const_mul]
  apply integral_mono_ae (hi.const_mul _) ((hn.sub ha).sub (ha.sub hb))
  filter_upwards [hp] with z hz
  change r^n * (1-s^m)^2 * window r s z ≤ (z^n-z^(n+m)) - (z^(n+m)-z^(n+m+m))
  rw [pow_add z (n+m), pow_add z n,
    show (z^n-z^n*z^m) - (z^n*z^m-z^n*z^m*z^m) = z^n*(1-z^m)^2 by ring]
  by_cases h : z ∈ Set.Ioc r s
  · rw [window, Set.indicator_of_mem h, mul_one]
    exact mul_le_mul (pow_le_pow_left₀ hr.le h.1.le n)
      (pow_le_pow_left₀ (sub_nonneg.mpr (pow_le_one₀ (hr.trans hrs).le hs.le))
        (sub_le_sub_left (pow_le_pow_left₀ hz h.2 _) 1) 2)
      (sq_nonneg _) (pow_nonneg hz _)
  · rw [window, Set.indicator_of_notMem h, mul_zero]
    positivity

/-- No spectral projection limit. Pick the spacing using only the upper
band endpoint and a strict margin, before taking any finite-volume limit. -/
theorem ordered_band_heat {α : Type*} {l : Filter α}
    {μ : α → Measure ℝ} [∀ a, IsFiniteMeasure (μ a)] {R : ℕ → ℝ}
    (hp : ∀ᶠ a in l, ∀ᵐ z ∂μ a, 0 ≤ z)
    (hi : ∀ t : ℕ, ∀ᶠ a in l, Integrable (fun z => z ^ t) (μ a))
    (ht : ∀ t, Tendsto (fun a => moment (μ a) t) l (𝓝 (R t)))
    (hm : Antitone R) {P : ℝ} (hl : ∀ t, P ≤ R t)
    {r s : ℝ} (hr : 0 < r) (hrs : r < s) (hs : s < 1)
    (n : ℕ) {C : ℝ} (hc : R n - P < r^n*C) :
    ∀ᶠ a in l, band (μ a) r s ≤ C := by
  have hlim : Tendsto (fun m : ℕ => r^n*(1-s^m)^2*C) atTop (𝓝 (r^n*C)) := by
    have h := tendsto_pow_atTop_nhds_zero_of_lt_one (hr.trans hrs).le hs
    simpa using (((h.const_sub 1).pow 2).const_mul (r^n)).mul_const C
  obtain ⟨m,hmc⟩ := (hlim.eventually (lt_mem_nhds hc)).exists
  have hv : (R n - R (n+m)) - (R (n+m) - R (n+m+m)) < r^n*(1-s^m)^2*C := by
    apply lt_of_le_of_lt _ hmc
    linarith [hl (n+m), hm (show n+m ≤ n+m+m by omega)]
  have hu := ((ht n).sub (ht (n+m))).sub ((ht (n+m)).sub (ht (n+m+m)))
  filter_upwards [hp,hi n,hi (n+m),hi (n+m+m),hu.eventually (gt_mem_nhds hv)]
    with a h0 hn ha hb hf
  have h := lt_of_le_of_lt (band_wide hr hrs hs h0 hn ha hb) hf
  exact (lt_of_mul_lt_mul_left h (by positivity)).le

/-- Quantitative low-energy estimate for each original interior band.
The moments are on the unmodified measures. No density assumption, uniform
control of the cutoff spectrum or interchange of limits is used. -/
theorem ordered_band_quadratic {α : Type*} {l : Filter α}
    {μ : α → Measure ℝ} [∀ a, IsFiniteMeasure (μ a)] {R : ℕ → ℝ}
    (hp : ∀ᶠ a in l, ∀ᵐ z ∂μ a, 0 ≤ z)
    (hi : ∀ t : ℕ, ∀ᶠ a in l, Integrable (fun z => z ^ t) (μ a))
    (ht : ∀ t, Tendsto (fun a => moment (μ a) t) l (𝓝 (R t)))
    (hm : Antitone R) {P A : ℝ} (hl : ∀ t, P ≤ R t)
    (decay : ∀ t : ℕ, 0 < t → (t:ℝ)^2 * (R t - P) ≤ A)
    {u s : ℝ} (hu : 0 < u) (hu' : u ≤ 1) (hrs : Real.exp (-u) < s) (hs : s < 1)
    {ε : ℝ} (he : 0 < ε) :
    ∀ᶠ a in l, band (μ a) (Real.exp (-u)) s ≤ Real.exp 2 * A * u^2 + ε := by
  let n := ⌈1/u⌉₊
  have hn : 0 < n := Nat.ceil_pos.mpr (by positivity)
  have hnu : 1 ≤ (n:ℝ)*u := (div_le_iff₀ hu).mp (Nat.le_ceil _)
  have hnu' : (n:ℝ)*u ≤ 2 := by
    have h : (n:ℝ) < 1/u + 1 := Nat.ceil_lt_add_one (by positivity)
    have hv := mul_lt_mul_of_pos_right h hu
    rw [add_mul, div_mul_cancel₀ _ hu.ne'] at hv
    linarith
  have hq : R n - P ≤ A*u^2 := by
    have h := mul_le_mul_of_nonneg_right (decay n hn) (sq_nonneg u)
    have h₁ := mul_le_mul_of_nonneg_right (pow_le_pow_left₀ (by norm_num) hnu 2)
      (sub_nonneg.mpr (hl n))
    linarith only [h,h₁]
  have hA : 0 ≤ A :=
    (mul_nonneg (sq_nonneg _) (sub_nonneg.mpr (hl n))).trans (decay n hn)
  have hx : 1 ≤ Real.exp (-u)^n * Real.exp 2 := by
    rw [← Real.exp_nat_mul, ← Real.exp_add, Real.one_le_exp_iff]
    linarith
  apply ordered_band_heat hp hi ht hm hl (Real.exp_pos _) hrs hs n
  rw [mul_add]
  refine lt_of_le_of_lt (hq.trans ?_) (lt_add_of_pos_right _ (by positivity))
  linarith only [mul_le_mul_of_nonneg_right hx (show 0 ≤ A*u^2 by positivity)]

/-- An identity evaluation with its true sign and cover number. The input
is the exponential budget after fixing an anchor, or averaging the anchors.
The hypotheses allow countably many regular addresses. -/
theorem large_support {ι : Type*} (w : ι → ℝ) (c : ι → ℕ)
    {d a : ℝ} (hd : 0 < d) (ha : 3 ≤ a)
    (h : Summable fun i => |w i| * Real.exp (a * (c i : ℝ)))
    (cap : ∑' i, |w i| * Real.exp (a * (c i : ℝ)) ≤ 1/64) :
    let t := fun i => if 2 * Real.log d ≤ (c i : ℝ) then w i else 0
    Summable t ∧ d^6 * |∑' i, t i| ≤ 1/64 := by
  intro t
  have hb (i : ι) : ‖d^6 * t i‖ ≤ |w i| * Real.exp (a * (c i : ℝ)) := by
    dsimp [t]
    split
    next hi =>
      rw [abs_mul, abs_of_pos (by positivity : 0 < d^6), mul_comm]
      apply mul_le_mul_of_nonneg_left _ (abs_nonneg _)
      rw [← Real.log_le_log_iff (by positivity) (Real.exp_pos _), Real.log_pow, Real.log_exp]
      push_cast
      linarith only [hi, mul_le_mul_of_nonneg_right ha (Nat.cast_nonneg (α := ℝ) (c i))]
    next => simp; positivity
  have hh : Summable (fun i => d^6 * t i) := Summable.of_norm_bounded h hb
  have hs : Summable t := by
    have he : (fun i => (d^6)⁻¹ * (d^6 * t i)) = t := by
      funext i
      field_simp
    rw [← he]
    exact hh.mul_left _
  refine ⟨hs, ?_⟩
  have hp := (norm_tsum_le_tsum_norm hh.norm).trans
    ((hh.norm.tsum_le_tsum hb h).trans cap)
  rwa [tsum_mul_left, Real.norm_eq_abs, abs_mul, abs_of_pos (by positivity : 0 < d^6)] at hp

/-- Volume conversion in the actual scalar update. The coarse density
gets multiplied by the number of coarse sites per unit physical volume. -/
theorem vacuum_step {v u d D b z : ℝ} (hd : 0 < d)
    (step : v = (D/d)^4 * u + b - z) :
    d^4 * v - D^4 * u = d^4 * (b - z) := by
  rw [step]
  field_simp
  ring

/-- A finite-depth bound uniform in the mesh. The two cutoff histories can
have different signed scalar terms and different support catalogues. -/
theorem relative_large_support (N : ℕ) (d x y : ℕ → ℝ)
    (hd : ∀ j < N, (3:ℝ)^j ≤ d j)
    (hx : ∀ j < N, (d j)^6 * |x j| ≤ 1/64)
    (hy : ∀ j < N, (d j)^6 * |y j| ≤ 1/64) :
    |∑ j ∈ Finset.range N, (d j)^4 * (x j - y j)| ≤ 9/256 := by
  have hstep (j : ℕ) (hj : j < N) :
      |(d j)^4 * (x j - y j)| ≤ (1/9:ℝ)^j * (1/32) := by
    have hu := hd j hj
    have hp : 0 < d j := lt_of_lt_of_le (by positivity) hu
    rw [abs_mul, abs_of_pos (by positivity : 0 < d j ^ 4)]
    apply le_of_mul_le_mul_left _ (by positivity : 0 < (9:ℝ)^j)
    have hs : (9:ℝ)^j ≤ d j ^ 2 := by
      rw [show (9:ℝ) = 3^2 by norm_num, ← pow_mul, Nat.mul_comm, pow_mul]
      exact pow_le_pow_left₀ (by positivity) hu _
    rw [← mul_assoc ((9:ℝ)^j) (((1:ℝ)/9)^j), ← mul_pow, show (9:ℝ)*(1/9)=1 by norm_num,
        one_pow, one_mul]
    apply (mul_le_mul_of_nonneg_right hs (by positivity)).trans
    have hxy := mul_le_mul_of_nonneg_left (abs_sub (x j) (y j)) (by positivity : 0 ≤ d j ^ 6)
    linarith only [hxy, hx j hj, hy j hj]
  apply (Finset.abs_sum_le_sum_abs _ _).trans
  refine (Finset.sum_le_sum (fun j hj => hstep j (Finset.mem_range.mp hj))).trans ?_
  rw [← Finset.sum_mul, geom_sum_eq (by norm_num : (1:ℝ)/9 ≠ 1)]
  have hf : (((1:ℝ)/9)^N - 1) / (1/9-1) * (1/32) =
      9/256 - 9/256 * ((1:ℝ)/9)^N := by ring
  rw [hf]
  exact sub_le_self _ (by positivity)

/-- The direct contribution of large supports to the pressure difference
can be deleted with an absolute error independent of both periods and N.
The underlying histories, the shorter arrays and the common-coupling
correction are identical on both sides of the subtraction. -/
theorem vacuum_truncate (N : ℕ) (d v w a b x y : ℕ → ℝ) (correction : ℝ)
    (h0 : d 0 = 1) (hd : ∀ j < N, (3:ℝ)^j ≤ d j)
    (hv : v N = 0) (hw : w N = 0)
    (h₁ : ∀ j < N, v j = (d (j+1) / d j)^4 * v (j+1) + a j - x j)
    (h₂ : ∀ j < N, w j = (d (j+1) / d j)^4 * w (j+1) + b j - y j)
    (hx : ∀ j < N, (d j)^6 * |x j| ≤ 1/64)
    (hy : ∀ j < N, (d j)^6 * |y j| ≤ 1/64) :
    |(v 0 - w 0 - correction) -
      ((∑ j ∈ Finset.range N, (d j)^4 * (a j - b j)) - correction)| ≤ 9/256 := by
  let f := fun j => (d j)^4 * (v j - w j)
  have hsum : (∑ j ∈ Finset.range N, (d j)^4 * (a j - b j)) =
      (v 0 - w 0) + ∑ j ∈ Finset.range N, (d j)^4 * (x j - y j) := by
    have ht : ∑ j ∈ Finset.range N, (f j - f (j+1)) = v 0 - w 0 := by
      rw [Finset.sum_range_sub' f]
      simp [f, h0, hv, hw]
    rw [← ht, ← Finset.sum_add_distrib]
    refine Finset.sum_congr rfl ?_
    intro j hj
    have hj' := Finset.mem_range.mp hj
    have hp : 0 < d j := lt_of_lt_of_le (by positivity) (hd j hj')
    dsimp [f]
    linarith only [vacuum_step hp (h₁ j hj'), vacuum_step hp (h₂ j hj')]
  rw [hsum, sub_sub_sub_cancel_right, sub_add_cancel_left, abs_neg]
  exact relative_large_support N d x y hd hx hy


/-- P records that a level has been reached with its full history. It may
include a singleton-domain curve, so no continuity in a new coupling is
required. Only the incoming points must pass the band test. Index zero
is the chosen stopping level and need not be in the band. -/
theorem descent_same_coupling {X : ℕ → Type*} (N : ℕ)
    (P : ∀ i, X i → Prop) (B : ∀ i, X i → ℝ) (H L : ℕ → ℝ) (ε : ℝ)
    (hε : 0 ≤ ε) (hL : ∀ i, 0 ≤ L i)
    (wide : ∀ i < N, 4 * ε * L N ≤ H (i+1))
    (start : ∃ x, P N x ∧ |B N x - H N| ≤ ε * L N)
    (step : ∀ i < N, ∀ x, P (i+1) x →
      B (i+1) x ∈ Set.Icc (H (i+1)/2) (2 * H (i+1)) →
      ∃ y, P i y ∧ |(B (i+1) x - B i y) - (H (i+1) - H i)| ≤ ε * (L (i+1) - L i)) :
    ∀ i ≤ N, ∃ y, P i y ∧ |B i y - H i| ≤ ε * (2 * L N - L i) := by
  intro i hi
  induction hi using Nat.decreasingInduction with
  | self =>
    obtain ⟨x,hx,hb⟩ := start
    exact ⟨x,hx,by linarith⟩
  | of_succ i hi ih =>
    obtain ⟨x,hx,hb⟩ := ih
    have hpos := mul_nonneg hε (hL (i+1))
    have htop := mul_nonneg hε (hL N)
    have hband : B (i+1) x ∈ Set.Icc (H (i+1)/2) (2 * H (i+1)) := by
      constructor <;> linarith [(abs_le.mp hb).1, (abs_le.mp hb).2, wide i hi]
    obtain ⟨y,hy,ht⟩ := step i hi x hx hband
    refine ⟨y,hy,abs_le.mpr ?_⟩
    constructor <;> linarith [(abs_le.mp hb).1, (abs_le.mp hb).2,
      (abs_le.mp ht).1, (abs_le.mp ht).2]

/-- A single blocking kernel evaluated at the flat configuration controls
the difference between log partition function and extensive vacuum scalar. -/
theorem flat_kernel_error {X : Type*} [MeasurableSpace X] {μ : Measure X}
    {f k : X → ℝ} {a v : ℝ}
    (hf : Integrable f μ) (hk : Integrable (fun x => k x * f x) μ)
    (hn : ∀ᵐ x ∂μ, 0 ≤ f x)
    (bounds : ∀ᵐ x ∂μ, k x ∈ Set.Icc (Real.exp (-a)) (Real.exp a))
    (flat : (∫ x, k x * f x ∂μ) = Real.exp v)
    (mass : 0 < ∫ x, f x ∂μ) :
    |Real.log (∫ x, f x ∂μ) - v| ≤ a := by
  have hlo : Real.exp (-a) * (∫ x, f x ∂μ) ≤ Real.exp v := by
    rw [← flat, ← integral_const_mul]
    apply integral_mono_ae (hf.const_mul _) hk
    filter_upwards [bounds, hn] with x hb hx
    exact mul_le_mul_of_nonneg_right hb.1 hx
  have hhi : Real.exp v ≤ Real.exp a * (∫ x, f x ∂μ) := by
    rw [← flat, ← integral_const_mul]
    apply integral_mono_ae hk (hf.const_mul _)
    filter_upwards [bounds, hn] with x hb hx
    exact mul_le_mul_of_nonneg_right hb.2 hx
  have h₁ := Real.log_le_log (mul_pos (Real.exp_pos _) mass) hlo
  have h₂ := Real.log_le_log (Real.exp_pos _) hhi
  rw [Real.log_mul (Real.exp_pos _).ne' mass.ne', Real.log_exp, Real.log_exp] at h₁ h₂
  exact abs_le.mpr ⟨by linarith, by linarith⟩


/-- With a shared top coupling z N = 0, a nonlinear payment difference
(exact divided differences already included in the prefix increments)
is a sum of local reset differences. No linearisation error occurs. -/
theorem reset_summation (N : ℕ) (z P a e : ℕ → ℝ)
    (hz : z N = 0) (hp : P 0 = 0)
    (pay : ∀ i < N, a i = (P (i+1) - P i) * z (i+1))
    (reset : ∀ i < N, z i = z (i+1) + e i) :
    ∑ i ∈ Finset.range N, a i = ∑ i ∈ Finset.range N, P i * e i := by
  apply sub_eq_zero.mp
  rw [← Finset.sum_sub_distrib]
  let f := fun i => P i * z i
  have ht : ∑ i ∈ Finset.range N, (f (i+1) - f i) = 0 := by
    rw [Finset.sum_range_sub f]
    simp [f,hp,hz]
  rw [← ht]
  refine Finset.sum_congr rfl ?_
  intro i hi
  rw [pay i (Finset.mem_range.mp hi)]
  dsimp [f]
  rw [reset i (Finset.mem_range.mp hi)]
  ring

/-- A fixed fraction of the next physical four-volume pays for all
earlier derivatives, even with a nonconstant sequence of block sizes. -/
theorem payment_prefix (d P : ℕ → ℝ) {C : ℝ} (hc : 0 ≤ C)
    (hp : P 0 = 0) (N : ℕ)
    (growth : ∀ i < N, 81 * (d i)^4 ≤ (d (i+1))^4)
    (pay : ∀ i < N, |P (i+1) - P i| ≤ C * (d (i+1))^4) :
    |P N| ≤ (81/80 * C) * (d N)^4 := by
  induction N with
  | zero => rw [hp, abs_zero]; positivity
  | succ i ih =>
    have hh := ih (fun k hk => growth k (by omega)) (fun k hk => pay k (by omega))
    have ht := mul_le_mul_of_nonneg_left (growth i (by omega)) hc
    have hu := abs_add_le (P (i+1) - P i) (P i)
    rw [sub_add_cancel] at hu
    linarith only [hu, ht, hh, pay i (by omega)]

/-- Estimate a weighted relative tail starting at any physical
denominator D. This applies both to the flat values and to the
coupling projections, with different multipliers. -/
theorem weighted_reset_tail (N : ℕ) (d P x y : ℕ → ℝ) {D C : ℝ}
    (hD : 0 < D) (hc : 0 < C) (hd : ∀ i < N, D * 3^i ≤ d i)
    (hp : ∀ i < N, |P i| ≤ C * (d i)^4)
    (hx : ∀ i < N, (d i)^6 * |x i| ≤ 1/64)
    (hy : ∀ i < N, (d i)^6 * |y i| ≤ 1/64) :
    D^2 * |∑ i ∈ Finset.range N, P i * (x i - y i)| ≤ C * (9/256) := by
  let b := fun i => d i / D
  let t := fun (w : ℕ → ℝ) i => D^6 * P i * w i / (C * (d i)^4)
  have hb : ∀ i < N, 3^i ≤ b i := by
    intro i hi
    exact (le_div_iff₀' hD).mpr (hd i hi)
  have pos (i) (hi : i < N) : 0 < d i := lt_of_lt_of_le (by positivity) (hd i hi)
  have cap (w : ℕ → ℝ) (hw : ∀ i < N, (d i)^6 * |w i| ≤ 1/64) (i) (hi : i < N) :
      b i ^ 6 * |t w i| ≤ 1/64 := by
    have hj := pos i hi
    dsimp [b,t]
    rw [abs_div, abs_mul, abs_mul, abs_of_pos (by positivity : 0 < D^6),
      abs_of_pos (by positivity : 0 < C * d i ^ 4)]
    refine le_trans (b := (d i)^6 * |w i|) ?_ (hw i hi)
    calc
      _ ≤ (d i / D)^6 * (D^6 * (C * (d i)^4) * |w i| / (C * (d i)^4)) := by
        gcongr
        exact hp i hi
      _ = _ := by field_simp
  have hh := relative_large_support N b (t x) (t y) hb (cap x hx) (cap y hy)
  have he : (∑ i ∈ Finset.range N, b i ^ 4 * (t x i - t y i)) =
      D^2 / C * ∑ i ∈ Finset.range N, P i * (x i - y i) := by
    rw [Finset.mul_sum]
    refine Finset.sum_congr rfl ?_
    intro i hi
    have hj := pos i (Finset.mem_range.mp hi)
    dsimp [b,t]
    field_simp
  rw [he, abs_mul, abs_of_pos (by positivity : 0 < D^2/C), div_mul_eq_mul_div] at hh
  exact (div_le_iff₀' hc).mp hh


/-- Multiplication propagates exponential row bounds. This is the
finite-matrix estimate used for powers of the scaled blank matrix. -/
theorem cover_row_product {ι : Type*} [Fintype ι] (w A B : ι → ι → ℝ) {a b : ℝ}
    (wn : ∀ i j, 0 ≤ w i j) (wt : ∀ i j k, w i k ≤ w i j * w j k)
    (ha : ∀ i, ∑ j, w i j * |A i j| ≤ a)
    (hb : ∀ j, ∑ k, w j k * |B j k| ≤ b) (bp : 0 ≤ b) (i : ι) :
    ∑ k, w i k * |∑ j, A i j * B j k| ≤ a*b := by
  calc
    _ ≤ ∑ k, ∑ j, w i j * |A i j| * (w j k * |B j k|) := by
      apply Finset.sum_le_sum
      intro k _
      apply (mul_le_mul_of_nonneg_left (Finset.abs_sum_le_sum_abs _ _) (wn i k)).trans
      rw [Finset.mul_sum]
      apply Finset.sum_le_sum
      intro j _
      rw [abs_mul]
      exact (mul_le_mul_of_nonneg_right (wt i j k) (by positivity : 0 ≤ |A i j| * |B j k|)).trans_eq
        (by ring)
    _ ≤ _ := by
      rw [Finset.sum_comm]
      apply le_trans _ (mul_le_mul_of_nonneg_right (ha i) bp)
      rw [Finset.sum_mul]
      apply Finset.sum_le_sum
      intro j _
      rw [← Finset.mul_sum]
      exact mul_le_mul_of_nonneg_left (hb j) (mul_nonneg (wn i j) (abs_nonneg _))

/-- For an intertwining pair, the downstairs diagonal is the sum along
the lifted column fibre. Only the other lifts can affect the answer.
The bound is independent of the number of sheets. -/
theorem cover_diagonal {ι : Type*} [Fintype ι] (i : ι) (fibre : Finset ι)
    (row w : ι → ℝ) {c x p : ℝ} (hi : i ∈ fibre) (hrow : ∑ j ∈ fibre, row j = x)
    (pos : 0 ≤ c) (wn : ∀ j, 0 ≤ w j)
    (far : ∀ j ∈ fibre, j ≠ i → c ≤ w j)
    (price : ∑ j, w j * |row j| ≤ p) :
    c * |x - row i| ≤ p := by
  classical
  rw [← hrow, ← Finset.sum_erase_eq_sub hi]
  apply (mul_le_mul_of_nonneg_left (Finset.abs_sum_le_sum_abs _ _) pos).trans
  rw [Finset.mul_sum]
  refine le_trans ?_ price
  apply le_trans (b := ∑ j ∈ fibre.erase i, w j * |row j|)
  · exact Finset.sum_le_sum fun j hj => mul_le_mul_of_nonneg_right
      (far j (Finset.mem_erase.mp hj).2 (Finset.mem_erase.mp hj).1) (abs_nonneg _)
  exact Finset.sum_le_sum_of_subset_of_nonneg (Finset.subset_univ _)
    (fun j _ _ => mul_nonneg (wn j) (abs_nonneg _))

/-- The numerical consequence of the external locality receipt. -/
theorem cover_rate {η α B z : ℝ} (hz : 2 ≤ z)
    (small : Real.exp (-(η*α/6)*B) * (z+1) < 1) :
    6 * Real.log 3 < η * α * B := by
  have h : Real.exp (-(η*α/6)*B) * 3 < 1 :=
    lt_of_le_of_lt (mul_le_mul_of_nonneg_left (by linarith : (3:ℝ) ≤ z+1)
      (Real.exp_pos _).le) small
  have ht := Real.log_lt_log (by positivity) h
  rw [Real.log_mul (Real.exp_pos _).ne' (by norm_num), Real.log_exp, Real.log_one] at ht
  linarith


/-- Two expansions of the same flat density. Both include the same
kinetic and mask factors. Only the sum of the constant and flat terms
is identified here, not any outgoing coupling. -/
theorem flat_reset_balance {V p b k x y : ℝ} (hV : 0 < V)
    (same : Real.exp (p * V - k - x) = Real.exp ((p - b) * V - k - y)) :
    x / V = b + y / V := by
  have he := Real.exp_injective same
  field_simp
  linarith

/-- A budget growing at most as d/64 still permits a summable error
after multiplying by the physical four-volume. -/
theorem early_flat_tail {ι : Type*} (w : ι → ℝ) (c : ι → ℕ)
    {d a : ℝ} (hd : 0 < d) (ha : 3 ≤ a)
    (h : Summable fun i => |w i| * Real.exp (a * (c i : ℝ)))
    (cap : ∑' i, |w i| * Real.exp (a * (c i : ℝ)) ≤ d/64) :
    let t := fun i => if 2 * Real.log d ≤ (c i : ℝ) then w i else 0
    Summable t ∧ d^5 * |∑' i, t i| ≤ 1/64 := by
  intro t
  let u := fun i => d⁻¹ * w i
  have hs : Summable fun i => |u i| * Real.exp (a * (c i : ℝ)) := by
    simpa only [u, abs_mul, abs_of_pos (inv_pos.mpr hd), mul_assoc] using h.mul_left d⁻¹
  have hc : ∑' i, |u i| * Real.exp (a * (c i : ℝ)) ≤ 1/64 := by
    simp only [u, abs_mul, abs_of_pos (inv_pos.mpr hd), mul_assoc, tsum_mul_left]
    rw [inv_mul_le_iff₀ hd]
    linarith
  have hh := large_support u c hd ha hs hc
  have eq : (fun i => if 2 * Real.log d ≤ (c i : ℝ) then u i else 0) =
      fun i => d⁻¹ * t i := by
    funext i
    dsimp [t,u]
    split <;> simp
  dsimp only at hh
  rw [eq] at hh
  constructor
  · simpa only [← mul_assoc, mul_inv_cancel₀ hd.ne', one_mul] using hh.1.mul_left d
  · have h₁ := hh.2
    rw [tsum_mul_left, abs_mul, abs_of_pos (inv_pos.mpr hd), ← mul_assoc,
      show d^6 * d⁻¹ = d^5 by field_simp] at h₁
    exact h₁

/-- A single displacement matrix reads the anchored quadratic response
whenever it agrees on the nonzero entries and constants are null. -/
theorem torus_moment {E : Type*} [Fintype E] (H D : E → E → ℝ) (x : E → ℝ)
    (row : ∀ i, ∑ j, H i j = 0) (col : ∀ j, ∑ i, H i j = 0)
    (chart : ∀ i j, H i j ≠ 0 → D i j = (x i - x j) ^ 2) :
    (-1 / 2 : ℝ) * (∑ i, ∑ j, D i j * H i j) =
      ∑ i, ∑ j, x i * x j * H i j := by
  have a : (∑ i, ∑ j, x i ^ 2 * H i j) = 0 := by
    simp_rw [← Finset.mul_sum, row, mul_zero, Finset.sum_const_zero]
  have b : (∑ i, ∑ j, x j ^ 2 * H i j) = 0 := by
    rw [Finset.sum_comm]
    simp_rw [← Finset.mul_sum, col, mul_zero, Finset.sum_const_zero]
  have e (i j) : D i j * H i j =
      x i ^ 2 * H i j + x j ^ 2 * H i j - 2 * (x i * x j * H i j) := by
    by_cases h : H i j = 0
    · simp [h]
    rw [chart i j h]
    ring
  simp_rw [e, Finset.sum_sub_distrib, Finset.sum_add_distrib]
  rw [a, b]
  simp_rw [← Finset.mul_sum]
  ring

/-- Compare two anchored projections through their common linear reading.
Only the error series need to be paid for. The inputs can use unrelated labels. -/
theorem reset_projection {I J : Type*} (a f : I → ℝ) (b g : J → ℝ)
    (ha : Summable a) (hf : Summable f) (hb : Summable b) (hg : Summable g)
    (same : ∑' i, f i = ∑' j, g j) :
    |(∑' i, a i) - ∑' j, b j| ≤
      (∑' i, |a i - f i|) + ∑' j, |b j - g j| := by
  have h : (∑' i, a i) - ∑' j, b j =
      (∑' i, (a i - f i)) - ∑' j, (b j - g j) := by
    rw [ha.tsum_sub hf, hb.tsum_sub hg, same]
    ring
  rw [h]
  refine (abs_sub _ _).trans (add_le_add ?_ ?_)
  · simpa only [Real.norm_eq_abs] using norm_tsum_le_tsum_norm (ha.sub hf).norm
  · simpa only [Real.norm_eq_abs] using norm_tsum_le_tsum_norm (hb.sub hg).norm

/-- A gauge-critical product has only single-position contributions to its
second derivative. Positions may repeat the same function or have zero value. -/
theorem flat_cluster {I : Type*} [DecidableEq I] (s : Finset I)
    (f : I → ℝ → ℝ) (h : I → ℝ)
    (smooth : ∀ᶠ t in 𝓝 (0 : ℝ), ∀ i ∈ s, DifferentiableAt ℝ (f i) t)
    (critical : ∀ i ∈ s, deriv (f i) 0 = 0)
    (second : ∀ i ∈ s, HasDerivAt (deriv (f i)) (h i) 0) :
    HasDerivAt (deriv (fun t => ∏ i ∈ s, f i t))
      (∑ i ∈ s, (∏ j ∈ s.erase i, f j 0) * h i) 0 := by
  have ident : deriv (fun t => ∏ i ∈ s, f i t) =ᶠ[𝓝 (0 : ℝ)]
      fun t => ∑ i ∈ s, (∏ j ∈ s.erase i, f j t) * deriv (f i) t := by
    filter_upwards [smooth] with t ht
    simpa only [smul_eq_mul] using (HasDerivAt.fun_finsetProd
      (fun i hi => (ht i hi).hasDerivAt)).deriv
  apply HasDerivAt.congr_of_eventuallyEq _ ident
  apply HasDerivAt.fun_sum
  intro i hi
  have hp := HasDerivAt.fun_finsetProd (u := s.erase i)
    (fun j hj => (smooth.self_of_nhds j (Finset.mem_of_mem_erase hj)).hasDerivAt)
  have hm := hp.mul (second i hi)
  rw [critical i hi, mul_zero, zero_add] at hm
  exact hm

/-- Absolute cost of the flat product plus all separate one-position
responses. No division by a possibly vanishing factor is needed. -/
theorem cluster_price {I : Type*} [DecidableEq I] (s : Finset I)
    (a b g : I → ℝ) {R : ℝ} (hR : 0 ≤ R)
    (ha : ∀ i ∈ s, |a i| ≤ g i) (hb : ∀ i ∈ s, |b i| ≤ R * g i) :
    |∏ i ∈ s, a i| + (∑ i ∈ s, |b i * ∏ j ∈ s.erase i, a j|) ≤
      (1 + s.card * R) * ∏ i ∈ s, g i := by
  have bound (u : Finset I) (hu : u ⊆ s) : |∏ i ∈ u, a i| ≤ ∏ i ∈ u, g i := by
    rw [Finset.abs_prod]
    exact Finset.prod_le_prod₀ (fun _ _ => abs_nonneg _) (fun i hi => ha i (hu hi))
  rw [add_mul, one_mul, mul_assoc, ← nsmul_eq_mul, ← Finset.sum_const]
  refine add_le_add (bound s le_rfl) (Finset.sum_le_sum fun i hi => ?_)
  rw [abs_mul, ← Finset.mul_prod_erase s g hi, ← mul_assoc]
  exact mul_le_mul (hb i hi) (bound _ (Finset.erase_subset i s)) (abs_nonneg _)
    (mul_nonneg hR ((abs_nonneg _).trans (ha i hi)))

/-- A predictor using both neighbouring slices. The input x is the
normalised one-step return of a transfer eigenfunction. -/
theorem neighbour_predictor (x b : ℝ) :
    1 - 4 * b * x + 2 * b ^ 2 * (1 + x ^ 2) =
      (1 - x ^ 2) / (1 + x ^ 2) +
      2 * (1 + x ^ 2) * (b - x / (1 + x ^ 2)) ^ 2 := by
  have hd : 0 < 1 + x ^ 2 := by positivity
  field_simp
  ring

/-- Time summation changes a sampler form bound to a squared physical
transfer deficit. The displayed inequalities are per time slice. -/
theorem cylinder_deficit {x γ h V E : ℝ} (hx : 0 ≤ x) (hu : x < 1)
    (var : V = (1 + x) / (1 - x))
    (test : γ * V ≤ E)
    (energy : E ≤ h * ((1 - x ^ 2) / (1 + x ^ 2))) :
    γ * (1 + x ^ 2) ≤ h * (1 - x) ^ 2 := by
  have h1 : 0 < 1 - x := sub_pos.mpr hu
  have h2 : 0 < 1 + x ^ 2 := by positivity
  have he := test.trans energy
  rw [var] at he
  field_simp at he
  apply le_of_mul_le_mul_left _ (show 0 < 1 + x by positivity)
  linarith only [he]

/-- A quadratic lower bound on the unnormalised sampler rate suffices
on the stationary cylinder. This does not change a periodic trace into
a vacuum matrix element. -/
theorem cylinder_clock {x γ h a M : ℝ} (hu : x ≤ 1)
    (hh : 0 < h)
    (rate : h * (a * M) ^ 2 ≤ γ)
    (bound : γ * (1 + x ^ 2) ≤ h * (1 - x) ^ 2) :
    x ≤ Real.exp (-(a * M)) := by
  have hg : 0 ≤ γ := le_trans (by positivity) rate
  have hl : (a * M) ^ 2 ≤ (1 - x) ^ 2 := by
    apply le_of_mul_le_mul_left _ hh
    exact rate.trans ((le_mul_of_one_le_right hg (by nlinarith : 1 ≤ 1 + x ^ 2)).trans bound)
  have hb : a * M ≤ 1 - x := by nlinarith
  linarith [Real.add_one_le_exp (-(a * M))]

/-- For one physical tick, an interior ratio above the vacuum threshold
must have an excited input. Shortening time by b ticks pays q^b. -/
theorem thermal_input {x y q r s : ℝ} (hx : 0 < x) (hqx : x ≤ q ∨ x = 1)
    (hqy : y ≤ q ∨ y = 1) (hr : q < r) (hs : s < 1)
    (b : ℕ) {w : ℝ} (hw : 0 ≤ w) (hq : 0 ≤ q) :
    w * x ^ b * window r s (y / x) ≤ q ^ b * w := by
  by_cases h : y / x ∈ Set.Ioc r s
  · have hle : x ≤ q := by
      rcases hqx with hle | h1
      · exact hle
      rw [h1, div_one] at h
      rcases hqy with hlow | heq
      · exact False.elim ((not_lt.mpr hlow) (hr.trans h.1))
      · exact False.elim ((ne_of_lt (h.2.trans_lt hs)) heq)
    rw [window, Set.indicator_of_mem h, mul_one, mul_comm w]
    exact mul_le_mul_of_nonneg_right (pow_le_pow_left₀ hx.le hle b) hw
  rw [window, Set.indicator_of_notMem h, mul_zero]
  exact mul_nonneg (pow_nonneg hq b) hw

end QM.WilsonReturns
