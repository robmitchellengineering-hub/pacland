/-
Copyright (c) 2026 Rob Mitchell. All rights reserved.
Released under MIT license as described in the file LICENSE.
Authors: PACLAND contributors
-/
module

public import PaclandProof.QM.BoundaryReturns
public import PaclandProof.QM.PhaseGap
public import Mathlib.Tactic.Linarith

/-!
# From finite real-time translate tests to a spectral exclusion

The heat-shifted vector need not itself be a word. Averaging one real-time cosine
keeps the mixed term exact. The double-angle identity also computes the
mean square from the initial reading and the heat test. After N replacements
the correction grows linearly while the desired signal grows quadratically.
-/

open MeasureTheory Filter Topology
open QM.BoundaryReturns

@[expose] public section
noncomputable section
namespace QM.CosineTests

/-- Even heat multiplier on the real energy line. -/
def heat (s E : ℝ) := Real.exp (-(s * |E|))

/-- A list allows repeated real times, corresponding to repeated word sums. -/
def trial : List ℝ → ℝ → ℝ
  | [], _ => 0
  | t :: ts, E => trial ts E + Real.cos (t * E)

variable {μ : Measure ℝ} [IsFiniteMeasure μ] {g f : ℝ → ℝ}

private lemma heat_bound {s : ℝ} (hs : 0 ≤ s) (E : ℝ) : ‖heat s E‖ ≤ 1 := by
  unfold heat
  rw [Real.norm_eq_abs, abs_of_pos (Real.exp_pos _), Real.exp_le_one_iff]
  exact neg_nonpos.mpr (mul_nonneg hs (abs_nonneg _))

private lemma cos_bound (t E : ℝ) : ‖Real.cos (t * E)‖ ≤ 1 := Real.abs_cos_le_one _

private lemma average_linear (hg : Integrable g μ) {s : ℝ} (hs : 0 < s) (a : ℝ) :
    let F := fun t => weight s t * (∫ E, g E * Real.cos (t * (a * E)) ∂μ)
    Integrable F ∧ (∫ t, F t) = ∫ E, g E * heat s (a * E) ∂μ := by
  let k := fun (E t : ℝ) => g E * (weight s t * Real.cos (t * (a * E)))
  have hi : Integrable (Function.uncurry k) (μ.prod volume) := by
    have h := (hg.mul_prod (weight_integrable hs)).mul_bdd
      (show AEStronglyMeasurable (fun z : ℝ × ℝ => Real.cos (z.2 * (a * z.1))) (μ.prod volume)
       from (by fun_prop : Continuous _).aestronglyMeasurable)
      (ae_of_all _ fun z => cos_bound z.2 (a * z.1))
    simp only [mul_assoc] at h
    exact h
  have hr (t : ℝ) : (∫ E, k E t ∂μ) = weight s t * (∫ E, g E * Real.cos (t * (a * E)) ∂μ) := by
    rw [← integral_const_mul]
    exact integral_congr_ae (ae_of_all _ fun E => mul_left_comm _ _ _)
  constructor
  · simp_rw [← hr]
    exact hi.integral_prod_right
  · simp_rw [← hr]
    rw [← integral_integral_swap hi]
    simp_rw [k, integral_const_mul, weight_cos hs, heat]

omit [IsFiniteMeasure μ] in
private lemma expand_square (hg : Integrable g μ) (hf : Integrable (fun E => g E * f E) μ)
    (hff : Integrable (fun E => g E * f E ^ 2) μ)
    {u : ℝ → ℝ} (hu : Continuous u) (hu1 : ∀ E, ‖u E‖ ≤ 1) :
    (∫ E, g E * (f E + u E) ^ 2 ∂μ) =
      (∫ E, g E * f E ^ 2 ∂μ) + 2 * (∫ E, g E * f E * u E ∂μ) +
        ∫ E, g E * u E ^ 2 ∂μ := by
  have h2 : ∀ E, ‖u E ^ 2‖ ≤ 1 := by
    intro E
    rw [norm_pow]
    exact pow_le_one₀ (norm_nonneg _) (hu1 E)
  have he : Integrable (fun E => g E * u E ^ 2) μ :=
    hg.mul_bdd (hu.pow 2).aestronglyMeasurable (ae_of_all _ h2)
  have hm := (hf.mul_bdd hu.aestronglyMeasurable (ae_of_all _ hu1)).const_mul (2 : ℝ)
  have hpoly (E : ℝ) : g E * (f E + u E) ^ 2 =
      (g E * f E ^ 2 + 2 * (g E * f E * u E)) + g E * u E ^ 2 := by ring
  simp_rw [hpoly]
  have ha : Integrable (fun E => g E * f E ^ 2 + 2 * (g E * f E * u E)) μ := hff.add hm
  rw [integral_add ha he, integral_add hff hm, integral_const_mul]

omit [IsFiniteMeasure μ] in
private lemma twice_square (hg : Integrable g μ) (t : ℝ) :
    2 * (∫ E, g E * Real.cos (t * E) ^ 2 ∂μ) =
      (∫ E, g E ∂μ) + ∫ E, g E * Real.cos (t * (2 * E)) ∂μ := by
  have hi := hg.mul_bdd (show Continuous (fun E => Real.cos (t * (2 * E))) from
    by fun_prop).aestronglyMeasurable (ae_of_all _ fun E => cos_bound t (2 * E))
  rw [← integral_const_mul, ← integral_add hg hi]
  refine integral_congr_ae (ae_of_all _ fun E => ?_)
  dsimp only
  rw [show t * (2 * E) = 2 * (t * E) by ring, Real.cos_two_mul]
  ring

/-- Averaging a cosine changes the square term by exactly (Q(1) − Q(h))/2.
This uses the observed initial reading in place of a total variation norm. -/
private lemma replace_one (hg : Integrable g μ) (hf : Integrable (fun E => g E * f E) μ)
    (hff : Integrable (fun E => g E * f E ^ 2) μ) {s : ℝ} (hs : 0 < s)
    {b : ℝ} (h : ∀ t, b ≤ ∫ E, g E * (f E + Real.cos (t * E)) ^ 2 ∂μ) :
    b - ((∫ E, g E ∂μ) - (∫ E, g E * heat s E ^ 2 ∂μ)) / 2 ≤
      ∫ E, g E * (f E + heat s E) ^ 2 ∂μ := by
  let k := 2 * b - 2 * (∫ E, g E * f E ^ 2 ∂μ) - (∫ E, g E ∂μ)
  have point (t : ℝ) : k ≤
      4 * (∫ E, g E * f E * Real.cos (t * (1 * E)) ∂μ) +
        ∫ E, g E * Real.cos (t * (2 * E)) ∂μ := by
    have eq := expand_square hg hf hff (u := fun E => Real.cos (t * E))
      (by fun_prop) (cos_bound t)
    simp only [one_mul]
    dsimp only [k]
    linarith [h t, twice_square hg t]
  obtain ⟨hi, he⟩ := average_linear hf hs 1
  obtain ⟨hj, hj'⟩ := average_linear hg hs 2
  have hl := integral_mono ((weight_integrable hs).mul_const k)
    ((hi.const_mul 4).add hj) (fun t => by
      dsimp only [Pi.add_apply]
      simpa only [mul_add, mul_left_comm (weight s t) 4] using
        mul_le_mul_of_nonneg_left (point t) (weight_nonneg hs t))
  simp only [Pi.add_apply] at hl
  dsimp only at he hj'
  rw [integral_mul_const, weight_mass hs, one_mul, integral_add (hi.const_mul 4) hj,
    integral_const_mul, he, hj'] at hl
  have dbl (E : ℝ) : heat s (2 * E) = heat s E ^ 2 := by
    unfold heat
    rw [abs_mul, abs_of_pos (by norm_num : (0 : ℝ) < 2), ← Real.exp_nat_mul]
    congr 1
    push_cast
    ring
  simp only [one_mul, dbl] at hl
  rw [expand_square hg hf hff (u := heat s) (by unfold heat; fun_prop) (heat_bound hs.le)]
  dsimp only [k] at hl
  linarith

private theorem trial_cont (ts : List ℝ) : Continuous (trial ts) := by
  induction ts with
  | nil => exact continuous_const (y := (0 : ℝ))
  | cons t ts ih =>
    change Continuous (fun E => trial ts E + Real.cos (t * E))
    exact ih.add (by fun_prop)

private lemma trial_bound (ts : List ℝ) (E : ℝ) : ‖trial ts E‖ ≤ ts.length := by
  induction ts with
  | nil => simp [trial]
  | cons t ts ih =>
    simp only [trial, List.length_cons, Nat.cast_add, Nat.cast_one]
    exact (norm_add_le _ _).trans (add_le_add ih (cos_bound _ _))

private theorem exact_step (hg : Integrable g μ) {s : ℝ} (hs : 0 < s)
    (N : ℕ) (test : ∀ ts : List ℝ, ts.length = N → 0 ≤ ∫ E, g E * trial ts E ^ 2 ∂μ) :
    -(((∫ E, g E ∂μ) - (∫ E, g E * heat s E ^ 2 ∂μ)) / 2) * N ≤
      (N : ℝ) ^ 2 * (∫ E, g E * heat s E ^ 2 ∂μ) := by
  let M := ((∫ E, g E ∂μ) - (∫ E, g E * heat s E ^ 2 ∂μ)) / 2
  have step : ∀ n : ℕ, ∀ ts : List ℝ, ts.length + n = N →
      -M * n ≤
        ∫ E, g E * (trial ts E + (n : ℝ) * heat s E) ^ 2 ∂μ := by
    intro n
    induction n with
    | zero =>
      intro ts ht
      simpa using test ts (by simpa using ht)
    | succ n ih =>
      intro ts ht
      let F (E : ℝ) := trial ts E + (n : ℝ) * heat s E
      have hc : Continuous F :=
        (trial_cont ts).add (continuous_const.mul (by unfold heat; fun_prop))
      have hb (E : ℝ) : ‖F E‖ ≤ (ts.length : ℝ) + n := by
        apply (norm_add_le _ _).trans
        refine add_le_add (trial_bound _ _) ?_
        rw [norm_mul, Real.norm_natCast]
        exact mul_le_of_le_one_right (by positivity) (heat_bound hs.le _)
      have hf : Integrable (fun E => g E * F E) μ :=
        hg.mul_bdd hc.aestronglyMeasurable (ae_of_all _ hb)
      have hff : Integrable (fun E => g E * F E ^ 2) μ :=
        hg.mul_bdd (c := ((ts.length : ℝ) + n) ^ 2)
          (show Continuous (fun E => F E ^ 2) from hc.pow 2).aestronglyMeasurable
          (ae_of_all _ fun E => by
            rw [norm_pow]
            exact pow_le_pow_left₀ (norm_nonneg _) (hb E) _)
      have h (t : ℝ) : -M * ↑n ≤
          ∫ E, g E * (F E + Real.cos (t * E)) ^ 2 ∂μ := by
        have eq (E : ℝ) : F E + Real.cos (t * E) =
            trial (t :: ts) E + n * heat s E := by
          rw [trial]; unfold F; ring
        simp_rw [eq]
        exact ih (t :: ts) (by rw [List.length_cons]; omega)
      have e (E : ℝ) : trial ts E + ((↑(n + 1 : ℕ)) : ℝ) * heat s E =
          F E + heat s E := by unfold F; push_cast; ring
      simp_rw [e]
      have hstep := replace_one hg hf hff hs h
      rw [Nat.cast_succ]
      unfold M at *
      linarith
  have h := step N [] (by simp)
  have he (E : ℝ) : g E * (trial [] E + N * heat s E) ^ 2 =
      (N : ℝ) ^ 2 * (g E * heat s E ^ 2) := by rw [trial]; ring
  simp_rw [he, integral_const_mul] at h
  exact h

/-- A length-N certificate in terms of the original reading alone.
For N > 0, nonnegativity on such trials implies Q(1) + (2N−1)Q(h) ≥ 0. -/
theorem reading_certificate (hg : Integrable g μ) {s : ℝ} (hs : 0 < s)
    {N : ℕ} (hN : 0 < N)
    (test : ∀ ts : List ℝ, ts.length = N → 0 ≤ ∫ E, g E * trial ts E ^ 2 ∂μ) :
    0 ≤ (∫ E, g E ∂μ) + (2 * (N : ℝ) - 1) * (∫ E, g E * heat s E ^ 2 ∂μ) := by
  have h := exact_step hg hs N test
  apply le_of_mul_le_mul_right _ (show (0 : ℝ) < N by positivity)
  linarith

/-- Failure certificate using the original signed reading, without any
unobservable total variation integral. -/
theorem reading_witness (hg : Integrable g μ) {s : ℝ} (hs : 0 < s)
    {δ : ℝ} (violation : (∫ E, g E * heat s E ^ 2 ∂μ) ≤ -δ)
    {N : ℕ} (hN : 0 < N) (size : (∫ E, g E ∂μ) < (2 * (N : ℝ) - 1) * δ) :
    ∃ ts : List ℝ, ts.length = N ∧ (∫ E, g E * trial ts E ^ 2 ∂μ) < 0 := by
  by_contra! failure
  have low := reading_certificate hg hs hN failure
  have hn : (1 : ℝ) ≤ N := by exact_mod_cast hN
  have high := mul_le_mul_of_nonneg_left violation (show 0 ≤ 2 * (N : ℝ) - 1 by linarith)
  linarith

/-- The earlier, coarser total variation bound also follows. -/
theorem finite_certificate (hg : Integrable g μ) {s : ℝ} (hs : 0 < s)
    (N : ℕ) (test : ∀ ts : List ℝ, ts.length = N → 0 ≤ ∫ E, g E * trial ts E ^ 2 ∂μ) :
    -(2 * (∫ E, |g E| ∂μ)) * N ≤
      (N : ℝ) ^ 2 * (∫ E, g E * heat s E ^ 2 ∂μ) := by
  have h := exact_step hg hs N test
  refine le_trans (mul_le_mul_of_nonneg_right ?_ (Nat.cast_nonneg N)) h
  have h1 : (∫ E, g E ∂μ) ≤ ∫ E, |g E| ∂μ := integral_mono hg hg.abs fun E => le_abs_self _
  have h2 : ‖∫ E, g E * heat s E ^ 2 ∂μ‖ ≤ ∫ E, |g E| ∂μ := by
    apply (norm_integral_le_integral_norm _).trans
    refine integral_mono_of_nonneg (ae_of_all _ fun _ => norm_nonneg _)
      hg.abs (ae_of_all _ fun E => ?_)
    dsimp only
    rw [norm_mul, norm_pow, ← Real.norm_eq_abs]
    exact mul_le_of_le_one_right (norm_nonneg _)
      (pow_le_one₀ (norm_nonneg _) (heat_bound hs.le E))
  rw [Real.norm_eq_abs] at h2
  linarith [(abs_le.mp h2).1, (abs_le.mp h2).2]

/-- A negative heat test has a witness at each sufficiently large finite length.
This conclusion is existential and does not specify a grid of sampling times. -/
theorem finite_witness (hg : Integrable g μ) {s : ℝ} (hs : 0 < s)
    {δ : ℝ} (hd : 0 < δ)
    (violation : (∫ E, g E * heat s E ^ 2 ∂μ) ≤ -δ)
    {N : ℕ} (size : 2 * (∫ E, |g E| ∂μ) < N * δ) :
    ∃ ts : List ℝ, ts.length = N ∧ (∫ E, g E * trial ts E ^ 2 ∂μ) < 0 := by
  by_contra! failure
  have low := finite_certificate hg hs N failure
  have high := mul_le_mul_of_nonneg_left violation (sq_nonneg (N : ℝ))
  have hnp : 0 < (N : ℝ) := pos_of_mul_pos_left
    (lt_of_le_of_lt (mul_nonneg (by norm_num) (integral_nonneg fun _ => abs_nonneg _)) size)
    hd.le
  have h := mul_lt_mul_of_pos_right size hnp
  linarith

/-- Positivity for all finite lists passes to an exact heat multiplier. -/
theorem heat_test (hg : Integrable g μ) {s : ℝ} (hs : 0 < s)
    (test : ∀ ts : List ℝ, 0 ≤ ∫ E, g E * trial ts E ^ 2 ∂μ) :
    0 ≤ ∫ E, g E * heat s E ^ 2 ∂μ := by
  let A := ∫ E, g E * heat s E ^ 2 ∂μ
  let M := ∫ E, |g E| ∂μ
  change 0 ≤ A
  by_contra! h
  obtain ⟨n, hn⟩ := exists_nat_gt (2 * M / (-A))
  obtain ⟨ts, _, hneg⟩ := finite_witness hg hs (neg_pos.mpr h)
    (by rw [neg_neg]) ((div_lt_iff₀ (neg_pos.mpr h)).mp hn)
  exact (test ts).not_gt hneg

private theorem heat_power {τ : ℝ} (n : ℕ) (E : ℝ) :
    heat ((n : ℝ) * τ / 2) E ^ 2 = heat τ E ^ n := by
  unfold heat
  rw [← Real.exp_nat_mul, ← Real.exp_nat_mul]
  congr 1
  push_cast
  ring

private theorem heat_pow_integrable {τ : ℝ} (ht : 0 < τ) (n : ℕ) :
    Integrable (fun E => heat τ E ^ n) μ := by
  apply (integrable_const (1 : ℝ)).mono' (by unfold heat; fun_prop)
  filter_upwards with E
  rw [norm_pow]
  exact pow_le_one₀ (norm_nonneg _) (heat_bound ht.le _)

/-- A one-step comparison for finite symmetric sums of real translations
forces the same comparison at every nonnegative integer multiple of τ. -/
theorem all_separations {τ : ℝ} (ht : 0 < τ) {q : ℝ}
    (test : ∀ ts : List ℝ,
      (∫ E, heat τ E * trial ts E ^ 2 ∂μ) ≤ q * ∫ E, trial ts E ^ 2 ∂μ)
    (n : ℕ) :
    (∫ E, heat τ E ^ (n + 1) ∂μ) ≤ q * ∫ E, heat τ E ^ n ∂μ := by
  cases n with
  | zero => simpa [trial] using (test [0])
  | succ n =>
    let k := n + 1
    let s := (k : ℝ) * τ / 2
    have hs : 0 < s := by unfold s k; positivity
    have hx : Integrable (heat τ) μ := by
      simpa using (heat_pow_integrable (μ := μ) ht 1)
    have hg : Integrable (fun E => q - heat τ E) μ := (integrable_const _).sub hx
    have htst (ts : List ℝ) :
        0 ≤ ∫ E, (q - heat τ E) * trial ts E ^ 2 ∂μ := by
      have hi : Integrable (fun E => trial ts E ^ 2) μ := by
        refine (integrable_const ((ts.length : ℝ) ^ 2)).mono'
          (show Continuous (fun E => trial ts E ^ 2) from
            (trial_cont ts).pow 2).aestronglyMeasurable
          (ae_of_all _ fun E => ?_)
        rw [norm_pow]
        exact pow_le_pow_left₀ (norm_nonneg _) (trial_bound ts E) _
      have hj : Integrable (fun E => heat τ E * trial ts E ^ 2) μ :=
        hi.bdd_mul (by unfold heat; fun_prop) (ae_of_all _ (heat_bound ht.le))
      simp_rw [sub_mul]
      rw [integral_sub (hi.const_mul _) hj, integral_const_mul]
      exact sub_nonneg.mpr (test ts)
    have h := heat_test hg hs htst
    have he (E : ℝ) : (q - heat τ E) * heat s E ^ 2 =
        q * heat τ E ^ k - heat τ E ^ (k + 1) := by
      dsimp only [s]
      rw [heat_power, pow_succ]; ring
    simp_rw [he] at h
    rw [integral_sub ((heat_pow_integrable ht k).const_mul q) (heat_pow_integrable ht (k+1)),
      integral_const_mul] at h
    exact sub_nonneg.mp h

/-- Moments are taken against the energy measure with the fixed sector
removed by the factor 1 − exp(−τ E). Symmetric real translations of one word
supply the filter tests. No exact heat shifts of words are assumed. -/
theorem spectrum_of_real_translates
    {X : Type*} [TopologicalSpace X] [CompactSpace X]
    [MeasurableSpace X] [BorelSpace X] {ν : Measure X}
    [IsProbabilityMeasure ν] [ν.IsOpenPosMeasure]
    {H : X → Type*} [∀ i, NormedAddCommGroup (H i)]
    [∀ i, InnerProductSpace ℂ (H i)] [∀ i, CompleteSpace (H i)]
    (T : ∀ i, H i →L[ℂ] H i) (hT : ∀ i, IsSelfAdjoint (T i))
    (hs : ∀ i, spectrum ℝ (T i) ⊆ Set.Icc 0 1)
    {W : Type*} (v : ∀ i, W → H i) (hd : ∀ i, DenseRange (v i))
    (hD : ∀ w n, Continuous (fun i => PhaseGap.dropAt (T i) (v i w) n))
    {τ q : ℝ} (ht : 0 < τ) (hq : 0 ≤ q) (hlt : q < 1)
    (ρ : W → Measure ℝ) [∀ w, IsFiniteMeasure (ρ w)]
    (moments : ∀ w n, (∫ i, PhaseGap.dropAt (T i) (v i w) n ∂ν) =
      ∫ E, heat τ E ^ n ∂ρ w)
    (translations : ∀ w (ts : List ℝ), ∃ u,
      (∫ i, PhaseGap.dropAt (T i) (v i u) 0 ∂ν) = (∫ E, trial ts E ^ 2 ∂ρ w) ∧
      (∫ i, PhaseGap.dropAt (T i) (v i u) 1 ∂ν) =
        ∫ E, heat τ E * trial ts E ^ 2 ∂ρ w)
    (strict : ∀ u, (∫ i, PhaseGap.dropAt (T i) (v i u) 1 ∂ν) ≤
      q * ∫ i, PhaseGap.dropAt (T i) (v i u) 0 ∂ν) :
    0 < 1 - q ∧ ∀ i, spectrum ℝ (T i) ⊆ Set.Icc 0 q ∪ {1} := by
  have decay (w : W) : ∃ C : ℝ, ∀ n,
      (∫ i, PhaseGap.dropAt (T i) (v i w) n ∂ν) ≤ C * q ^ n := by
    have run := all_separations (μ := ρ w) ht (q := q) (fun ts => by
      obtain ⟨u, h0, h1⟩ := translations w ts
      rw [← h0, ← h1]
      exact strict u)
    refine ⟨∫ E, heat τ E ^ 0 ∂ρ w, fun n => ?_⟩
    rw [moments]
    induction n with
    | zero => simp
    | succ n ih =>
      rw [pow_succ q, ← mul_assoc, mul_comm _ q]
      exact (run n).trans (mul_le_mul_of_nonneg_left ih hq)
  have gap := PhaseGap.spectrum_of_mean_decay (ν := ν) T hT hs v hd hD hq decay
  refine ⟨sub_pos.mpr hlt, ?_⟩
  intro i x hx
  rcases lt_or_eq_of_le (hs i hx).2 with h | h
  · exact Or.inl ⟨(hs i hx).1, le_of_not_gt (fun h' => gap i x hx h' h)⟩
  · exact Or.inr h

/-- One implication from unselected, mixed boundary pairings to the spectrum
of each phase. The input identities identify the representation, translations
and moments. The final inequality is the outstanding uniform estimate. -/
theorem spectrum_of_boundary_readings
    {X : Type*} [MetricSpace X] [CompactSpace X]
    [MeasurableSpace X] [BorelSpace X] {ν : Measure X}
    [IsProbabilityMeasure ν] [ν.IsOpenPosMeasure]
    {H : X → Type*} [∀ i, NormedAddCommGroup (H i)]
    [∀ i, InnerProductSpace ℂ (H i)] [∀ i, CompleteSpace (H i)]
    (T : ∀ i, H i →L[ℂ] H i) (hT : ∀ i, IsSelfAdjoint (T i))
    (hs : ∀ i, spectrum ℝ (T i) ⊆ Set.Icc 0 1)
    {W : Type*} (v : ∀ i, W → H i) (hd : ∀ i, DenseRange (v i))
    (hC : ∀ w (n : ℕ), Continuous fun i => (inner ℂ (((T i)^n) (v i w)) (v i w)).re)
    {τ q : ℝ} (ht : 0 < τ) (hq : 0 ≤ q) (hlt : q < 1)
    (ρ : W → Measure ℝ) [∀ w, IsFiniteMeasure (ρ w)]
    (moments : ∀ w n, (∫ i, PhaseGap.dropAt (T i) (v i w) n ∂ν) =
      ∫ E, heat τ E ^ n ∂ρ w)
    (translations : ∀ w (ts : List ℝ), ∃ u,
      (∫ i, PhaseGap.dropAt (T i) (v i u) 0 ∂ν) = (∫ E, trial ts E ^ 2 ∂ρ w) ∧
      (∫ i, PhaseGap.dropAt (T i) (v i u) 1 ∂ν) =
        ∫ E, heat τ E * trial ts E ^ 2 ∂ρ w)
    {I : W → Type*} [∀ w, Fintype (I w)]
    (c : ∀ w, I w → ℂ) (a : ∀ w i, I w → H i)
    (hv : ∀ w i, v i w = ∑ j, c w j • a w i j)
    (U : ∀ i, ℝ → H i →L[ℂ] H i)
    (K : ∀ w, X → ℝ → I w → I w → ℂ) (B : ∀ w, ℝ → I w → I w → ℂ)
    (hk : ∀ w i t j k, inner ℂ (a w i j) (U i t (a w i k)) = K w i t j k)
    (hc : ∀ w t j k, Continuous fun i => K w i t j k)
    (hb : ∀ w t j k, (∫ i, K w i t j k ∂ν) = B w t j k)
    {P : Type*} [MeasurableSpace P] (σ : W → X → Measure P)
    [∀ w i, IsFiniteMeasure (σ w i)]
    {energy : P → ℝ} (hm : Measurable energy) (hp : ∀ w i, ∀ᵐ p ∂σ w i, 0 ≤ energy p)
    (hspec : ∀ w i t, inner ℂ (v i w) (U i t (v i w)) =
      ∫ p, Complex.exp (↑(t * energy p) * Complex.I) ∂σ w i)
    (hheat : ∀ w i (n : ℕ), (inner ℂ (((T i)^n) (v i w)) (v i w)).re =
      ∫ p, Real.exp (-(((n : ℝ) * τ) * energy p)) ∂σ w i)
    (R : W → ℝ → ℝ)
    (hR : ∀ w s, R w s = reading (fun t => (pairSum (c w) (c w) (B w t)).re) s)
    (strict : ∀ w, R w τ - R w (2 * τ) ≤ q * (R w 0 - R w τ)) :
    0 < 1 - q ∧ ∀ i, spectrum ℝ (T i) ⊆ Set.Icc 0 q ∪ {1} := by
  have eq (w : W) (n : ℕ) (i : X) := PhaseGap.dropAt_eq (T i) (hT i) (v i w) n
  have hD (w : W) (n : ℕ) : Continuous (fun i => PhaseGap.dropAt (T i) (v i w) n) := by
    simp_rw [eq w n]
    exact (hC w n).sub (hC w (n + 1))
  apply spectrum_of_real_translates (ν := ν) T hT hs v hd hD ht hq hlt ρ moments translations
  intro w
  have ret (n : ℕ) :
      (∫ i, (inner ℂ (((T i)^n) (v i w)) (v i w)).re ∂ν) = R w ((n : ℝ) * τ) := by
    simp_rw [hheat w]
    rw [hR]
    refine word_heat ν (a w) U (K w) (B w) (hk w) (hc w) (hb w) (c w) (σ w)
      hm (hp w) ?_ (mul_nonneg (Nat.cast_nonneg _) ht.le)
    intro i t
    simpa only [hv w i] using hspec w i t
  have hi (n : ℕ) := (hC w n).integrable_of_hasCompactSupport (μ := ν)
    (HasCompactSupport.of_compactSpace _)
  have drop (n : ℕ) : (∫ i, PhaseGap.dropAt (T i) (v i w) n ∂ν) =
      R w ((n : ℝ) * τ) - R w (((n + 1 : ℕ) : ℝ) * τ) := by
    simp_rw [eq w n]
    rw [integral_sub (hi n) (hi (n+1)), ret, ret]
  rw [drop, drop]
  norm_num
  exact sub_le_iff_le_add.mp (strict w)

end QM.CosineTests
