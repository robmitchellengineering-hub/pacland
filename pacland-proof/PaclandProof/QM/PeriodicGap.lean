import Mathlib.Analysis.CStarAlgebra.ContinuousFunctionalCalculus.Order
import Mathlib.Analysis.CStarAlgebra.ContinuousLinearMap
import Mathlib.Analysis.InnerProductSpace.StarOrder
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

/-! Five periodic readings. The physical comparison is an explicit hypothesis.
The dense-range argument follows QM.PhaseGap on the selected Wilson branch. -/

open Filter Topology
open scoped InnerProductSpace
noncomputable section
namespace QM.PeriodicGap

def firstSq (R : ℕ → ℝ) := R 0 - 2 * R 2 + R 4
def secondSq (R : ℕ → ℝ) := R 0 - 4 * R 1 + 6 * R 2 - 4 * R 3 + R 4
def margin (q : ℝ) (R : ℕ → ℝ) :=
  (1 + q)^2 * secondSq R - (1 - q)^2 * firstSq R

theorem symbol (q z : ℝ) :
    margin q (fun n => z^n) = 4 * (1-z)^2 * (q-z) * (1-q*z) := by
  unfold margin secondSq firstSq
  ring

theorem excludes {q x : ℝ} (h0 : 0 < q) (_hq : q < 1) (hx : x < 1) (hqx : q < x)
    (h : 0 ≤ margin q (fun n => x^n)) : False := by
  rw [symbol] at h
  have hp : 0 < 1 - q*x := by
    nlinarith [mul_lt_mul_of_pos_left hx h0]
  exact (not_lt_of_ge h) (mul_neg_of_neg_of_pos
    (mul_neg_of_pos_of_neg (mul_pos (by norm_num) (pow_pos (sub_pos.mpr hx) _))
      (sub_neg.mpr hqx)) hp)

variable {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [CompleteSpace E]
def reading (T : E →L[ℂ] E) (v : E) (n : ℕ) := (inner ℂ ((T ^ n) v) v).re

theorem form (T : E →L[ℂ] E) (ht : IsSelfAdjoint T) (v : E) (q : ℝ) :
    (inner ℂ (cfc (fun x : ℝ => margin q (fun n => x^n)) T v) v).re =
      margin q (reading T v) := by
  unfold margin firstSq secondSq reading
  let p (n : ℕ) := fun x : ℝ => x ^ n
  let a := fun x => p 0 x - 4 * p 1 x + 6 * p 2 x - 4 * p 3 x + p 4 x
  let b := fun x => p 0 x - 2 * p 2 x + p 4 x
  rw [cfc_sub (fun x => (1+q)^2 * a x) (fun x => (1-q)^2 * b x) T,
    cfc_const_mul _ a T, cfc_const_mul _ b T]
  unfold a b
  rw [cfc_add T (fun x => p 0 x - 4 * p 1 x + 6 * p 2 x - 4 * p 3 x) (p 4),
    cfc_sub (fun x => p 0 x - 4 * p 1 x + 6 * p 2 x) (fun x => 4 * p 3 x) T,
    cfc_add T (fun x => p 0 x - 4 * p 1 x) (fun x => 6 * p 2 x),
    cfc_sub (p 0) (fun x => 4 * p 1 x) T,
    cfc_add T (fun x => p 0 x - 2 * p 2 x) (p 4),
    cfc_sub (p 0) (fun x => 2 * p 2 x) T,
    cfc_const_mul 4 (p 1) T, cfc_const_mul 6 (p 2) T, cfc_const_mul 4 (p 3) T,
    cfc_const_mul 2 (p 2) T]
  unfold p
  rw [cfc_pow_id T 0 ht, cfc_pow_id T 1 ht, cfc_pow_id T 2 ht, cfc_pow_id T 3 ht,
    cfc_pow_id T 4 ht]
  simp only [
    sub_apply, add_apply, smul_apply, inner_sub_left, inner_add_left,
    inner_smul_left_eq_smul, Complex.add_re, Complex.sub_re, Complex.smul_re, smul_eq_mul]

theorem spectrum_of_five {T : E →L[ℂ] E} (ht : IsSelfAdjoint T)
    (hs : spectrum ℝ T ⊆ Set.Icc 0 1) {W : Type*} {v : W → E} (hd : DenseRange v)
    {q : ℝ} (hq : 0 < q) (hu : q < 1)
    (h : ∀ w, 0 ≤ margin q (reading T (v w))) :
    spectrum ℝ T ⊆ Set.Icc 0 q ∪ {1} := by
  let g := fun x : ℝ => margin q (fun n => x^n)
  have hg : Continuous g := by unfold g margin firstSq secondSq; fun_prop
  have hn : 0 ≤ cfc g T := by
    apply ContinuousLinearMap.nonneg_iff_isPositive.mpr
    refine ⟨ContinuousLinearMap.isSelfAdjoint_iff_isSymmetric.mp (cfc_predicate g T), ?_⟩
    intro u
    change 0 ≤ (inner ℂ (cfc g T u) u).re
    refine hd.induction_on (p := fun z => 0 ≤ (inner ℂ (cfc g T z) z).re)
      u (isClosed_le continuous_const (by fun_prop)) ?_
    intro w
    exact (form T ht (v w) q).symm ▸ h w
  intro x hx
  rcases (hs hx).2.eq_or_lt with h | h
  · exact Or.inr h
  left
  exact ⟨(hs hx).1, le_of_not_gt fun hqx =>
    excludes hq hu h hqx ((cfc_nonneg_iff g T).mp hn x hx)⟩

/-- One filter can encode nested cutoffs. Only five returns have to converge. -/
theorem spectrum_of_ordered_five {T : E →L[ℂ] E} (ht : IsSelfAdjoint T)
    (hs : spectrum ℝ T ⊆ Set.Icc 0 1) {W : Type*} {v : W → E} (hd : DenseRange v)
    {q : ℝ} (hq : 0 < q) (hu : q < 1)
    {ι : Type*} {l : Filter ι} [l.NeBot] (R : W → ι → ℕ → ℝ)
    (readout : ∀ w n, n ≤ 4 → Tendsto (fun i => R w i n) l (𝓝 (reading T (v w) n)))
    (compare : ∀ w, ∀ ε : ℝ, 0 < ε → ∀ᶠ i in l, -ε ≤ margin q (R w i)) :
    spectrum ℝ T ⊆ Set.Icc 0 q ∪ {1} := by
  apply spectrum_of_five ht hs hd hq hu
  intro w
  have a := readout w 0 (by decide)
  have b := readout w 1 (by decide)
  have c := readout w 2 (by decide)
  have d := readout w 3 (by decide)
  have e := readout w 4 (by decide)
  have lim : Tendsto (fun i => margin q (R w i)) l (𝓝 (margin q (reading T (v w)))) :=
    (((((a.sub (b.const_mul 4)).add (c.const_mul 6)).sub (d.const_mul 4)).add e).const_mul
      ((1+q)^2)).sub (((a.sub (c.const_mul 2)).add e).const_mul ((1-q)^2))
  by_contra! h
  have hb := ge_of_tendsto lim (compare w (-margin q (reading T (v w)) / 2) (by linarith))
  linarith

/-- The converse on the continuum space, including continuous spectrum. -/
theorem five_of_spectrum {T : E →L[ℂ] E} (ht : IsSelfAdjoint T)
    {q : ℝ} (hq : 0 < q) (hu : q < 1)
    (h : spectrum ℝ T ⊆ Set.Icc 0 q ∪ {1}) (v : E) :
    0 ≤ margin q (reading T v) := by
  let g := fun x : ℝ => margin q (fun n => x^n)
  have hn : 0 ≤ cfc g T := by
    apply cfc_nonneg
    intro x hx
    dsimp only [g]
    rw [symbol]
    rcases h hx with hq' | he
    · have hprod := mul_lt_mul_of_pos_left (hq'.2.trans_lt hu) hq
      exact mul_nonneg (mul_nonneg (mul_nonneg (by norm_num) (sq_nonneg _))
        (sub_nonneg.mpr hq'.2)) (by linarith)
    · change x = 1 at he
      simp [he]
  rw [← form T ht v q]
  exact (ContinuousLinearMap.nonneg_iff_isPositive.mp hn).re_inner_nonneg_left v

/-- The full signed expression is a weighted sum of the two squared
commutators on any finite list of level pairs. -/
theorem pair_expansion {ι : Type*} [Fintype ι] (w z : ι → ℝ) (q : ℝ) :
    margin q (fun n => ∑ i, w i * (z i)^n) =
    ∑ i, w i * ((1+q)^2 * (1-z i)^4 - (1-q)^2 * (1-(z i)^2)^2) := by
  unfold margin secondSq firstSq
  simp only [Finset.mul_sum, ← Finset.sum_sub_distrib, ← Finset.sum_add_distrib]
  apply Finset.sum_congr rfl
  intro i _
  ring

/-- Exact repair when the two sector bounds are available. Positivity of
the auxiliary form gives the split estimate by the parallelogram law.
No simultaneous diagonalization of the auxiliary form is assumed. -/
theorem split_domination {ι : Type*} [Fintype ι] (x w : ι → ℝ)
    {A Alo Ahi heat b : ℝ} (hb : 0 ≤ b)
    (split : A ≤ 2 * (Alo + Ahi))
    (lo : Alo ≤ ∑ i, if x i ≤ 2 then x i * w i else 0)
    (hi : Ahi ≤ ∑ i, if x i ≤ 2 then 0 else 2 * w i)
    (lifted : b * (∑ i, min (x i) 2 * w i) ≤ heat) :
    b / 2 * A ≤ heat := by
  have h : Alo + Ahi ≤ ∑ i, min (x i) 2 * w i := by
    refine (add_le_add lo hi).trans ?_
    rw [← Finset.sum_add_distrib]
    apply Finset.sum_le_sum
    intro i _
    by_cases hx : x i ≤ 2
    · simp [hx]
    · simp [hx, min_eq_right (le_of_not_ge hx)]
  apply le_trans _ lifted
  have ha := mul_le_mul_of_nonneg_left (split.trans (mul_le_mul_of_nonneg_left h
    (by norm_num : (0:ℝ) ≤ 2))) hb
  linarith

/-- The two minima in the earlier assembly need not agree. -/
theorem minima_differ :
    min ((0:ℝ)+4) (2+2) > min (0:ℝ) 2 + min 4 2 := by norm_num

/-- Sharp cyclic bound in cross-multiplied form. For a nonconstant mode
take u = cos(kθ), weights exp(x cos θ), lower and upper exp(±x). -/
theorem cyclic_bound {ι : Type*} [Fintype ι] (u w : ι → ℝ)
    {a b : ℝ} (ha : 0 ≤ a) (hb : 0 ≤ b)
    (hw : ∀ i, w i ∈ Set.Icc a b)
    (hu : ∀ i, u i ∈ Set.Icc (-1) 1) (hz : ∑ i, u i = 0) :
    (a+b) * (∑ i, w i * u i) ≤ (b-a) * (∑ i, w i) := by
  have low : a * (∑ _i : ι, (1:ℝ)) ≤ (∑ i, w i) - ∑ i, w i * u i := by
    calc
      _ = ∑ i, a * (1-u i) := by rw [← Finset.mul_sum, Finset.sum_sub_distrib, hz, sub_zero]
      _ ≤ ∑ i, w i * (1-u i) :=
        Finset.sum_le_sum fun i _ => mul_le_mul_of_nonneg_right (hw i).1 (sub_nonneg.mpr (hu i).2)
      _ = _ := by simp only [mul_sub, mul_one, Finset.sum_sub_distrib]
  have high : (∑ i, w i) + (∑ i, w i * u i) ≤ b * (∑ _i : ι, (1:ℝ)) := by
    calc
      _ = ∑ i, w i * (1+u i) := by simp only [mul_add, mul_one, Finset.sum_add_distrib]
      _ ≤ ∑ i, b * (1+u i) :=
        Finset.sum_le_sum fun i _ => mul_le_mul_of_nonneg_right (hw i).2 (by linarith [(hu i).1])
      _ = _ := by rw [← Finset.mul_sum, Finset.sum_add_distrib, hz, add_zero]
  linarith [mul_le_mul_of_nonneg_left low hb, mul_le_mul_of_nonneg_left high ha]

end QM.PeriodicGap
#print axioms QM.PeriodicGap.pair_expansion
#print axioms QM.PeriodicGap.five_of_spectrum
#print axioms QM.PeriodicGap.cyclic_bound
#print axioms QM.PeriodicGap.split_domination
#print axioms QM.PeriodicGap.spectrum_of_ordered_five
