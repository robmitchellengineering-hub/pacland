import Mathlib.MeasureTheory.Integral.Bochner.Set
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

open MeasureTheory
namespace YangMills.Pacland

variable {X : Type*} [MetricSpace X] [MeasurableSpace X] [BorelSpace X] [CompactSpace X]

/-- Continuous nonnegative convex sequences with nonincreasing means
are nonincreasing at every point of the support. -/
theorem phase_convex (μ : Measure X) [IsFiniteMeasure μ] [μ.IsOpenPosMeasure]
    (f : ℕ → X → ℝ) (hc : ∀ n, Continuous (f n)) (hp : ∀ n x, 0 ≤ f n x)
    (cv : ∀ n x, f (n+1) x - f n x ≤ f (n+2) x - f (n+1) x)
    (avg : ∀ n, (∫ x, f (n+1) x ∂μ) ≤ ∫ x, f n x ∂μ)
    (n : ℕ) (a : X) : f (n+1) a ≤ f n a := by
  by_contra! bad
  let g := fun x => max 0 (f (n+1) x - f n x)
  have cg : Continuous g := continuous_const.max ((hc _).sub (hc _))
  have ig : Integrable g μ := cg.integrable_of_hasCompactSupport (HasCompactSupport.of_compactSpace _)
  have pg : 0 < ∫ x, g x ∂μ :=
    integral_pos_of_integrable_nonneg_nonzero cg ig (fun _ => le_max_left _ _)
      (x := a) (ne_of_gt (lt_max_of_lt_right (sub_pos.mpr bad)))
  have growth (x : X) (k : ℕ) : (k : ℝ) * g x ≤ f (n+k) x := by
    by_cases hs : f (n+1) x ≤ f n x
    · simpa [g, max_eq_left (sub_nonpos.mpr hs)] using hp (n+k) x
    have slope (j : ℕ) : g x ≤ f (n+j+1) x - f (n+j) x := by
      induction j with
      | zero => simp [g, max_eq_right (sub_nonneg.mpr (le_of_not_ge hs))]
      | succ j ih => exact ih.trans (cv (n+j) x)
    induction k with
    | zero => simpa using hp n x
    | succ k ih =>
      rw [Nat.cast_succ, add_mul, one_mul, ← Nat.add_assoc]
      exact (add_le_add ih (slope k)).trans_eq (by ring)
  have upper (k : ℕ) : (∫ x, f (n+k) x ∂μ) ≤ ∫ x, f n x ∂μ := by
    induction k with
    | zero => exact le_rfl
    | succ k ih => exact (avg (n+k)).trans ih
  obtain ⟨k,hk⟩ := exists_nat_gt ((∫ x, f n x ∂μ) / (∫ x, g x ∂μ))
  apply (not_le_of_gt ((div_lt_iff₀ pg).mp hk))
  rw [← integral_const_mul]
  exact (integral_mono (ig.const_mul _) ((hc (n+k)).integrable_of_hasCompactSupport
    (HasCompactSupport.of_compactSpace _)) (fun x => growth x k)).trans (upper k)

theorem phase_drop_transfer (μ : Measure X) [IsFiniteMeasure μ] [μ.IsOpenPosMeasure]
    (D : ℕ → X → ℝ) (q : ℝ) (hq : 0 < q)
    (hc : ∀ n, Continuous (D n)) (hp : ∀ n x, 0 ≤ D n x)
    (sq : ∀ n x, q * (D (n+1) x - q * D n x) ≤ D (n+2) x - q * D (n+1) x)
    (avg : ∀ n, (∫ x, D (n+1) x ∂μ) ≤ q * ∫ x, D n x ∂μ)
    (n : ℕ) (a : X) : D (n+1) a ≤ q * D n a := by
  let f := fun (j : ℕ) (x : X) => D j x / q^j
  have cv (j : ℕ) (x : X) : f (j+1) x - f j x ≤ f (j+2) x - f (j+1) x := by
    unfold f
    rw [pow_succ, pow_add]
    field_simp
    nlinarith [sq j x]
  have mean (j : ℕ) : (∫ x, f (j+1) x ∂μ) ≤ ∫ x, f j x ∂μ := by
    unfold f
    rw [integral_div, integral_div, pow_succ]
    field_simp
    linarith [avg j]
  have h := phase_convex μ f (fun j => (hc j).div_const _)
    (fun j x => div_nonneg (hp j x) (pow_pos hq _).le) cv mean n a
  unfold f at h
  rw [pow_succ] at h
  field_simp at h
  linarith

#print axioms phase_convex
#print axioms phase_drop_transfer
end YangMills.Pacland
