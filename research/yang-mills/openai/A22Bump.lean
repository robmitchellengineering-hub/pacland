import PublicGap

/-! A geometric sequence of public separated Wilson tests. The bumps are chosen
before the correlation is supplied. They work for every continuous kernel on
the separated locus and every complex coefficient. -/
set_option autoImplicit false
noncomputable section
namespace YangMills.Pacland
open MeasureTheory Filter Metric Set Function
open scoped Topology ContDiff
variable {n : ℕ}

theorem separated_points (x : Points n) (hx : x ∈ WilsonFamily.separated n) :
    ∃ b : ℕ → WilsonFamily.SeparatedTest n,
    ∀ (K : Points n → ℂ), ContinuousOn K (WilsonFamily.separated n) →
    ∀ c : ℂ, Tendsto (fun j => ∫ y, (c • b j) y * K y) atTop (𝓝 (c * K x)) := by
  let U := WilsonFamily.separated n
  obtain ⟨r, hr, hu⟩ := Metric.mem_nhds_iff.mp (U.isOpen.mem_nhds hx)
  let R := fun j : ℕ => r / ((j : ℝ) + 2)
  have hp (j : ℕ) : 0 < R j := by unfold R; positivity
  have hs (j : ℕ) : R j < r := by
    unfold R
    rw [div_lt_iff₀ (by positivity)]
    nlinarith [Nat.cast_nonneg (α := ℝ) j]
  have ht : Tendsto R atTop (𝓝 0) :=
    tendsto_const_nhds.div_atTop (tendsto_atTop_add_const_right _ _ tendsto_natCast_atTop_atTop)
  let B := fun j : ℕ => (⟨R j / 2, R j, half_pos (hp j), half_lt_self (hp j)⟩ : ContDiffBump x)
  let v := fun j => (B j).normed volume
  let f := fun j y => (v j y : ℂ)
  have hts (j : ℕ) : tsupport (f j) = closedBall x (R j) := by
    have he : support (f j) = support (v j) := by ext y; simp [f]
    rw [tsupport, he, ← tsupport]
    exact (B j).tsupport_normed_eq
  let b : ℕ → WilsonFamily.SeparatedTest n := fun j =>
    ⟨f j, Complex.ofRealCLM.contDiff.comp (B j).contDiff_normed,
      (show IsCompact (tsupport (f j)) by rw [hts]; exact isCompact_closedBall _ _),
      fun y hy => hu (closedBall_subset_ball (hs j) ((hts j) ▸ hy))⟩
  refine ⟨b, fun K hk c => ?_⟩
  have hc : ContinuousAt K x := (hk x hx).continuousAt (U.isOpen.mem_nhds hx)
  have hi (j : ℕ) : Integrable (fun y => b j y * K y) := by
    refine Continuous.integrable_of_hasCompactSupport ?_ ((b j).hasCompactSupport.mul_right)
    refine continuous_iff_continuousAt.mpr fun y => ?_
    by_cases hy : y ∈ U
    · exact (b j).continuous.continuousAt.mul ((hk y hy).continuousAt (U.isOpen.mem_nhds hy))
    have ho : ∀ᶠ z in 𝓝 y, z ∉ tsupport (b j) :=
      (isClosed_tsupport _).isOpen_compl.mem_nhds
        (show y ∈ (tsupport (b j))ᶜ from fun h => hy ((b j).tsupport_subset h))
    refine continuousAt_const.congr (?_ : (fun _ => (0 : ℂ)) =ᶠ[𝓝 y] fun z => b j z * K z)
    filter_upwards [ho] with z hz
    rw [show b j z = 0 from notMem_support.mp (fun h => hz (subset_closure h)), zero_mul]
  have hl : Tendsto (fun j => ∫ y, b j y * K y) atTop (𝓝 (K x)) := by
    refine Metric.tendsto_nhds.mpr fun ε he => ?_
    obtain ⟨δ, hd, hδ⟩ := Metric.continuousAt_iff.mp hc (ε/2) (half_pos he)
    filter_upwards [ht.eventually (gt_mem_nhds hd)] with j hj
    have hv : Integrable (v j) := (B j).integrable_normed
    have hone : ∫ y, v j y = 1 := (B j).integral_normed
    rw [dist_eq_norm]
    calc
      _ = ‖∫ y, (b j y * K y - v j y • K x)‖ := by
        rw [integral_sub (hi j) (hv.smul_const _), integral_smul_const, hone, one_smul]
      _ ≤ ∫ y, ‖b j y * K y - v j y • K x‖ := norm_integral_le_integral_norm _
      _ ≤ ∫ y, v j y * (ε/2) := by
        apply integral_mono ((hi j).sub (hv.smul_const _)).norm (hv.mul_const _)
        intro y
        change ‖(v j y : ℂ) * K y - v j y • K x‖ ≤ v j y * (ε/2)
        rw [← Complex.real_smul, ← smul_sub, norm_smul, Real.norm_eq_abs,
          abs_of_nonneg (show 0 ≤ v j y from (B j).nonneg_normed _)]
        by_cases hz : v j y = 0
        · rw [hz, zero_mul, zero_mul]
        have hy : y ∈ ball x (R j) := ((B j).support_normed_eq (μ := volume)) ▸
          (show y ∈ support ((B j).normed volume) from hz)
        exact mul_le_mul_of_nonneg_left (by rw [← dist_eq_norm]; exact (hδ ((mem_ball.mp hy).trans hj)).le)
          ((B j).nonneg_normed _)
      _ < ε := by rw [integral_mul_const, hone, one_mul]; exact half_lt_self he
  apply (hl.const_mul c).congr
  intro j
  rw [← integral_const_mul]
  exact integral_congr_ae (Eventually.of_forall fun y => (mul_assoc c (b j y) (K y)).symm)

/-- A single actual Term at each index. Its coefficient is inside the test. -/
theorem point_terms {g : GaugeGroup} {C : WilsonFamily g} (T : Hierarchy C)
    (x : Points n) (hx : x ∈ WilsonFamily.separated n)
    (v : Fin n → C.Token) (c : ℂ)
    (hk : ContinuousOn (T.correlation none (T.project ∘ v)) (WilsonFamily.separated n)) :
    ∃ b : ℕ → WilsonFamily.SeparatedTest n,
      Tendsto (fun j => averaged T [⟨n, v, c • b j⟩]) atTop
        (𝓝 ((c * T.correlation none (T.project ∘ v) x).re)) := by
  obtain ⟨b, hb⟩ := separated_points x hx
  refine ⟨b, ?_⟩
  simpa only [averaged, List.map_cons, List.map_nil, List.sum_cons, List.sum_nil,
    add_zero, Function.comp_def] using
    (Complex.continuous_re.tendsto _).comp (hb _ hk c)

#print axioms point_terms
#print axioms separated_points
end YangMills.Pacland
