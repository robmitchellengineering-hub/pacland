import Mathlib.Data.Matrix.Basic
import Mathlib.LinearAlgebra.Matrix.NonsingularInverse

/-! # Operational reconstruction — recover dynamics and geometry without the internal representation

The v52 supplement's advance: a concrete example of recovering an object's **operational dynamics and
geometry** from its scalar responses alone. The mechanism is classical Hankel/realization theory: the
scalar response `f(w) = a·R_w·b` (for words `w` over the norm-5 rotation generators) is reconstructed
as `f(w) = α·T_w·β` with `α = a·C`, `T_p = C⁻¹·R_p·C`, `β = C⁻¹·b` — the generators are recovered up
to **similarity** (conjugation by the invertible `C`), without ever observing `R_p`. Kernel-checked here
are the two structural facts that make this work:

- `conjugation_preserves_product` — conjugation `R ↦ C⁻¹RC` preserves products, so the whole word
  algebra (all operational composition laws) is transported exactly.
- `similarity_preserves_metric` — if `RᵀR = 1` (an orthogonal rotation), the reconstructed generator
  `T = C⁻¹RC` preserves the pulled-back metric `G = CᵀC` (positive definite), so geometry is recovered
  up to similarity.
- `similarity_preserves_noncomm` — noncommutativity is preserved, so the operational noncommutative
  dynamics survive the reconstruction.

The `prime_operational_reconstruction.py` experiment (3267 held-out words, all preserved; reconstructed
generators noncommuting; invariant metric solved up to scale) is the concrete instance. The integral
lattice is NOT recovered by rational similarity (a genuine loss) — that stays open. -/

namespace PaclandProof

/-- **Conjugation preserves products.** `C⁻¹(R·S)C = (C⁻¹RC)(C⁻¹SC)`, so the map `R ↦ C⁻¹RC` is a
ring automorphism — every word identity (the operational composition law) is transported exactly. -/
theorem conjugation_preserves_product {n : ℕ} (R S C : Matrix (Fin n) (Fin n) ℚ) [Invertible C] :
    C⁻¹ * (R * S) * C = (C⁻¹ * R * C) * (C⁻¹ * S * C) := by
  simp [Matrix.mul_assoc, Matrix.mul_inv_of_invertible]

/-- **Similarity preserves the invariant metric (geometry recovered up to similarity).** If `RᵀR = 1`
(orthogonal), the conjugate `T = C⁻¹RC` preserves the pulled-back metric `G = CᵀC`: `TᵀGT = G`. The
reconstruction therefore recovers the Euclidean geometry up to the positive-definite rescaling `CᵀC`. -/
theorem similarity_preserves_metric {n : ℕ} (R C : Matrix (Fin n) (Fin n) ℚ) [Invertible C]
    (hR : R.transpose * R = 1) :
    (C⁻¹ * R * C).transpose * (C.transpose * C) * (C⁻¹ * R * C) = C.transpose * C := by
  have hCT : C * (C⁻¹ * R * C) = R * C := by
    simp [Matrix.mul_assoc, Matrix.mul_inv_of_invertible]
  have h1 : (C * (C⁻¹ * R * C)).transpose * (C * (C⁻¹ * R * C)) = C.transpose * C := by
    calc
      (C * (C⁻¹ * R * C)).transpose * (C * (C⁻¹ * R * C))
          = (R * C).transpose * (R * C) := by rw [hCT]
      _ = (C.transpose * R.transpose) * (R * C) := by rw [Matrix.transpose_mul]
      _ = C.transpose * (R.transpose * R) * C := by simp [Matrix.mul_assoc]
      _ = C.transpose * C := by rw [hR]; simp
  rw [Matrix.transpose_mul] at h1
  simpa [Matrix.mul_assoc] using h1

/-- **Similarity preserves noncommutativity (operational dynamics recovered).** If `R·S ≠ S·R`, then
`(C⁻¹RC)(C⁻¹SC) ≠ (C⁻¹SC)(C⁻¹RC)` — the reconstructed generators are noncommuting exactly when the
originals are. -/
theorem similarity_preserves_noncomm {n : ℕ} (R S C : Matrix (Fin n) (Fin n) ℚ) [Invertible C]
    (h : R * S ≠ S * R) :
    (C⁻¹ * R * C) * (C⁻¹ * S * C) ≠ (C⁻¹ * S * C) * (C⁻¹ * R * C) := by
  intro hc
  apply h
  have hc' : C⁻¹ * (R * S) * C = C⁻¹ * (S * R) * C := by
    simpa [conjugation_preserves_product R S C, conjugation_preserves_product S R C] using hc
  have hc2 : C * (C⁻¹ * (R * S) * C) * C⁻¹ = C * (C⁻¹ * (S * R) * C) * C⁻¹ :=
    congrArg (fun M => C * M * C⁻¹) hc'
  simpa [Matrix.mul_assoc, Matrix.mul_inv_of_invertible, Matrix.inv_mul_of_invertible] using hc2

end PaclandProof
