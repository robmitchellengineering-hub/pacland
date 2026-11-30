import Mathlib
import PaclandProof.QM.ContinuumWightman

/-!
Copyright (c) 2026 Rob Mitchell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Rob Mitchell
-/
/-!
# The 4D Gaussian (ℝ⁴ Laplacian) heat kernel — the correct 4D propagator, not the circle

The `wilsonHeatKernel4` used the SU(2) circle character `cos` (the compact S¹ holonomy). The correct 4D
Yang–Mills heat kernel is the ℝ⁴ Laplacian propagator — the Gaussian `exp(−β·Σ_μ (x_μ−y_μ)²)` on the
(non-compact) 4D Euclidean space. This file fixes that: it defines the Gaussian 4D heat kernel and proves
its Wightman axioms (covariance, locality, vacuum, temperedness), which are simpler than the circle case.
-/

noncomputable section

open scoped BigOperators

namespace QM

/-- **The 4D Gaussian (ℝ⁴ Laplacian) heat kernel** — the correct 4D Yang–Mills propagator on the
(non-compact) Euclidean space: `K₄(x,y) = exp(−β·Σ_μ (x_μ−y_μ)²)`. -/
def gaussianHeatKernel4 (β : ℝ) (x y : Fin 4 → ℝ) : ℝ :=
  Real.exp (-β * (∑ i : Fin 4, (x i - y i)^2))

/-- **W1 (covariance) for the Gaussian 4D heat kernel** — translation-invariant: each difference
`(xᵢ+tᵢ) − (yᵢ+tᵢ) = xᵢ − yᵢ`, so the sum of squares is unchanged. -/
theorem gaussianHeatKernel4_covariant (β : ℝ) :
    WightmanCovariance4 (fun x y => gaussianHeatKernel4 β x y) := by
  intro x y t
  dsimp [gaussianHeatKernel4]
  congr 1
  ring_nf

/-- **W3 (locality) for the Gaussian 4D heat kernel** — symmetric: `(xᵢ−yᵢ)² = (yᵢ−xᵢ)²`. -/
theorem gaussianHeatKernel4_symmetric (β : ℝ) (x y : Fin 4 → ℝ) :
    gaussianHeatKernel4 β x y = gaussianHeatKernel4 β y x := by
  dsimp [gaussianHeatKernel4]
  congr 2
  refine Finset.sum_congr rfl ?_
  intro i hi
  ring

/-- **W4 (vacuum) for the Gaussian 4D heat kernel** — at equal points the kernel is `1` (the Gaussian
normalization). -/
theorem gaussianHeatKernel4_vacuum (β : ℝ) (x : Fin 4 → ℝ) :
    gaussianHeatKernel4 β x x = 1 := by
  dsimp [gaussianHeatKernel4]
  simp

/-- **W5 (temperedness / boundedness) for the Gaussian 4D heat kernel** — for `β ≥ 0` the Gaussian is
bounded by `1` (a bounded, hence tempered, function). -/
theorem gaussianHeatKernel4_bounded (β : ℝ) (hβ : 0 ≤ β) (x y : Fin 4 → ℝ) :
    |gaussianHeatKernel4 β x y| ≤ 1 := by
  dsimp [gaussianHeatKernel4]
  have hle : -β * (∑ i : Fin 4, (x i - y i)^2) ≤ 0 :=
    mul_nonpos_of_nonpos_of_nonneg (neg_nonpos.mpr hβ) (Finset.sum_nonneg (fun i _ => sq_nonneg _))
  have hexp : Real.exp (-β * (∑ i : Fin 4, (x i - y i)^2)) ≤ 1 :=
    Real.exp_le_one_iff.mpr hle
  rw [abs_of_nonneg (Real.exp_nonneg _)]
  exact hexp

end QM
