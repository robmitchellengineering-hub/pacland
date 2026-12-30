import Mathlib
import PaclandProof.QM.TransferCertificate

/-!
Copyright (c) 2026 Rob Mitchell. All rights reserved.
Released under Apache 2.0 license as described in the file LICENSE.
Authors: Rob Mitchell
-/
/-!
# The operator / matrix lift of the transfer certificate (R1)

`TransferCertificate.lean` proves the *scalar* core: for `x² ≥ c·x` with `x ≥ 0` and `c > 0`, the
spectrum point satisfies `x = 0 ∨ c ≤ x`. This file is the *operator lift*: for a symmetric
positive-semidefinite matrix `L` (the `I − T` gap operator), the Loewner certificate
`∀ v, c·⟨v, L v⟩ ≤ ⟨v, L² v⟩` forces **every eigenvalue** `λ` of `L` to satisfy `λ = 0 ∨ c ≤ λ` —
the spectrum of `L` is contained in `{0} ∪ [c, ∞)`. This is the finite-dimensional step that turns
the recovered interacting estimate `(I−T)² ≥ c_G(I−T)` into a spectral gap for the transfer operator.
-/

noncomputable section

open scoped Matrix BigOperators

namespace PaclandProof

theorem transfer_certificate_eigenvalue_gap {m : ℕ} (L : Matrix (Fin m) (Fin m) ℝ)
    (hPSD : L.PosSemidef) {c : ℝ} (hc : 0 < c)
    (hcert : ∀ v : Fin m → ℝ, c * (v ⬝ᵥ (L *ᵥ v)) ≤ v ⬝ᵥ ((L * L) *ᵥ v)) :
    ∀ k : Fin m, hPSD.1.eigenvalues k = 0 ∨ c ≤ hPSD.1.eigenvalues k := by
  intro k
  let v : Fin m → ℝ := ⇑(hPSD.1.eigenvectorBasis k)
  have hvec : L *ᵥ v = (hPSD.1.eigenvalues k) • v := by
    exact hPSD.1.mulVec_eigenvectorBasis k
  have hcertv := hcert v
  -- the eigenvector basis is orthonormal, so ‖v‖² = v ⬝ᵥ v = 1
  have hunit : v ⬝ᵥ v = 1 := by
    have hnorm : ‖hPSD.1.eigenvectorBasis k‖ = 1 := (hPSD.1.eigenvectorBasis.orthonormal).1 k
    have hsq : ‖hPSD.1.eigenvectorBasis k‖ ^ 2 = 1 ^ 2 := by rw [hnorm]
    rw [EuclideanSpace.real_norm_sq_eq] at hsq
    norm_num at hsq
    simpa [v, dotProduct, sq] using hsq
  -- ⟨v, L v⟩ = λ · ‖v‖² = λ
  have hinner : v ⬝ᵥ (L *ᵥ v) = hPSD.1.eigenvalues k := by
    rw [hvec]
    calc
      v ⬝ᵥ ((hPSD.1.eigenvalues k) • v) = (hPSD.1.eigenvalues k) • (v ⬝ᵥ v) := by
        rw [dotProduct_smul]
      _ = hPSD.1.eigenvalues k := by simp [hunit]
  -- ⟨v, L² v⟩ = λ² · ‖v‖² = λ²
  have hinner2 : v ⬝ᵥ ((L * L) *ᵥ v) = (hPSD.1.eigenvalues k) ^ 2 := by
    have hsq : (L * L) *ᵥ v = (hPSD.1.eigenvalues k) ^ 2 • v := by
      calc
        (L * L) *ᵥ v = L *ᵥ (L *ᵥ v) := by rw [Matrix.mulVec_mulVec v L L]
        _ = L *ᵥ ((hPSD.1.eigenvalues k) • v) := by rw [hvec]
        _ = (hPSD.1.eigenvalues k) • (L *ᵥ v) := by
          rw [Matrix.mulVec_smul]
        _ = (hPSD.1.eigenvalues k) • ((hPSD.1.eigenvalues k) • v) := by rw [hvec]
        _ = (hPSD.1.eigenvalues k) ^ 2 • v := by rw [← mul_smul, ← pow_two]
    rw [hsq]
    calc
      v ⬝ᵥ ((hPSD.1.eigenvalues k) ^ 2 • v) = (hPSD.1.eigenvalues k) ^ 2 • (v ⬝ᵥ v) := by
        rw [dotProduct_smul]
      _ = (hPSD.1.eigenvalues k) ^ 2 := by simp [hunit]
  -- the scalar core: c·λ ≤ λ² and λ ≥ 0 ⟹ λ = 0 ∨ c ≤ λ
  have hquad : c * (hPSD.1.eigenvalues k) ≤ (hPSD.1.eigenvalues k) ^ 2 := by
    have hcertv' := hcertv
    rw [hinner, hinner2] at hcertv'
    exact hcertv'
  have hnonneg : 0 ≤ hPSD.1.eigenvalues k := by
    exact Matrix.PosSemidef.eigenvalues_nonneg hPSD k
  exact certificate_gap_scalar_of_nonneg hc hnonneg hquad

end PaclandProof
