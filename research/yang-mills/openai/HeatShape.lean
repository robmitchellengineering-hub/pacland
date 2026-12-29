import Mathlib.MeasureTheory.Integral.Bochner.Set
import Mathlib.Tactic.Ring

open MeasureTheory
namespace YangMills.Pacland

theorem heat_shape {Y : Type*} [MeasurableSpace Y] (ν : Measure Y) (s : Y → ℝ)
    (hs : ∀ᵐ y ∂ν, s y ∈ Set.Icc (0:ℝ) 1)
    (hi : ∀ k : ℕ, Integrable (fun y => s y ^ k) ν)
    (D : ℕ → ℝ) (hd : ∀ k, D k = (∫ y, s y ^ k ∂ν) - ∫ y, s y ^ (k+1) ∂ν)
    (q : ℝ) (n : ℕ) :
    0 ≤ D n ∧ q * (D (n+1) - q * D n) ≤ D (n+2) - q * D (n+1) := by
  let f := fun (k : ℕ) (y : Y) => s y ^ k - s y ^ (k+1)
  have hf (k : ℕ) : Integrable (f k) ν := (hi k).sub (hi (k+1))
  have he (k : ℕ) : D k = ∫ y, f k y ∂ν := by
    rw [hd k, ← integral_sub (hi k) (hi (k+1))]
  have hg (k : ℕ) : D (k+1) - q * D k = ∫ y, f (k+1) y - q * f k y ∂ν := by
    rw [integral_sub (hf _) ((hf _).const_mul q), integral_const_mul, he (k+1), he k]
  constructor
  · rw [he n]
    apply integral_nonneg_of_ae
    filter_upwards [hs] with y hy
    unfold f
    rw [pow_succ]
    exact sub_nonneg.mpr (mul_le_of_le_one_right (pow_nonneg hy.1 n) hy.2)
  · rw [hg n, hg (n+1), ← integral_const_mul]
    apply integral_mono_ae (((hf _).sub ((hf _).const_mul q)).const_mul q)
      ((hf _).sub ((hf _).const_mul q))
    filter_upwards [hs] with y hy
    apply sub_nonneg.mp
    change 0 ≤ (f (n+2) y - q * f (n+1) y) - q * (f (n+1) y - q * f n y)
    have eq : (f (n+2) y - q * f (n+1) y) - q * (f (n+1) y - q * f n y) =
        s y ^ n * (1 - s y) * (s y - q)^2 := by
      unfold f
      ring
    rw [eq]
    exact mul_nonneg (mul_nonneg (pow_nonneg hy.1 _) (sub_nonneg.mpr hy.2)) (sq_nonneg _)

#print axioms heat_shape
end YangMills.Pacland
