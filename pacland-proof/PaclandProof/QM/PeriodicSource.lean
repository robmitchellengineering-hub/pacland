import PaclandProof.QM.PeriodicTail

/-!
A one-sided test for the mixed source on a reflected half. Work over the reals
(use realification for complex observables). The boundary projection and
physical input data must come from the same cutoff. The Wilson factorisation
and construction of convergent trials are separate paper arguments.
-/
open Filter Topology
open scoped RealInnerProductSpace
noncomputable section
namespace QM.PeriodicSource
open QM.PeriodicGap QM.PeriodicTail

variable {V : Type*} [NormedAddCommGroup V] [InnerProductSpace ℝ V]

def score (d b r : V) : ℝ := 2 * ⟪d,b⟫ - ‖b‖^2 - ‖r‖^2

/-- The source difference is the loss at the near boundary minus the
loss at the far boundary, plus a square and the requested penalty. -/
theorem loss_balance (q W : ℝ) (f g : V) :
    2 * (q * ‖f‖^2 - ⟪f,g⟫) =
      (W - ‖g‖^2) - (W - ‖f‖^2) + ‖f-g‖^2 - 2*(1-q)*‖f‖^2 := by
  rw [norm_sub_sq_real]
  ring

/-- Exact cost of both trial errors. f and g stand for the boundary
projections of u and v. b is a boundary function and r projects to g. -/
theorem defect (q : ℝ) (u v f g b r : V)
    (hb : ⟪(2*q) • u - v,b⟫ = ⟪(2*q) • f - g,b⟫)
    (hr : ⟪r,g⟫ = ‖g‖^2) :
    4*q*(q*‖f‖^2 - ⟪f,g⟫) =
    score ((2*q) • u - v) b r + ‖(2*q) • f - g - b‖^2 + ‖r-g‖^2 := by
  unfold score
  rw [hb, norm_sub_sq_real ((2*q) • f - g), norm_sub_sq_real r, hr,
    norm_sub_sq_real, real_inner_smul_left, norm_smul, mul_pow, Real.norm_eq_abs, sq_abs]
  ring

/-- Width of the two-sided interval is observable, even when the boundary
projections themselves are unknown. Each residual has the same pairing as
its input with the corresponding trial boundary function. -/
theorem width (d v b a r t : V) (hd : ⟪r,b⟫ = ⟪d,b⟫) (hv : ⟪t,a⟫ = ⟪v,a⟫) :
    -score v a r - score d b t = ‖r-b‖^2 + ‖t-a‖^2 := by
  unfold score
  rw [norm_sub_sq_real, norm_sub_sq_real, hd, hv]
  ring

/-- Iteration requires only that each local averaging step fixes the
pairing with the same boundary function. -/
theorem preserve (P : V → V) (g v : V) (h : ∀ w, ⟪P w,g⟫ = ⟪w,g⟫) (n : ℕ) :
    ⟪P^[n] v,g⟫ = ⟪v,g⟫ := by
  induction n with
  | zero => rfl
  | succ n ih => rw [Function.iterate_succ_apply', h, ih]

theorem of_score {q : ℝ} (hq : 0 < q) (u v f g b r : V)
    (hb : ⟪(2*q) • u - v,b⟫ = ⟪(2*q) • f - g,b⟫)
    (hr : ⟪r,g⟫ = ‖g‖^2)
    (pass : 0 ≤ score ((2*q) • u - v) b r) :
    ⟪f,g⟫ ≤ q * ‖f‖^2 := by
  apply sub_nonneg.mp
  apply nonneg_of_mul_nonneg_right _ (show 0 < 4*q by positivity)
  rw [defect q u v f g b r hb hr]
  exact add_nonneg (add_nonneg pass (sq_nonneg _)) (sq_nonneg _)

/-- No choice of q in the measurements. Test the unit source and use
an upper bound on the diagonal from an additional residual w. -/
theorem relative (u v f g b t w : V) {δ : ℝ} (hp : 0 ≤ δ)
    (hb : ⟪(2:ℝ) • u - v,b⟫ = ⟪(2:ℝ) • f - g,b⟫)
    (ht : ⟪t,g⟫ = ‖g‖^2) (hw : ⟪w,f⟫ = ‖f‖^2)
    (pass : 4*δ*‖w‖^2 ≤ score ((2:ℝ) • u - v) b t) :
    ⟪f,g⟫ ≤ (1-δ)*‖f‖^2 := by
  have h := sq_nonneg ‖w-f‖
  rw [norm_sub_sq_real, hw] at h
  have le : ‖f‖^2 ≤ ‖w‖^2 := by linarith only [h]
  have hb' : ⟪(2*(1:ℝ)) • u - v,b⟫ = ⟪(2*(1:ℝ)) • f - g,b⟫ := by simpa
  have d := defect 1 u v f g b t hb' ht
  rw [mul_one] at d
  simp only [mul_one, one_mul] at d
  linarith only [pass, d, mul_le_mul_of_nonneg_left le hp,
    sq_nonneg ‖(2:ℝ) • f - g - b‖, sq_nonneg ‖t-g‖]

/-- A strictly positive sign eventually has positive trial scores if both
errors vanish, with no requirement on the rate across cutoffs. -/
theorem eventual_pass {q : ℝ} (hq : 0 < q) (u v f g : V) (b r : ℕ → V)
    (hb : ∀ n, ⟪(2*q) • u - v,b n⟫ = ⟪(2*q) • f - g,b n⟫)
    (hr : ∀ n, ⟪r n,g⟫ = ‖g‖^2)
    (eb : Tendsto b atTop (𝓝 ((2*q) • f - g))) (er : Tendsto r atTop (𝓝 g))
    (pos : ⟪f,g⟫ < q * ‖f‖^2) :
    ∀ᶠ n in atTop, 0 < score ((2*q) • u - v) (b n) (r n) := by
  have h₁ := ((tendsto_const_nhds (x := (2*q) • f - g)).sub eb).norm.pow 2
  have h₂ := (er.sub (tendsto_const_nhds (x := g))).norm.pow 2
  have h := h₁.add h₂
  simp only [sub_self, norm_zero, zero_pow (by decide : (2:ℕ) ≠ 0), add_zero] at h
  filter_upwards [h.eventually (gt_mem_nhds
    (mul_pos (show 0 < 4*q by positivity) (sub_pos.mpr pos)))] with n hn
  have hn' : ‖(2*q) • f - g - b n‖^2 + ‖r n - g‖^2 <
      4*q*(q*‖f‖^2 - ⟪f,g⟫) := hn
  linarith only [hn', defect q u v f g (b n) (r n) (hb n) (hr n)]

/-- The trial space may change at every cutoff. The two identified entries
are the diagonal and mixed entries of the reflected Gram matrix. -/
def Witness (V : Type*) [NormedAddCommGroup V] [InnerProductSpace ℝ V]
    (q : ℝ) (A : ℕ → ℝ) (h : ℕ) : Prop :=
  ∃ u v f g b r : V, A h = ‖f‖^2 ∧ A (h+1) = ⟪f,g⟫ ∧
    ⟪(2*q) • u - v,b⟫ = ⟪(2*q) • f - g,b⟫ ∧ ⟪r,g⟫ = ‖g‖^2 ∧
    0 ≤ score ((2*q) • u - v) b r

theorem spectrum_of_trials {E : Type*} [NormedAddCommGroup E]
    [InnerProductSpace ℂ E] [CompleteSpace E] {T : E →L[ℂ] E}
    (ht : IsSelfAdjoint T) (hs : spectrum ℝ T ⊆ Set.Icc 0 1)
    {W : Type*} {v : W → E} (hd : DenseRange v)
    {q : ℝ} (hq : 0 < q) (hu : q < 1)
    {ι : Type*} {l : Filter ι} [l.NeBot] (R : W → ι → ℕ → ℝ)
    (readout : ∀ w n, n ≤ 4 → Tendsto (fun i => R w i n) l (𝓝 (reading T (v w) n)))
    (F : ι → ℕ → ℝ) (horizon : ι → ℕ)
    (regular : ∀ᶠ i in l, Steps q (horizon i) (F i) ∧ F i 0 ≤ 1)
    (dom : ∀ w, ∃ K : ℝ, 0 ≤ K ∧ ∀ᶠ i in l,
      Steps q (horizon i) (curvature (R w i)) ∧ 0 ≤ curvature (R w i) 0 ∧
      curvature (R w i) (horizon i) ≤ K * F i (horizon i))
    (D : ι → Type*) [∀ i, NormedAddCommGroup (D i)] [∀ i, InnerProductSpace ℝ (D i)]
    (tests : ∀ m : ℕ, ∃ᶠ i in l, m < horizon i ∧ Witness (D i) q (F i) (horizon i)) :
    spectrum ℝ T ⊆ Set.Icc 0 q ∪ {1} := by
  apply spectrum_of_aggregate ht hs hd hq hu R readout F horizon regular dom
  intro m
  refine (tests m).mono ?_
  rintro i ⟨hi,u,w,f,g,b,r,hf,hg,hb,hr,pass⟩
  refine ⟨hi, ?_⟩
  unfold excess
  rw [hf, hg]
  exact sub_nonpos.mpr (of_score hq u w f g b r hb hr pass)

end QM.PeriodicSource
#print axioms QM.PeriodicSource.loss_balance
#print axioms QM.PeriodicSource.defect
#print axioms QM.PeriodicSource.width
#print axioms QM.PeriodicSource.preserve
#print axioms QM.PeriodicSource.of_score
#print axioms QM.PeriodicSource.relative
#print axioms QM.PeriodicSource.eventual_pass
#print axioms QM.PeriodicSource.spectrum_of_trials
