import PaclandProof.QM.AnimalsBound

/-! Apply the actual PACLAND rooted-animal count to a probability law with
a joint exponential moment. No independence or model-specific gap input. -/
set_option autoImplicit false
noncomputable section
namespace YangMills.Pacland.WilsonAnimals
open MeasureTheory Filter
open scoped Topology

variable {Ω V : Type} [MeasurableSpace Ω] [Fintype V] [DecidableEq V]
  (μ : Measure Ω) [IsProbabilityMeasure μ] (X : V → Ω → ℝ)

def weight (S : Finset V) (x : Ω) := Real.exp ((∑ v ∈ S, X v x)/2)
def hot (t : ℝ) (S : Finset V) := {x : Ω | (S.card : ℝ)*t ≤ ∑ v ∈ S, X v x}

structure Moment (C : ℝ) : Prop where
  measurable : ∀ v, Measurable (X v)
  finite : ∀ S, Integrable (weight X S) μ
  bound : ∀ S, (∫ x, weight X S x ∂μ) ≤ C^S.card

omit [Fintype V] [DecidableEq V] in
theorem hot_bound {C : ℝ} (h : Moment μ X C) (t : ℝ) (S : Finset V) :
    μ.real (hot X t S) ≤ (C * Real.exp (-(t/2)))^S.card := by
  have hs : MeasurableSet (hot X t S) :=
    measurableSet_le measurable_const (Finset.measurable_fun_sum _ (fun v _ => h.measurable v))
  have b : μ.real (hot X t S) * Real.exp (S.card * (t/2)) ≤ C^S.card := by
    rw [← smul_eq_mul, ← setIntegral_const]
    refine le_trans ?_ ((setIntegral_le_integral (s := hot X t S) (h.finite S)
      (ae_of_all _ fun x => (Real.exp_pos _).le)).trans (h.bound S))
    apply integral_mono_ae (integrable_const _) (h.finite S).integrableOn
    filter_upwards [ae_restrict_mem hs] with x hx
    apply Real.exp_le_exp.mpr
    change (S.card : ℝ)*t ≤ ∑ v ∈ S, X v x at hx
    linarith
  rw [mul_pow,Real.exp_neg,inv_pow,← Real.exp_nat_mul,← div_eq_mul_inv]
  exact (le_div_iff₀ (Real.exp_pos _)).mpr b

variable (G : SimpleGraph V) [DecidableRel G.Adj] [Fintype G.edgeSet]

def animals (r : V) (n : ℕ) : Finset (Finset V) :=
  Finset.univ.filter (fun S : Finset V =>
    r ∈ S ∧ (G.induce (S : Set V)).Connected ∧ S.card = n)

theorem rooted_sum (r : V) (Δ : ℕ) (hd : G.maxDegree ≤ Δ)
    (a : Finset V → ℝ) (q : ℝ) (hq : 0 ≤ q)
    (ha : ∀ S, a S ≤ q ^ S.card) (n : ℕ) :
    ∑ S ∈ animals G r n, a S ≤ 2 * (2 * ((Δ:ℝ)+1)^2 * q)^n := by
  have hc : (animals G r n).card ≤ (2*n)*(Δ+1)^(2*(n-1)) :=
    QM.rooted_animals_count_bound_gen G r Δ hd n
  have hb : (n : ℝ) ≤ 2^n := by exact_mod_cast (Nat.lt_two_pow_self (n := n)).le
  have hw : ((Δ:ℝ)+1)^(2*(n-1)) ≤ (((Δ:ℝ)+1)^2)^n := by
    rw [← pow_mul]
    exact pow_le_pow_right₀ (by simp) (by omega)
  calc
    _ ≤ ∑ _S ∈ animals G r n, q^n := by
      refine Finset.sum_le_sum fun S hS => (ha S).trans ?_
      rw [(Finset.mem_filter.mp hS).2.2.2]
    _ = ((animals G r n).card:ℝ) * q^n := by simp
    _ ≤ (2 * (n:ℝ) * ((Δ:ℝ)+1)^(2*(n-1))) * q^n := by
      exact mul_le_mul_of_nonneg_right (by exact_mod_cast hc) (by positivity)
    _ ≤ (2 * 2^n * (((Δ:ℝ)+1)^2)^n) * q^n := by gcongr
    _ = _ := by simp only [mul_pow]; ring

theorem hot_root {C : ℝ} (h : Moment μ X C) (hC : 0 ≤ C)
    (r : V) (Δ : ℕ) (hd : G.maxDegree ≤ Δ) (t : ℝ) (n : ℕ) :
    μ.real (⋃ S ∈ animals G r n, hot X t S) ≤
      2 * (2 * ((Δ:ℝ)+1)^2 * (C * Real.exp (-(t/2))))^n :=
  (measureReal_biUnion_finset_le _ _).trans
    (rooted_sum G r Δ hd _ _ (by positivity) (hot_bound μ X h t) n)

omit [Fintype V] [DecidableEq V] [IsProbabilityMeasure μ] in
theorem increment_bound {C u : ℝ} (h : Moment μ X C) (hu : 0 ≤ u)
    (hx : ∀ v x, 0 ≤ X v x) (S : Finset V) :
    (∫ x, ∏ v ∈ S, (1 - Real.exp (-(u * X v x))) ∂μ) ≤ (2 * u * C)^S.card := by
  have hn (v : V) (x : Ω) : 0 ≤ 1 - Real.exp (-(u * X v x)) :=
    sub_nonneg.mpr (Real.exp_le_one_iff.mpr (neg_nonpos.mpr (mul_nonneg hu (hx v x))))
  have hb (x : Ω) : ∏ v ∈ S, (1 - Real.exp (-(u * X v x))) ≤
      (2*u)^S.card * weight X S x := by
    calc
      _ ≤ ∏ v ∈ S, (2*u * Real.exp (X v x / 2)) := by
        refine Finset.prod_le_prod₀ (fun v _ => hn v x) fun v _ => ?_
        have e : X v x / 2 ≤ Real.exp (X v x / 2) :=
          le_trans (le_add_of_nonneg_right zero_le_one) (Real.add_one_le_exp (X v x / 2))
        linarith [Real.add_one_le_exp (-(u * X v x)), mul_le_mul_of_nonneg_left e hu]
      _ = _ := by
        rw [Finset.prod_mul_distrib, Finset.prod_const, ← Real.exp_sum, ← Finset.sum_div]
        rfl
  calc
    _ ≤ ∫ x, (2*u)^S.card * weight X S x ∂μ :=
      integral_mono_of_nonneg (ae_of_all _ fun x => Finset.prod_nonneg fun v _ => hn v x)
        ((h.finite S).const_mul _) (ae_of_all _ hb)
    _ ≤ _ := by
      rw [integral_const_mul, mul_pow (2*u) C]
      exact mul_le_mul_of_nonneg_left (h.bound S) (by positivity)

omit [IsProbabilityMeasure μ] in
theorem increment_root {C u : ℝ} (h : Moment μ X C) (hC : 0 ≤ C)
    (hu : 0 ≤ u) (hx : ∀ v x, 0 ≤ X v x)
    (r : V) (Δ : ℕ) (hd : G.maxDegree ≤ Δ) (n : ℕ) :
    ∑ S ∈ animals G r n, (∫ x, ∏ v ∈ S, (1 - Real.exp (-(u * X v x))) ∂μ) ≤
      2 * (2 * ((Δ:ℝ)+1)^2 * (2*u*C))^n :=
  rooted_sum G r Δ hd _ _ (by positivity) (increment_bound μ X h hu hx) n

theorem polynomial_tail (k : ℕ) {q : ℝ} (hq : 0 ≤ q) (hl : q < 1)
    (a : ℕ → ℕ) (ha : ∀ᶠ D in atTop, D ≤ (a D)^2) :
    Tendsto (fun D : ℕ => (D:ℝ)^k * q^(a D)) atTop (𝓝 0) := by
  have ht : Tendsto a atTop atTop := by
    refine tendsto_atTop.2 fun b => ?_
    filter_upwards [ha, eventually_ge_atTop (b^2)] with D hD hb
    by_contra! h
    exact (hb.trans hD).not_gt (Nat.pow_lt_pow_left h (by decide))
  refine squeeze_zero' (Eventually.of_forall fun D => by positivity) ?_
    ((tendsto_pow_const_mul_const_pow_of_lt_one (2*k) hq hl).comp ht)
  filter_upwards [ha] with D hD
  simp only [Function.comp_apply, pow_mul]
  have : (D:ℝ) ≤ (a D:ℝ)^2 := by exact_mod_cast hD
  gcongr


/-- A clear straight segment connects its endpoints in any transitive
reachability relation that contains the consecutive good edges. -/
theorem straight {α : Type} (R : α → α → Prop) (refl : ∀ x, R x x)
    (trans : ∀ {x y z}, R x y → R y z → R x z)
    (f : ℕ → α) (ok : ℕ → Prop)
    (step : ∀ i, ok i → ok (i+1) → R (f i) (f (i+1)))
    {a b : ℕ} (hab : a ≤ b) (clear : ∀ i, a ≤ i → i ≤ b → ok i) :
    R (f a) (f b) := by
  induction b, hab using Nat.le_induction with
  | base => exact refl _
  | succ b hb ih =>
    exact trans (ih fun i hi hj => clear i hi (by omega))
      (step b (clear b hb (by omega)) (clear _ (by omega) le_rfl))

/-- Every window ending at t has a clean preceding row and a clean column
back to that row. R may be connectivity of active faces, and f a representative
of each cell. The conclusion covers *every* layer from a fixed root. -/
theorem strip_cover {α : Type} (R : α → α → Prop) (refl : ∀ x, R x x)
    (trans : ∀ {x y z}, R x y → R y z → R x z)
    (symm : ∀ {x y}, R x y → R y x)
    (f : ℕ → ℕ → α) (ok : ℕ → ℕ → Prop) (K d : ℕ) (hk : 0 < K)
    (across : ∀ t j, ok t j → ok t (j+1) → R (f t j) (f t (j+1)))
    (along : ∀ t j, ok t j → ok (t+1) j → R (f t j) (f (t+1) j))
    (start : ∀ j, j < K → ok 0 j)
    (row : ∀ t, K ≤ t → t ≤ d → ∃ s, t-K ≤ s ∧ s < t ∧ ∀ j, j < K → ok s j)
    (col : ∀ t, t ≤ d → ∃ j, j < K ∧ ∀ i, t-K ≤ i → i ≤ t → ok i j) :
    ∀ t, t ≤ d → ∃ j, j < K ∧ ok t j ∧ R (f 0 0) (f t j) := by
  intro t
  induction t using Nat.strong_induction_on with
  | h t ih =>
    intro ht
    by_cases hz : t = 0
    · subst t
      exact ⟨0, hk, start _ hk, refl _⟩
    obtain ⟨s,hs,hs',hrow⟩ : ∃ s, t-K ≤ s ∧ s < t ∧ ∀ j, j < K → ok s j := by
      by_cases h : K ≤ t
      · exact row t h ht
      · exact ⟨0, by omega, by omega, start⟩
    obtain ⟨a,ha,_,har⟩ := ih s hs' (by omega)
    obtain ⟨j,hj,hcol⟩ := col t ht
    have hor (i : ℕ) (hi : i < K) : R (f s 0) (f s i) :=
      straight R refl trans (f s) (ok s) (across s) (Nat.zero_le i)
        (fun b _ hb => hrow b (by omega))
    refine ⟨j,hj,hcol _ (by omega) le_rfl,trans har ?_⟩
    refine trans (symm (hor a ha)) (trans (hor j hj) ?_)
    exact straight R refl trans (fun i => f i j) (fun i => ok i j)
      (fun i => along i j) hs'.le (fun i hi he => hcol _ (hs.trans hi) he)


/-- One replica's share of the probability of closing all faces of S. -/
def closedFactor (β : ℝ) (S : Finset V) (x : Ω) : ℝ :=
  ∏ v ∈ S, Real.exp (X v x - 2*β)

omit [Fintype V] [DecidableEq V] [IsProbabilityMeasure μ] in
theorem closed_single {C β : ℝ} (h : Moment μ X C)
    (hx : ∀ v x, X v x ≤ 2*β) (S : Finset V) :
    (∫ x, closedFactor X β S x ∂μ) ≤ (C * Real.exp (-β))^S.card := by
  have hb (x : Ω) : closedFactor X β S x ≤
      weight X S x * Real.exp (-β)^S.card := by
    unfold closedFactor weight
    rw [← Real.exp_sum, ← Real.exp_nat_mul, ← Real.exp_add, Finset.sum_sub_distrib,
        Finset.sum_const, nsmul_eq_mul]
    apply Real.exp_le_exp.mpr
    have hsum := Finset.sum_le_sum (s := S) (fun v _ => hx v x)
    rw [Finset.sum_const, nsmul_eq_mul] at hsum
    linarith
  calc
    _ ≤ ∫ x, weight X S x * Real.exp (-β)^S.card ∂μ :=
      integral_mono_of_nonneg (ae_of_all _ fun x =>
        Finset.prod_nonneg fun v _ => (Real.exp_pos _).le)
        ((h.finite S).mul_const _) (ae_of_all _ hb)
    _ ≤ _ := by
      rw [integral_mul_const, mul_pow]
      exact mul_le_mul_of_nonneg_right (h.bound S) (by positivity)

omit [Fintype V] [DecidableEq V] in
theorem closed_joint {C β : ℝ} (h : Moment μ X C)
    (hx : ∀ v x, X v x ≤ 2*β) (S : Finset V) :
    (∫ z, closedFactor X β S z.1 * closedFactor X β S z.2 ∂μ.prod μ) ≤
      (C^2 * Real.exp (-(2*β)))^S.card := by
  rw [integral_prod_mul, ← sq, show -(2*β) = (2:ℕ) * (-β) by push_cast; ring,
    Real.exp_nat_mul, ← mul_pow, pow_right_comm]
  have hn : 0 ≤ ∫ x, closedFactor X β S x ∂μ :=
    integral_nonneg fun x => Finset.prod_nonneg fun v _ => (Real.exp_pos _).le
  exact pow_le_pow_left₀ hn (closed_single μ X h hx S) 2

#print axioms QM.rooted_animals_count_bound_gen
#print axioms hot_bound
#print axioms rooted_sum
#print axioms hot_root
#print axioms increment_bound
#print axioms increment_root
#print axioms polynomial_tail
#print axioms straight
#print axioms strip_cover
#print axioms closed_single
#print axioms closed_joint
end YangMills.Pacland.WilsonAnimals
