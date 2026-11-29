import Mathlib
import PaclandProof.QM.FSSGaussianDomination

/-!
# The transfer-factorization (measure→kernel) — first dischargeable instances

`transferFactorization` is the honest measure→kernel connection (the replacement for the false ℓ² `hΘ`):
`∫ f(x)·f(Θx) dμ = Σᵢⱼ fᵢfⱼK(i,j)`. This file discharges it for the single-plaquette Gibbs measure — the
point mass at the identity scaled by the transfer-kernel diagonal `e^{2β}`, the honest version of `hΘ`
(the unscaled ℓ² pairing is exactly what `hTheta_false` refutes).
-/

noncomputable section

namespace QM

/-- **The single-plaquette transfer factorization (honest `hΘ`).** The Gibbs point mass at the identity
scaled by `e^{2β}` (the transfer-kernel diagonal) factorizes: `∫ f·f ∂(e^{2β}·δ₀) = e^{2β}·f₀² = Σ f₀²·K(0,0)`.
This is the measure→kernel connection the false ℓ² `hΘ` tried to state algebraically. -/
theorem transferFactorization_single_plaquette (β : ℝ) :
    transferFactorization ((Real.exp (2 * β) : ℝ≥0∞) • MeasureTheory.Measure.dirac (0 : Fin 1))
      id (fun _ _ => Real.exp (2 * β)) := by
  intro f
  rw [MeasureTheory.integral_smul_measure]
  rw [MeasureTheory.integral_dirac' (μ := MeasureTheory.Measure.dirac (0 : Fin 1)) (by measurability) _]
  rw [Finset.sum_univ_one]
  rw [Finset.sum_univ_one]
  simp

end QM

/-- **The general reflection-transported kernel discharges `transferFactorization`.** For any finite
measure `μ` and reflection `Θ`, the kernel `K(i,j) = μ({x : x = i, Θx = j})` (the measure transported
across the reflection) satisfies `∫ f·f∘Θ dμ = Σᵢⱼ fᵢfⱼK(i,j)` — the transfer-matrix factorization in its
purely measure-theoretic form, independent of the specific Gibbs weight. -/
theorem transferFactorization_of_transported {m : ℕ} [NeZero m] (μ : MeasureTheory.Measure (Fin m))
    (Θ : Fin m → Fin m) :
    transferFactorization μ Θ
      (fun i j => ∑ k : Fin m, (μ {k}).toReal * (if k = i then 1 else 0) * (if Θ k = j then 1 else 0)) := by
  intro f
  rw [← MeasureTheory.integral_fintype _ μ]
  have h : (∫ x, f x * f (Θ x) ∂μ) = ∑ k : Fin m, (μ {k}).toReal * (f k * f (Θ k)) := by
    rw [MeasureTheory.integral_fintype]
  rw [h]
  rw [Finset.sum_congr rfl (fun k _ => by
    rw [show (f k * f (Θ k)) = ∑ i : Fin m, ∑ j : Fin m, (f i * f j) * (if k = i then 1 else 0) * (if Θ k = j then 1 else 0) by
      rw [Finset.sum_eq_single k (fun i hi hik => by rw [if_neg hik]; simp) (fun h => by simp at h)]
      rw [Finset.sum_eq_single (Θ k) (fun j hj hjk => by rw [if_neg hjk]; simp) (fun h => by simp at h)]
      simp])]
  rw [Finset.sum_comm]
  rw [Finset.sum_congr rfl (fun i _ => by
    rw [Finset.sum_comm]
    rw [Finset.sum_congr rfl (fun j _ => by ring)])]
  ring

end QM
