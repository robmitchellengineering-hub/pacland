import Mathlib.Analysis.SpecialFunctions.Trigonometric.Bounds
import Mathlib.Analysis.Real.Pi.Bounds
import Mathlib.MeasureTheory.Integral.Bochner.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring
import Mathlib.Tactic.Positivity

/-! A relative drop estimate from a finite array of spacelike translations.
No uniformity in support radius, lag or adjoint cost is assumed. -/
set_option autoImplicit false
noncomputable section
namespace YangMills.Pacland.Packing
open MeasureTheory Finset

def drop (t : ℝ) := 1 - Real.exp (-t)
def grid {ι : Type} [Fintype ι] (a : ι → ℝ) :=
  ∑ i, ∑ j, Real.cos (a i - a j)

theorem grid_pos {ι : Type} [Fintype ι] (a : ι → ℝ) : 0 ≤ grid a := by
  have h : grid a = (∑ i, Real.cos (a i))^2 + (∑ i, Real.sin (a i))^2 := by
    simp only [grid,Real.cos_sub,sum_add_distrib,sq,sum_mul,mul_sum]
    exact congrArg₂ (· + ·) Finset.sum_comm Finset.sum_comm
  rw [h]
  positivity

theorem grid_low {ι : Type} [Fintype ι] (a : ι → ℝ)
    (h : ∀ i j, |a i - a j| ≤ 1/2) :
    (Fintype.card ι : ℝ)^2 / 2 ≤ grid a := by
  have hc (i j) : (1:ℝ)/2 ≤ Real.cos (a i - a j) := by
    have z := (abs_le.mp (Real.abs_cos_sub_cos_le (a i - a j) 0)).1
    rw [Real.cos_zero,sub_zero] at z
    linarith [h i j]
  have g : (∑ _i : ι, ∑ _j : ι, (1:ℝ)/2) ≤ grid a :=
    sum_le_sum fun i _ => sum_le_sum fun j _ => hc i j
  simp only [sum_const,card_univ,nsmul_eq_mul] at g
  linarith

theorem drop_nonneg {t : ℝ} (ht : 0 ≤ t) : 0 ≤ drop t :=
  sub_nonneg.mpr (Real.exp_le_one_iff.mpr (neg_nonpos.mpr ht))

theorem pulse_cap {t p : ℝ} (ht : 0 ≤ t) (hp : p ≤ t) (hb : p ≤ 1) :
    p ≤ 2 * drop t := by
  have h := mul_le_mul_of_nonneg_right (Real.add_one_le_exp t) (Real.exp_pos (-t)).le
  rw [← Real.exp_add, add_neg_cancel, Real.exp_zero] at h
  have h1 : p * (1+t) ≤ 2 * drop t * (1+t) := by
    unfold drop
    nlinarith [mul_le_mul_of_nonneg_right hb ht]
  exact le_of_mul_le_mul_right h1 (by linarith)

theorem weighted_point {t p u z k N : ℝ}
    (ht : 0 ≤ t) (hu : 0 < u) (hu1 : u ≤ 1)
    (hp : 0 ≤ p) (hl : t ≤ 1 → t / Real.pi ≤ p)
    (hz : 0 ≤ z) (hz1 : z ≤ 1)
    (hk : 0 ≤ k) (hkl : t ≤ u → N^2 / 2 ≤ k) :
    drop u * N^2 * (z * drop t) ≤
      N^2 * (z * drop t ^ 2) + 8 * drop u * (p * k) := by
  have hd := drop_nonneg ht
  have hd' := drop_nonneg hu.le
  by_cases h : t ≤ u
  · have hpt : drop t ≤ 4 * p := by
      have a := (div_le_iff₀ Real.pi_pos).mp (hl (h.trans hu1))
      unfold drop
      nlinarith [Real.add_one_le_exp (-t),mul_le_mul_of_nonneg_left Real.pi_lt_four.le hp]
    have h1 := mul_le_mul_of_nonneg_left
      ((mul_le_of_le_one_left hd hz1).trans hpt) (sq_nonneg N)
    have h2 := mul_le_mul_of_nonneg_left (hkl h) hp
    have h3 : N^2 * (z * drop t) ≤ 8 * (p*k) := by linarith
    nlinarith only [mul_le_mul_of_nonneg_left h3 hd',
      show 0 ≤ N^2 * (z * drop t^2) by positivity]
  · have hle : drop u ≤ drop t :=
      sub_le_sub_left (Real.exp_le_exp.mpr (neg_le_neg (le_of_not_ge h))) _
    nlinarith only [mul_le_mul_of_nonneg_right hle
      (show 0 ≤ N^2 * z * drop t by positivity),
      show 0 ≤ 8 * drop u * (p*k) by positivity]

/-- The upper bound uses off-diagonal cancellation in the *sum* of
forward and adjoint measures. No positivity of a single cross term. -/
theorem grid_charge {ι : Type} [Fintype ι] [DecidableEq ι]
    (forward reverse : ι → ι → ℝ) (M : ℝ)
    (zero : ∀ i j, i ≠ j → forward i j + reverse i j = 0)
    (diag : ∀ i, forward i i + reverse i i ≤ 2*M)
    (pos : 0 ≤ ∑ i, ∑ j, reverse i j) :
    (∑ i, ∑ j, forward i j) ≤ (Fintype.card ι : ℝ) * (2*M) := by
  have h (i) : (∑ j, (forward i j + reverse i j)) ≤ 2*M := by
    rw [sum_eq_single_of_mem i (mem_univ i)]
    · exact diag i
    · exact fun j _ ne => zero i j (Ne.symm ne)
  have b := Finset.sum_le_sum (s := Finset.univ) (fun i _ => h i)
  simp only [sum_add_distrib,sum_const,card_univ,nsmul_eq_mul] at b
  linarith

theorem integrate_grid {Ω : Type} [MeasurableSpace Ω] (μ : Measure Ω)
    (E pulse z k : Ω → ℝ) (N u : ℝ) (hu : 0 < u) (hu1 : u ≤ 1)
    (he : ∀ᵐ x ∂μ, 0 ≤ E x)
    (hp : ∀ᵐ x ∂μ, 0 ≤ pulse x ∧ (E x ≤ 1 → E x / Real.pi ≤ pulse x))
    (hz : ∀ᵐ x ∂μ, 0 ≤ z x ∧ z x ≤ 1)
    (hk : ∀ᵐ x ∂μ, 0 ≤ k x ∧ (E x ≤ u → N^2/2 ≤ k x))
    (ha : Integrable (fun x => z x * drop (E x)) μ)
    (hb : Integrable (fun x => z x * drop (E x)^2) μ)
    (hc : Integrable (fun x => pulse x * k x) μ) :
    drop u * N^2 * (∫ x, z x * drop (E x) ∂μ) ≤
      N^2 * (∫ x, z x * drop (E x)^2 ∂μ) +
        8 * drop u * (∫ x, pulse x * k x ∂μ) := by
  rw [← integral_const_mul, ← integral_const_mul, ← integral_const_mul,
    ← integral_add (hb.const_mul _) (hc.const_mul _)]
  apply integral_mono_ae (ha.const_mul _) ((hb.const_mul _).add (hc.const_mul _))
  filter_upwards [he,hp,hz,hk] with x ex px zx kx
  exact weighted_point ex hu hu1 px.1 px.2 zx.1 zx.2 kx.1 kx.2

theorem restricted_contraction {D Dnext Q M N u : ℝ}
    (hu : 0 < u) (hn : 0 < N)
    (est : drop u * N^2 * D ≤ N^2 * (D - Dnext) + 8 * drop u * Q)
    (charge : Q ≤ N * (2*M)) (budget : 32*M ≤ N*D) :
    Dnext ≤ (1 - drop u / 2) * D := by
  have h := mul_le_mul_of_nonneg_left budget hn.le
  have b : 8*Q ≤ N^2*D/2 := by linarith
  apply le_of_mul_le_mul_left _ (sq_pos_of_pos hn)
  nlinarith only [est,mul_le_mul_of_nonneg_left b (drop_nonneg hu.le)]

#print axioms grid_pos
#print axioms grid_low
#print axioms drop_nonneg
#print axioms pulse_cap
#print axioms weighted_point
#print axioms grid_charge
#print axioms integrate_grid
#print axioms restricted_contraction
end YangMills.Pacland.Packing
