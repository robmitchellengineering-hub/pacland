import ChallengeSpec

/-! Support and scale of each unsummed term in WilsonFamily.smear. -/
set_option autoImplicit false
noncomputable section
namespace YangMills.Pacland.Incidence
open Filter MeasureTheory
open scoped Topology
variable {g : GaugeGroup} {C : WilsonFamily g} (R : WilsonRegularity C)

def sites (v : C.Token) (N p : ℕ) (x : Site (C.period p * C.denominator N)) :=
  (R.localSupport v).choose.image fun z =>
    (fun i => (z i : ZMod (C.period p * C.denominator N).val)) + x

variable {N p n : ℕ} (v : Fin n → C.Token)
  (x : Fin n → Site (C.period p * C.denominator N))

def protects (N p : ℕ) (v : Fin n → C.Token)
    (x : Fin n → Site (C.period p * C.denominator N))
    (e : Site (C.period p * C.denominator N) × Axis) : Prop :=
  ∃ i, e.1 ∈ sites R (v i) N p (x i) ∧ e.1 + Pi.single e.2 1 ∈ sites R (v i) N p (x i)

theorem product_local (U V : Configuration g (C.period p * C.denominator N))
    (h : ∀ e, protects R N p v x e → U e = V e) :
    (∏ i, C.insertion N p (v i) (x i) U) = ∏ i, C.insertion N p (v i) (x i) V := by
  refine Finset.prod_congr rfl fun i _ => ?_
  exact (R.localSupport (v i)).choose_spec N p (x i) U V
    (fun e he ht => h e ⟨i,he,ht⟩)

include R in
theorem product_invariant (t : Site (C.period p * C.denominator N) → g.image)
    (U : Configuration g (C.period p * C.denominator N)) :
    (∏ i, C.insertion N p (v i) (x i)
      (fun e => t e.1 * U e * (t (e.1 + Pi.single e.2 1))⁻¹)) =
    ∏ i, C.insertion N p (v i) (x i) U :=
  Finset.prod_congr rfl fun i _ => R.invariant N p (v i) (x i) t U

include R in
theorem beta_uniform (b : ℝ) : ∀ᶠ N in atTop, ∀ p, b ≤ C.beta N p := by
  obtain ⟨a,ha,h⟩ := R.running
  have hden : Tendsto (fun N => ((C.denominator N).val : ℝ)) atTop atTop :=
    tendsto_natCast_atTop_atTop.comp C.denominatorStrict.tendsto_atTop
  have hl : Tendsto (fun N => Real.log (C.mesh N)⁻¹) atTop atTop := by
    simpa only [WilsonFamily.mesh, inv_inv,Function.comp_def] using Real.tendsto_log_atTop.comp hden
  filter_upwards [h _ (half_pos ha),hl.eventually (eventually_gt_atTop (max 0 (b / (a/2))))] with N hN hL
  intro p
  have h0 := lt_of_le_of_lt (le_max_left _ _) hL
  have hb := lt_of_le_of_lt (le_max_right _ _) hL
  have hy := (abs_lt.mp (hN p)).1
  have hq : a/2 < C.beta N p / Real.log (C.mesh N)⁻¹ := by linarith
  have hu := (lt_div_iff₀ h0).mp hq
  have hv := (div_lt_iff₀ (half_pos ha)).mp hb
  linarith

include R in
theorem forest_base_small : ∀ᶠ N in atTop, ∀ p,
    4 * Real.exp (-2 * C.beta N p) ≤ 1/2 := by
  filter_upwards [beta_uniform R (Real.log 8 / 2)] with N hN
  intro p
  have h : -2 * C.beta N p ≤ -Real.log 8 := by linarith [hN p]
  have k := Real.exp_le_exp.mpr h
  rw [Real.exp_neg,Real.exp_log (by norm_num : (0:ℝ)<8)] at k
  linarith

#print axioms product_local
#print axioms product_invariant
#print axioms beta_uniform
#print axioms forest_base_small
end YangMills.Pacland.Incidence
