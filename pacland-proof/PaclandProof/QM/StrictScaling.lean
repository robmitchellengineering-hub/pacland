import PaclandProof.QM.BesselIntegral
import PaclandProof.QM.PhaseGap

/-!
# Two choices of spacing for the same Bessel mode

The statements here use the first cosine coefficient of the normalized
circle kernel. The Wilson application requires a separate comparison with
the full return differences. The numerical lower envelope and the actual
coefficient have different scaling limits.
-/

noncomputable section
open Real Filter Topology MeasureTheory
namespace QM.StrictScaling

/-- The torus form hypothesis fails at the zero vector for every kernel. -/
theorem no_unscaled_form_bound (K : ∀ m : ℕ, Fin m → Fin m → ℝ)
    (g : ℕ → ℝ) (hu : ∃ c : ℝ, 0 < c ∧ ∀ V : ℕ, 0 < V → c ≤ g V) :
    ¬ ∀ (V : ℕ) (f : ℕ → ℝ), g V ≤
        ∑ i : Fin V, ∑ j : Fin V, f i * K V i j * f j := by
  obtain ⟨c, hc, h⟩ := hu
  intro lower
  have h0 := lower 1 (fun _ => 0)
  simp only [zero_mul, Finset.sum_const_zero] at h0
  exact (not_le.mpr hc) ((h 1 one_pos).trans h0)

/-- An integration by parts and sin² θ ≤ 2(1 − cos θ) give the lower barrier. -/
theorem ratio_barrier {x : ℝ} (hx : 0 < x) :
    (2*x + 1) * besselI 1 x ≤ 2*x * besselI 0 x := by
  let w (t : ℝ) := Real.exp (x * Real.cos t)
  have hw : Continuous w := by unfold w; fun_prop
  have hc : Continuous (fun t => w t * Real.cos t) := hw.mul continuous_cos
  have hc' : (∫ t in (0 : ℝ)..π, Real.cos t * w t) = π * besselI 1 x := by
    simp_rw [mul_comm (Real.cos _) (w _)]
    exact integral_exp_cos_mul_cos_eq_besselI1 x
  have line : (∫ t in (0 : ℝ)..π, (Real.sin t)^2 * w t) ≤
      ∫ t in (0 : ℝ)..π, 2 * (w t - w t * Real.cos t) := by
    apply intervalIntegral.integral_mono_on Real.pi_pos.le
      (((continuous_sin.pow 2).mul hw).intervalIntegrable _ _)
      ((continuous_const.mul (hw.sub hc)).intervalIntegrable _ _)
    intro t _
    have h : (Real.sin t)^2 ≤ 2 * (1 - Real.cos t) := by
      nlinarith [Real.sin_sq_add_cos_sq t, sq_nonneg (1 - Real.cos t)]
    have h' := mul_le_mul_of_nonneg_right h (show 0 ≤ w t from (Real.exp_pos _).le)
    change Real.sin t ^ 2 * w t ≤ 2 * (w t - w t * Real.cos t)
    linarith
  have he : (∫ t in (0 : ℝ)..π, w t) = π * besselI 0 x :=
    integral_exp_cos_eq_besselI0 x
  have he' : (∫ t in (0 : ℝ)..π, w t * Real.cos t) = π * besselI 1 x :=
    integral_exp_cos_mul_cos_eq_besselI1 x
  have hi : (∫ t in (0 : ℝ)..π, (Real.sin t)^2 * w t) =
      (1/x) * (∫ t in (0 : ℝ)..π, Real.cos t * w t) := integral_sin_sq_exp_cos hx.ne'
  rw [hi, hc', intervalIntegral.integral_const_mul, intervalIntegral.integral_sub
    (hw.intervalIntegrable _ _) (hc.intervalIntegrable _ _), he, he'] at line
  field_simp at line
  linarith

/-- Polynomial rather than exponentially small loss at one step. -/
theorem polynomial_loss {β : ℝ} (hb : 0 < β) :
    1 / (4*β + 1) ≤ heatKernelMassGap β := by
  have hx : 0 < 2*β := by positivity
  have h0 : 0 < besselI 0 (2*β) := besselI_pos hx
  unfold heatKernelMassGap
  have hr : (4*β+1) * (besselI 1 (2*β) / besselI 0 (2*β)) ≤ 4*β := by
    rw [← mul_div_assoc, div_le_iff₀ h0]
    linarith [ratio_barrier hx]
  rw [div_le_iff₀ (show 0 < 4*β + 1 by positivity)]
  linarith

private def barrier (x : ℝ) :=
  x^2 * besselI 1 x - (x^2 - x/2 - 3) * besselI 0 x

private theorem barrier_deriv {x : ℝ} (hx : 0 < x) :
    HasDerivAt barrier ((x^2 - 2*x + 1/2) * besselI 0 x +
      (-x^2 + 3*x/2 + 3) * besselI 1 x) x := by
  have id' : HasDerivAt (fun t : ℝ => t) 1 x := hasDerivAt_id x
  have h := ((id'.pow 2).mul (besselI1_hasDerivAt x hx.ne')).sub
    ((((id'.pow 2).sub (id'.div_const 2)).sub_const 3).mul (besselI0_hasDerivAt x))
  unfold barrier
  convert h using 1
  simp only [Pi.pow_apply, Pi.sub_apply]
  field_simp
  ring

/-- The derivative has the sign of a sum of two positive terms. -/
private theorem barrier_nonneg {x : ℝ} (hx : 2 ≤ x) : 0 ≤ barrier x := by
  have mono : MonotoneOn barrier (Set.Ici (2 : ℝ)) := by
    apply monotoneOn_of_deriv_nonneg (convex_Ici _)
    · intro t ht
      exact (barrier_deriv (show 0 < t by linarith [Set.mem_Ici.mp ht])).continuousAt.continuousWithinAt
    · intro t ht
      rw [interior_Ici] at ht
      have h2 := Set.mem_Ioi.mp ht
      exact (barrier_deriv (show 0 < t by linarith)).differentiableAt.differentiableWithinAt
    · intro t ht
      rw [interior_Ici] at ht
      have h2 := Set.mem_Ioi.mp ht
      have hp : 0 < t := by linarith
      rw [(barrier_deriv hp).deriv]
      have hA : 0 ≤ t^2 - 2*t + 1/2 := by nlinarith
      have p := mul_nonneg hA (sub_nonneg.mpr (ratio_barrier hp))
      have r := mul_nonneg (show 0 ≤ 5*t + 1/2 by linarith)
        (besselI_nonneg (n := 1) hp.le)
      apply le_of_mul_le_mul_left _ (show 0 < 2*t by positivity)
      linarith
  have b : 0 ≤ barrier 2 := by
    unfold barrier
    norm_num
    nlinarith [besselI_nonneg (n := 1) (show (0 : ℝ) ≤ 2 by norm_num)]
  exact b.trans (mono (Set.mem_Ici.mpr le_rfl) hx hx)


/-- Explicit finite-coupling error bars for the bare scale. -/
theorem quarter_bounds {β : ℝ} (hb : 1 ≤ β) :
    1/4 - 1/β ≤ β * heatKernelMassGap β ∧ β * heatKernelMassGap β ≤ 1/4 + 1/β := by
  have hp : 0 < β := by linarith
  have low := (div_le_iff₀ (show 0 < 4*β + 1 by positivity)).mp (polynomial_loss hp)
  have ub : heatKernelMassGap β ≤ 1 / (2*β) := bessel_activity_le_one_div_beta (by positivity)
  have hu := ub.trans (one_div_le_one_div_of_le hp (show β ≤ 2*β by linarith))
  constructor
  · linarith [one_div_pos.mpr hp]
  · have h0 : 0 < besselI 0 (2*β) := besselI_pos (by positivity)
    have h := barrier_nonneg (show 2 ≤ 2*β by linarith)
    unfold barrier at h
    have hr : 4*β^2 * heatKernelMassGap β ≤ β+3 := by
      unfold heatKernelMassGap
      rw [mul_sub, mul_one, ← mul_div_assoc, sub_le_comm, le_div_iff₀ h0]
      linarith
    apply le_of_mul_le_mul_left _ hp
    simp only [mul_add, mul_one_div, div_self hp.ne']
    linarith

/-- Sharp bare-scale limit for the circle mode. -/
theorem physical_mass_tendsto_sharp :
    Tendsto (fun β : ℝ => β * heatKernelMassGap β) atTop (𝓝 (1/4 : ℝ)) := by
  have h : Tendsto (fun x : ℝ => 1 / x) atTop (𝓝 0) := tendsto_const_nhds.div_atTop tendsto_id
  have hl := (tendsto_const_nhds (x := (1/4 : ℝ))).sub h
  have hu := (tendsto_const_nhds (x := (1/4 : ℝ))).add h
  rw [sub_zero] at hl
  rw [add_zero] at hu
  exact tendsto_of_tendsto_of_tendsto_of_le_of_le' hl hu
    ((eventually_ge_atTop 1).mono fun _ hb => (quarter_bounds hb).1)
    ((eventually_ge_atTop 1).mono fun _ hb => (quarter_bounds hb).2)

/-- The SU(2) running factor used in the existing comparison. -/
def spacing (β : ℝ) := Real.exp (-(12 * Real.pi ^ 2 / 11) * β)

def amplitude : ℝ := 1/2 - 1/Real.pi

theorem amplitude_pos : 0 < amplitude := by
  unfold amplitude
  rw [sub_pos]
  exact one_div_lt_one_div_of_lt (by norm_num) (by linarith [Real.pi_gt_three])

/-- Lower control of the per-step decay rate suffices, with overshoot allowed. -/
theorem scaled_power {r A a τ : ℝ} {m : ℕ} (hr : 0 ≤ r) (hA : 0 < A)
    (ht : 0 < τ) (hclock : τ ≤ (m : ℝ) * a) (hstep : r ≤ Real.exp (-(A*a))) :
    r^m ≤ Real.exp (-(A*τ)) ∧ Real.exp (-(A*τ)) < 1 := by
  constructor
  · apply (pow_le_pow_left₀ hr hstep m).trans
    rw [← Real.exp_nat_mul, Real.exp_le_exp]
    linarith [mul_le_mul_of_nonneg_left hclock hA.le]
  · exact Real.exp_lt_one_iff.mpr (neg_neg_of_pos (mul_pos hA ht))

/-- A common fixed-time contraction for this coefficient, for all positive β. -/
theorem single_mode_strict {β τ : ℝ} {m : ℕ} (hb : 0 < β) (ht : 0 < τ)
    (hclock : τ ≤ (m : ℝ) * spacing β) :
    (besselI 1 (2 * β) / besselI 0 (2 * β)) ^ m ≤ Real.exp (-(amplitude*τ)) ∧
      Real.exp (-(amplitude*τ)) < 1 := by
  have h : 0 ≤ 2 * β := by positivity
  exact scaled_power (div_nonneg (besselI_nonneg h) (besselI_nonneg h))
    amplitude_pos ht hclock (single_plaquette_radius_bound β hb)

/-- At running spacing the same coefficient has an unbounded rescaled loss.
This rules out inferring a finite mass for this particular mode on that clock. -/
theorem running_loss_lower {β : ℝ} (hb : 1 ≤ β) :
    β ≤ heatKernelMassGap β / spacing β := by
  have hp : 0 < β := by linarith
  have hc : 4 ≤ 12 * Real.pi ^ 2 / 11 := by nlinarith [Real.pi_gt_three]
  have h : (4*β+1)*β ≤ Real.exp (12 * Real.pi ^ 2 / 11 * β) := by
    calc
      _ ≤ (2*β+1)*(2*β+1) := by nlinarith
      _ ≤ Real.exp (2*β) * Real.exp (2*β) := by
        have hl := Real.add_one_le_exp (2*β)
        exact mul_self_le_mul_self (by positivity) hl
      _ ≤ _ := by
        rw [← Real.exp_add, Real.exp_le_exp]
        linarith [mul_le_mul_of_nonneg_right hc hp.le]
  unfold spacing
  rw [neg_mul, Real.exp_neg, div_inv_eq_mul]
  apply le_trans _ (mul_le_mul_of_nonneg_right (polynomial_loss hp) (Real.exp_pos _).le)
  rw [one_div, ← div_eq_inv_mul, le_div_iff₀ (by positivity : 0 < 4*β+1)]
  linarith

theorem running_loss_tendsto :
    Tendsto (fun β => heatKernelMassGap β / spacing β) atTop atTop :=
  tendsto_atTop_mono' atTop ((eventually_ge_atTop 1).mono fun _ h => running_loss_lower h)
    tendsto_id

end QM.StrictScaling
