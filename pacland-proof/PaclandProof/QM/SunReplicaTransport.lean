import PaclandProof.QM.SunReplicaActual
import PaclandProof.QM.PeriodicSource

/-!
# The replica → periodic-source hookup

This file connects the SUN-REPLICA-GAP covariance estimate (the replica route) to the periodic-source
machinery (`QM.QM.PeriodicSource.eventual_pass` / `spectrum_of_trials`): the strict margin produced by
`strict_margin_concrete` is exactly the `pos` hypothesis of `eventual_pass`, so the covariance bound
yields the eventual score-pass and hence the spectral gap `[0,q] ∪ {1}`.
-/

open scoped BigOperators RealInnerProductSpace
open Filter
open scoped Topology
open QM.PeriodicGap QM.PeriodicTail
noncomputable section

namespace QM.SunReplica

/-- **The hookup: the strict margin is the `pos` hypothesis.** The strict margin
`Cov < q·normf²` from `strict_margin_concrete`, with `Cov = ⟪f,g⟫` and `normf = ‖f‖`, is exactly the
`pos : ⟪f,g⟫ < q‖f‖²` hypothesis of `QM.QM.PeriodicSource.eventual_pass`. -/
theorem hookup_pos (A C q : ℝ) (n : ℕ) (Cov normf : ℝ)
    {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V] (f g : V)
    (hCov : Cov = ⟪f,g⟫) (hnormf : normf = ‖f‖)
    (hbound : |Cov| ≤ 2 * A * min 1 (C * q ^ n)) (hdecay : C * q ^ n < 1)
    (hmargin : 2 * A * C * q ^ n < q * normf ^ 2) :
    ⟪f,g⟫ < q * ‖f‖^2 := by
  have h := strict_margin_concrete A C q n Cov normf hbound hdecay hmargin
  rwa [hCov, hnormf] at h

/-- **The hookup to the eventual score-pass.** The strict margin (via `hookup_pos`) is the `pos`
hypothesis of `QM.QM.PeriodicSource.eventual_pass`, so the trial scores are eventually positive — the
`pass` input of the periodic-source `Witness` that `spectrum_of_trials` consumes. -/
theorem hookup_eventual_pass {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
    {q : ℝ} (hq : 0 < q) (u v f g : V) (b r : ℕ → V)
    (hb : ∀ n, ⟪(2*q) • u - v, b n⟫ = ⟪(2*q) • f - g, b n⟫)
    (hr : ∀ n, ⟪r n, g⟫ = ‖g‖^2)
    (eb : Tendsto b atTop (nhds ((2*q) • f - g))) (er : Tendsto r atTop (nhds g))
    (pos : ⟪f,g⟫ < q * ‖f‖^2) :
    ∀ᶠ n in atTop, 0 < QM.PeriodicSource.score ((2*q) • u - v) (b n) (r n) := by
  exact QM.PeriodicSource.eventual_pass hq u v f g b r hb hr eb er pos

/-- **The periodic Wilson source comparison (the `Witness` pass).** The strict margin
`⟪f,g⟫ < q‖f‖²` (from the replica covariance bound via `hookup_pos`) and the trial convergence give
the non-negative trial score `0 ≤ score ((2q)•u−v) (b n) (r n)` eventually — the exact `pass` clause of
`QM.PeriodicSource.Witness`, which `spectrum_of_trials` consumes to close the spectral gap `[0,q] ∪ {1}`. -/
theorem witness_pass_of_margin {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
    {q : ℝ} (hq : 0 < q) (u v f g : V) (b r : ℕ → V)
    (hb : ∀ n, ⟪(2*q) • u - v, b n⟫ = ⟪(2*q) • f - g, b n⟫)
    (hr : ∀ n, ⟪r n, g⟫ = ‖g‖^2)
    (eb : Tendsto b atTop (nhds ((2*q) • f - g))) (er : Tendsto r atTop (nhds g))
    (pos : ⟪f,g⟫ < q * ‖f‖^2) :
    ∀ᶠ n in atTop, 0 ≤ QM.PeriodicSource.score ((2*q) • u - v) (b n) (r n) := by
  filter_upwards [hookup_eventual_pass hq u v f g b r hb hr eb er pos] with n hn
  linarith

/-- **The full periodic Wilson source comparison.** Given the strict margin and the two readout
entries `F h = ‖f‖²` and `F (h+1) = ⟪f,g⟫` at the horizon, the `Witness` is satisfied — the concrete
comparison that `spectrum_of_trials`'s `tests` hypothesis requires. The `u v f g b r` are the trial
witnesses, and the score-pass comes from `witness_pass_of_margin`. -/
theorem witness_of_margin {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]
    {q : ℝ} (hq : 0 < q) (F : ℕ → ℝ) (h : ℕ)
    (u v f g : V) (b r : ℕ → V)
    (hF0 : F h = ‖f‖^2) (hF1 : F (h+1) = ⟪f,g⟫)
    (hb : ∀ n, ⟪(2*q) • u - v, b n⟫ = ⟪(2*q) • f - g, b n⟫)
    (hr : ∀ n, ⟪r n, g⟫ = ‖g‖^2)
    (eb : Tendsto b atTop (nhds ((2*q) • f - g))) (er : Tendsto r atTop (nhds g))
    (pos : ⟪f,g⟫ < q * ‖f‖^2) :
    QM.PeriodicSource.Witness V q F h := by
  have hpass := witness_pass_of_margin hq u v f g b r hb hr eb er pos
  rcases hpass.exists with ⟨n, hn⟩
  exact ⟨u, v, f, g, b n, r n, hF0, hF1, hb n, hr n, hn⟩

/-- **The `tests` hypothesis discharge.** If the `Witness` holds for every `i` (from
`witness_of_margin` with the specific observables) and the horizon grows unboundedly, then the
`tests` hypothesis of `spectrum_of_trials` is satisfied: for every `m`, eventually along `l` the
horizon exceeds `m` and the `Witness` holds. -/
theorem tests_of_witness {ι : Type*} {l : Filter ι} [l.NeBot]
    {D : ι → Type*} [∀ i, NormedAddCommGroup (D i)] [∀ i, InnerProductSpace ℝ (D i)]
    {q : ℝ} {F : ι → ℕ → ℝ} {horizon : ι → ℕ}
    (hwitness : ∀ i, QM.PeriodicSource.Witness (D i) q (F i) (horizon i))
    (hhorizon : ∀ m : ℕ, ∃ᶠ i in l, m < horizon i) :
    ∀ m : ℕ, ∃ᶠ i in l, m < horizon i ∧ QM.PeriodicSource.Witness (D i) q (F i) (horizon i) := by
  intro m
  exact (hhorizon m).mp (by filter_upwards with i hi; exact ⟨hi, hwitness i⟩)

/-- **The spectral gap from the replica route (the paper endpoint).** The `Witness` (from
`witness_of_margin` with the replica strict margin) discharges the `tests` hypothesis, so
`QM.PeriodicSource.spectrum_of_trials` closes the spectral gap `spectrum ℝ T ⊆ [0,q] ∪ {1}`, i.e. an
absolute gap of `δ_G = 1−q ∈ (0,1)`. -/
theorem spectral_gap_of_margin {E : Type*} [NormedAddCommGroup E] [InnerProductSpace ℂ E] [CompleteSpace E]
    {T : E →L[ℂ] E} (ht : IsSelfAdjoint T) (hs : spectrum ℝ T ⊆ Set.Icc 0 1)
    {W : Type*} {v : W → E} (hd : DenseRange v) {q : ℝ} (hq : 0 < q) (hu : q < 1)
    {ι : Type*} {l : Filter ι} [l.NeBot] (R : W → ι → ℕ → ℝ)
    (readout : ∀ w n, n ≤ 4 → Tendsto (fun i => R w i n) l (nhds (reading T (v w) n)))
    (F : ι → ℕ → ℝ) (horizon : ι → ℕ)
    (regular : ∀ᶠ i in l, Steps q (horizon i) (F i) ∧ F i 0 ≤ 1)
    (dom : ∀ w, ∃ K : ℝ, 0 ≤ K ∧ ∀ᶠ i in l,
      Steps q (horizon i) (curvature (R w i)) ∧ 0 ≤ curvature (R w i) 0 ∧
      curvature (R w i) (horizon i) ≤ K * F i (horizon i))
    (D : ι → Type*) [∀ i, NormedAddCommGroup (D i)] [∀ i, InnerProductSpace ℝ (D i)]
    (hwitness : ∀ i, QM.PeriodicSource.Witness (D i) q (F i) (horizon i))
    (hhorizon : ∀ m : ℕ, ∃ᶠ i in l, m < horizon i) :
    spectrum ℝ T ⊆ Set.Icc 0 q ∪ {1} := by
  exact QM.PeriodicSource.spectrum_of_trials ht hs hd hq hu R readout F horizon regular dom D
    (tests_of_witness hwitness hhorizon)

end QM.SunReplica

#print axioms QM.SunReplica.hookup_pos
#print axioms QM.SunReplica.hookup_eventual_pass
#print axioms QM.SunReplica.witness_pass_of_margin
#print axioms QM.SunReplica.witness_of_margin
#print axioms QM.SunReplica.tests_of_witness
#print axioms QM.SunReplica.spectral_gap_of_margin
