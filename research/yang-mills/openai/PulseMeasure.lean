import PulsePacking
import Mathlib.MeasureTheory.Integral.Bochner.Set
import Mathlib.Tactic.FunProp

/-! Forward measure and adjoint measure are distinct. All cross cancellation
is for their sum, as in EveryPhase.two_average. -/
set_option autoImplicit false
noncomputable section
namespace YangMills.Pacland.Packing
open MeasureTheory Finset Filter

variable {Ω ι : Type} [MeasurableSpace Ω]
    (μ ν : Measure Ω) [IsFiniteMeasure μ] [IsFiniteMeasure ν]
    (E p : Ω → ℝ) (a : Ω → ι → ℝ)

def D (n : ℕ) := ∫ x, (Real.exp (-E x))^n * drop (E x) ∂μ
def entry (i j : ι) := ∫ x, p x * Real.cos (a x i - a x j) ∂μ

structure Conditions : Prop where
  energy : Measurable E
  pulse : Measurable p
  angle : ∀ i, Measurable (fun x => a x i)
  bounds : ∀ᵐ x ∂μ, 0 ≤ E x ∧ 0 ≤ p x ∧ p x ≤ 1 ∧ p x ≤ E x ∧
    (E x ≤ 1 → E x / Real.pi ≤ p x)

theorem drop_int (h : Conditions μ E p a) (n k : ℕ) :
    Integrable (fun x => Real.exp (-E x)^n * drop (E x)^k) μ := by
  have he := h.energy
  refine (integrable_const (μ := μ) (1:ℝ)).mono' ?_ ?_
  · unfold drop
    fun_prop
  filter_upwards [h.bounds] with x hx
  have ht := hx.1
  have h₀ := drop_nonneg ht
  have h₁ : drop (E x) ≤ 1 := sub_le_self _ (Real.exp_pos _).le
  rw [Real.norm_eq_abs,abs_of_nonneg (by positivity)]
  exact (mul_le_of_le_one_left (by positivity)
    (pow_le_one₀ (Real.exp_pos _).le (Real.exp_le_one_iff.mpr (neg_nonpos.mpr ht)))).trans
    (pow_le_one₀ h₀ h₁)

theorem drop_int_one (h : Conditions μ E p a) (n : ℕ) :
    Integrable (fun x => Real.exp (-E x)^n * drop (E x)) μ := by
  simpa only [pow_one] using drop_int μ E p a h n 1

theorem diff_D (h : Conditions μ E p a) (n : ℕ) :
    D μ E n - D μ E (n+1) =
      ∫ x, Real.exp (-E x)^n * drop (E x)^2 ∂μ := by
  unfold D
  rw [← integral_sub (drop_int_one μ E p a h n) (drop_int_one μ E p a h (n+1))]
  refine integral_congr_ae (ae_of_all _ fun x => ?_)
  unfold drop
  ring

theorem entry_int (h : Conditions μ E p a) (i j : ι) :
    Integrable (fun x => p x * Real.cos (a x i - a x j)) μ := by
  have ha := h.angle
  have hp := h.pulse
  refine (integrable_const (μ := μ) (1:ℝ)).mono' ?_ ?_
  · exact (hp.mul (Real.continuous_cos.measurable.comp
      ((ha i).sub (ha j)))).aestronglyMeasurable
  filter_upwards [h.bounds] with x hx
  rw [Real.norm_eq_abs,abs_mul,abs_of_nonneg hx.2.1]
  exact (mul_le_of_le_one_left (abs_nonneg _) hx.2.2.1).trans (Real.abs_cos_le_one _)

theorem grid_integral [Fintype ι] (h : Conditions μ E p a) :
    Integrable (fun x => p x * grid (a x)) μ ∧
    (∫ x, p x * grid (a x) ∂μ) = ∑ i, ∑ j, entry μ p a i j := by
  have row (i : ι) : Integrable (fun x => ∑ j, p x * Real.cos (a x i - a x j)) μ :=
    integrable_finsetSum _ fun j _ => entry_int μ E p a h i j
  simp only [grid,mul_sum]
  refine ⟨integrable_finsetSum _ (fun i _ => row i),?_⟩
  rw [integral_finsetSum _ (fun i _ => row i)]
  refine sum_congr rfl fun i _ => ?_
  exact integral_finsetSum _ (fun j _ => entry_int μ E p a h i j)

theorem diag_cap (h : Conditions μ E p a) (i : ι) : entry μ p a i i ≤ 2 * D μ E 0 := by
  unfold entry D
  rw [← integral_const_mul]
  apply integral_mono_ae (entry_int μ E p a h i i) ((drop_int_one μ E p a h 0).const_mul _)
  filter_upwards [h.bounds] with x hx
  simp only [sub_self,Real.cos_zero,mul_one,pow_zero,one_mul]
  exact pulse_cap hx.1 hx.2.2.2.1 hx.2.2.1

variable [Fintype ι]

theorem packed (h : Conditions μ E p a) (h' : Conditions ν E p a)
    (zero : ∀ i j, i ≠ j → entry μ p a i j + entry ν p a i j = 0)
    (n : ℕ) (u : ℝ) (hu : 0 < u) (hu1 : u ≤ 1)
    (small : ∀ᵐ x ∂μ, E x ≤ u → ∀ i j, |a x i - a x j| ≤ 1/2) :
    drop u * (Fintype.card ι : ℝ)^2 * D μ E n ≤
      (Fintype.card ι : ℝ)^2 * (D μ E n - D μ E (n+1)) +
        8 * drop u * ((Fintype.card ι : ℝ) * (2 * (D μ E 0 + D ν E 0))) := by
  classical
  have pos : 0 ≤ ∑ i, ∑ j, entry ν p a i j := by
    rw [← (grid_integral ν E p a h').2]
    apply integral_nonneg_of_ae
    filter_upwards [h'.bounds] with x hx
    exact mul_nonneg hx.2.1 (grid_pos _)
  have cap := grid_charge (entry μ p a) (entry ν p a) (D μ E 0 + D ν E 0)
    zero (fun i => by linarith [diag_cap μ E p a h i,diag_cap ν E p a h' i]) pos
  rw [← (grid_integral μ E p a h).2] at cap
  rw [diff_D μ E p a h n]
  refine le_trans ?_ (add_le_add le_rfl (mul_le_mul_of_nonneg_left cap
    (mul_nonneg (by norm_num) (drop_nonneg hu.le))))
  refine integrate_grid μ E p (fun x => Real.exp (-E x)^n) (fun x => grid (a x))
    _ u hu hu1 ?_ ?_ ?_ ?_ (drop_int_one μ E p a h n)
    (drop_int μ E p a h n 2) (grid_integral μ E p a h).1
  · exact h.bounds.mono fun _ hx => hx.1
  · exact h.bounds.mono fun _ hx => ⟨hx.2.1,hx.2.2.2.2⟩
  · filter_upwards [h.bounds] with x hx
    exact ⟨by positivity,pow_le_one₀ (Real.exp_pos _).le
      (Real.exp_le_one_iff.mpr (neg_nonpos.mpr hx.1))⟩
  · exact small.mono fun x hx => ⟨grid_pos _,fun hE => grid_low _ (hx hE)⟩

theorem packed_contraction (h : Conditions μ E p a) (h' : Conditions ν E p a)
    (zero : ∀ i j, i ≠ j → entry μ p a i j + entry ν p a i j = 0)
    (n : ℕ) (u : ℝ) (hu : 0 < u) (hu1 : u ≤ 1)
    (small : ∀ᵐ x ∂μ, E x ≤ u → ∀ i j, |a x i - a x j| ≤ 1/2)
    (hn : 0 < (Fintype.card ι : ℝ))
    (budget : 32 * (D μ E 0 + D ν E 0) ≤ (Fintype.card ι : ℝ) * D μ E n) :
    D μ E (n+1) ≤ (1 - drop u / 2) * D μ E n :=
  restricted_contraction hu hn (packed μ ν E p a h h' zero n u hu hu1 small) le_rfl budget

#print axioms packed
#print axioms packed_contraction
end YangMills.Pacland.Packing
