import Mathlib

/-!
Copyright (c) 2026 Rob Mitchell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Rob Mitchell
-/
/-!
# Operator tomography (QUATERNION-INTERMEDIATE-ORDERS — finite witnesses)

For an unknown inserted linear operator `X`, the mixed measurements are `M_X = O·X·C` where `C` is the
reachability (controllability) matrix and `O` the observability matrix. When `O` and `C` are invertible,
the `d²` scalar entries of `M_X` recover `X` exactly: `X = O⁻¹·M_X·C⁻¹`. A nonzero difference `X − Y`
has a nonzero entry, hence a separating mixed experiment.
-/

noncomputable section

namespace PaclandProof

/-- **Mixed operator tomography (the recovery).** `M = O·X·C` with `O`, `C` invertible gives
`X = O⁻¹·M·C⁻¹` — the `d²` scalar entries of `M` determine `X`. -/
theorem mixed_operator_tomography {d : Type*} [Fintype d] [DecidableEq d]
    (O X C M : Matrix d d ℝ) (hO : IsUnit O.det) (hC : IsUnit C.det)
    (hM : M = O * X * C) :
    X = O⁻¹ * M * C⁻¹ := by
  rw [hM]
  calc
    X = X * (1 : Matrix d d ℝ) := by simp
    _ = X * (C * C⁻¹) := by rw [← Matrix.mul_nonsing_inv C hC]
    _ = (X * C) * C⁻¹ := by rw [Matrix.mul_assoc]
    _ = (1 : Matrix d d ℝ) * (X * C) * C⁻¹ := by simp
    _ = (O⁻¹ * O) * (X * C) * C⁻¹ := by rw [← Matrix.nonsing_inv_mul O hO]
    _ = O⁻¹ * (O * (X * C)) * C⁻¹ := by rw [Matrix.mul_assoc]
    _ = O⁻¹ * (O * X * C) * C⁻¹ := by rw [Matrix.mul_assoc]

/-- **A nonzero difference has a separating entry.** If `D = X − Y ≠ 0`, some coordinate `(i, j)` has
`D i j ≠ 0` — a separating mixed experiment. -/
theorem exists_nonzero_entry {d : Type*} [Fintype d] [DecidableEq d]
    (D : Matrix d d ℝ) (hD : D ≠ 0) :
    ∃ i j, D i j ≠ 0 := by
  contrapose! hD
  ext i j
  exact hD i j

/-- **The tomography is injective.** If `O`, `C` are invertible and `O·X·C = O·Y·C`, then `X = Y` —
the reconstruction is faithful. -/
theorem tomography_injective {d : Type*} [Fintype d] [DecidableEq d]
    (O X Y C : Matrix d d ℝ) (hO : IsUnit O.det) (hC : IsUnit C.det)
    (h : O * X * C = O * Y * C) :
    X = Y := by
  have hX := mixed_operator_tomography O X C (O * X * C) hO hC rfl
  have hY := mixed_operator_tomography O Y C (O * Y * C) hO hC rfl
  rw [hX, hY, h]

end PaclandProof
