import Mathlib

/-!
Strong-coupling replica constants: `p = 1 − e^(−4N|β|)`, `q = 15p`, and the strict-contraction
range `q < 1 ⟺ |β| < log(15/14)/(4N)`.
-/

noncomputable section
open scoped BigOperators RealInnerProductSpace

namespace QM.SunReplica

noncomputable def replicaP (N : ℕ) (β : ℝ) : ℝ := 1 - Real.exp (-4 * (N : ℝ) * |β|)
noncomputable def replicaQ (N : ℕ) (β : ℝ) : ℝ := 15 * replicaP N β

theorem replicaP_lt_one (N : ℕ) (β : ℝ) : replicaP N β < 1 := by
  unfold replicaP
  have hpos : 0 < Real.exp (-4 * (N : ℝ) * |β|) := Real.exp_pos _
  linarith

theorem replicaP_pos (N : ℕ) (hN : 0 < N) (β : ℝ) (hβ : 0 < |β|) : 0 < replicaP N β := by
  unfold replicaP
  have harg : -4 * (N : ℝ) * |β| < 0 := by
    have hNℝ : 0 < (N : ℝ) := by exact_mod_cast hN
    have hpos : 0 < 4 * (N : ℝ) * |β| := mul_pos (mul_pos (by norm_num) hNℝ) hβ
    linarith
  have hexp : Real.exp (-4 * (N : ℝ) * |β|) < 1 := Real.exp_lt_one_iff.mpr harg
  linarith

theorem replicaQ_pos (N : ℕ) (hN : 0 < N) (β : ℝ) (hβ : 0 < |β|) : 0 < replicaQ N β := by
  unfold replicaQ
  exact mul_pos (by norm_num) (replicaP_pos N hN β hβ)

theorem replicaQ_lt_one_iff (N : ℕ) (hN : 0 < N) (β : ℝ) :
    replicaQ N β < 1 ↔ |β| < Real.log (15 / 14) / (4 * (N : ℝ)) := by
  unfold replicaQ replicaP
  have hNℝ : 0 < (N : ℝ) := by exact_mod_cast hN
  have h4N : 0 < 4 * (N : ℝ) := mul_pos (by norm_num) hNℝ
  have hlogeq : -Real.log (14 / 15) = Real.log (15 / 14) := by
    rw [← Real.log_inv]
    norm_num
  have hlogiff : ∀ y : ℝ, Real.log (14 / 15) < y ↔ 14 / 15 < Real.exp y :=
    fun y => Real.log_lt_iff_lt_exp (x := 14 / 15) (y := y) (by norm_num : (0 : ℝ) < 14 / 15)
  constructor
  · intro hq
    have he : 14 / 15 < Real.exp (-4 * (N : ℝ) * |β|) := by
      nlinarith [hq]
    have hlog : Real.log (14 / 15) < -4 * (N : ℝ) * |β| :=
      (hlogiff (-4 * (N : ℝ) * |β|)).mpr he
    have hβlt : 4 * (N : ℝ) * |β| < Real.log (15 / 14) := by
      rw [← hlogeq]
      linarith
    exact (lt_div_iff₀ h4N).mpr (by simpa [mul_comm, mul_left_comm, mul_assoc] using hβlt)
  · intro hβ
    have hβ' : |β| * (4 * (N : ℝ)) < Real.log (15 / 14) := (lt_div_iff₀ h4N).mp hβ
    have hlog : Real.log (14 / 15) < -4 * (N : ℝ) * |β| := by
      rw [← hlogeq] at hβ'
      nlinarith
    have he : 14 / 15 < Real.exp (-4 * (N : ℝ) * |β|) :=
      (hlogiff (-4 * (N : ℝ) * |β|)).mp hlog
    nlinarith [he]

/-- **The geometric majorant.** In the strict-contraction range `0 < |β| < log(15/14)/(4N)`, the
branching ratio `q = replicaQ N β` satisfies `0 < q < 1`, so the marked-chain geometric series sums
to `(1 − q)⁻¹` — the volume-uniform majorant of the union bound in the replica cancellation. -/
theorem replicaQ_geometric_sum (N : ℕ) (hN : 0 < N) (β : ℝ)
    (hβpos : 0 < |β|) (hβlt : |β| < Real.log (15 / 14) / (4 * (N : ℝ))) :
    ∑' d : ℕ, replicaQ N β ^ d = (1 - replicaQ N β)⁻¹ := by
  have hqpos : 0 < replicaQ N β := replicaQ_pos N hN β hβpos
  have hqlt : replicaQ N β < 1 := (replicaQ_lt_one_iff N hN β).mpr hβlt
  have habs : |replicaQ N β| < 1 := by
    rwa [abs_of_pos hqpos]
  exact tsum_geometric_of_abs_lt_one habs

open scoped BigOperators RealInnerProductSpace

/-- **The finite two-copy covariance identity.** For a finite index set with uniform counting weight,
twice the (un-normalised) covariance of `F` and `H` equals the double sum of
`(F u − F v)(H u − H v)` over the two copies. This is the exact algebraic core of the replica swap at
finite truncation: the swapped difference cancels on the off-diagonal, leaving twice the covariance. -/
theorem finite_covariance {X : Type*} [Fintype X] (F H : X → ℝ) :
    ∑ u : X, ∑ v : X, (F u - F v) * (H u - H v) =
      2 * ((Fintype.card X : ℝ) * (∑ x, F x * H x) - (∑ x, F x) * (∑ x, H x)) := by
  have hdiag1 : ∑ u : X, ∑ v : X, F u * H u = (Fintype.card X : ℝ) * (∑ x, F x * H x) := by
    simp [Finset.mul_sum, mul_comm, mul_left_comm, mul_assoc]
  have hdiag2 : ∑ u : X, ∑ v : X, F v * H v = (Fintype.card X : ℝ) * (∑ x, F x * H x) := by
    simp [Finset.mul_sum, mul_comm, mul_left_comm, mul_assoc]
  have hoff : ∑ u : X, ∑ v : X, F u * H v = (∑ x : X, F x) * (∑ x : X, H x) := by
    exact (Finset.sum_mul_sum (s := Finset.univ) (t := Finset.univ) (f := F) (g := H)).symm
  have hoff2 : ∑ u : X, ∑ v : X, F v * H u = (∑ x : X, F x) * (∑ x : X, H x) := by
    rw [Finset.sum_comm (s := Finset.univ) (t := Finset.univ)]
    exact (Finset.sum_mul_sum (s := Finset.univ) (t := Finset.univ) (f := F) (g := H)).symm
  rw [show (∑ u : X, ∑ v : X, (F u - F v) * (H u - H v)) =
      (∑ u : X, ∑ v : X, ((F u * H u + F v * H v) - (F u * H v + F v * H u))) by
      congr 1; ext u; congr 1; ext v; ring]
  simp_rw [Finset.sum_sub_distrib, Finset.sum_add_distrib]
  rw [hdiag1, hdiag2, hoff, hoff2]
  ring

/-- **The union-bound arithmetic of the replica cancellation.** The marked-chain count
`6A · 15^n` (each link on ≤ 6 plaquettes; branching 3·5 = 15) times the per-chain swap probability
`p^(n+1)` collapses to the geometric factor `6A · p · q^n` (with `q = 15p`). This is the quantitative
step that turns the combinatorial path count into the covariance bound's `6A·p·q^(d−1)`. -/
theorem replica_chain_factor (N : ℕ) (n : ℕ) (A β : ℝ) :
    (6 * A) * (15 : ℝ) ^ n * replicaP N β ^ n * replicaP N β =
      (6 * A) * replicaP N β * replicaQ N β ^ n := by
  unfold replicaQ
  rw [mul_pow]
  ring

/-- **The covariance bound from the swap bound.** The two-copy swap identity transports a bound on
the double sum `|Σ(F u − F v)(H u − H v)| ≤ C·q^n` (the path-count × swap-probability bound of the
replica cancellation) to the un-normalised covariance bound
`|card·ΣFH − ΣF·ΣH| ≤ C·q^n/2`. This is the structural step that connects the swap to the covariance,
the key input of the SUN-REPLICA-GAP estimate. -/
theorem covariance_bound_of_swap {X : Type*} [Fintype X] (C q : ℝ) (n : ℕ) (F H : X → ℝ)
    (hbound : |∑ u : X, ∑ v : X, (F u - F v) * (H u - H v)| ≤ C * q ^ n) :
    |(Fintype.card X : ℝ) * (∑ x, F x * H x) - (∑ x, F x) * (∑ x, H x)| ≤ C * q ^ n / 2 := by
  have h := finite_covariance F H
  rw [h] at hbound
  rw [abs_mul] at hbound
  norm_num at hbound
  linarith


/-- The relative margin `δ_G = 1 − q` (the spectral gap of the replica transfer). -/
noncomputable def replicaDelta (N : ℕ) (β : ℝ) : ℝ := 1 - replicaQ N β

/-- **δ_G = 1−q ∈ (0,1) in the strict-contraction range.** For `N > 0` and
`0 < |β| < log(15/14)/(4N)`, the relative margin `δ_G = 1 − 15(1−e^(−4N|β|))` is strictly between
0 and 1 — the cutoff-independent group-dependent positive gap of the replica transfer. -/
theorem replicaDelta_pos_lt_one (N : ℕ) (hN : 0 < N) (β : ℝ)
    (hβpos : 0 < |β|) (hβlt : |β| < Real.log (15 / 14) / (4 * (N : ℝ))) :
    0 < replicaDelta N β ∧ replicaDelta N β < 1 := by
  unfold replicaDelta
  have hqpos : 0 < replicaQ N β := replicaQ_pos N hN β hβpos
  have hqlt : replicaQ N β < 1 := (replicaQ_lt_one_iff N hN β).mpr hβlt
  constructor <;> linarith

/-- **The covariance bound transports to the projected margin.** A covariance bound `⟨a,c⟩ ≤ q‖a‖²`
gives the relative margin `(1−q)‖a‖² ≤ ‖a‖² − ⟨a,c⟩` — exactly the projected-margin term in
`concrete_reduction`, so `δ_G = 1−q`. This is the structural link from the replica covariance to the
equation-(22) margin. -/
theorem margin_of_covariance {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
    (a c : V) (q : ℝ) (hcov : ⟪a,c⟫ ≤ q * ‖a‖^2) :
    (1 - q) * ‖a‖^2 ≤ ‖a‖^2 - ⟪a,c⟫ := by
  nlinarith [hcov]

/-- **The two-copy per-plaquette ratio bound (the "actual law" input).** Given the trace bound
`|x| ≤ N` (for `x = Re Tr U` with `U ∈ SU(N)`, the actual `trace_norm_le_card_of_unitary` fact) and
`β ≥ 0`, the ratio of two-copy Boltzmann factors
`exp(βx_U)·exp(βx_V) / (exp(βx_U')·exp(βx_V'))` is bounded below by `e^(−4Nβ)`. This is the abstract
step that turns the SU(N) trace bound into the replica swap probability `p = 1 − e^(−4N|β|)` under the
actual coupled law. -/
theorem replica_ratio_bound (N β : ℝ) (hβ : 0 ≤ β)
    (xU xV xU' xV' : ℝ)
    (hxU : |xU| ≤ N) (hxV : |xV| ≤ N) (hxU' : |xU'| ≤ N) (hxV' : |xV'| ≤ N) :
    Real.exp (-4 * N * β) ≤
      Real.exp (β * xU) * Real.exp (β * xV) /
        (Real.exp (β * xU') * Real.exp (β * xV')) := by
  have hxU_neg : -N ≤ xU := (abs_le.mp hxU).1
  have hxV_neg : -N ≤ xV := (abs_le.mp hxV).1
  have hxU'_pos : xU' ≤ N := (abs_le.mp hxU').2
  have hxV'_pos : xV' ≤ N := (abs_le.mp hxV').2
  have hsum_low : -2 * N * β ≤ β * xU + β * xV := by
    nlinarith [mul_le_mul_of_nonneg_right hxU_neg hβ, mul_le_mul_of_nonneg_right hxV_neg hβ]
  have hsum_high : β * xU' + β * xV' ≤ 2 * N * β := by
    nlinarith [mul_le_mul_of_nonneg_right hxU'_pos hβ, mul_le_mul_of_nonneg_right hxV'_pos hβ]
  have hexp_low : Real.exp (-2 * N * β) ≤ Real.exp (β * xU) * Real.exp (β * xV) := by
    rw [← Real.exp_add]
    exact Real.exp_le_exp.mpr hsum_low
  have hexp_high : Real.exp (β * xU') * Real.exp (β * xV') ≤ Real.exp (2 * N * β) := by
    rw [← Real.exp_add]
    exact Real.exp_le_exp.mpr hsum_high
  have hden_pos : 0 < Real.exp (β * xU') * Real.exp (β * xV') := mul_pos (Real.exp_pos _) (Real.exp_pos _)
  have hgoal : Real.exp (-4 * N * β) * (Real.exp (β * xU') * Real.exp (β * xV')) ≤
      Real.exp (β * xU) * Real.exp (β * xV) := by
    calc
      Real.exp (-4 * N * β) * (Real.exp (β * xU') * Real.exp (β * xV'))
          ≤ Real.exp (-4 * N * β) * Real.exp (2 * N * β) := by
            exact mul_le_mul_of_nonneg_left hexp_high (Real.exp_pos _).le
      _ = Real.exp (-2 * N * β) := by
            rw [← Real.exp_add]
            ring_nf
      _ ≤ Real.exp (β * xU) * Real.exp (β * xV) := hexp_low
  exact (le_div_iff₀ hden_pos).mpr hgoal

/-- **The abstract path-count bound (the counting argument).** A chain sequence with root count
`chains 1 ≤ R` (the first plaquette, chosen from ≤ |A| links × L plaquettes each) and branching
recurrence `chains (n+1) ≤ chains n · B` (each plaquette leaves via ≤ P−1 links, each entering
≤ L−1 further plaquettes) satisfies `chains n ≤ R · B^(n−1)` for `n ≥ 1`. Instantiating
`R = 6|A|` and `B = (4−1)(6−1) = 15` gives the SUN-REPLICA-GAP bound `6|A|·15^(d−1)`. -/
theorem chain_count_bound (R B : ℕ) (chains : ℕ → ℕ)
    (h1 : chains 1 ≤ R) (hrec : ∀ n, chains (n + 1) ≤ chains n * B) (n : ℕ) (hn : 0 < n) :
    chains n ≤ R * B ^ (n - 1) := by
  induction n with
  | zero => exact (Nat.not_lt_zero 0 hn).elim
  | succ n ih =>
      cases n with
      | zero => simpa using h1
      | succ m =>
          have hn' : 0 < m + 1 := Nat.succ_pos m
          have hih := ih hn'
          calc
            chains (m + 2) ≤ chains (m + 1) * B := hrec (m + 1)
            _ ≤ (R * B ^ m) * B := Nat.mul_le_mul_right B hih
            _ = R * B ^ (m + 1) := by rw [pow_succ]; ac_rfl

/-- **The incidence branching.** Each link is on ≤ 6 plaquettes and each plaquette has ≤ 4 links,
so a chain leaves a plaquette via ≤ 3 of its 4 links, each entering ≤ 5 further plaquettes (6−1):
the branching factor is `(4−1)·(6−1) = 15` — the `15` in `q = 15p`. -/
theorem replica_branching : (4 - 1) * (6 - 1) = 15 := by norm_num

/-- The source score `2⟨d,b⟩ − ‖b‖² − ‖r‖²` (the same form as `QM.PeriodicSource.score`; duplicated
here so this module stays self-contained). -/
noncomputable def score {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V] (d b r : V) : ℝ :=
  2 * ⟪d,b⟫ - ‖b‖^2 - ‖r‖^2

/-- **The ideal score-pass from the covariance bound.** Given the covariance bound
`⟨a,c⟩ ≤ (1−δ)‖a‖²` (the replica margin, δ = 1−q), the score at the ideal zero-residual boundary
`(w = a, t = c, b = 2a−c)` passes: `4δ‖a‖² ≤ score (2a−c) (2a−c) c`. This is the transport that turns
the replica covariance into the equation-(22) score-pass — the link to `QM.PeriodicSource.relative`
and hence to the spectral gap. -/
theorem score_pass_of_covariance {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
    (a c : V) (δ : ℝ) (hcov : ⟪a,c⟫ ≤ (1 - δ) * ‖a‖^2) :
    4 * δ * ‖a‖^2 ≤ score ((2:ℝ) • a - c) ((2:ℝ) • a - c) c := by
  unfold score
  rw [real_inner_self_eq_norm_sq]
  rw [norm_sub_sq_real]
  rw [real_inner_smul_left, norm_smul, mul_pow, Real.norm_eq_abs, sq_abs]
  ring_nf
  nlinarith [hcov]

/-- **The strict score positivity (the `eventual_pass` input).** Given the strict covariance
`⟨a,c⟩ < (1−δ)‖a‖²` (δ = 1−q, the replica decay) and `δ ≥ 0`, the score at the ideal boundary is
strictly positive: `0 < score (2a−c) (2a−c) c`. This is the strict counterpart of
`score_pass_of_covariance`, supplying the `pos` hypothesis that `QM.PeriodicSource.eventual_pass`
uses to get the eventual positivity of the trial scores. -/
theorem strict_score_pos {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
    (a c : V) (δ : ℝ) (hδ : 0 ≤ δ) (hcov : ⟪a,c⟫ < (1 - δ) * ‖a‖^2) :
    0 < score ((2:ℝ) • a - c) ((2:ℝ) • a - c) c := by
  have hscore : score ((2:ℝ) • a - c) ((2:ℝ) • a - c) c = 4 * (‖a‖^2 - ⟪a,c⟫) := by
    unfold score
    rw [real_inner_self_eq_norm_sq, norm_sub_sq_real, real_inner_smul_left, norm_smul, mul_pow,
      Real.norm_eq_abs, sq_abs]
    ring_nf
  rw [hscore]
  have hmargin : δ * ‖a‖^2 < ‖a‖^2 - ⟪a,c⟫ := by
    nlinarith [hcov]
  nlinarith [hmargin, mul_nonneg (by norm_num : 0 ≤ (4 : ℝ)) (mul_nonneg hδ (sq_nonneg ‖a‖))]

/-- **The strict covariance from the strict swap bound.** The strict two-copy swap bound
`|Σ(F u − F v)(H u − H v)| < C·q^n` transports (via `finite_covariance`) to the strict covariance
`|card·ΣFH − ΣF·ΣH| < C·q^n/2` — the strict version of `covariance_bound_of_swap`. This is the input
that, with the strict margin `⟨f,g⟩ < q‖f‖²`, feeds `strict_score_pos` and hence `eventual_pass`. -/
theorem strict_covariance_of_swap {X : Type*} [Fintype X] (C q : ℝ) (n : ℕ) (F H : X → ℝ)
    (hbound : |∑ u : X, ∑ v : X, (F u - F v) * (H u - H v)| < C * q ^ n) :
    |(Fintype.card X : ℝ) * (∑ x, F x * H x) - (∑ x, F x) * (∑ x, H x)| < C * q ^ n / 2 := by
  have h := finite_covariance F H
  rw [h] at hbound
  rw [abs_mul] at hbound
  norm_num at hbound
  nlinarith


end QM.SunReplica

#print axioms QM.SunReplica.replicaQ_lt_one_iff
#print axioms QM.SunReplica.finite_covariance
#print axioms QM.SunReplica.replica_chain_factor
#print axioms QM.SunReplica.covariance_bound_of_swap
#print axioms QM.SunReplica.covariance_bound_of_swap
#print axioms QM.SunReplica.replicaDelta_pos_lt_one
#print axioms QM.SunReplica.margin_of_covariance
#print axioms QM.SunReplica.replica_ratio_bound
#print axioms QM.SunReplica.chain_count_bound
#print axioms QM.SunReplica.score_pass_of_covariance
#print axioms QM.SunReplica.strict_score_pos
#print axioms QM.SunReplica.strict_covariance_of_swap
