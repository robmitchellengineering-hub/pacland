import Mathlib

/-! Grid diameter bound (the counting half of the GLN discrete grid covering):
if two vectors differ by < h in every coordinate, their Euclidean (L2) diameter
is ≤ √d·h. With the grid spacing h = ρ/d this gives √d·h ≤ ρ, i.e. a whole
floor-code fibre fits inside one ρ-ball. -/
open scoped BigOperators
namespace YangMills.Pacland.WilsonAnimals

theorem sqrt_sum_sq_le_sqrt_mul {d : ℕ} (u v : Fin d → ℝ) (h : ℝ) (hh : 0 ≤ h) :
    (∀ i, |u i - v i| < h) →
      Real.sqrt (∑ i : Fin d, |u i - v i| ^ 2) ≤ Real.sqrt (d : ℝ) * h := by
  intro hc
  have hsum : (∑ i : Fin d, |u i - v i| ^ 2) ≤ (d : ℝ) * h ^ 2 := by
    have hs : ∀ i, |u i - v i| ^ 2 ≤ h ^ 2 := by
      intro i
      rw [sq_le_sq]
      exact le_of_lt (by simpa [abs_of_nonneg hh] using hc i)
    calc
      (∑ i : Fin d, |u i - v i| ^ 2) ≤ ∑ i : Fin d, h ^ 2 := by
        exact Finset.sum_le_sum (fun i _ => hs i)
      _ = (d : ℝ) * h ^ 2 := by simp
  have hsqrt : Real.sqrt (∑ i : Fin d, |u i - v i| ^ 2) ≤
      Real.sqrt ((d : ℝ) * h ^ 2) := by
    exact Real.sqrt_le_sqrt hsum
  have hsqrt_eq : Real.sqrt ((d : ℝ) * h ^ 2) = Real.sqrt (d : ℝ) * h := by
    rw [Real.sqrt_mul (by positivity : 0 ≤ (d : ℝ)) (h ^ 2)]
    rw [Real.sqrt_sq_eq_abs]
    rw [abs_of_nonneg hh]
  rwa [hsqrt_eq] at hsqrt

end YangMills.Pacland.WilsonAnimals
