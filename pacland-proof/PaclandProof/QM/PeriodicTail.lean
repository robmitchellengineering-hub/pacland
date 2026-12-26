import Mathlib.Analysis.PSeries
import PaclandProof.QM.PeriodicGap

/-!
An aggregate can be tested at a growing separation on the periodic circle.
Only the five fixed readings have to converge. A strict ratio on the physical
Wilson data is still an input. The one-step inequality permits ratios above one.
-/
open Filter Topology
noncomputable section
namespace QM.PeriodicTail
open QM.PeriodicGap

def curvature (R : ℕ → ℝ) (n : ℕ) := R n - 2 * R (n+1) + R (n+2)
def excess (q : ℝ) (B : ℕ → ℝ) (n : ℕ) := B (n+1) - q * B n
def Steps (q : ℝ) (N : ℕ) (B : ℕ → ℝ) : Prop :=
  ∀ n, n < N → q * excess q B n ≤ excess q B (n+1)

theorem identity (q : ℝ) (R : ℕ → ℝ) :
    margin q R = 4*(q * excess q (curvature R) 1 - excess q (curvature R) 0) := by
  unfold margin firstSq secondSq excess curvature
  norm_num
  ring

theorem pair_square (q z : ℝ) (n : ℕ) :
    excess q (curvature (fun k => z^k)) (n+1) -
      q * excess q (curvature (fun k => z^k)) n =
    z^n * (1-z)^2 * (z-q)^2 := by
  unfold excess curvature
  simp only [pow_add]
  ring

theorem finite_steps {ι : Type*} [Fintype ι] (w z : ι → ℝ)
    (hw : ∀ i, 0 ≤ w i) (hz : ∀ i, 0 ≤ z i) (q : ℝ) (N : ℕ) :
    Steps q N (curvature fun n => ∑ i, w i * z i ^ n) := by
  intro n _
  apply sub_nonneg.mp
  unfold excess curvature
  simp only [Finset.mul_sum, ← Finset.sum_sub_distrib, ← Finset.sum_add_distrib]
  refine Finset.sum_nonneg fun i _ => ?_
  have h := mul_nonneg (hw i) (mul_nonneg
    (mul_nonneg (pow_nonneg (hz i) n) (sq_nonneg (1-z i))) (sq_nonneg (z i-q)))
  rw [← pair_square q (z i) n] at h
  unfold excess curvature at h
  linarith only [h]

variable {q : ℝ} {N : ℕ} {A B : ℕ → ℝ}

/-- A single end ratio controls all previous ratios, without division by a reading. -/
theorem backward (hq : 0 < q) (ha : Steps q N A) (last : excess q A N ≤ 0) :
    ∀ n, n ≤ N → excess q A n ≤ 0 := by
  intro n hn
  induction hn using Nat.decreasingInduction with
  | self => exact last
  | of_succ n hn ih =>
    exact nonpos_of_mul_nonpos_right ((ha n hn).trans ih) hq

theorem aggregate (hq : 0 < q) (ha : Steps q N A) (last : excess q A N ≤ 0)
    (a0 : A 0 ≤ 1) : A N ≤ q^N := by
  have bound (n : ℕ) (hn : n ≤ N) : A n ≤ q^n := by
    induction n with
    | zero => simpa using a0
    | succ n ih =>
      have m := Nat.le_of_succ_le hn
      rw [pow_succ']
      exact (sub_nonpos.mp (backward hq ha last n m)).trans
        (mul_le_mul_of_nonneg_left (ih m) hq.le)
  exact bound N le_rfl

/-- The linear tangent estimate for powers, expressed using finite differences. -/
theorem tangent (hq : 0 < q) (hb : Steps q N B) :
    q^N * (q * B 0 + (N:ℝ) * excess q B 0) ≤ q * B N := by
  have both (n : ℕ) (hn : n ≤ N) :
      q^n * excess q B 0 ≤ excess q B n ∧
      q^n * (q * B 0 + (n:ℝ) * excess q B 0) ≤ q * B n := by
    induction n with
    | zero => simp
    | succ n ih =>
      obtain ⟨u,v⟩ := ih (Nat.le_of_succ_le hn)
      rw [pow_succ', Nat.cast_add_one]
      constructor
      · rw [mul_assoc]
        exact (mul_le_mul_of_nonneg_left u hq.le).trans (hb n hn)
      · have h := mul_le_mul_of_nonneg_left (add_le_add v u) hq.le
        unfold excess at *
        linarith only [h]
  exact (both N le_rfl).2

/-- Finite quantitative error. A weight bounded below by 1/K at the
last reading suffices. No lower bound on B 0 is required beyond zero. -/
theorem finite_margin {K : ℝ} (R : ℕ → ℝ) (hq : 0 < q) (hu : q < 1)
    (hn : 0 < N) (hk : 0 ≤ K) (ha : Steps q N A) (last : excess q A N ≤ 0)
    (a0 : A 0 ≤ 1) (hb : Steps q N (curvature R)) (h0 : 0 ≤ curvature R 0)
    (cover : curvature R N ≤ K * A N) :
    -(4*q*K) ≤ (N:ℝ) * margin q R := by
  have hcap := cover.trans (mul_le_mul_of_nonneg_left (aggregate hq ha last a0) hk)
  have t := (tangent hq hb).trans (mul_le_mul_of_nonneg_left hcap hq.le)
  rw [show q * (K*q^N) = q^N * (q*K) by ring] at t
  have d := le_of_mul_le_mul_left t (pow_pos hq N)
  have u : (N:ℝ) * excess q (curvature R) 0 ≤ q*K := by
    linarith only [d, mul_nonneg hq.le h0]
  have v := mul_le_mul_of_nonneg_left (hb 0 hn) (mul_nonneg (Nat.cast_nonneg (α:=ℝ) N) hq.le)
  have z := mul_le_mul_of_nonneg_left u (show 0 ≤ 1-q^2 by nlinarith)
  rw [identity]
  linarith only [v,z,mul_nonneg (sq_nonneg q) (mul_nonneg hq.le hk)]

/-- Good cutoffs need only occur frequently at arbitrarily long separations.
All word labels see the same aggregate and late time. The five limits
still refer to the same selected operator. -/
theorem spectrum_of_aggregate {E : Type*} [NormedAddCommGroup E]
    [InnerProductSpace ℂ E] [CompleteSpace E] {T : E →L[ℂ] E}
    (ht : IsSelfAdjoint T) (hs : spectrum ℝ T ⊆ Set.Icc 0 1)
    {W : Type*} {v : W → E} (hd : DenseRange v)
    (hq : 0 < q) (hu : q < 1)
    {ι : Type*} {l : Filter ι} [l.NeBot] (R : W → ι → ℕ → ℝ)
    (readout : ∀ w n, n ≤ 4 → Tendsto (fun i => R w i n) l (𝓝 (reading T (v w) n)))
    (F : ι → ℕ → ℝ) (horizon : ι → ℕ)
    (regular : ∀ᶠ i in l, Steps q (horizon i) (F i) ∧ F i 0 ≤ 1)
    (dom : ∀ w, ∃ K : ℝ, 0 ≤ K ∧ ∀ᶠ i in l,
      Steps q (horizon i) (curvature (R w i)) ∧ 0 ≤ curvature (R w i) 0 ∧
      curvature (R w i) (horizon i) ≤ K * F i (horizon i))
    (late : ∀ m : ℕ, ∃ᶠ i in l, m < horizon i ∧ excess q (F i) (horizon i) ≤ 0) :
    spectrum ℝ T ⊆ Set.Icc 0 q ∪ {1} := by
  apply spectrum_of_five ht hs hd hq hu
  intro w
  obtain ⟨K,hk,hdom⟩ := dom w
  have a := readout w 0 (by decide)
  have b := readout w 1 (by decide)
  have c := readout w 2 (by decide)
  have d := readout w 3 (by decide)
  have e := readout w 4 (by decide)
  have lim : Tendsto (fun i => margin q (R w i)) l (𝓝 (margin q (reading T (v w)))) :=
    (((((a.sub (b.const_mul 4)).add (c.const_mul 6)).sub (d.const_mul 4)).add e).const_mul
      ((1+q)^2)).sub (((a.sub (c.const_mul 2)).add e).const_mul ((1-q)^2))
  by_contra! h
  let ε := -margin q (reading T (v w)) / 2
  have ep : 0 < ε := by unfold ε; linarith
  obtain ⟨m,hm⟩ := exists_nat_gt (4*q*K/ε)
  have small := (tendsto_order.mp lim).2 (-ε) (by unfold ε; linarith)
  obtain ⟨i,⟨hi,hi'⟩,⟨hf,hf'⟩,⟨hs',h0,hcov⟩,hbad⟩ :=
    ((late m).and_eventually (regular.and (hdom.and small))).exists
  have hp := Nat.zero_lt_of_lt hi
  have hc := finite_margin (R w i) hq hu hp hk hf hi' hf' hs' h0 hcov
  have big := (div_lt_iff₀ ep).mp (hm.trans (Nat.cast_lt.mpr hi))
  have small' := mul_lt_mul_of_pos_left hbad (Nat.cast_pos.mpr hp)
  linarith only [hc, big, small']


def fourth (n : ℕ) : ℝ :=
  ((n:ℝ)+1) * ((n:ℝ)+2) * ((n:ℝ)+3) * ((n:ℝ)+4)

/-- If the weighted readings are bounded then every coefficient c below
four is attained along a cofinal sequence. The loss c/(n+5) tends to zero. -/
theorem fourth_drop (A : ℕ → ℝ) (ha : ∀ n, 0 < A n)
    {K c : ℝ} (bound : ∀ n, fourth n * A n ≤ K) (hc : c < 4) :
    ∃ᶠ (n : ℕ) in atTop, ((n:ℝ)+5)*A (n+1) < ((n:ℝ)+5-c)*A n := by
  by_contra h
  have bad : ∀ᶠ (n : ℕ) in atTop, ((n:ℝ)+5-c)*A n ≤ ((n:ℝ)+5)*A (n+1) := by
    simpa only [Filter.Frequently, not_not, not_lt] using h
  obtain ⟨m,hm⟩ := eventually_atTop.mp bad
  let D := fun n => fourth n * A n
  have hp (n : ℕ) : 0 < D n := by
    unfold D fourth
    have := ha n
    positivity
  have step (n : ℕ) (hn : m ≤ n) :
      (4-c)*D n ≤ ((n:ℝ)+1)*(D (n+1)-D n) := by
    have u := mul_le_mul_of_nonneg_left (hm n hn) (show 0 ≤ fourth n by unfold fourth; positivity)
    unfold D fourth
    rw [Nat.cast_add_one]
    unfold fourth at u
    linarith only [u]
  have mono (n : ℕ) (hn : m ≤ n) : D m ≤ D n := by
    induction n, hn using Nat.le_induction with
    | base => exact le_rfl
    | succ n hn ih =>
      have pos := (mul_pos (sub_pos.mpr hc) (hp n)).trans_le (step n hn)
      exact ih.trans (sub_nonneg.mp (nonneg_of_mul_nonneg_right pos.le (by positivity)))
  let b := (4-c)*D m
  have bp : 0 < b := mul_pos (sub_pos.mpr hc) (hp m)
  let H := fun n : ℕ => ∑ i ∈ Finset.range n, (1:ℝ)/((i:ℝ)+1)
  have aux (n : ℕ) (hn : m ≤ n) : b * (H n - H m) ≤ D n - D m := by
    induction n, hn using Nat.le_induction with
    | base => simp
    | succ n hn ih =>
      have w : b / ((n:ℝ)+1) ≤ D (n+1) - D n := by
        rw [div_le_iff₀ (by positivity), mul_comm (D (n+1)-D n)]
        exact (mul_le_mul_of_nonneg_left (mono n hn) (sub_nonneg.mpr hc.le)).trans (step n hn)
      rw [show H (n+1) = H n + 1/((n:ℝ)+1) by exact Finset.sum_range_succ _ n]
      rw [show b/((n:ℝ)+1) = b * (1/((n:ℝ)+1)) by ring] at w
      linarith only [ih,w]
  have divg : Tendsto H atTop atTop := Real.tendsto_sum_range_one_div_nat_succ_atTop
  obtain ⟨n,hn,hbig⟩ := ((eventually_ge_atTop m).and
    (divg.eventually (eventually_gt_atTop (H m + K/b)))).exists
  have hh := (div_lt_iff₀ bp).mp (show K/b < H n-H m by linarith only [hbig])
  have up : D n ≤ K := bound n
  linarith only [hh, aux n hn, up, hp m]

end QM.PeriodicTail
#print axioms QM.PeriodicTail.fourth_drop
#print axioms QM.PeriodicTail.pair_square
#print axioms QM.PeriodicTail.finite_steps
#print axioms QM.PeriodicTail.finite_margin
#print axioms QM.PeriodicTail.spectrum_of_aggregate
