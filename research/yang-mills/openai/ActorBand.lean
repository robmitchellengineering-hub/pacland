import Construction

/- Run inside the pinned external Lean 4.32 project. -/
namespace YangMills
open MeasureTheory

/-- Dense diagonal tests for the actual public energy-momentum measure. -/
theorem projection_zero_of_dense_diagonals
    {H : HilbertSpace} (E : EnergyMomentumMeasure H)
    {B : Set Spacetime} (hB : MeasurableSet B)
    {W : Type*} (v : W → H.carrier) (hd : DenseRange v)
    (hz : ∀ w, (E.diagonal (v w)).real B = 0) :
    E.projection B = 0 := by
  have h : ∀ w, E.projection B (v w) = 0 := by
    intro w
    have hp := E.intersection hB hB
    rw [Set.inter_self] at hp
    apply (inner_self_eq_zero (𝕜 := ℂ)).mp
    rw [← ContinuousLinearMap.adjoint_inner_right, E.selfAdjoint hB,
      ← ContinuousLinearMap.comp_apply, hp, ← E.diagonalIdentity hB, hz w]
    simp
  have hc : IsClosed {x : H.carrier | E.projection B x = 0} :=
    isClosed_eq (E.projection B).continuous continuous_const
  have sub : Set.range v ⊆ {x : H.carrier | E.projection B x = 0} := by
    rintro _ ⟨w, rfl⟩
    exact h w
  apply ContinuousLinearMap.ext
  intro x
  exact (closure_minimal sub hc) (hd x)

open Filter Topology

/-- It suffices to test arbitrarily small positive band mass by a
    preparation-dependent lower coefficient. No uniform overlap needed. -/
theorem projection_zero_of_drop_rates
    {H : HilbertSpace} (E : EnergyMomentumMeasure H)
    {B : Set Spacetime} (hB : MeasurableSet B)
    {W : Type*} (v : W → H.carrier) (hd : DenseRange v)
    (D : W → ℕ → ℝ) {q r : ℝ} (hq : 0 ≤ q) (hr : q < r)
    (upper : ∀ w, ∃ C : ℝ, ∀ n : ℕ, D w n ≤ C * q ^ n)
    (detect : ∀ w, 0 < (E.diagonal (v w)).real B →
      ∃ c : ℝ, 0 < c ∧ ∀ n : ℕ, r ^ n * c ≤ D w n) :
    E.projection B = 0 := by
  apply projection_zero_of_dense_diagonals E hB v hd
  intro w
  by_contra hn
  have hp : 0 < (E.diagonal (v w)).real B :=
    lt_of_le_of_ne ENNReal.toReal_nonneg (Ne.symm hn)
  obtain ⟨c, hc, lower⟩ := detect w hp
  obtain ⟨C, bound⟩ := upper w
  have rp : 0 < r := hq.trans_lt hr
  have hbound (n : ℕ) : c ≤ C * (q / r) ^ n := by
    rw [div_pow, ← mul_div_assoc, le_div_iff₀ (pow_pos rp n), mul_comm]
    exact (lower n).trans (bound n)
  have hlim := (tendsto_pow_atTop_nhds_zero_of_lt_one (div_nonneg hq rp.le)
    ((div_lt_one rp).mpr hr)).const_mul C
  rw [mul_zero] at hlim
  exact (not_lt_of_ge (ge_of_tendsto hlim (Eventually.of_forall hbound))) hc

/-- The very same actors as in constructed. The selected actor and band
    are explicit. No claim that the diagonal hypothesis is automatic. -/
theorem actor_band_of_dense_diagonals
    {G : YM.Gauge} {L : YM.Register G} {S : YM.Table L}
    (A : YM.Boundary.Wightman S) (m : ℝ) (hm : 0 < m)
    (hB : MeasurableSet {x : Spacetime | 0 < time x ∧ time x < m})
    {W : Type*} (v : W → (stateSpace A).carrier) (hd : DenseRange v)
    (hz : ∀ w, ((view A).energyMomentum.diagonal (v w)).real
      {x : Spacetime | 0 < time x ∧ time x < m} = 0) :
    ∃ M : ℝ, 0 < M ∧ (view A).energyMomentum.projection
      {x : Spacetime | 0 < time x ∧ time x < M} = 0 :=
  ⟨m, hm, projection_zero_of_dense_diagonals _ hB v hd hz⟩

#print axioms YangMills.projection_zero_of_dense_diagonals
#print axioms YangMills.projection_zero_of_drop_rates
#print axioms YangMills.actor_band_of_dense_diagonals
end YangMills
