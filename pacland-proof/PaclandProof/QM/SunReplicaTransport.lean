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

end QM.SunReplica

#print axioms QM.SunReplica.hookup_pos
#print axioms QM.SunReplica.hookup_eventual_pass
