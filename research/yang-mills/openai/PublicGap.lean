import ChallengeSpec

/-! A conditional PACLAND endpoint on the public YangMills.Hierarchy itself.
The analytic reading bound is an input. No construction is postulated here.
Use one physical time unit for the step. -/
noncomputable section
open MeasureTheory Filter Topology
namespace YangMills.Pacland

def band (M : ℝ) : Set Spacetime := {p | 0 < time p ∧ time p < M}

lemma band_measurable (M : ℝ) : MeasurableSet (band M) := by
  have ht : Continuous time := by unfold time; fun_prop
  exact (measurableSet_lt (measurable_const (a := (0:ℝ))) ht.measurable).inter
    (measurableSet_lt ht.measurable (measurable_const (a := M)))

/-- Clipping makes the integrand bounded even off the forward cone. -/
def step (p : Spacetime) := Real.exp (-max 0 (time p))
lemma step_cont : Continuous step := by unfold step time; fun_prop
lemma step_bounds (p : Spacetime) : step p ∈ Set.Icc (0:ℝ) 1 :=
  ⟨(Real.exp_pos _).le, Real.exp_le_one_iff.mpr (neg_nonpos.mpr (le_max_left _ _))⟩

def drop (μ : Measure Spacetime) (n : ℕ) : ℝ :=
  ∫ p, step p ^ n * (1 - step p) ∂μ

/-- A small drop at a word-dependent time excludes the open band on that word.
The lower test uses the whole open band, with weight vanishing at zero. -/
theorem null_band (μ : Measure Spacetime) [IsFiniteMeasure μ] (M : ℝ)
    (small : ∀ ε : ℝ, 0 < ε → ∃ n : ℕ, drop μ n < ε * Real.exp (-M) ^ n) :
    μ (band M) = 0 := by
  let f := (band M).indicator (fun p => 1 - step p)
  have nf : 0 ≤ f := Set.indicator_nonneg (fun p _ => sub_nonneg.mpr (step_bounds p).2)
  have fi : Integrable f μ := by
    apply Integrable.indicator _ (band_measurable M)
    refine Integrable.of_bound (continuous_const.sub step_cont).aestronglyMeasurable 1 ?_
    exact Eventually.of_forall fun p => by
      rw [Real.norm_eq_abs, abs_of_nonneg (sub_nonneg.mpr (step_bounds p).2)]
      exact sub_le_self _ (step_bounds p).1
  have lower (n : ℕ) : (∫ p, f p ∂μ) * Real.exp (-M)^n ≤ drop μ n := by
    unfold drop
    rw [← integral_mul_const]
    apply integral_mono (fi.mul_const _)
    · refine Integrable.of_bound ((step_cont.pow n).mul
        (continuous_const.sub step_cont)).aestronglyMeasurable 1 ?_
      refine Eventually.of_forall fun p => ?_
      obtain ⟨h0,h1⟩ := step_bounds p
      rw [Real.norm_eq_abs, abs_of_nonneg (mul_nonneg (pow_nonneg h0 _) (sub_nonneg.mpr h1))]
      exact (mul_le_of_le_one_left (sub_nonneg.mpr h1) (pow_le_one₀ h0 h1)).trans (sub_le_self _ h0)
    · intro p
      change f p * _ ≤ _
      by_cases hp : p ∈ band M
      · have hle : Real.exp (-M) ≤ step p := by
          unfold step
          rw [max_eq_right hp.1.le]
          exact Real.exp_le_exp.mpr (neg_le_neg hp.2.le)
        rw [show f p = 1 - step p from Set.indicator_of_mem hp _, mul_comm]
        exact mul_le_mul_of_nonneg_right
          (pow_le_pow_left₀ (Real.exp_pos _).le hle n) (sub_nonneg.mpr (step_bounds p).2)
      · rw [show f p = 0 from Set.indicator_of_notMem hp _, zero_mul]
        exact mul_nonneg (pow_nonneg (step_bounds p).1 _) (sub_nonneg.mpr (step_bounds p).2)
  have hz : (∫ p, f p ∂μ) = 0 := by
    refine le_antisymm ?_ (integral_nonneg nf)
    by_contra! h
    obtain ⟨n, hn⟩ := small _ h
    exact (lower n).not_gt hn
  apply measure_eq_zero_iff_ae_notMem.mpr
  filter_upwards [(integral_eq_zero_iff_of_nonneg nf fi).mp hz] with p hp
  intro h
  have lt : step p < 1 := Real.exp_lt_one_iff.mpr (neg_neg_of_pos (lt_max_of_lt_right h.1))
  change f p = 0 at hp
  rw [show f p = 1 - step p from Set.indicator_of_mem h _] at hp
  exact (sub_pos.mpr lt).ne' hp

variable {g : GaugeGroup} {C : WilsonFamily g} (T : Hierarchy C)

abbrev Word := List (T.labels.carrier × YangMills.TestFunction)
def reading (w : Word T) (n : ℕ) :=
  drop (T.theory.energyMomentum.diagonal (T.theory.fields.vector w).1) n

/-- The tested states are single smeared field words. Their span is supplied
by the actual W1 axiom of this hierarchy. -/
theorem exclude {order : ℕ → ℕ} (h : T.Properties order) (M : ℝ)
    (small : ∀ w : Word T, ∀ ε : ℝ, 0 < ε → ∃ n : ℕ,
      reading T w n < ε * Real.exp (-M) ^ n) :
    T.theory.energyMomentum.projection (band M) = 0 := by
  let E := T.theory.energyMomentum
  let P := E.projection (band M)
  have hm := band_measurable M
  have dom := h.reconstruction.axioms.w1.domain
  have sub : T.theory.fields.domain ≤ P.toLinearMap.ker := by
    rw [dom.cyclicVacuum]
    apply Submodule.span_le.mpr
    rintro _ ⟨w,rfl⟩
    let v := (T.theory.fields.vector w).1
    change E.projection (band M) v = 0
    have hi := E.intersection hm hm
    rw [Set.inter_self] at hi
    have hz := null_band (E.diagonal v) M (small w)
    apply (inner_self_eq_zero (𝕜 := ℂ)).mp
    rw [← ContinuousLinearMap.adjoint_inner_right, E.selfAdjoint hm,
      ← ContinuousLinearMap.comp_apply, hi, ← E.diagonalIdentity hm]
    simp [Measure.real, hz]
  apply ContinuousLinearMap.ext
  intro v
  exact (closure_minimal (show (T.theory.fields.domain : Set T.H.carrier) ⊆
    (P.toLinearMap.ker : Set T.H.carrier) from sub) P.isClosed_ker) (dom.denseDomain v)

/-- Each term can carry a sign or complex coefficient in the test itself. -/
structure Term {g : GaugeGroup} (C : WilsonFamily g) where
  n : ℕ
  token : Fin n → C.Token
  test : WilsonFamily.SeparatedTest n

def finite (xs : List (Term C)) (k L : ℕ) : ℝ :=
  (xs.map (fun a => (C.smear k L a.token a.test).re)).sum

def averaged (xs : List (Term C)) : ℝ :=
  (xs.map (fun a => (∫ x, a.test x * T.correlation none (T.project ∘ a.token) x).re)).sum

/-- Use the actual Wilson convergence clause. No interchange of limits. -/
theorem ordered {order : ℕ → ℕ} (h : T.Properties order) (xs : List (Term C)) :
    ∃ row : ℕ → ℝ,
      (∀ᶠ L : ℕ in atTop, Tendsto (fun k => finite xs k (order L)) atTop (𝓝 (row L))) ∧
      Tendsto row atTop (𝓝 (averaged T xs)) := by
  induction xs with
  | nil =>
    refine ⟨fun _ => 0, ?_, ?_⟩
    · exact Eventually.of_forall fun L => by simp [finite]
    · simp [averaged]
  | cons a xs ih =>
    obtain ⟨r, hr, hv⟩ := ih
    obtain ⟨suit, z, hz, hzv⟩ := h.wilson a.n a.token a.test
    refine ⟨fun L => (z (order L)).re + r L, ?_, ?_⟩
    · filter_upwards [suit, hr] with L hs hu
      simpa only [finite, List.map_cons, List.sum_cons, Function.comp_def] using
        ((Complex.continuous_re.tendsto _).comp (hz _ hs)).add hu
    · simpa only [averaged, List.map_cons, List.sum_cons, Function.comp_def] using
        ((Complex.continuous_re.tendsto _).comp hzv).add hv

/-- The two research inputs. The outer preparation limit must select the actual
theory. The small test is on the normalized finite Wilson sums in that order. -/
structure SourceTest (order : ℕ → ℕ) (M : ℝ) where
  samples : Word T → ℕ → ℕ → List (Term C)
  identify : ∀ w n, Tendsto (fun j => averaged T (samples w n j))
    atTop (𝓝 (reading T w n))
  small : ∀ w, ∀ δ : ℝ, 0 < δ → ∃ n : ℕ,
    ∃ᶠ j : ℕ in atTop, ∃ᶠ L : ℕ in atTop, ∃ᶠ k : ℕ in atTop,
      finite (samples w n j) k (order L) ≤ δ * Real.exp (-M) ^ n

theorem public_gap {order : ℕ → ℕ} (h : T.Properties order) {M : ℝ}
    (s : SourceTest T order M) : T.theory.energyMomentum.projection (band M) = 0 := by
  apply exclude T h M
  intro w ε he
  obtain ⟨n, hn⟩ := s.small w (ε/2) (half_pos he)
  refine ⟨n, lt_of_le_of_lt ?_
    (mul_lt_mul_of_pos_right (half_lt_self he) (pow_pos (Real.exp_pos _) n))⟩
  apply le_of_tendsto_of_frequently (s.identify w n)
  refine hn.mono fun j hj => ?_
  obtain ⟨row, hr, hv⟩ := ordered T h (s.samples w n j)
  apply le_of_tendsto_of_frequently hv
  exact (hj.and_eventually hr).mono fun _ hh => le_of_tendsto_of_frequently hh.2 hh.1

/-- One witness in scope throughout. One successful extraction suffices. -/
def Target (g : GaugeGroup) : Prop :=
  ∃ C : WilsonFamily g, WilsonRegularity C ∧
    ∃ order : ℕ → ℕ, StrictMono order ∧ ∃ T : Hierarchy C, T.Properties order ∧
      ∃ M : ℝ, 0 < M ∧ T.theory.energyMomentum.projection (band M) = 0

theorem assemble (reg : WilsonRegularity C) {order : ℕ → ℕ} (inc : StrictMono order)
    (h : T.Properties order) {M : ℝ} (pos : 0 < M) (s : SourceTest T order M) :
    Target g :=
  ⟨C, reg, order, inc, T, h, M, pos, public_gap T h s⟩

#print axioms ordered
#print axioms public_gap
#print axioms assemble
#print axioms null_band
#print axioms exclude
end YangMills.Pacland
