import Mathlib.Analysis.SpecificLimits.Basic
import Mathlib.Tactic.Linarith
import Mathlib.Tactic.Ring

namespace YangMills.Pacland.Wrap

theorem ramp {x : ℝ} (hx : 1 ≤ x) (k : ℕ) :
    (k:ℝ)*(x-1) ≤ x^k - 1 := by
  induction k with
  | zero => simp
  | succ k ih =>
    rw [pow_succ, Nat.cast_succ]
    nlinarith [one_le_pow₀ hx (n := k)]

-- Leave k physical shifts between the last tested norm and the opposite seam.
theorem wrap_cost {x : ℝ} (hx : 1 ≤ x) (n k : ℕ) :
    (k:ℝ)^2 * (x^(2*n) * (1-x)^2) ≤ x^(2*(n+k)) := by
  have a := ramp hx k
  have hp : 0 ≤ (k:ℝ)*(x-1) := mul_nonneg (by positivity) (by linarith)
  have h := pow_le_pow_left₀ hp (show (k:ℝ)*(x-1) ≤ x^k by linarith) 2
  have hx0 : 0 ≤ x := by linarith
  rw [Nat.mul_add, pow_add, Nat.mul_comm 2 k, pow_mul x k 2]
  convert mul_le_mul_of_nonneg_left h (pow_nonneg hx0 (2*n)) using 1
  ring

-- Only x>1 can penalize the far end, and x=1 is killed exactly.
theorem penalty {x q : ℝ} (hx : 1 ≤ x) (hq : 0 ≤ q) (n k : ℕ) :
    (k:ℝ)^2 * (x^(2*n)*(1-x)^2*(x^2-q)) ≤ x^(2*(n+1+k)) := by
  calc
    _ ≤ (k:ℝ)^2 * (x^(2*n)*(1-x)^2*x^2) := by
      have hx0 : 0 ≤ x := by linarith
      gcongr
      exact sub_le_self _ hq
    _ = (k:ℝ)^2 * (x^(2*(n+1))*(1-x)^2) := by
      rw [Nat.mul_add, Nat.mul_one, pow_add]; ring
    _ ≤ _ := wrap_cost hx _ _

#print axioms ramp
#print axioms wrap_cost
#print axioms penalty
end YangMills.Pacland.Wrap

namespace YangMills.Pacland.Wrap
open Finset
theorem split_bound {ι : Type} (s : Finset ι) (x w : ι → ℝ)
    (hx : ∀ i ∈ s, 0 ≤ x i) (hw : ∀ i ∈ s, 0 ≤ w i)
    {q : ℝ} (hq : 0 ≤ q) (n k : ℕ) :
    (k:ℝ)^2 * (∑ i ∈ s, w i * (x i^(2*n)*(1-x i)^2*(x i^2-q))) ≤
      (k:ℝ)^2 * (∑ i ∈ s, if x i ≤ 1 ∧ q < x i^2 then
        w i * (x i^(2*n)*(1-x i)^2*(x i^2-q)) else 0) +
      ∑ i ∈ s, w i * x i^(2*(n+1+k)) := by
  rw [Finset.mul_sum, Finset.mul_sum, ← Finset.sum_add_distrib]
  refine Finset.sum_le_sum fun i hi => ?_
  have hp := hx i hi
  have hwi := hw i hi
  split
  · exact le_add_of_nonneg_right (by positivity)
  · rename_i e
    rw [mul_zero, zero_add]
    by_cases h : x i ≤ 1
    · have t : x i ^ 2 ≤ q := le_of_not_gt (fun ht => e ⟨h,ht⟩)
      exact le_trans (mul_nonpos_of_nonneg_of_nonpos (sq_nonneg _)
        (mul_nonpos_of_nonneg_of_nonpos hwi
          (mul_nonpos_of_nonneg_of_nonpos (by positivity) (sub_nonpos.mpr t)))) (by positivity)
    · rw [mul_left_comm]
      exact mul_le_mul_of_nonneg_left (penalty (le_of_not_ge h) hq n k) hwi
#print axioms split_bound
end YangMills.Pacland.Wrap

namespace YangMills.Pacland.Wrap
open Finset

-- Uniform in the tested lag, with no count of eigenvalues.
theorem band {ι : Type} (s : Finset ι) (x w : ι → ℝ)
    (hx : ∀ i ∈ s, 0 ≤ x i) (hw : ∀ i ∈ s, 0 ≤ w i)
    {q δ : ℝ} (hq : 0 ≤ q) (hd : 0 ≤ δ) (n k : ℕ) :
    (k:ℝ)^2 * (∑ i ∈ s, w i * (x i^(2*n)*(1-x i)^2*(x i^2-q))) ≤
      (k:ℝ)^2 * (δ * ∑ i ∈ s, w i +
        ∑ i ∈ s, if x i < 1-δ ∧ q+δ < x i^2 then w i else 0) +
      ∑ i ∈ s, w i * x i^(2*(n+1+k)) := by
  refine (split_bound s x w hx hw hq n k).trans ?_
  refine add_le_add ?_ le_rfl
  apply mul_le_mul_of_nonneg_left _ (sq_nonneg _)
  rw [Finset.mul_sum, ← Finset.sum_add_distrib]
  apply Finset.sum_le_sum
  intro i hi
  have hp := hx i hi
  have hwi := hw i hi
  split
  · rename_i he
    have h0 := he.1
    have h1 : 0 ≤ 1-x i := by linarith
    have h2 : 0 ≤ x i^2-q := by linarith [he.2]
    have h3 : x i^2-q ≤ 1 := by nlinarith
    have h4 := pow_le_one₀ hp h0 (n := 2*n)
    have h5 : (1-x i)^2 ≤ 1-x i := by nlinarith
    have h6 : (1-x i)^2 ≤ 1 := by linarith
    have h7 : x i^(2*n)*(1-x i)^2 ≤ (1-x i)^2 :=
      mul_le_of_le_one_left (sq_nonneg _) h4
    have h8 : x i^(2*n)*(1-x i)^2*(x i^2-q) ≤ (1-x i)^2 :=
      (mul_le_of_le_one_right (by positivity) h3).trans h7
    split
    · exact (mul_le_of_le_one_right hwi (h8.trans h6)).trans
        (le_add_of_nonneg_left (mul_nonneg hd hwi))
    · rename_i hbad
      rw [add_zero,mul_comm δ]
      apply mul_le_mul_of_nonneg_left _ hwi
      by_cases hh : x i < 1-δ
      · have hl : x i^2 ≤ q+δ := le_of_not_gt fun ht => hbad ⟨hh,ht⟩
        exact (mul_le_of_le_one_left h2 (h7.trans h6)).trans (by linarith)
      · exact h8.trans (by linarith)
  · split <;> positivity

#print axioms band
end YangMills.Pacland.Wrap

namespace YangMills.Pacland.Wrap
-- A real polynomial y in translations will be evaluated at the atom x.
theorem filter_cost {x c r : ℝ} (m : ℕ) (y : ℝ) (h : |x-c| ≤ r) :
    1 ≤ 2*((1-(x-c)^m*y)^2 + (r^m*y)^2) := by
  have p := pow_le_pow_left₀ (abs_nonneg _) h m
  have b := pow_le_pow_left₀ (by positivity : 0 ≤ |x-c|^m) p 2
  rw [← abs_pow, sq_abs] at b
  have t := mul_le_mul_of_nonneg_right b (sq_nonneg y)
  linarith [sq_nonneg (1-2*(x-c)^m*y)]
#print axioms filter_cost
end YangMills.Pacland.Wrap

namespace YangMills.Pacland.Wrap
open Finset
theorem filtered {ι : Type} (s : Finset ι) (x w y : ι → ℝ)
    (hx : ∀ i ∈ s, 0 ≤ x i) (hw : ∀ i ∈ s, 0 ≤ w i)
    {q δ c r : ℝ} (hq : 0 ≤ q) (hd : 0 ≤ δ) (n k m : ℕ)
    (cover : ∀ t : ℝ, 0 ≤ t → t < 1-δ → q+δ < t^2 → |t-c| ≤ r) :
    (k:ℝ)^2 * (∑ i ∈ s, w i * (x i^(2*n)*(1-x i)^2*(x i^2-q))) ≤
      (k:ℝ)^2 * (δ * ∑ i ∈ s, w i +
        2 * ∑ i ∈ s, w i * ((1-(x i-c)^m*y i)^2 + (r^m*y i)^2)) +
      ∑ i ∈ s, w i * x i^(2*(n+1+k)) := by
  refine (band s x w hx hw hq hd n k).trans (add_le_add ?_ le_rfl)
  refine mul_le_mul_of_nonneg_left (add_le_add le_rfl ?_) (sq_nonneg _)
  rw [Finset.mul_sum]
  apply Finset.sum_le_sum
  intro i hi
  have hwi := hw i hi
  split
  · rename_i h
    have t := filter_cost m (y i) (cover (x i) (hx i hi) h.1 h.2)
    rw [mul_left_comm]
    exact le_mul_of_one_le_right hwi t
  · positivity
#print axioms filtered
end YangMills.Pacland.Wrap
